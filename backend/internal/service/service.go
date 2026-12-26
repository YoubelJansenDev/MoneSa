package service

import (
	"context"
	"errors"
	"time"

	"github.com/google/uuid"

	"monesa/backend/internal/domain"
	"monesa/backend/internal/repository"
	"monesa/backend/internal/security"
)

type AuthService struct {
	repo     *repository.Repository
	tokenMgr *security.TokenManager
}

func NewAuthService(repo *repository.Repository, tokenMgr *security.TokenManager) *AuthService {
	return &AuthService{repo: repo, tokenMgr: tokenMgr}
}

func (s *AuthService) Login(ctx context.Context, req domain.LoginRequest, ip, ua string) (*domain.AuthResponse, error) {
	user, err := s.repo.GetUserByUsername(ctx, req.Username)
	if err != nil {
		if errors.Is(err, domain.ErrNotFound) {
			s.repo.InsertAuditLog(ctx, nil, "AUTH_LOGIN_FAILED", ip, ua)
			return nil, domain.ErrInvalidCredentials
		}
		return nil, err
	}

	if !user.IsActive {
		return nil, domain.ErrAccountDisabled
	}

	ok, err := security.VerifyPassword(req.Password, user.PasswordHash)
	if err != nil || !ok {
		s.repo.InsertAuditLog(ctx, &user.ID, "AUTH_LOGIN_FAILED", ip, ua)
		return nil, domain.ErrInvalidCredentials
	}

	resp, err := s.issueTokens(ctx, user, req.DeviceName)
	if err != nil {
		return nil, err
	}
	s.repo.InsertAuditLog(ctx, &user.ID, "AUTH_LOGIN_SUCCESS", ip, ua)
	return resp, nil
}

func (s *AuthService) Refresh(ctx context.Context, req domain.RefreshRequest) (*domain.AuthResponse, error) {
	oldHash := security.HashToken(req.RefreshToken)
	_, userID, err := s.repo.FindValidRefreshToken(ctx, oldHash)
	if err != nil {
		return nil, err
	}

	// Rotate refresh token.
	_ = s.repo.RevokeRefreshToken(ctx, oldHash)

	user, err := s.repo.GetUserByID(ctx, userID)
	if err != nil {
		return nil, domain.ErrInvalidRefreshToken
	}
	if !user.IsActive {
		return nil, domain.ErrAccountDisabled
	}

	return s.issueTokens(ctx, user, req.DeviceName)
}

func (s *AuthService) Logout(ctx context.Context, rawRefreshToken string, userID uuid.UUID, ip, ua string) error {
	if rawRefreshToken != "" {
		_ = s.repo.RevokeRefreshToken(ctx, security.HashToken(rawRefreshToken))
	}
	s.repo.InsertAuditLog(ctx, &userID, "AUTH_LOGOUT", ip, ua)
	return nil
}

func (s *AuthService) ChangePassword(ctx context.Context, userID uuid.UUID, req domain.ChangePasswordRequest, ip, ua string) error {
	user, err := s.repo.GetUserByID(ctx, userID)
	if err != nil {
		return err
	}
	ok, err := security.VerifyPassword(req.OldPassword, user.PasswordHash)
	if err != nil || !ok {
		return domain.ErrInvalidOldPassword
	}

	newHash, err := security.HashPassword(req.NewPassword)
	if err != nil {
		return err
	}
	if err := s.repo.UpdateUserPassword(ctx, userID, newHash); err != nil {
		return err
	}
	s.repo.InsertAuditLog(ctx, &userID, "PASSWORD_CHANGED", ip, ua)
	return nil
}

func (s *AuthService) issueTokens(ctx context.Context, user *domain.User, deviceName string) (*domain.AuthResponse, error) {
	accessToken, expiresAt, err := s.tokenMgr.GenerateAccessToken(user.ID, user.Username)
	if err != nil {
		return nil, err
	}

	rawRefresh, refreshHash, err := security.GenerateOpaqueRefreshToken()
	if err != nil {
		return nil, err
	}

	refreshExp := time.Now().UTC().Add(s.tokenMgr.RefreshTTL())
	if err := s.repo.SaveRefreshToken(ctx, user.ID, refreshHash, deviceName, refreshExp); err != nil {
		return nil, err
	}

	return &domain.AuthResponse{
		AccessToken:  accessToken,
		RefreshToken: rawRefresh,
		ExpiresAt:    expiresAt,
		User:         *user,
	}, nil
}

// ---------- Finance Service ----------

type FinanceService struct {
	repo *repository.Repository
}

func NewFinanceService(repo *repository.Repository) *FinanceService {
	return &FinanceService{repo: repo}
}

func (s *FinanceService) GetDashboard(ctx context.Context, userID uuid.UUID) (*domain.DashboardResponse, error) {
	user, err := s.repo.GetUserByID(ctx, userID)
	if err != nil {
		return nil, err
	}

	wallets, err := s.repo.ListWalletsByUser(ctx, userID)
	if err != nil {
		return nil, err
	}

	var total int64
	for _, w := range wallets {
		total += w.Balance
	}

	weekStart := StartOfCurrentWeekWIB(time.Now())
	weeklyIncome, weeklySpent, _, err := s.repo.GetWeeklyAllowanceTotals(ctx, userID, weekStart)
	if err != nil {
		return nil, err
	}

	return &domain.DashboardResponse{
		User:         *user,
		TotalBalance: total,
		Wallets:      wallets,
		Weekly:       BuildWeeklySummary(weekStart, weeklyIncome, weeklySpent),
	}, nil
}

func (s *FinanceService) GetProjection(ctx context.Context, userID uuid.UUID) (*domain.ProjectionResponse, error) {
	wallets, err := s.repo.ListWalletsByUser(ctx, userID)
	if err != nil {
		return nil, err
	}

	var total int64
	for _, w := range wallets {
		total += w.Balance
	}

	weekStart := StartOfCurrentWeekWIB(time.Now())
	weeklyIncome, weeklySpent, daily, err := s.repo.GetWeeklyAllowanceTotals(ctx, userID, weekStart)
	if err != nil {
		return nil, err
	}

	return BuildProjection(total, weekStart, weeklyIncome, weeklySpent, daily), nil
}

func (s *FinanceService) ListWallets(ctx context.Context, userID uuid.UUID) ([]domain.Wallet, error) {
	return s.repo.ListWalletsByUser(ctx, userID)
}

func (s *FinanceService) ListCategories(ctx context.Context, userID uuid.UUID) ([]domain.Category, error) {
	return s.repo.ListCategoriesByUser(ctx, userID)
}

func (s *FinanceService) ListTransactions(ctx context.Context, userID uuid.UUID, limit, offset int) (*domain.PaginatedTransactionsResponse, error) {
	if limit <= 0 {
		limit = 20
	}
	if limit > 50 {
		limit = 50
	}
	if offset < 0 {
		offset = 0
	}

	items, hasMore, err := s.repo.ListTransactionsPaginated(ctx, userID, limit, offset)
	if err != nil {
		return nil, err
	}
	return &domain.PaginatedTransactionsResponse{
		Items:   items,
		Limit:   limit,
		Offset:  offset,
		HasMore: hasMore,
	}, nil
}

func (s *FinanceService) RecordIncome(ctx context.Context, userID uuid.UUID, req domain.CreateIncomeRequest) (*domain.Transaction, error) {
	return s.repo.RecordIncomeTx(ctx, userID, req)
}

func (s *FinanceService) RecordExpense(ctx context.Context, userID uuid.UUID, req domain.CreateExpenseRequest) (*domain.Transaction, error) {
	return s.repo.RecordExpenseTx(ctx, userID, req)
}

func (s *FinanceService) RecordTransfer(ctx context.Context, userID uuid.UUID, req domain.CreateTransferRequest) (*domain.Transaction, error) {
	return s.repo.RecordTransferTx(ctx, userID, req)
}

func (s *FinanceService) DeleteTransaction(ctx context.Context, userID, txID uuid.UUID) error {
	return s.repo.DeleteTransactionTx(ctx, userID, txID)
}

// BuildWeeklySummary calculates server-side weekly remaining balance & percentage left.
func BuildWeeklySummary(weekStart time.Time, weeklyIncome, weeklySpent int64) domain.WeeklySummary {
	if weeklyIncome < 0 {
		weeklyIncome = 0
	}
	if weeklySpent < 0 {
		weeklySpent = 0
	}
	remaining := weeklyIncome - weeklySpent
	if remaining < 0 {
		remaining = 0
	}
	pctLeft := 0
	if weeklyIncome > 0 {
		pctLeft = int((remaining * 100) / weeklyIncome)
	}
	return domain.WeeklySummary{
		WeekStart:       weekStart,
		WeeklyIncome:    weeklyIncome,
		WeeklySpent:     weeklySpent,
		WeeklyRemaining: remaining,
		PercentLeft:     pctLeft,
	}
}

// BuildProjection computes the 2-week and 1-month (4-week) consistency projection server-side.
func BuildProjection(totalBalance int64, weekStart time.Time, weeklyIncome, weeklySpent int64, daily []domain.DailySpending) *domain.ProjectionResponse {
	weekly := BuildWeeklySummary(weekStart, weeklyIncome, weeklySpent)
	gain2W := weekly.WeeklyRemaining * 2
	gain1M := weekly.WeeklyRemaining * 4

	return &domain.ProjectionResponse{
		TotalBalance:         totalBalance,
		Weekly:               weekly,
		Projected2WeeksGain:  gain2W,
		Projected2WeeksTotal: totalBalance + gain2W,
		Projected1MonthGain:  gain1M,
		Projected1MonthTotal: totalBalance + gain1M,
		DailySpending:        daily,
	}
}

// StartOfCurrentWeekWIB returns Monday 00:00:00 WIB (UTC+7) converted to UTC.
func StartOfCurrentWeekWIB(now time.Time) time.Time {
	wib := time.FixedZone("WIB", 7*3600)
	local := now.In(wib)
	weekday := int(local.Weekday())
	if weekday == 0 {
		weekday = 7 // Sunday -> 7
	}
	daysSinceMonday := weekday - 1
	monday := time.Date(local.Year(), local.Month(), local.Day()-daysSinceMonday, 0, 0, 0, 0, wib)
	return monday.UTC()
}
