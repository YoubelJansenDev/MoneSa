# MoneSa (Money Saving)

**MoneSa** adalah aplikasi **akuntan keuangan pribadi** lintas platform (**Mobile & Desktop**) dengan tampilan **Clean Soft Liquid Glass** (Dark Mode & Light Mode).

> **Konsep Utama:** MoneSa **bukan** aplikasi penyimpan uang atau e-wallet, melainkan buku besar pribadi untuk mencatat setiap uang yang masuk, mengelompokkannya ke kantong keuangan Anda (**BCA, OVO, ShopeePay, GoPay**), mencatat pengeluaran spesifik (contoh: *"Cafe A — Rp 59.000 via OVO"*), memotong uang jajan mingguan secara otomatis, dan melihat estimasi tabungan jika konsisten selama **2 minggu** maupun **1 bulan**.

---

## Preview Desain UI

| Mobile — Dark Liquid Glass | Mobile — Light Liquid Glass |
| :---: | :---: |
| ![MoneSa Mobile Dark](design/mockups/monesa-mobile-dark.jpg) | ![MoneSa Mobile Light](design/mockups/monesa-mobile-light.jpg) |

| Desktop — Dark Liquid Glass |
| :---: |
| ![MoneSa Desktop Dark](design/mockups/monesa-desktop-dark.jpg) |

*(Prototipe interaktif HTML juga tersedia di `design/index.html`.)*

---

## Fitur Utama

- **Saldo Murni dari Input Pengguna:** Tampilan saldo hanya menampilkan uang yang benar-benar diinput ke kantong Anda.
- **Tombol `+` untuk Duit Masuk:** Input uang masuk ke salah satu dari 4 kantong utama (**BCA, OVO, ShopeePay, GoPay**) dengan opsi menandainya sebagai **Uang Jajan Mingguan**.
- **Auto-Deduct Uang Jajan Mingguan:** Klik **Catat Pengeluaran** untuk mengetik bebas nama tempat/keperluan (misal `Cafe A`, `GrabBike`, `Makan Siang`) — saldo kantong dan sisa uang jajan mingguan langsung terpotong otomatis secara atomik di server.
- **Slide Estimasi Konsistensi:** Halaman khusus yang memproyeksikan total tabungan jika pola hemat mingguan dipertahankan selama **2 Minggu** dan **1 Bulan (4 Minggu)** lengkap dengan grafik pengeluaran harian.
- **Riwayat Transaksi Terpaginasi:** Pencatatan lengkap arus masuk & keluar dengan logo brand vektor SVG (`BCA`, `OVO`, `ShopeePay`, `GoPay`, `Grab`, `Gojek`, `DANA`, `Mandiri`, `BRI`, `Cash`).
- **Dual Theme & Privacy Toggle:** Mendukung **Dark Mode** & **Light Mode** bernuansa Liquid Glass serta tombol sembunyikan saldo (`Rp •••••••`).

---

## Tech Stack

| Layer | Teknologi | Keterangan |
| :--- | :--- | :--- |
| **Frontend (Mobile & Desktop)** | **Flutter (Dart)** | `flutter_riverpod`, `go_router`, `dio`, `flutter_svg`, `flutter_secure_storage`, `google_fonts` |
| **Backend REST API** | **Golang** | `chi/v5`, `pgx/v5`, `validator/v10`, `golang-jwt/jwt/v5`, `golang.org/x/crypto/argon2` |
| **Database** | **PostgreSQL** | Dikelola via **DBeaver**, nominal Rupiah presisi `BIGINT`, transaksi ACID `BEGIN ... COMMIT` |

---

## Fondasi Keamanan

Seluruh sistem dibangun mengacu pada checklist keamanan pada `docs/SECURITY.md`:
- **Password Hashing:** **Argon2id** dengan salt kriptografis acak per pengguna & constant-time verification.
- **Autentikasi:** Access Token **JWT** berumur pendek (15 menit) + rotasi Refresh Token tersimpan aman (`flutter_secure_storage`).
- **Anti-IDOR & Server-Side Calculation:** Setiap query SQL memverifikasi kepemilikan `user_id` dari token JWT, dengan seluruh kalkulasi saldo & proyeksi dilakukan di backend dalam row-locked transaction (`FOR UPDATE`).
- **Proteksi API:** Rate limiting pada endpoint autentikasi (`429 Too Many Requests`), CORS whitelist ketat, parameterized queries 100% (anti SQL Injection), HTTP Security Headers, redacted JSON logging, serta pesan error generik tanpa membocorkan stack trace.
- **Secret Hygiene:** File `.env` dan skema `.sql` lokal diblokir di `.gitignore` dan tidak disertakan di repositori.

---

## Struktur Proyek

```text
monesa/
├── backend/            # Golang REST API (handler -> service -> repository) & CLI Argon2id
├── frontend/           # Flutter App (Mobile Android/iOS, Desktop Windows, & Web)
├── design/             # Interactive Liquid Glass prototype, 11 SVG brand logos, & UI mockups
├── docs/               # PRD.md, DESIGN_SYSTEM.md, ARCHITECTURE.md, SECURITY.md
├── AGENTS.md           # Panduan kerja AI coding agent
└── CLAUDE.md           # Pointer @AGENTS.md
```

---

## Menjalankan Secara Lokal

### 1. Backend (Golang)
Salin `backend/.env.example` menjadi `backend/.env`, isi konfigurasi PostgreSQL & `JWT_SECRET` minimal 32 karakter, lalu jalankan:

```powershell
cd backend
go mod tidy
go test ./...
go run ./cmd/api
```

### 2. Frontend (Flutter)
Pastikan Flutter SDK sudah terpasang di `PATH`, lalu jalankan:

```powershell
cd frontend
flutter pub get
flutter analyze
flutter test

# Jalankan di Chrome (Web)
flutter run -d chrome --web-port=3000

# Atau jalankan di Windows Desktop
flutter run -d windows
```
