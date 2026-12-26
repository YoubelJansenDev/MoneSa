# Design System — MoneSa (Money Saving)

## 01 Brand Identity
**Clean, Soft Liquid Glass, Ethereal Minimalism, Trustworthy Fintech.**
Menggabungkan kebersihan tipografi fintech modern dengan sentuhan **Liquid Glass** (kaca cair transparan ala iOS modern/VisionOS): sudut yang jauh lebih halus dan organik, lapisan kaca buram (*frosted translucent glass*) dengan pantulan cahaya tipis (*specular top-edge highlight*), serta semburat cahaya latar (*ambient aurora mesh*) yang super lembut agar tampilan tidak pernah terasa kaku atau kotak keras — tetap ultra-clean di **Dark Mode** maupun **Light Mode**, baik di **HP** maupun **Desktop**.

---

## 02 Colour Palette & Liquid Glass Tokens

### A. Dark Mode (Obsidian Liquid Glass)
| Token Name | Value / Hex | Use For |
|---|---|---|
| `bg-canvas` | `#07090E` | Deep midnight obsidian backdrop |
| `ambient-orb-1` | `rgba(16, 185, 129, 0.16)` | Soft emerald aurora glow (top-right / behind balance) |
| `ambient-orb-2` | `rgba(56, 189, 248, 0.12)` | Soft sapphire/cyan ambient depth (bottom-left) |
| `ambient-orb-3` | `rgba(139, 92, 246, 0.10)` | Subtle violet ambient depth (analytics side) |
| `glass-surface` | `rgba(255, 255, 255, 0.055)` | Primary Liquid Glass cards (`blur: 24px`) |
| `glass-surface-elevated` | `rgba(255, 255, 255, 0.09)` | Nested tiles, pills, inputs, quick actions (`blur: 18px`) |
| `glass-border` | `rgba(255, 255, 255, 0.11)` | Subtle translucent outer edge |
| `glass-specular` | `rgba(255, 255, 255, 0.22)` | Top inner edge highlight (1px liquid sheen) |
| `text-primary` | `#F8FAFC` | Primary headings, balance numbers, active icons |
| `text-secondary` | `#A1B0C5` | Labels, subtitles, dates, merchant metadata |
| `text-muted` | `#64748B` | Placeholders, chart axis labels |
| `accent-primary` | `#FFFFFF` | Active pills, primary CTA, floating `+` button |
| `accent-primary-fg` | `#090D16` | Text/icon color inside `accent-primary` |
| `brand-emerald` | `#34D399` | Positive growth, remaining allowance, saving projections |
| `brand-emerald-soft` | `rgba(52, 211, 153, 0.16)` | Soft tint behind positive pills & sparkline fill |
| `semantic-expense` | `#FB7185` | Expense indicators, budget over-limit alert |
| `semantic-info` | `#38BDF8` | Projection highlight, transfer badge |
| `semantic-warning` | `#FBBF24` | Weekly allowance >80% used |

### B. Light Mode (Frosted Porcelain Liquid Glass)
| Token Name | Value / Hex | Use For |
|---|---|---|
| `bg-canvas` | `#EEF2F7` | Soft porcelain mist backdrop |
| `ambient-orb-1` | `rgba(16, 185, 129, 0.15)` | Gentle mint aurora wash behind glass |
| `ambient-orb-2` | `rgba(56, 189, 248, 0.14)` | Gentle sky-blue aurora wash |
| `ambient-orb-3` | `rgba(167, 139, 250, 0.12)` | Gentle lavender aurora wash |
| `glass-surface` | `rgba(255, 255, 255, 0.68)` | Primary Liquid Glass cards (`blur: 24px`) |
| `glass-surface-elevated` | `rgba(255, 255, 255, 0.84)` | Nested pills, inputs, quick actions |
| `glass-border` | `rgba(255, 255, 255, 0.85)` | Crisp frosted white edge + subtle `rgba(15,23,42,0.06)` outer shadow |
| `glass-specular` | `rgba(255, 255, 255, 0.95)` | Top specular light reflection |
| `text-primary` | `#0F172A` | Primary headings, balance numbers |
| `text-secondary` | `#475569` | Labels, subtitles, category metadata |
| `text-muted` | `#94A3B8` | Placeholders, axis labels |
| `accent-primary` | `#0F172A` | Active pills, primary CTA, floating `+` button |
| `accent-primary-fg` | `#FFFFFF` | Text/icon color inside `accent-primary` |
| `brand-emerald` | `#059669` | Positive growth, remaining allowance, saving projections |
| `brand-emerald-soft` | `rgba(5, 150, 105, 0.12)` | Soft tint behind positive pills |
| `semantic-expense` | `#E11D48` | Expense indicators, over-budget alert |
| `semantic-info` | `#0284C7` | Projection highlight, transfer badge |
| `semantic-warning` | `#D97706` | Weekly allowance >80% used |

### C. Primary & Secondary Brand Tokens
**4 Kantong Utama:**
| Brand | Key | Primary Hex | Default Role |
|---|---|---|---|
| **BCA** | `bca` | `#0060AF` | Tabungan Utama |
| **OVO** | `ovo` | `#5F3DC4` | Jajan, Cafe, Grab/Gojek |
| **ShopeePay** | `shopeepay` | `#EE4D2D` | Belanja & Makanan |
| **GoPay** | `gopay` | `#00AED6` | Harian & QRIS |

**Merchant & Kantong Opsional:** `monesa` (`#22C55E`), `grab` (`#00B14F`), `gojek` (`#00AA13`), `dana` (`#118EEA`), `mandiri` (`#003D79`), `bri` (`#00529C`), `cash` (`#10B981`).

---

## 03 Typography
- **Display & Numbers Font:** `Plus Jakarta Sans` — wajib `tabular-nums` (`FontFeature.tabularFigures()`) untuk seluruh nominal Rupiah.
- **UI & Body Font:** `Inter`
- **Currency Format:** `Rp 275.000`, `Rp 59.000`, `Rp 14.850.000` (pemisah ribuan titik, tanpa `,00`).

| Style | Font | Size (Mobile / Desktop) | Weight | Line Height |
|---|---|---|---|---|
| `Balance Hero` | Plus Jakarta Sans | 32px / 36px | Bold (700) | 1.15 |
| `H1` | Plus Jakarta Sans | 24px / 28px | Bold (700) | 1.25 |
| `H2` | Plus Jakarta Sans | 18px / 20px | SemiBold (600) | 1.30 |
| `H3 / Card Title` | Inter | 15px / 16px | SemiBold (600) | 1.35 |
| `Body` | Inter | 14px / 14px | Regular (400) | 1.50 |
| `Caption / Meta` | Inter | 12px / 12px | Regular (400) | 1.40 |

---

## 04 Spacing & Soft Geometry (Shape Halus)
Skala kelipatan **4px / 8px**: `4, 8, 12, 16, 20, 24, 32, 48px`.

**Border Radius (Lebih Lembut & Organik — Anti Kaku):**
- **Hero & Main Liquid Glass Cards:** `28px` (dengan continuous smooth corner / squircle feel)
- **Standard Glass Cards (Wallet, Projection, Allowance):** `22px`
- **Quick Action Glass Squircle Buttons:** `20px`
- **Form Inputs & Dropdowns:** `16px`
- **Brand Logo Badges:** `14px` (soft squircle)
- **Pills, Floating Nav Bar & Buttons:** `999px` (full capsule)

---

## 05 Liquid Glass Recipe (Flutter Implementation Guide)
Untuk memastikan efek **Liquid Glass** tetap halus dan **60 FPS** di Mobile & Desktop Flutter:
- Gunakan `ClipRRect(borderRadius: BorderRadius.circular(28))` + `BackdropFilter(filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22))`.
- Bungkus dengan `Container` ber-`LinearGradient` semi-transparan (lebih terang tipis di sudut kiri-atas ke sudut kanan-bawah untuk meniru pembiasan cahaya kaca) dan `Border.all` `1px` dengan warna `glass-border` + top inner highlight `glass-specular`.
- **Aturan Performa:** Batasi lapisan `BackdropFilter` hanya pada kartu permukaan utama & floating dock (bukan pada setiap item di dalam `ListView` panjang) agar scroll tetap mulus.

---

## 06 Core Components

### 1. Hero Balance Liquid Glass Card
- Menampilkan total gabungan 4 kantong utama (`BCA + OVO + ShopeePay + GoPay`), tombol eye hide/show saldo, persentase pertumbuhan bulan ini, dan smooth glowing emerald sparkline.

### 2. Weekly Allowance Tracker Card (Uang Jajan Mingguan)
- Menampilkan jatah mingguan (misal **`Rp 275.000 / minggu`**), total terpakai minggu ini (misal **`-Rp 59.000`** dari `Cafe A`), dan nominal **Sisa Jajan Minggu Ini (`Rp 216.000`)** yang besar dan jelas.
- Progress bar kapsul halus (`height: 8px`, rounded `999px`) yang berubah warna secara halus (Emerald -> Amber >75% -> Rose >95%).
- Tombol cepat **"+ Catat Jajan / Makan"** langsung di kartu agar bisa langsung input `"Cafe A — Rp 59.000 via OVO"`.

### 3. Savings Consistency Estimator Card (Proyeksi 2 Minggu & 1 Bulan)
- Kartu kaca beraksen gradient emerald-cyan lembut yang menampilkan simulasi otomatis jika pola sisa/hemat mingguan dipertahankan konsisten:
  - **Konsisten 2 Minggu:** Menampilkan tambahan tabungan (`+Rp 432.000`) & estimasi total saldo baru.
  - **Konsisten 1 Bulan (4 Minggu):** Menampilkan tambahan tabungan (`+Rp 864.000`) & estimasi total saldo baru.
  - Menyertakan formula transparan kecil di bawahnya (misal: *Berdasarkan sisa mingguan Rp 216.000/mgg + alokasi rutin*) agar angka terasa nyata dan memotivasi.

### 4. 4 Primary Wallet Glass Cards (BCA, OVO, ShopeePay, GoPay)
- Grid 2x2 di Mobile dan 4 kolom sejajar di Desktop.
- Setiap kartu kaca menampilkan logo SVG brand (`40x40px`), nama dompet, peruntukan singkat, saldo real-time, dan progress bar tipis.

### 5. Quick Expense Modal / Sheet (Input Nama Tempat Bebas)
- Permukaan modal menggunakan translucent glass yang kontras tinggi dengan tema aktif (`dark obsidian glass` di Dark Mode, `frosted porcelain glass` di Light Mode) — **dilarang** memakai native dropdown/input putih polos pada Dark Mode agar teks tidak pernah tertutup atau hilang kontras.
- Field **Nama Pengeluaran / Tempat** (contoh placeholder: `Cafe A, Kopi, GrabBike...`) dengan fill permukaan input mengikuti tema (`--input-bg`) dan ring fokus emerald halus.
- Field **Nominal (Rp)** dengan format ribuan otomatis (`tabularFigures`).
- Selector **Bayar Pakai Kantong** (`OVO`, `ShopeePay`, `GoPay`, `BCA` — glass tile dengan logo SVG!).
- Selector **Kategori** berbentuk **Liquid Glass Pill Chips** (`Makanan & Cafe`, `Grab / Gojek`, `Belanja`, `Hiburan`, `Tagihan`) agar 1x tap langsung terpilih tanpa popup native yang menutupi tombol simpan.
- Live preview otomatis: `Sisa jajan: Rp 275.000 → Rp 216.000` beserta estimasi konsisten 1 bulan.

### 6. Floating Liquid Glass Navigation & Pemisahan Halaman
- **Mobile (`< 640px`):** Floating translucent capsule dock di bawah layar (`border-radius: 999px`, `blur: 24px`) dengan 5 slot:
  - `Home` (Clean: hanya Total Saldo, Uang Jajan Mingguan + tombol `Catat Pengeluaran`, & 4 Kantong Utama `BCA/OVO/ShopeePay/GoPay`)
  - `Riwayat` (Daftar lengkap duit masuk & pengeluaran)
  - **`+` (Tombol bulat tengah):** Khusus membuka modal **Input Duit Masuk**
  - `Estimasi` (Slide terpisah khusus **Estimasi Konsisten 2 Minggu & 1 Bulan** + grafik mingguan)
  - `Profil` (`YoubelMonesa`, switch tema, hide/show saldo)
- **Desktop (`> 1024px`):** Floating soft glass Left Sidebar (`246px`, `border-radius: 26px`) dengan menu terpisah (`Home`, `Riwayat Transaksi`, `Estimasi Tabungan`), tombol `+ Input Duit Masuk` & `Catat Pengeluaran` di top bar, serta kartu profil `YoubelMonesa`.

### 7. Skeleton Screen Loading
- Tetap wajib menerapkan translucent shimmer skeleton saat memuat data API (`docs/SECURITY.md` Poin 13).

---

## 07 Icons & Brand Assets
- **UI Icons:** `Lucide Icons` (`lucide_icons_flutter`), rounded stroke `1.75px`.
- **Brand SVG Logos:** Tersimpan di `design/assets/logos/` (`monesa.svg`, `bca.svg`, `ovo.svg`, `shopeepay.svg`, `gopay.svg`, `grab.svg`, `gojek.svg`, `dana.svg`, `mandiri.svg`, `bri.svg`, `cash.svg`).

---

## 08 Breakpoints
- **Mobile:** `< 640px` — 1 kolom vertikal lembut, Floating Glass Bottom Dock.
- **Tablet:** `640px – 1024px` — Compact Glass Rail, 2 kolom grid.
- **Desktop:** `> 1024px` — Floating Glass Sidebar (`252px`) + 2-column Bento Liquid Glass Dashboard.

---

## 09 Strict UI Rules
- Dilarang menggunakan warna di luar token Section 02; wajib melalui `ThemeExtension<MoneSaColors>`.
- Wajib mendukung **Dark Mode & Light Mode** dengan kontras teks minimal WCAG AA di atas permukaan kaca.
- Wajib `tabularFigures` pada seluruh nominal Rupiah dan angka estimasi.
- Jangan membuat sudut tajam (`< 12px`) pada kartu/kontainer agar karakter *soft liquid glass* konsisten di seluruh aplikasi.
