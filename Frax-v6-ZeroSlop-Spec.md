# Frax v6.0 — Zero-AI-Slop Architecture, Native iOS 26 Liquid Glass & Complete 11-Module Spec

- **Version:** `6.0.0` (iOS Build `9` · Android `versionCode 6`)
- **Bundle / Package ID:** `com.frax.finance`
- **iOS Artifact:** `F:\files\HANAN\MAKN ENDE\KELAS XI\SEMESTER 02\VOCATIONAL\PROJECT\Frax\Frax-iOS.ipa` (CI Run `49715422898`)
- **Android Artifact:** `F:\files\HANAN\MAKN ENDE\KELAS XI\SEMESTER 02\VOCATIONAL\PROJECT\Frax\Frax-Android.apk` (CI Run `49718568777`)

---

## 1. Anti-AI-Slop Audit (Applied Skills)

Built strictly using the installed production design & engineering skills:
- **`ui-unslop`**: Eliminated foggy white pseudo-glass gradients on content cards, removed decorative radial glow blobs and rainbow gradient display text, replaced fragmented 3-box metric strips with cohesive hairline-divided containers, and removed 100% of structural emojis.
- **`liquid-glass-design`**: Reserved native iOS 26 Liquid Glass (`GlassEffectContainer` + `.glassEffect(.regular.interactive(), in: ...)`) strictly for floating interactive chrome (top circular controls, floating bottom dock, center `+` FAB outside `GlassEffectContainer` at `zIndex(99)`). Content surfaces sit on crisp matte OLED (`#121418` on `#090A0D`) with `0.75pt` neutral hairlines (`rgba(255,255,255,0.085)`).
- **`make-interfaces-feel-better`**: Concentric nested radii (`outer 16pt = inner 12pt + 4pt padding`), spring tactile press feedback (`scaleEffect(0.97)`), `44pt/42dp` minimum touch hitboxes, and tabular numerals (`tnum` / `.monospacedDigit()`).
- **`ui-ux-pro-max` + `swiftui-patterns`**: Single owned luxury accent (`Champagne Gold #E2C478`), pure Pearl White `#F5F5F7` primary balance display (~16:1 WCAG AAA contrast), semantic status colors (`Emerald`, `Coral`, `Amber`) reserved exclusively for financial signals.

---

## 2. All 11 Complete Interactive Modules (Persisted in Encrypted Vault)

Every item in the `Lainnya` drawer wires to a real, interactive, vault-persisted screen on **both iOS and Android**:

1. **Portofolio Aset (`PortfolioAssetsSheet` / `PortfolioAssetsModal`)** — Track Stocks (`BBCA`), Gold (`ANTM`), Crypto (`BTC`), Deposits (`DEP`), and Mutual Funds with live total valuation, cost basis, profit/loss, and ROI%.
2. **Frax AI Chat (`FraxAIChatSheet` / `FraxAIChatModalScreen`)** — Live vault-aware assistant reading real Net Worth, Safe-to-Spend, runway, upcoming subscriptions, debts, and installments.
3. **Goals / Target Tabungan (`GoalsSheet` / `GoalsModal`)** — Create savings targets and tap `Setor` to deduct from a wallet account and log a real transfer transaction.
4. **Budget / Anggaran Bulanan (`BudgetSheet` / `BudgetModal`)** — Per-category monthly spending limits dynamically computed against actual `EXPENSE` transactions with health thresholds (`<70%` Emerald, `70–89%` Amber, `>=90%` Coral).
5. **Hutang & Piutang (`DebtsSheet` / `DebtsModal`)** — Segmented payable vs receivable ledger with payment recording and automatic balance progress bars.
6. **Cicilan & Tenor (`InstallmentsSheet` / `InstallmentsModal`)** — Track installment plans (`paidMonths / totalMonths`, billing day, remaining total) and pay 1 month directly from a wallet account.
7. **Kalender Tagihan (`CalendarView` / `CalendarModalScreen`)** — Real `< >` month navigation (`java.util.Calendar` / `Foundation.Calendar`), accurate weekday alignment (`Sen–Min`), real CDN service favicons (OpenAI, Netflix, Spotify) + vector utility icons (PLN, PDAM, WiFi), and H-1 local notifications.
8. **Langganan Rutin (`SubscriptionsManagerSheet` / `SubscriptionsManagerModal`)** — Monthly + annual projection summary and per-subscription iOS Liquid Droplet Toggle for Auto-Renew.
9. **Laporan Kesehatan Keuangan (`LaporanSheet` / `LaporanModalScreen`)** — 100% live-computed `/100` score ring across 5 real factors (`Tabungan`, `Goals`, `Budget`, `Hutang`, `Darurat`), upcoming bill alerts, investment ROI & cashflow surplus insights, and Net Worth summary.
10. **Koneksi Real-Time & Vault (`ConnectionsView` / `ConnectionsDialog`)** — Notification auto-detect (Android `NotificationListenerService` + iOS Shortcuts/Intent & Mutasi Paste), custom HTTPS API sync with Bearer + HMAC-SHA256 signing, and AES-GCM encrypted `FRAX1:` cross-device vault backup/restore.
11. **Pengaturan (`SettingsSheet` / `SettingsModalScreen`)** — Face ID / Biometric vault lock, PIN lock, privacy balance masking, and account management.

### Additional Upgraded Core Flows
- **Real Cashflow Chart (`Arus Kas 7H / 14H`)**: Daily income vs expense buckets computed directly from `transactions` with tap-to-inspect daily tooltip.
- **Complete `Tambah Transaksi` (`QuickEntrySheet` / `QuickEntryDialog`)**: Real `Dari → Ke` Transfer selector, real Credit Card payment selector, inline `+ Tambah Kategori`, `Hari Ini / Kemarin` timestamp selection, Voice AI parsing, and on-device Receipt OCR (Apple Vision / Google ML Kit).
- **36 Textured EMV Bank & E-Wallet Cards + 7 Luxury Finishes**: Stacked wallet cards with real custom artwork, EMV gold chip, contactless icon, and custom photo upload support.
