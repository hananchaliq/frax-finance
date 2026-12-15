# Frax v2 Design & Contrast Specification (iOS & Android Parity)

## 1. Perbaikan Kritis dari Audit Visual v1
1. **Fix Kontras Teks vs Background (100% Terbaca):**
   - Semua *card* & *sheet* tidak lagi bergantung pada warna sistem yang ambigu.
   - **60% Pearl Canvas (`#F8F7F4` / `#FFFFFF`)** selalu memakai teks **Obsidian Ink (`#121316`)** & muted `#52555E`.
   - **30% Obsidian Surface (`#121316` / `#1C1E24`)** selalu memakai teks **Pure White (`#FFFFFF`)** & **Champagne Gold (`#E6C775`)**.
   - **20% Luxury Gold (`#C9A24D` / `#E6C775`)** tombol/pill selalu memakai teks **Obsidian (`#121316`)** (rasio kontras > 7:1), bukan putih di atas emas!
   - **Kartu Berpola & Foto Asli:** Selalu dilapisi *gradient scrim* (`rgba(0,0,0,0.28)` di sisi atas/bawah teks) agar nominal saldo & nama bank tetap tajam meski foto/corak kartunya terang.
2. **Tipografi Khas Frax (Bukan Font Polos Default):**
   - **Editorial Display Serif** untuk logo & judul mewah (`Frax`, `Total Kekayaan`).
   - **Geometric Rounded + `tabular-nums`** untuk semua angka saldo, mutasi, & chip nominal.
3. **Layout `Tambah Kartu` Rapi & Lega:**
   - **iOS (`AddAccountSheet`):** *Full-height sheet* terstruktur rapi: Preview Kartu Real di atas → 4-Tab Kategori (`Bank | E-Wallet | Kartu Elektronik | Tunai`) → Picker Grid/List dengan ikon bank + Search → Form detail berjarak konsisten `16pt` → Tombol CTA fixed di bawah.
   - **Android (`AddAccountScreen`):** Mengganti `AlertDialog` sempit menjadi **Full-Screen Modal Sheet** identik dengan iOS, sehingga preview kartu, pilihan 30+ template, dan form saldo tidak bertumpuk/sempit.

## 2. Katalog 32 Template Kartu Realistis (Chip Emas EMV + NFC + Corak Asli)
Setiap kartu dilengkapi **EMV Gold Chip 3D** (kecuali Tunai), simbol **NFC Contactless (`)))`)**, motif latar khas (gelombang guilloche, garis diagonal, pola batik/hex, watermark brand), dan lencana jaringan (**VISA / Mastercard / GPN / QRIS**):

- **Bank (18 Template):**
  1. `BCA Tahapan Blue` · 2. `BCA Prioritas Black` · 3. `BCA Xpresi Teal` · 4. `Mandiri Livin' Gold` · 5. `Mandiri Platinum Obsidian` · 6. `BRI BritAma Navy` · 7. `BRI Simpedes Sky` · 8. `BNI Taplus Emerald` · 9. `BNI Emerald Black` · 10. `BSI Hasanah Jade` · 11. `Bank Jago Sun` · 12. `Jago Syariah Forest` · 13. `SeaBank Coral` · 14. `blu by BCA Cyan` · 15. `CIMB Niaga Crimson` · 16. `Jenius m-Card Electric` · 17. `OCBC Nyala Charcoal` · 18. `PermataME Indigo`
- **Dompet Digital (6 Template):**
  19. `GoPay Plus Aqua` · 20. `OVO Premier Violet` · 21. `DANA Premium Azure` · 22. `ShopeePay Scarlet` · 23. `LinkAja Crimson` · 24. `AstraPay Sapphire`
- **Kartu Elektronik (5 Template):**
  25. `Mandiri e-money` · 26. `BCA Flazz` · 27. `BRI Brizzi` · 28. `BNI TapCash` · 29. `JakCard DKI`
- **Tunai & Frax Luxury Editions (3+ Template):**
  30. `Tunai Heritage Cream` · 31. `Frax 24K Bullion Gold` · 32. `Frax Obsidian Matte` (+ Upload Foto Kartu Asli).

## 3. Paritas Dual-OS (iOS SwiftUI & Android Jetpack Compose)
- **iOS:** Default native `TabView` + Liquid Glass Speed-Dial `+` + `FraxLiquidToggle`.
- **Android:** Identical floating frosted Liquid Glass 4-Tab Bar + Speed-Dial `+` + `FraxLiquidToggle` (droplet spring animation) + `NotificationListenerService`.
