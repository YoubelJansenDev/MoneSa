# MoneSa — Design Workspace (Clean Liquid Glass Edition)

Folder ini berisi seluruh aset desain, mockup visual **Liquid Glass**, dan prototipe interaktif untuk **MoneSa (Money Saving)** sebelum masuk ke tahap implementasi Flutter.

## Isi Folder
- [`index.html`](./index.html) — **Interactive Liquid Glass Prototype**: buka langsung di browser (Chrome/Edge) untuk mencoba:
  - Toggle **Dark Mode ↔ Light Mode** (Liquid Glass frosted surfaces + ambient aurora glow).
  - Switch **Mobile (HP) ↔ Desktop**.
  - **Live Auto-Deduct Calculator**: klik **"+ Tes Input Pengeluaran (Cafe A)"**, ketik bebas nama tempat & nominal, pilih kantong (**BCA, OVO, ShopeePay, GoPay**), dan lihat sisa **Uang Jajan Mingguan (`Rp 275.000`)**, saldo dompet, serta **Estimasi Konsisten 2 Minggu & 1 Bulan** langsung terhitung otomatis!
- `assets/logos/` — 11 file **SVG vektor** ringan (`< 1 KB` per file) siap pakai di Flutter (`flutter_svg`):
  - **4 Kantong Utama:** `bca.svg`, `ovo.svg`, `shopeepay.svg`, `gopay.svg`
  - **App & Merchant/Tambahan:** `monesa.svg`, `grab.svg`, `gojek.svg`, `dana.svg`, `mandiri.svg`, `bri.svg`, `cash.svg`
- `mockups/` — High-resolution visual presentation mockups:
  - `monesa-mobile-dark.jpg` (Mobile Dark — Liquid Glass)
  - `monesa-mobile-light.jpg` (Mobile Light — Liquid Glass)
  - `monesa-desktop-dark.jpg` (Desktop Dark — Liquid Glass)
  - `monesa-desktop-light.jpg` (Desktop Light — Base Clean Light; versi Liquid Glass Light Desktop interaktif tersedia penuh di `index.html`)

## Referensi Token & Aturan UI
Seluruh token kaca, radius halus (`22px–28px`), warna Dark/Light, dan panduan `BackdropFilter` Flutter mengacu pada [`../docs/DESIGN_SYSTEM.md`](../docs/DESIGN_SYSTEM.md).
