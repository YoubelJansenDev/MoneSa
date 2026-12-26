# Security & Performance Checklist — MoneSa

Dokumen ini mengadopsi seluruh **22 poin utama (termasuk revisi teknis) + 6 poin rekomendasi produksi** dari *Panduan Keamanan & Performa Aplikasi*, dipetakan secara spesifik untuk stack **Flutter + Golang + PostgreSQL (DBeaver)**.

> **Prinsip Utama:** Keamanan dibangun sejak baris kode pertama, bukan ditambahkan belakangan. Setiap PR/fitur baru wajib patuh pada aturan di bawah ini.

---

## 01 Authentication, Authorization & Secrets

| # | Aturan | Implementasi Wajib di MoneSa | Status Target |
|---|---|---|---|
| **1** | **Simpan API Key & Secret di Sisi Server** | `JWT_SECRET`, `DATABASE_URL`, dan secret pihak ketiga hanya hidup di `.env` backend Golang. Dilarang keras menyimpan secret di kode Flutter/Dart. | Mandatory V1 |
| **2** | **Otorisasi Tingkat Objek (Anti-IDOR)** | Setiap query `SELECT/UPDATE/DELETE` di Golang wajib menyertakan `AND user_id = $userID` yang diambil dari JWT claims yang sudah terverifikasi, **bukan** dari body/query parameter. | Mandatory V1 |
| **3** | **Jangan Percaya Kalkulasi dari Client** | Flutter hanya mengirim item transaksi/alokasi (`wallet_id`, `amount`). Backend Golang wajib menghitung ulang total alokasi, validasi saldo mencukupi, dan update saldo di dalam transaksi PostgreSQL (`SELECT ... FOR UPDATE`). | Mandatory V1 |
| **4** | **Matikan Mode Debug di Produksi** | Gunakan `APP_ENV=production` dan `APP_DEBUG=false`. Nonaktifkan stack trace HTTP dan pprof endpoints di produksi. | Mandatory V1 |
| **5** | **Validasi Input di Sisi Server** | Semua endpoint Golang wajib memvalidasi payload via `go-playground/validator` + validasi bisnis (nominal `> 0`, batas maksimal wajar, panjang string, format UUID, enum `income/expense/transfer`). | Mandatory V1 |
| **6** | **Sembunyikan `.env` & File Rahasia** | `.env`, `*.pem`, `*.key`, `*.p12`, `*.jks` wajib terdaftar di `.gitignore`. Hanya `.env.example` (tanpa nilai asli) yang boleh masuk Git. Web server memblokir akses dotfiles. | Mandatory V1 |
| **7** | **Hash Password dengan Argon2id (Revisi)** | **Dilarang menggunakan MD5, SHA-1, atau SHA-256.** Wajib menggunakan **Argon2id** (`memory=64MB, iterations=3, parallelism=4, salt=16 bytes random, keyLen=32`) untuk seluruh password termasuk akun `YoubelMonesa`. | Mandatory V1 |
| **8** | **Gunakan HTTPS di Seluruh Endpoint** | Semua komunikasi produksi Flutter -> Golang wajib melalui HTTPS (TLS 1.2/1.3) dengan auto-redirect HTTP -> HTTPS. | Pre-Release |
| **9** | **Rate-Limit Login & Reset Password** | Endpoint `/api/v1/auth/login` dan `/api/v1/auth/password` dibatasi maksimal **5 percobaan gagal per menit per IP dan per username** (mengembalikan `429 Too Many Requests`). | Mandatory V1 |
| **10** | **Kunci CORS ke Domain Resmi (Revisi)** | Dilarang menggunakan `Access-Control-Allow-Origin: *` pada API terautentikasi. Batasi ke whitelist `ALLOWED_ORIGINS`. **Catatan:** CORS hanya proteksi browser; verifikasi Bearer JWT di server tetap lapisan pertahanan utama. | Mandatory V1 |
| **11** | **Timeout untuk Panggilan Eksternal & DB** | Semua panggilan HTTP keluar dan query PostgreSQL wajib menggunakan `context.WithTimeout` (5–10 detik), serta `ReadTimeout`/`WriteTimeout`/`IdleTimeout` pada `http.Server` Golang. | Mandatory V1 |
| **12** | **Jangan Pernah Log Token atau Password** | Middleware logging (`slog`) wajib me-redact header `Authorization`, `Cookie`, serta field `password`, `password_hash`, `access_token`, dan `refresh_token`. | Mandatory V1 |

---

## 02 Performance, UX & Data Handling

| # | Aturan | Implementasi Wajib di MoneSa | Status Target |
|---|---|---|---|
| **13** | **Skeleton Screen Saat Memuat Data** | Dashboard, Wallet list, Analytics chart, dan Transaction list di Flutter wajib menampilkan shimmer skeleton UI saat `AsyncLoading`, bukan blank screen atau spinner polos. | Mandatory V1 |
| **14** | **Format Gambar Modern & Ringan** | Semua ikon & logo brand (BCA, DANA, OVO, ShopeePay, Grab, Gojek, dll.) memakai **SVG vektor** (`< 5 KB` per file). Avatar/ilustrasi foto memakai **WebP** terkompresi, bukan PNG besar. | Mandatory V1 |
| **15** | **Paginasi untuk Daftar Panjang** | `GET /api/v1/transactions` wajib menerapkan cursor/offset pagination (default `limit=20`, maksimum `limit=50`). Dilarang `SELECT * FROM transactions` tanpa `LIMIT`. | Mandatory V1 |
| **16** | **Pindahkan Proses Lambat ke Background** | Pembuatan laporan bulanan/tahunan (export CSV/PDF) diproses melalui background worker queue (goroutine worker pool + status polling), bukan memblokir HTTP request. | Mandatory V1 |
| **17** | **Lazy Loading di Bawah Lipatan (Revisi)** | Daftar transaksi panjang menggunakan `ListView.builder` / `SliverList` (lazy render). Hero Balance Card & elemen utama di atas layar (above the fold) dirender langsung tanpa delay lazy loading. | Mandatory V1 |
| **18** | **Hapus Akun Uji Coba & Debug Flag** | Tidak ada akun dummy (`admin@test.com` / `123456`) atau debug route di produksi. Akun `YoubelMonesa` memakai password kuat ber-hash Argon2id dan flag `must_change_password = TRUE` saat setup awal. | Mandatory V1 |
| **19** | **Sembunyikan Stack Trace pada Error** | Error `500` hanya mengembalikan JSON ramah (`{"error":"Terjadi kesalahan pada sistem, silakan coba lagi nanti.","request_id":"..."}`). Detail error SQL/stack trace hanya dicatat di log internal server. | Mandatory V1 |
| **20** | **Validasi Upload File & Magic Bytes (Revisi)** | Jika pengguna mengunggah foto profil/bukti transaksi: batasi ukuran maksimal **2 MB**, allowlist ketat (`image/webp`, `image/jpeg`, `image/png`), validasi **magic bytes** biner asli (bukan cuma ekstensi/MIME), acak nama file ke UUID, dan simpan di luar folder eksekusi kode. | Mandatory V1 |
| **21** | **Matikan Directory Listing** | Konfigurasi Nginx (`autoindex off;`) dan Golang tidak pernah mengekspos `http.FileServer` langsung ke folder internal/upload. | Pre-Release |
| **22** | **Uji Semuanya & Laporan Audit Jujur** | Sebelum rilis, jalankan unit test, integration test, dan audit keamanan menyeluruh lalu buat laporan terbuka poin mana yang sudah lulus dan mana yang masih perlu tindakan manual. | Pre-Release |

---

## 03 Rekomendasi Tambahan Produksi (Poin 23–28)

| # | Aturan | Implementasi Wajib di MoneSa | Status Target |
|---|---|---|---|
| **23** | **Cegah SQL Injection & XSS** | 100% query PostgreSQL di Golang menggunakan parameterized queries (`$1, $2` via `pgx/v5`), dilarang `fmt.Sprintf` untuk nilai SQL. Untuk tampilan Web/HTML, pastikan output selalu di-escape & gunakan CSP. | Mandatory V1 |
| **24** | **Amankan Token Sesi & Proteksi CSRF** | Mobile & Desktop menyimpan token di `flutter_secure_storage`. Jika Flutter Web memakai cookie sesi, wajib `HttpOnly`, `Secure`, `SameSite=Strict` + validasi token anti-CSRF pada mutasi (`POST/PUT/DELETE`). | Mandatory V1 |
| **25** | **Pasang HTTP Security Headers** | Middleware Golang / Reverse Proxy wajib menambahkan: `Strict-Transport-Security`, `Content-Security-Policy`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, dan `Referrer-Policy: no-referrer`. | Mandatory V1 |
| **26** | **Audit Dependensi Rutin** | Jalankan `govulncheck ./...` pada backend Golang dan pemeriksaan paket/CVE pada `pubspec.lock` Flutter sebelum rilis. | Pre-Release |
| **27** | **Backup PostgreSQL Otomatis & Uji Restore** | Jadwalkan backup harian (`pg_dump` terkompresi + terenkripsi) ke penyimpanan terpisah dan lakukan simulasi *restore* berkala lewat DBeaver/`pg_restore`. | Pre-Release |
| **28** | **Monitoring Error & Uptime** | Integrasikan pelaporan crash/error (misal Sentry dengan redaction data sensitif) dan pantau endpoint `/health` untuk deteksi downtime cepat. | Pre-Release |

---

## 04 Pre-Release Verification Protocol
Sebelum aplikasi dirilis ke produksi, jalankan audit akhir terhadap semua 28 poin di atas dan catat hasilnya secara transparan (Lulus / Belum / Butuh Tindakan Manual Pengguna seperti pemasangan sertifikat SSL & jadwal backup server).
