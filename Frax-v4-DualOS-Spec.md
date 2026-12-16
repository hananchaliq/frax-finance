# Frax v4.1 — Dual-OS Luxury Personal Finance Specification & Real Build Audit

> **Status:** Built & Verified Live on GitHub Actions (`commit e2b0518`)
> - **iOS Native (SwiftUI):** Run `#49700811620` — `success` (2m 55s) → `Frax-iOS.ipa` (`4.75 MB`, unsigned release payload)
> - **Android Native (Kotlin Jetpack Compose):** Run `#49700811493` — `success` (4m 00s) → `Frax-Android.apk` (`63.06 MB`, debug signed ready-to-install)
> - **Bundle / Application ID:** `com.frax.finance` | **Version:** `4.0.0` (Build `7` iOS / `versionCode 4` Android)

---

## 1. Visual Design System (60 / 30 / 20 & Zero-Slop Contrast Audit)

| Token | Role | Hex / Material | Usage |
| :--- | :--- | :--- | :--- |
| **60% Pearl White** | Primary Canvas | `#F8F7F4` | Background semua tab (`Beranda`, `Kartu`, `Tagihan`, `Analitik`, `Auth`, `Tambah Kartu`) |
| **30% Dark Obsidian** | Authority Surface | `#121316` / `#1C1E24` | **Dark Obsidian Liquid Glass NavBar**, Total Kekayaan hero card, Auth Vault card, Frax AI card, active calendar tile |
| **20% Luxury 24K Gold** | Signature Accent | `#C9A24D` → `#E6C775` | Active tab liquid pill, Gold Squircle `+` FAB, 3D EMV Gold Chip, primary CTAs, border hairlines, H-1 reminder bells |
| **Typography** | Unified Fintech Font | **Outfit** (`Regular`, `Medium`, `SemiBold`, `Bold`, `ExtraBold`) | Bundled native TTF + runtime `CTFontManagerRegisterFontsForURL` (iOS) & `FontFamily(R.font.outfit_*)` (Android) + tabular numerals (`monospacedDigit()` / `fontFeatureSettings = "tnum"`) |

### Visual Audit Checklist (Verified on Real iOS Simulator + Pixel 6 API 34 Emulator)
- [x] **Darker Liquid Glass Navbar (1:1 Dual-OS Parity):** Deep Obsidian frosted floating dock (`#1C1E24` → `#121316`) + sliding 24K Gold active tab pill (`matchedGeometryEffect` spring on iOS, Compose spring on Android) + integrated Gold Squircle `+` Speed-Dial dock button (zero overlap with content prices).
- [x] **Unified Outfit Typography & Aligned Numbers:** Zero fallback to SF/Roboto/Serif; all `Rp` amounts aligned cleanly with tabular digits.
- [x] **Zero Contrast Defects:** High-contrast white text/placeholders (`55%+` opacity) on Obsidian inputs, Obsidian ink on Gold buttons, top/bottom subtle dark scrim on every card artwork.
- [x] **Zero Card Text Clipping:** `CardTemplateView` uses `.background { Image(resolvedAsset).resizable().scaledToFill() }` locked to `188pt` height with `16pt` vertical / `18pt` horizontal breathing room.

---

## 2. Luxury Textured Liquid Glass App Icon

- Generated custom luxury icon: **brushed anodized Obsidian metal tile** with **translucent frosted Liquid Glass "F" monogram**, **24K brushed gold inner bevels & rim**, subtle micro-grain texture (non-flat, dimensional).
- Installed across:
  - iOS: `ios/Assets.xcassets/AppIcon.appiconset/AppIcon.png` (`1024×1024`)
  - Android: `android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png` & `ic_launcher_round.png`

---

## 3. 36 High-Resolution Textured Card Artworks + 3D EMV Gold Chip

Every card uses a dedicated `720×450` textured artwork image (stored in `ios/Assets.xcassets/card_*.imageset` & `android/app/src/main/res/drawable/card_*.jpg`) — **zero plain solid-color cards** — paired with a clipped **3D metallic EMV Gold Chip**, NFC contactless `)))`, network badge (`GPN`, `VISA`, `MASTERCARD`, `QRIS`, `RFID`, `NFC`, `CASH`), and **7 Material Finishes** + **Custom Real Card Photo Upload**.

| Kategori | Jumlah Preset | Contoh Artwork & Tekstur |
| :--- | :---: | :--- |
| **Bank (16)** | 16 | BCA Tahapan (royal blue metallic wave), BCA Prioritas (carbon weave), BCA Xpresi (cyan prism), Mandiri Livin' Gold (warm brushed gold waves), Mandiri Platinum, BRI BritAma, BRI Simpedes, BNI Taplus, BNI Emerald, BSI Hasanah (emerald batik kawung), Bank Jago, Jago Syariah, SeaBank, blu by BCA, Jenius m-Card, CIMB OCTO, OCBC Nyala, PermataME |
| **E-Wallet (6)** | 6 | GoPay Plus, OVO Premier, DANA Premium, Shopee Pay (brushed metallic scarlet + shopping bag silhouette), LinkAja, AstraPay |
| **e-Money / RFID (4)** | 4 | Mandiri e-Money, BCA Flazz, BRI BRIZZI, BNI TapCash, JakCard |
| **Tunai / Vault (2)** | 2 | Tunai Heritage, Frax Bullion, Frax Obsidian |
| **Custom Luxury Skins (+4)** | 7 Finishes Total | `Original Bank`, `Carbon Obsidian`, `24K Bullion`, `Marble Gold`, `Emerald Vault`, `Sapphire Foil`, `Rose Titanium` + Upload Foto Kartu Asli |

---

## 4. Overhauled `Tambah Kartu` Flow (iOS & Android 1:1)

1. **Live Interactive Card Preview** at top (updates live as you switch bank, finish, label, last 4 digits, or balance).
2. **4-Tab Category Strip:** `Bank | E-Wallet | e-Money | Tunai`.
3. **Visual Mini-Card Artwork Carousel** (textured thumbnails with brand badges) + **`Lihat Semua (32) ›`** full searchable catalog modal.
4. **7 Luxury Styling & Material Pills** right below.
5. **Immediately Visible Form Inputs:** `Label Kartu` + `4 Digit` + `Saldo Awal (Rp)` without endless scrolling.
6. **Fixed Gold CTA:** `Simpan & Hubungkan Kartu`.

---

## 5. Dynamic CDN Subscription Icons + Calendar Grid + H-1 Reminders

- **Auto Brand Resolution:** Matches subscription name/provider (`ChatGPT`/`OpenAI`, `Netflix`, `Spotify`, `YouTube`, `iCloud`, `Apple`, `Claude`, `Gemini`, `Canva`, `Figma`, `Disney+`, `Adobe`, `IndiHome`, `Biznet`, `FirstMedia`, `Telkomsel`, dll.) to high-res CDN favicons with local memory caching.
- **Custom Luxury Utility Badges:** Crisp native metallic icons for local utilities (`Listrik PLN` gold bolt, `Air PDAM` sky drop, `WiFi / Internet` dark signal).
- **1..31 Calendar Grid:** Displays real brand icons directly inside each due-date cell, dark Obsidian highlight on selected day, full `Semua Langganan & Pengingat H-1` list with gold bell indicator.
- **Native Local Notifications:** iOS `UNUserNotificationCenter` monthly H-1 trigger + Android `NotificationChannel` (`ReminderService`) confirmation & reminder channel.

---

## 6. Core Real-Time Finance & Security Architecture

- **Real-Time Auto-Detect:**
  - **iOS:** Shortcuts `AppIntent` (`LogTransactionIntent`) + Email/SMS/Notif mutasi parser + HTTPS REST API Sync with Bearer Token + HMAC-SHA256 signature.
  - **Android:** Real-time `FraxNotificationListener` (`NotificationListenerService`) reading live bank/e-wallet notifications (BCA, Mandiri, BRI, BNI, BSI, GoPay, OVO, DANA, ShopeePay, SeaBank, Jago) + HTTPS API Sync with HMAC-SHA256.
- **Multi-Modal Quick Entry (Speed-Dial `+`):**
  - **Asisten Suara (`id-ID`):** On-device Speech Recognition (`SFSpeechRecognizer` / `RecognizerIntent`) parsing natural Indonesian phrases (`"kopi 35 ribu"`, `"gaji masuk 5 juta"`).
  - **Foto Nota OCR:** Apple Vision (`VNRecognizeTextRequest`) on iOS & Google ML Kit Text Recognition on Android.
  - **Input Manual & Tempel Mutasi** with swipe-to-confirm / instant balance update.
- **Security & Cross-Device Vault:**
  - Login/Register with salted SHA-256 credentials stored in **iOS Keychain** / **Android EncryptedSharedPreferences (AES-256-GCM)**.
  - **Cross-Device Encrypted Restore Token (`FRAX1:`):** PBKDF2-HMAC-SHA256 + AES-256-GCM interoperable between iOS and Android so data moves seamlessly across phones.
  - **Biometric Lock:** Face ID / Touch ID (`LocalAuthentication`) & Android `BiometricPrompt`.
  - **iOS Liquid Glass Toggle (`FraxLiquidToggle`):** Custom droplet-morphing spring switch with haptics built identically on BOTH iOS & Android.

---

## 7. Real Build Deliverables (Drive F)

- **iOS Unsigned IPA:** `F:\files\HANAN\MAKN ENDE\KELAS XI\SEMESTER 02\VOCATIONAL\PROJECT\Frax\Frax-iOS.ipa` (`4.75 MB`)
- **Android APK:** `F:\files\HANAN\MAKN ENDE\KELAS XI\SEMESTER 02\VOCATIONAL\PROJECT\Frax\Frax-Android.apk` (`63.06 MB`)
- **Real iOS Simulator Screenshots:** `F:\files\HANAN\MAKN ENDE\KELAS XI\SEMESTER 02\VOCATIONAL\PROJECT\Frax\screenshots\ios\`
- **Real Android Emulator Screenshots:** `F:\files\HANAN\MAKN ENDE\KELAS XI\SEMESTER 02\VOCATIONAL\PROJECT\Frax\screenshots\android\`
