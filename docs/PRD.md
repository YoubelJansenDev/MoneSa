# Product Requirements Document — MoneSa

## 01 Product Overview
- **Product Name:** MoneSa (Money Saving)
- **Tagline:** Personal finance accountant bernuansa *Liquid Glass* yang bersih untuk mencatat pendapatan, mengalokasikan dana, melacak jajan harian, dan memproyeksikan konsistensi tabungan.
- **Description:** MoneSa adalah aplikasi pencatatan dan alokasi keuangan pribadi lintas platform (Mobile & Desktop) berbasis Flutter, Golang, dan PostgreSQL. MoneSa **bukan** aplikasi penyimpan uang atau e-wallet, melainkan buku besar akuntan pribadi: pengguna menginput uang masuk (atau jatah mingguan), mengalokasikannya ke kantong utama (**BCA**, **OVO**, **ShopeePay**, **GoPay**), mencatat pengeluaran spesifik (seperti *"Cafe A — Rp 59.000 via OVO"*), dan langsung melihat sisa dana serta estimasi total uang jika konsisten menabung selama **2 minggu** maupun **1 bulan**.

## 02 Problem
Pengeluaran harian yang tersebar di berbagai e-wallet (OVO, ShopeePay, GoPay) dan rekening tabungan (BCA) sering membuat pengguna kehilangan jejak:
- Tidak langsung sadar berapa sisa jatah mingguan setelah jajan di tempat tertentu (misal dari Rp 275.000/minggu terpakai Rp 59.000 di Cafe A).
- Sulit melihat gambaran masa depan: *"Kalau pola hemat & alokasi saya konsisten 2 minggu atau 1 bulan ke depan, uang saya bakal terkumpul berapa?"*

## 03 Goal
Membantu pengguna (`YoubelMonesa`) mencatat pendapatan, memantau jatah mingguan dengan pengurangan otomatis per transaksi, dan memvisualisasikan proyeksi tabungan 2 minggu & 1 bulan secara instan dalam waktu **< 20 detik per input**, di HP maupun Desktop.

## 04 Target Users
- **Primary User:** `YoubelMonesa` (pengguna utama pribadi yang mengelola dana di **BCA**, **OVO**, **ShopeePay**, dan **GoPay**).
- **Future Expansion (Ready by Architecture):** Pengguna individu lain yang ingin memakai pendekatan *pocket allocation + weekly budget projection* tanpa menghubungkan kredensial bank asli.

## 05 Core Features (Version 1)
- **Personal Account Authentication:** Login aman untuk `YoubelMonesa` dengan password ter-hash **Argon2id**, sesi JWT + Refresh Token, serta fitur ganti password.
- **4 Kantong Utama (Primary Wallets) + Kantong Kustom:**
  - Default langsung fokus pada 4 kantong utama: **BCA** (Tabungan), **OVO** (Transportasi & Jajan), **ShopeePay** (Belanja & Makanan), dan **GoPay** (Harian & QRIS).
  - Tetap mendukung penambahan kantong tambahan (DANA, Mandiri, BRI, Cash) jika diperlukan suatu saat.
- **Input Duit Masuk via Tombol `+` & Tampilan Saldo Murni:**
  - Tombol bulat utama **`+`** di tengah Bottom Navigation (dan tombol `+ Input Duit Masuk` di Desktop) berfungsi khusus untuk **menginput duit masuk** ke salah satu kantong (**BCA, OVO, ShopeePay, GoPay**) dengan opsi menandainya sebagai **Uang Jajan Mingguan**.
  - Seluruh angka yang tampil di Dashboard (Total Saldo, saldo per kantong, dan Uang Jajan Mingguan) murni berasal dari uang yang benar-benar diinput pengguna — mulai dari `Rp 0` tanpa angka dummy agar 100% sinkron.
- **Tombol `Catat Pengeluaran` & Pengurangan Otomatis (Auto-Deduction):**
  - Pada kartu **Uang Jajan Mingguan** di Home terdapat tombol **`Catat Pengeluaran`**.
  - Saat pengguna menginput pengeluaran spesifik — contoh: **`"Cafe A"`**, kategori **Makanan & Cafe**, via **OVO**, nominal **Rp 59.000** — sistem otomatis mengurangi saldo kantong **OVO** sekaligus memotong **Uang Jajan Mingguan** (`Rp 275.000 - Rp 59.000 = Rp 216.000`) secara atomik di server.
- **Halaman/Slide Terpisah untuk Estimasi Konsistensi (2 Minggu & 1 Bulan):**
  - Halaman **Home** dijaga tetap super bersih (hanya Total Saldo, Uang Jajan Mingguan + tombol `Catat Pengeluaran`, dan 4 Kantong Utama).
  - Fitur **Estimasi Konsistensi 2 Minggu & 1 Bulan** ditempatkan pada tab/slide terpisah (**Estimasi**) agar pengguna bisa melihat proyeksi tabungan dan grafik mingguan kapan saja tanpa membuat Home terasa penuh.
- **Dashboard & Analytics Bernuansa Liquid Glass:**
  - Kartu **Total Balance** (dengan eye toggle hide/show saldo + sparkline), kartu **Uang Jajan Mingguan**, kartu **Estimasi Konsistensi (2 Minggu & 1 Bulan)**, grid 4 kantong utama (**BCA, OVO, ShopeePay, GoPay**), grafik pengeluaran (`1M`, `3M`, `6M`, `1Y`), donut breakdown kategori, dan daftar transaksi terbaru dengan logo brand.
- **Dual Theme & Responsive Multi-Platform:**
  - Estetika **Clean Soft Liquid Glass** pada **Dark Mode** dan **Light Mode**.
  - Adaptif untuk **Mobile (Android/iOS)** dan **Desktop (Windows/macOS/Web)**.

## 06 Out of Scope (for now)
- Penyimpanan uang sungguhan, transfer riil, atau integrasi payment gateway (Midtrans/Xendit/BI-FAST).
- Scraping atau Open Banking API otomatis ke mutasi asli BCA, OVO, ShopeePay, atau GoPay.
- Fitur investasi saham, reksadana, kripto, atau multi-mata uang selain IDR (`Rp`).
- Scan struk otomatis berbasis AI/OCR di V1.
- Admin dashboard multi-tenant, split-bill sosial, atau registrasi publik terbuka.

## 07 Success Metrics
- 100% transaksi harian (`Cafe A`, Grab/Gojek, belanja, alokasi BCA) tercatat akurat dengan pengurangan saldo & jatah mingguan otomatis tanpa selisih.
- Pengguna selalu mengetahui sisa jatah mingguan dan proyeksi tabungan 2 minggu / 1 bulan dalam satu pandangan di Dashboard.
- Waktu input transaksi baru < 20 detik di HP maupun Desktop.
- Memenuhi seluruh 28 poin checklist keamanan & performa pada `docs/SECURITY.md`.
