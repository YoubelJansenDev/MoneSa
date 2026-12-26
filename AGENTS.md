# Agent Instructions — MoneSa

## 01 Purpose
File ini memberikan konteks dan aturan wajib untuk setiap AI coding agent yang bekerja pada proyek **MoneSa (Money Saving)**. Ikuti seluruh aturan ini pada setiap sesi sebelum menulis kode.

## 02 Before You Start
- Baca `docs/PRD.md` untuk memahami tujuan produk, fitur V1, dan batas *Out of Scope*.
- Baca `docs/DESIGN_SYSTEM.md` sebelum membuat atau mengubah UI apa pun.
- Baca `docs/ARCHITECTURE.md` sebelum membuat file baru, endpoint, atau menambahkan dependensi.
- Baca `docs/SECURITY.md` sebelum menulis logic autentikasi, query database, API, upload file, atau konfigurasi produksi.
- Periksa komponen dan aset yang sudah ada (termasuk `design/assets/logos/`) sebelum membuat yang baru.

## 03 General Rules
- **Stack Tetap:** Frontend wajib **Flutter (Dart)** untuk Mobile & Desktop; Backend wajib **Golang**; Database wajib **PostgreSQL** (DDL dikelola dan dieksekusi manual oleh pengguna di **DBeaver**).
- **Desain Presisi:** Ikuti `docs/DESIGN_SYSTEM.md` secara ketat. Dilarang menambah warna hardcoded di luar token Dark Mode & Light Mode.
- **Dual Theme & Responsive:** Setiap layar wajib mendukung **Dark Mode & Light Mode** serta bekerja rapi di **Mobile (`< 640px`)** dan **Desktop (`> 1024px`)**.
- **Scope Discipline:** Hanya bangun fitur yang ada di `docs/PRD.md`. Tanya pengguna terlebih dahulu sebelum menambahkan fitur baru.
- **Modular & Bersih:** Satu file/komponen untuk satu tanggung jawab. Jangan buat file duplikat atau tidak perlu.

## 04 Code Guidelines
- **Flutter:** Gunakan `flutter_riverpod`, `go_router`, `ThemeExtension<MoneSaColors>`, `FontFeature.tabularFigures()` untuk semua nominal Rupiah, dan `flutter_svg` untuk logo brand (BCA, DANA, OVO, ShopeePay, GoPay, Grab, Gojek, Cash).
- **Wajib Tangani 3 State:** Setiap tampilan data wajib menangani state **Loading (Skeleton Screen)**, **Error (pesan ramah)**, dan **Empty State**.
- **Golang:** Ikuti arsitektur `handler -> service -> repository`. Gunakan `pgx/v5` parameterized queries (`$1, $2`), `context.WithTimeout`, dan `BIGINT` untuk seluruh nominal Rupiah.
- **Atomic Ledger:** Setiap mutasi saldo wallet (income, allocation, expense, transfer) wajib berjalan di dalam transaksi PostgreSQL (`BEGIN ... COMMIT`) dengan kalkulasi sisi server.

## 05 Security (Wajib Patuh `docs/SECURITY.md`)
- **Dilarang keras** menaruh API key, JWT secret, atau kredensial DB di kode frontend atau commit `.env` ke Git.
- **Anti-IDOR:** Semua query data pengguna wajib memfilter `user_id` dari token JWT yang sudah diverifikasi server.
- **Password Hashing:** Wajib **Argon2id** (dilarang MD5/SHA-256).
- **Never Trust Client Totals:** Validasi seluruh input di backend Golang dan hitung ulang total alokasi/saldo di server.
- **No Sensitive Logging:** Jangan pernah mencetak password, JWT, atau refresh token di log maupun mengembalikan stack trace mentah ke client.
- **Pagination Mandatory:** Semua endpoint list transaksi wajib menggunakan `LIMIT` + pagination (default 20, max 50).

## 06 Useful Commands
```bash
# Backend (Golang) — dijalankan dari folder backend/
go mod tidy
go run ./cmd/api
go test ./...
govulncheck ./...

# Frontend (Flutter) — dijalankan dari folder frontend/
flutter pub get
flutter analyze
flutter test
flutter run -d windows   # Desktop preview
flutter run              # Mobile preview
```

## 07 When Unsure
- Cek folder `docs/` terlebih dahulu (`PRD.md`, `DESIGN_SYSTEM.md`, `ARCHITECTURE.md`, `SECURITY.md`, `DATABASE_SCHEMA.sql`).
- Cek konvensi kode yang sudah ada di proyek.
- Tanyakan ke pengguna sebelum mengubah skema database PostgreSQL (karena pengguna mengeksekusi SQL secara manual di DBeaver) atau membuat perubahan arsitektur besar.
