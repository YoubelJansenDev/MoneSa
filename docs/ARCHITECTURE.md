# Architecture — MoneSa (Money Saving)

## 01 System Overview
```text
[Flutter Client: Android / iOS / Windows / Web — Liquid Glass UI]
        │
        │  HTTPS (TLS 1.3) + JSON REST API + Bearer JWT
        ▼
[Reverse Proxy (Nginx / Caddy) — TLS, HSTS, Security Headers, No Directory Listing]
        │
        ▼
[Golang REST API Server (Chi + Validator + Rate Limiter + Structured Logging)]
        │
        │  Parameterized Queries (pgx/v5 Connection Pool + ACID Transactions)
        ▼
[PostgreSQL 16+ Database — Schema & Seed Executed via DBeaver]
```

## 02 Tech Stack
| Area | Tool / Library | Purpose |
|---|---|---|
| **Frontend Framework** | Flutter 3.x (Dart) | Single codebase untuk Mobile (Android/iOS) & Desktop (Windows/macOS/Web) |
| **Frontend State & Routing** | `flutter_riverpod`, `go_router` | State management reaktif & routing adaptif Mobile/Desktop |
| **Frontend Networking** | `dio` | HTTP client dengan interceptor JWT refresh, timeout eksplisit, & error mapping |
| **Frontend Charts & Assets** | `fl_chart`, `flutter_svg`, `lucide_icons_flutter` | Sparkline, bar chart, donut chart, logo SVG brand (BCA, OVO, ShopeePay, GoPay, Grab, Gojek) |
| **Frontend Secure Storage** | `flutter_secure_storage` | Penyimpanan token terenkripsi (Keychain/Keystore/Windows Credential Manager) |
| **Backend Language & Router** | Go 1.22+, `go-chi/chi/v5` | REST API cepat, modular, dengan middleware keamanan composable |
| **Backend Database Driver** | `jackc/pgx/v5` (`pgxpool`) | Native PostgreSQL driver dengan parameterized query ketat |
| **Password Hashing** | `golang.org/x/crypto/argon2` | Hashing password **Argon2id** dengan salt kriptografis acak |
| **Auth Token** | `golang-jwt/jwt/v5` | Access Token JWT (15 menit) + Refresh Token rotasi di DB |
| **Validation** | `go-playground/validator/v10` | Validasi tipe data, batas nominal, panjang teks, dan aturan bisnis di server |
| **Database** | PostgreSQL 16+ | Penyimpanan ACID; skema & seed dijalankan manual via **DBeaver** |
| **Logging** | Go `log/slog` (JSON) | Structured logging dengan middleware redaction untuk field sensitif |

## 03 Project Structure
```text
monesa/
├── AGENTS.md                       # Aturan utama AI coding agent
├── CLAUDE.md                       # Pointer `@AGENTS.md` untuk Claude Code
├── .gitignore                      # Blokir .env, *.key, *.pem, build artifacts
├── docs/
│   ├── PRD.md                      # Product Requirements Document
│   ├── DESIGN_SYSTEM.md            # Token Liquid Glass Dark/Light, tipografi, komponen
│   ├── ARCHITECTURE.md             # Dokumen arsitektur & alur data ini
│   ├── SECURITY.md                 # 28 poin checklist keamanan & performa
│   └── DATABASE_SCHEMA.sql         # DDL PostgreSQL + seed YoubelMonesa (untuk DBeaver)
├── design/
│   ├── index.html                  # Interactive Liquid Glass Prototype (live auto-deduct & estimator)
│   ├── assets/logos/               # 11 SVG vektor (MoneSa, BCA, OVO, ShopeePay, GoPay, Grab, Gojek, dll.)
│   └── mockups/                    # 4 High-Res Mockups (Mobile & Desktop, Dark & Light)
├── backend/                        # Golang REST API (fase implementasi berikutnya)
│   ├── cmd/
│   │   ├── api/main.go             # Entry point server HTTP
│   │   └── hashpass/main.go        # CLI helper generate Argon2id hash untuk DBeaver seed
│   └── internal/                   # config, database, middleware, domain, repository, service, handler
└── frontend/                       # Flutter Multi-Platform App (fase implementasi berikutnya)
    ├── assets/logos/               # Salinan SVG dari design/assets/logos/
    └── lib/
        ├── core/                   # theme (Liquid Glass), network, router, reusable glass widgets
        └── features/               # auth, dashboard, wallets, allowance, transactions, analytics, profile
```

## 04 Data Flow

### A. Login Flow (`YoubelMonesa`)
1. User login via `POST /api/v1/auth/login` (melewati Rate Limiter: maks 5 percobaan gagal/menit per IP & akun).
2. Backend memverifikasi password terhadap `password_hash` via **Argon2id**.
3. Server mengembalikan Access Token JWT (15m) + Refresh Token (rotasi DB 7d), disimpan Flutter di `flutter_secure_storage`.

### B. Expense Input & Auto-Deduction Flow (Contoh: "Cafe A" Rp 59.000 via OVO)
1. User mengisi form di Flutter:
   - `title`: `"Cafe A"`
   - `wallet_id`: ID kantong **OVO**
   - `category_id`: ID kategori **Makanan & Minuman**
   - `amount`: `59000`
   - `counts_toward_weekly_budget`: `true`
2. Backend Golang memvalidasi kepemilikan `wallet_id` & `category_id` milik `user_id` dari JWT (anti-IDOR) serta `amount > 0`.
3. Dalam satu **PostgreSQL Transaction (`BEGIN ... COMMIT`)**:
   - Row lock `SELECT balance FROM wallets WHERE id = $1 AND user_id = $2 FOR UPDATE`.
   - Verifikasi saldo OVO mencukupi; kurangi `wallets.balance = wallets.balance - 59000`.
   - Insert baris baru di `transactions` dengan `counts_toward_weekly_budget = true`.
4. Server menghitung ulang secara server-side:
   - Saldo terbaru OVO & Total Balance.
   - `weekly_spent` minggu berjalan dan `weekly_remaining = weekly_limit - weekly_spent` (misal: `275.000 - 59.000 = 216.000`).
   - Estimasi proyeksi konsistensi **2 Minggu** dan **1 Bulan**.
5. Flutter langsung merender angka terbaru tanpa menghitung logika bisnis kritikal secara sepihak di client.

### C. Consistency Projection Calculation (Server-Side)
Endpoint `GET /api/v1/analytics/projection` menghitung secara server-side dari data riil PostgreSQL:
- `weekly_allowance_limit` (misal `Rp 275.000`)
- `current_week_spent` (misal `Rp 59.000`)
- `current_week_remaining = MAX(0, weekly_allowance_limit - current_week_spent)` (misal `Rp 216.000`)
- `recurring_weekly_saving_allocation` (opsional, dari alokasi rutin ke kantong tabungan BCA)
- `projected_2_weeks_gain = (current_week_remaining + recurring_weekly_saving_allocation) * 2`
- `projected_1_month_gain = (current_week_remaining + recurring_weekly_saving_allocation) * 4`
- `projected_total_2_weeks = current_total_balance + projected_2_weeks_gain`
- `projected_total_1_month = current_total_balance + projected_1_month_gain`

## 05 Core REST API Endpoints (Draft Contract)
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/health` | Health check minimal (`{"status":"ok"}`) |
| `POST` | `/api/v1/auth/login` | Login (`YoubelMonesa`), rate-limited |
| `POST` | `/api/v1/auth/refresh` | Rotasi Refresh Token & Access Token |
| `POST` | `/api/v1/auth/logout` | Revoke Refresh Token |
| `PUT` | `/api/v1/auth/password` | Ganti password (Argon2id) |
| `GET` | `/api/v1/dashboard` | Total Balance, 4 Primary Wallets, Weekly Allowance Status, Projection Summary |
| `GET/POST/PUT/DELETE` | `/api/v1/wallets` | CRUD kantong (BCA, OVO, ShopeePay, GoPay, dll.) |
| `GET/PUT` | `/api/v1/budgets/weekly` | Atur nominal jatah mingguan (misal `Rp 275.000`) & hari mulai siklus minggu |
| `POST` | `/api/v1/allocations` | Input pendapatan & alokasi ke beberapa kantong secara atomik |
| `GET/POST/DELETE` | `/api/v1/transactions` | Riwayat transaksi terpaginasi + input pengeluaran (`Cafe A`), masuk, transfer |
| `GET` | `/api/v1/analytics?range=1M` | Bar Chart pengeluaran & Donut Chart kategori (`1M/3M/6M/1Y`) |
| `GET` | `/api/v1/analytics/projection` | Kalkulasi estimasi konsisten **2 Minggu**, **1 Bulan**, & **3 Bulan** |
| `POST` | `/api/v1/exports` | Background job queue untuk export CSV/PDF |

## 06 Database & DBeaver Workflow
- Seluruh nominal uang disimpan sebagai **`BIGINT` (Rupiah bulat)** tanpa error floating-point.
- Skema lengkap (termasuk tabel `weekly_budgets`, 4 kantong utama `BCA/OVO/ShopeePay/GoPay`, dan seed `YoubelMonesa`) siap di-execute manual via **DBeaver** di [`docs/DATABASE_SCHEMA.sql`](./DATABASE_SCHEMA.sql).

## 07 Scalability & Maintainability
- Modular feature-first di Flutter; layered clean architecture (`handler -> service -> repository`) di Golang.
- Indeks komposit PostgreSQL menjaga query paginasi dan agregasi mingguan/bulanan tetap instan.
- Proses export laporan berat dipindahkan ke background worker queue (Poin 16 checklist keamanan).
