package domain

import (
	"errors"
	"time"

	"github.com/google/uuid"
)

var (
	ErrNotFound            = errors.New("data tidak ditemukan")
	ErrInvalidCredentials  = errors.New("username atau password salah")
	ErrAccountDisabled     = errors.New("akun tidak aktif")
	ErrInsufficientBalance = errors.New("saldo kantong tidak mencukupi")
	ErrSameWalletTransfer  = errors.New("kantong asal dan tujuan tidak boleh sama")
	ErrInvalidRefreshToken = errors.New("refresh token tidak valid atau sudah kedaluwarsa")
	ErrInvalidOldPassword  = errors.New("password lama tidak sesuai")
)

type User struct {
	ID                 uuid.UUID `json:"id"`
	Username           string    `json:"username"`
	DisplayName        string    `json:"display_name"`
	PasswordHash       string    `json:"-"`
	MustChangePassword bool      `json:"must_change_password"`
	ThemePreference    string    `json:"theme_preference"`
	HideBalanceDefault bool      `json:"hide_balance_default"`
	IsActive           bool      `json:"is_active"`
	CreatedAt          time.Time `json:"created_at"`
}

type Wallet struct {
	ID             uuid.UUID `json:"id"`
	UserID         uuid.UUID `json:"user_id"`
	Name           string    `json:"name"`
	Purpose        string    `json:"purpose"`
	WalletKind     string    `json:"wallet_kind"`
	BrandKey       string    `json:"brand_key"`
	AccentHex      string    `json:"accent_hex"`
	Balance        int64     `json:"balance"`
	MonthlyTarget  int64     `json:"monthly_target"`
	IsSavingPocket bool      `json:"is_saving_pocket"`
	SortOrder      int16     `json:"sort_order"`
}

type Category struct {
	ID       uuid.UUID `json:"id"`
	Name     string    `json:"name"`
	Kind     string    `json:"kind"`
	IconKey  string    `json:"icon_key"`
	ColorHex string    `json:"color_hex"`
}

type Transaction struct {
	ID                uuid.UUID  `json:"id"`
	UserID            uuid.UUID  `json:"user_id"`
	WalletID          uuid.UUID  `json:"wallet_id"`
	WalletName        string     `json:"wallet_name"`
	WalletBrandKey    string     `json:"wallet_brand_key"`
	TargetWalletID    *uuid.UUID `json:"target_wallet_id,omitempty"`
	CategoryID        *uuid.UUID `json:"category_id,omitempty"`
	CategoryName      string     `json:"category_name,omitempty"`
	TxType            string     `json:"tx_type"`
	Amount            int64      `json:"amount"`
	Title             string     `json:"title"`
	MerchantKey       *string    `json:"merchant_key,omitempty"`
	Notes             *string    `json:"notes,omitempty"`
	IsWeeklyAllowance bool       `json:"is_weekly_allowance"`
	TransactionDate   time.Time  `json:"transaction_date"`
	CreatedAt         time.Time  `json:"created_at"`
}

type WeeklySummary struct {
	WeekStart       time.Time `json:"week_start"`
	WeeklyIncome    int64     `json:"weekly_income"`
	WeeklySpent     int64     `json:"weekly_spent"`
	WeeklyRemaining int64     `json:"weekly_remaining"`
	PercentLeft     int       `json:"percent_left"`
}

type DailySpending struct {
	Label  string `json:"label"`
	Amount int64  `json:"amount"`
}

type DashboardResponse struct {
	User         User          `json:"user"`
	TotalBalance int64         `json:"total_balance"`
	Wallets      []Wallet      `json:"wallets"`
	Weekly       WeeklySummary `json:"weekly"`
}

type ProjectionResponse struct {
	TotalBalance          int64           `json:"total_balance"`
	Weekly                WeeklySummary   `json:"weekly"`
	Projected2WeeksGain   int64           `json:"projected_2_weeks_gain"`
	Projected2WeeksTotal  int64           `json:"projected_2_weeks_total"`
	Projected1MonthGain   int64           `json:"projected_1_month_gain"`
	Projected1MonthTotal  int64           `json:"projected_1_month_total"`
	DailySpending         []DailySpending `json:"daily_spending"`
}

type PaginatedTransactionsResponse struct {
	Items   []Transaction `json:"items"`
	Limit   int           `json:"limit"`
	Offset  int           `json:"offset"`
	HasMore bool          `json:"has_more"`
}

// ---------- Request DTOs ----------

type LoginRequest struct {
	Username   string `json:"username" validate:"required,min=3,max=50"`
	Password   string `json:"password" validate:"required,min=1,max=128"`
	DeviceName string `json:"device_name" validate:"omitempty,max=120"`
}

type AuthResponse struct {
	AccessToken  string    `json:"access_token"`
	RefreshToken string    `json:"refresh_token"`
	ExpiresAt    time.Time `json:"expires_at"`
	User         User      `json:"user"`
}

type RefreshRequest struct {
	RefreshToken string `json:"refresh_token" validate:"required,min=16,max=256"`
	DeviceName   string `json:"device_name" validate:"omitempty,max=120"`
}

type LogoutRequest struct {
	RefreshToken string `json:"refresh_token" validate:"omitempty,max=256"`
}

type ChangePasswordRequest struct {
	OldPassword string `json:"old_password" validate:"required,min=1,max=128"`
	NewPassword string `json:"new_password" validate:"required,min=8,max=128"`
}

type CreateIncomeRequest struct {
	WalletID          uuid.UUID  `json:"wallet_id" validate:"required"`
	Amount            int64      `json:"amount" validate:"required,gt=0,lte=100000000000"`
	Title             string     `json:"title" validate:"required,min=1,max=120"`
	IsWeeklyAllowance bool       `json:"is_weekly_allowance"`
	Notes             *string    `json:"notes" validate:"omitempty,max=500"`
	TransactionDate   *time.Time `json:"transaction_date"`
}

type CreateExpenseRequest struct {
	WalletID                 uuid.UUID  `json:"wallet_id" validate:"required"`
	CategoryID               *uuid.UUID `json:"category_id"`
	Amount                   int64      `json:"amount" validate:"required,gt=0,lte=100000000000"`
	Title                    string     `json:"title" validate:"required,min=1,max=120"`
	CountsTowardWeeklyBudget bool       `json:"counts_toward_weekly_budget"`
	Notes                    *string    `json:"notes" validate:"omitempty,max=500"`
	TransactionDate          *time.Time `json:"transaction_date"`
}

type CreateTransferRequest struct {
	SourceWalletID uuid.UUID `json:"source_wallet_id" validate:"required"`
	TargetWalletID uuid.UUID `json:"target_wallet_id" validate:"required"`
	Amount         int64     `json:"amount" validate:"required,gt=0,lte=100000000000"`
	Title          string    `json:"title" validate:"required,min=1,max=120"`
	Notes          *string   `json:"notes" validate:"omitempty,max=500"`
}
