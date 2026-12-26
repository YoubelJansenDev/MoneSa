package repository

import (
	"context"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/jackc/pgx/v5"
	"github.com/jackc/pgx/v5/pgxpool"

	"monesa/backend/internal/domain"
)

const queryTimeout = 5 * time.Second

type Repository struct {
	pool *pgxpool.Pool
}

func New(pool *pgxpool.Pool) *Repository {
	return &Repository{pool: pool}
}

func (r *Repository) GetUserByUsername(ctx context.Context, username string) (*domain.User, error) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	var u domain.User
	err := r.pool.QueryRow(ctx, `
		SELECT id, username, display_name, password_hash, must_change_password,
		       theme_preference, hide_balance_default, is_active, created_at
		FROM users
		WHERE username = $1
	`, username).Scan(
		&u.ID, &u.Username, &u.DisplayName, &u.PasswordHash, &u.MustChangePassword,
		&u.ThemePreference, &u.HideBalanceDefault, &u.IsActive, &u.CreatedAt,
	)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrNotFound
	}
	if err != nil {
		return nil, err
	}
	return &u, nil
}

func (r *Repository) GetUserByID(ctx context.Context, userID uuid.UUID) (*domain.User, error) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	var u domain.User
	err := r.pool.QueryRow(ctx, `
		SELECT id, username, display_name, password_hash, must_change_password,
		       theme_preference, hide_balance_default, is_active, created_at
		FROM users
		WHERE id = $1
	`, userID).Scan(
		&u.ID, &u.Username, &u.DisplayName, &u.PasswordHash, &u.MustChangePassword,
		&u.ThemePreference, &u.HideBalanceDefault, &u.IsActive, &u.CreatedAt,
	)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrNotFound
	}
	if err != nil {
		return nil, err
	}
	return &u, nil
}

func (r *Repository) UpdateUserPassword(ctx context.Context, userID uuid.UUID, newHash string) error {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	cmd, err := r.pool.Exec(ctx, `
		UPDATE users
		SET password_hash = $1, must_change_password = FALSE
		WHERE id = $2
	`, newHash, userID)
	if err != nil {
		return err
	}
	if cmd.RowsAffected() == 0 {
		return domain.ErrNotFound
	}
	return nil
}

func (r *Repository) InsertAuditLog(ctx context.Context, userID *uuid.UUID, action, ip, ua string) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	var ipPtr *string
	if ip != "" {
		ipPtr = &ip
	}
	_, _ = r.pool.Exec(ctx, `
		INSERT INTO audit_logs (user_id, action, ip_address, user_agent)
		VALUES ($1, $2, $3::inet, $4)
	`, userID, action, ipPtr, truncate(ua, 250))
}

func (r *Repository) SaveRefreshToken(ctx context.Context, userID uuid.UUID, tokenHash, deviceName string, expiresAt time.Time) error {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	_, err := r.pool.Exec(ctx, `
		INSERT INTO refresh_tokens (user_id, token_hash, device_name, expires_at)
		VALUES ($1, $2, $3, $4)
	`, userID, tokenHash, truncate(deviceName, 120), expiresAt)
	return err
}

func (r *Repository) FindValidRefreshToken(ctx context.Context, tokenHash string) (uuid.UUID, uuid.UUID, error) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	var tokenID, userID uuid.UUID
	err := r.pool.QueryRow(ctx, `
		SELECT id, user_id
		FROM refresh_tokens
		WHERE token_hash = $1 AND revoked_at IS NULL AND expires_at > NOW()
	`, tokenHash).Scan(&tokenID, &userID)
	if errors.Is(err, pgx.ErrNoRows) {
		return uuid.Nil, uuid.Nil, domain.ErrInvalidRefreshToken
	}
	if err != nil {
		return uuid.Nil, uuid.Nil, err
	}
	return tokenID, userID, nil
}

func (r *Repository) RevokeRefreshToken(ctx context.Context, tokenHash string) error {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	_, err := r.pool.Exec(ctx, `
		UPDATE refresh_tokens
		SET revoked_at = NOW()
		WHERE token_hash = $1 AND revoked_at IS NULL
	`, tokenHash)
	return err
}

func (r *Repository) ListWalletsByUser(ctx context.Context, userID uuid.UUID) ([]domain.Wallet, error) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	rows, err := r.pool.Query(ctx, `
		SELECT id, user_id, name, purpose, wallet_kind::text, brand_key, accent_hex,
		       balance, monthly_target, is_saving_pocket, sort_order
		FROM wallets
		WHERE user_id = $1 AND is_archived = FALSE
		ORDER BY sort_order ASC, name ASC
	`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	wallets := make([]domain.Wallet, 0, 4)
	for rows.Next() {
		var w domain.Wallet
		if err := rows.Scan(
			&w.ID, &w.UserID, &w.Name, &w.Purpose, &w.WalletKind, &w.BrandKey, &w.AccentHex,
			&w.Balance, &w.MonthlyTarget, &w.IsSavingPocket, &w.SortOrder,
		); err != nil {
			return nil, err
		}
		wallets = append(wallets, w)
	}
	return wallets, rows.Err()
}

func (r *Repository) ListCategoriesByUser(ctx context.Context, userID uuid.UUID) ([]domain.Category, error) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	rows, err := r.pool.Query(ctx, `
		SELECT id, name, kind::text, icon_key, color_hex
		FROM categories
		WHERE user_id = $1
		ORDER BY kind ASC, name ASC
	`, userID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	out := make([]domain.Category, 0, 8)
	for rows.Next() {
		var c domain.Category
		if err := rows.Scan(&c.ID, &c.Name, &c.Kind, &c.IconKey, &c.ColorHex); err != nil {
			return nil, err
		}
		out = append(out, c)
	}
	return out, rows.Err()
}

func (r *Repository) RecordIncomeTx(ctx context.Context, userID uuid.UUID, req domain.CreateIncomeRequest) (*domain.Transaction, error) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	var walletName, brandKey string
	var balance int64
	err = tx.QueryRow(ctx, `
		SELECT name, brand_key, balance
		FROM wallets
		WHERE id = $1 AND user_id = $2 AND is_archived = FALSE
		FOR UPDATE
	`, req.WalletID, userID).Scan(&walletName, &brandKey, &balance)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrNotFound
	}
	if err != nil {
		return nil, err
	}

	txDate := time.Now().UTC()
	if req.TransactionDate != nil {
		txDate = req.TransactionDate.UTC()
	}

	var t domain.Transaction
	err = tx.QueryRow(ctx, `
		INSERT INTO transactions (user_id, wallet_id, tx_type, amount, title, notes, is_weekly_allowance, transaction_date)
		VALUES ($1, $2, 'income', $3, $4, $5, $6, $7)
		RETURNING id, user_id, wallet_id, tx_type::text, amount, title, notes, is_weekly_allowance, transaction_date, created_at
	`, userID, req.WalletID, req.Amount, req.Title, req.Notes, req.IsWeeklyAllowance, txDate).Scan(
		&t.ID, &t.UserID, &t.WalletID, &t.TxType, &t.Amount, &t.Title, &t.Notes, &t.IsWeeklyAllowance, &t.TransactionDate, &t.CreatedAt,
	)
	if err != nil {
		return nil, err
	}

	_, err = tx.Exec(ctx, `
		UPDATE wallets SET balance = balance + $1 WHERE id = $2 AND user_id = $3
	`, req.Amount, req.WalletID, userID)
	if err != nil {
		return nil, err
	}

	if err := tx.Commit(ctx); err != nil {
		return nil, err
	}

	t.WalletName = walletName
	t.WalletBrandKey = brandKey
	return &t, nil
}

func (r *Repository) RecordExpenseTx(ctx context.Context, userID uuid.UUID, req domain.CreateExpenseRequest) (*domain.Transaction, error) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	var walletName, brandKey string
	var balance int64
	err = tx.QueryRow(ctx, `
		SELECT name, brand_key, balance
		FROM wallets
		WHERE id = $1 AND user_id = $2 AND is_archived = FALSE
		FOR UPDATE
	`, req.WalletID, userID).Scan(&walletName, &brandKey, &balance)
	if errors.Is(err, pgx.ErrNoRows) {
		return nil, domain.ErrNotFound
	}
	if err != nil {
		return nil, err
	}

	if balance < req.Amount {
		return nil, domain.ErrInsufficientBalance
	}

	var catName string
	if req.CategoryID != nil {
		err = tx.QueryRow(ctx, `
			SELECT name FROM categories WHERE id = $1 AND user_id = $2
		`, *req.CategoryID, userID).Scan(&catName)
		if errors.Is(err, pgx.ErrNoRows) {
			return nil, domain.ErrNotFound
		}
		if err != nil {
			return nil, err
		}
	}

	txDate := time.Now().UTC()
	if req.TransactionDate != nil {
		txDate = req.TransactionDate.UTC()
	}

	var t domain.Transaction
	err = tx.QueryRow(ctx, `
		INSERT INTO transactions (user_id, wallet_id, category_id, tx_type, amount, title, notes, is_weekly_allowance, transaction_date)
		VALUES ($1, $2, $3, 'expense', $4, $5, $6, $7, $8)
		RETURNING id, user_id, wallet_id, category_id, tx_type::text, amount, title, notes, is_weekly_allowance, transaction_date, created_at
	`, userID, req.WalletID, req.CategoryID, req.Amount, req.Title, req.Notes, req.CountsTowardWeeklyBudget, txDate).Scan(
		&t.ID, &t.UserID, &t.WalletID, &t.CategoryID, &t.TxType, &t.Amount, &t.Title, &t.Notes, &t.IsWeeklyAllowance, &t.TransactionDate, &t.CreatedAt,
	)
	if err != nil {
		return nil, err
	}

	_, err = tx.Exec(ctx, `
		UPDATE wallets SET balance = balance - $1 WHERE id = $2 AND user_id = $3
	`, req.Amount, req.WalletID, userID)
	if err != nil {
		return nil, err
	}

	if err := tx.Commit(ctx); err != nil {
		return nil, err
	}

	t.WalletName = walletName
	t.WalletBrandKey = brandKey
	t.CategoryName = catName
	return &t, nil
}

func (r *Repository) RecordTransferTx(ctx context.Context, userID uuid.UUID, req domain.CreateTransferRequest) (*domain.Transaction, error) {
	if req.SourceWalletID == req.TargetWalletID {
		return nil, domain.ErrSameWalletTransfer
	}

	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return nil, err
	}
	defer tx.Rollback(ctx)

	// Lock both wallets in deterministic ID order to avoid deadlocks.
	rows, err := tx.Query(ctx, `
		SELECT id, name, brand_key, balance
		FROM wallets
		WHERE user_id = $1 AND id IN ($2, $3) AND is_archived = FALSE
		ORDER BY id ASC
		FOR UPDATE
	`, userID, req.SourceWalletID, req.TargetWalletID)
	if err != nil {
		return nil, err
	}

	type wInfo struct {
		name, brand string
		balance     int64
	}
	found := make(map[uuid.UUID]wInfo, 2)
	for rows.Next() {
		var id uuid.UUID
		var info wInfo
		if err := rows.Scan(&id, &info.name, &info.brand, &info.balance); err != nil {
			rows.Close()
			return nil, err
		}
		found[id] = info
	}
	rows.Close()

	src, okSrc := found[req.SourceWalletID]
	_, okDst := found[req.TargetWalletID]
	if !okSrc || !okDst {
		return nil, domain.ErrNotFound
	}
	if src.balance < req.Amount {
		return nil, domain.ErrInsufficientBalance
	}

	var t domain.Transaction
	err = tx.QueryRow(ctx, `
		INSERT INTO transactions (user_id, wallet_id, target_wallet_id, tx_type, amount, title, notes, is_weekly_allowance, transaction_date)
		VALUES ($1, $2, $3, 'transfer', $4, $5, $6, FALSE, NOW())
		RETURNING id, user_id, wallet_id, target_wallet_id, tx_type::text, amount, title, notes, is_weekly_allowance, transaction_date, created_at
	`, userID, req.SourceWalletID, req.TargetWalletID, req.Amount, req.Title, req.Notes).Scan(
		&t.ID, &t.UserID, &t.WalletID, &t.TargetWalletID, &t.TxType, &t.Amount, &t.Title, &t.Notes, &t.IsWeeklyAllowance, &t.TransactionDate, &t.CreatedAt,
	)
	if err != nil {
		return nil, err
	}

	if _, err := tx.Exec(ctx, `UPDATE wallets SET balance = balance - $1 WHERE id = $2 AND user_id = $3`, req.Amount, req.SourceWalletID, userID); err != nil {
		return nil, err
	}
	if _, err := tx.Exec(ctx, `UPDATE wallets SET balance = balance + $1 WHERE id = $2 AND user_id = $3`, req.Amount, req.TargetWalletID, userID); err != nil {
		return nil, err
	}

	if err := tx.Commit(ctx); err != nil {
		return nil, err
	}

	t.WalletName = src.name
	t.WalletBrandKey = src.brand
	return &t, nil
}

func (r *Repository) DeleteTransactionTx(ctx context.Context, userID, txID uuid.UUID) error {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	tx, err := r.pool.Begin(ctx)
	if err != nil {
		return err
	}
	defer tx.Rollback(ctx)

	var walletID uuid.UUID
	var targetWalletID *uuid.UUID
	var txType string
	var amount int64

	err = tx.QueryRow(ctx, `
		SELECT wallet_id, target_wallet_id, tx_type::text, amount
		FROM transactions
		WHERE id = $1 AND user_id = $2
		FOR UPDATE
	`, txID, userID).Scan(&walletID, &targetWalletID, &txType, &amount)
	if errors.Is(err, pgx.ErrNoRows) {
		return domain.ErrNotFound
	}
	if err != nil {
		return err
	}

	switch txType {
	case "income", "allocation":
		var bal int64
		if err := tx.QueryRow(ctx, `SELECT balance FROM wallets WHERE id = $1 AND user_id = $2 FOR UPDATE`, walletID, userID).Scan(&bal); err != nil {
			return err
		}
		if bal < amount {
			return fmt.Errorf("%w: saldo tidak cukup untuk membatalkan duit masuk", domain.ErrInsufficientBalance)
		}
		if _, err := tx.Exec(ctx, `UPDATE wallets SET balance = balance - $1 WHERE id = $2 AND user_id = $3`, amount, walletID, userID); err != nil {
			return err
		}
	case "expense":
		if _, err := tx.Exec(ctx, `UPDATE wallets SET balance = balance + $1 WHERE id = $2 AND user_id = $3`, amount, walletID, userID); err != nil {
			return err
		}
	case "transfer":
		if targetWalletID != nil {
			var targetBal int64
			if err := tx.QueryRow(ctx, `SELECT balance FROM wallets WHERE id = $1 AND user_id = $2 FOR UPDATE`, *targetWalletID, userID).Scan(&targetBal); err != nil {
				return err
			}
			if targetBal < amount {
				return domain.ErrInsufficientBalance
			}
			if _, err := tx.Exec(ctx, `UPDATE wallets SET balance = balance - $1 WHERE id = $2 AND user_id = $3`, amount, *targetWalletID, userID); err != nil {
				return err
			}
			if _, err := tx.Exec(ctx, `UPDATE wallets SET balance = balance + $1 WHERE id = $2 AND user_id = $3`, amount, walletID, userID); err != nil {
				return err
			}
		}
	}

	if _, err := tx.Exec(ctx, `DELETE FROM transactions WHERE id = $1 AND user_id = $2`, txID, userID); err != nil {
		return err
	}

	return tx.Commit(ctx)
}

// ListTransactionsPaginated always enforces LIMIT (default 20, max 50) (Checklist #15).
func (r *Repository) ListTransactionsPaginated(ctx context.Context, userID uuid.UUID, limit, offset int) ([]domain.Transaction, bool, error) {
	if limit <= 0 {
		limit = 20
	}
	if limit > 50 {
		limit = 50
	}
	if offset < 0 {
		offset = 0
	}

	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	// Fetch limit+1 rows to accurately compute has_more.
	rows, err := r.pool.Query(ctx, `
		SELECT t.id, t.user_id, t.wallet_id, w.name, w.brand_key,
		       t.target_wallet_id, t.category_id, COALESCE(c.name, ''),
		       t.tx_type::text, t.amount, t.title, t.merchant_key, t.notes,
		       t.is_weekly_allowance, t.transaction_date, t.created_at
		FROM transactions t
		JOIN wallets w ON w.id = t.wallet_id AND w.user_id = t.user_id
		LEFT JOIN categories c ON c.id = t.category_id AND c.user_id = t.user_id
		WHERE t.user_id = $1
		ORDER BY t.transaction_date DESC, t.id DESC
		LIMIT $2 OFFSET $3
	`, userID, limit+1, offset)
	if err != nil {
		return nil, false, err
	}
	defer rows.Close()

	items := make([]domain.Transaction, 0, limit)
	for rows.Next() {
		var t domain.Transaction
		if err := rows.Scan(
			&t.ID, &t.UserID, &t.WalletID, &t.WalletName, &t.WalletBrandKey,
			&t.TargetWalletID, &t.CategoryID, &t.CategoryName,
			&t.TxType, &t.Amount, &t.Title, &t.MerchantKey, &t.Notes,
			&t.IsWeeklyAllowance, &t.TransactionDate, &t.CreatedAt,
		); err != nil {
			return nil, false, err
		}
		items = append(items, t)
	}
	if err := rows.Err(); err != nil {
		return nil, false, err
	}

	hasMore := len(items) > limit
	if hasMore {
		items = items[:limit]
	}
	return items, hasMore, nil
}

// GetWeeklyAllowanceTotals aggregates income & expenses marked as weekly allowance for the current week (starting Monday).
func (r *Repository) GetWeeklyAllowanceTotals(ctx context.Context, userID uuid.UUID, weekStart time.Time) (weeklyIncome int64, weeklySpent int64, daily []domain.DailySpending, err error) {
	ctx, cancel := context.WithTimeout(ctx, queryTimeout)
	defer cancel()

	weekEnd := weekStart.AddDate(0, 0, 7)

	err = r.pool.QueryRow(ctx, `
		SELECT
			COALESCE(SUM(CASE WHEN tx_type = 'income' AND is_weekly_allowance = TRUE THEN amount ELSE 0 END), 0),
			COALESCE(SUM(CASE WHEN tx_type = 'expense' AND is_weekly_allowance = TRUE THEN amount ELSE 0 END), 0)
		FROM transactions
		WHERE user_id = $1
		  AND transaction_date >= $2
		  AND transaction_date < $3
	`, userID, weekStart, weekEnd).Scan(&weeklyIncome, &weeklySpent)
	if err != nil {
		return 0, 0, nil, err
	}

	labels := []string{"Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"}
	totals := make([]int64, 7)

	rows, err := r.pool.Query(ctx, `
		SELECT EXTRACT(ISODOW FROM transaction_date)::int AS dow, COALESCE(SUM(amount), 0)
		FROM transactions
		WHERE user_id = $1
		  AND tx_type = 'expense'
		  AND transaction_date >= $2
		  AND transaction_date < $3
		GROUP BY dow
	`, userID, weekStart, weekEnd)
	if err != nil {
		return 0, 0, nil, err
	}
	defer rows.Close()

	for rows.Next() {
		var dow int
		var sum int64
		if err := rows.Scan(&dow, &sum); err != nil {
			return 0, 0, nil, err
		}
		if dow >= 1 && dow <= 7 {
			totals[dow-1] = sum
		}
	}
	if err := rows.Err(); err != nil {
		return 0, 0, nil, err
	}

	daily = make([]domain.DailySpending, 7)
	for i := 0; i < 7; i++ {
		daily[i] = domain.DailySpending{Label: labels[i], Amount: totals[i]}
	}
	return weeklyIncome, weeklySpent, daily, nil
}

func truncate(s string, max int) string {
	if len(s) <= max {
		return s
	}
	return s[:max]
}
