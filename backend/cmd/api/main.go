package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"github.com/go-chi/chi/v5"
	chimw "github.com/go-chi/chi/v5/middleware"

	"monesa/backend/internal/config"
	"monesa/backend/internal/database"
	"monesa/backend/internal/handler"
	"monesa/backend/internal/middleware"
	"monesa/backend/internal/repository"
	"monesa/backend/internal/security"
	"monesa/backend/internal/service"
)

func main() {
	logger := slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{
		Level: slog.LevelInfo,
	}))

	cfg, err := config.Load()
	if err != nil {
		logger.Error("config_load_failed", slog.String("error", err.Error()))
		os.Exit(1)
	}

	ctx := context.Background()
	pool, err := database.NewPostgresPool(ctx, cfg.DatabaseURL())
	if err != nil {
		logger.Error("database_connect_failed", slog.String("error", err.Error()))
		os.Exit(1)
	}
	defer pool.Close()

	tokenMgr := security.NewTokenManager(cfg.JWTSecret, cfg.JWTAccessTTL, cfg.JWTRefreshTTL)
	repo := repository.New(pool)
	authSvc := service.NewAuthService(repo, tokenMgr)
	financeSvc := service.NewFinanceService(repo)
	h := handler.New(authSvc, financeSvc, logger)

	authRateLimiter := middleware.NewRateLimiter(5, time.Minute)

	r := chi.NewRouter()
	r.Use(chimw.RequestID)
	r.Use(middleware.RedactedLogger(logger))
	r.Use(middleware.Recoverer(logger))
	r.Use(middleware.SecurityHeaders(cfg.AppEnv))
	r.Use(middleware.CORS(cfg.AllowedOrigins))

	r.Get("/health", h.Health)

	r.Route("/api/v1", func(api chi.Router) {
		// Public auth endpoints (rate-limited: max 5/min per IP)
		api.With(authRateLimiter.Middleware).Post("/auth/login", h.Login)
		api.Post("/auth/refresh", h.Refresh)

		// Protected endpoints (JWT verified, anti-IDOR)
		api.Group(func(priv chi.Router) {
			priv.Use(middleware.AuthMiddleware(tokenMgr))

			priv.Post("/auth/logout", h.Logout)
			priv.With(authRateLimiter.Middleware).Put("/auth/password", h.ChangePassword)

			priv.Get("/dashboard", h.Dashboard)
			priv.Get("/wallets", h.ListWallets)
			priv.Get("/categories", h.ListCategories)

			priv.Get("/transactions", h.ListTransactions)
			priv.Post("/transactions/income", h.RecordIncome)
			priv.Post("/transactions/expense", h.RecordExpense)
			priv.Post("/transactions/transfer", h.RecordTransfer)
			priv.Delete("/transactions/{id}", h.DeleteTransaction)

			priv.Get("/analytics/projection", h.Projection)
		})
	})

	srv := &http.Server{
		Addr:         cfg.ServerAddr,
		Handler:      r,
		ReadTimeout:  10 * time.Second,
		WriteTimeout: 15 * time.Second,
		IdleTimeout:  60 * time.Second,
	}

	go func() {
		logger.Info("monesa_api_started", slog.String("addr", cfg.ServerAddr), slog.String("env", cfg.AppEnv))
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			logger.Error("server_listen_failed", slog.String("error", err.Error()))
			os.Exit(1)
		}
	}()

	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGINT, syscall.SIGTERM)
	<-stop

	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	_ = srv.Shutdown(shutdownCtx)
	logger.Info("monesa_api_stopped")
}
