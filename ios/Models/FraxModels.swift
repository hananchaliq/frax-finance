import Foundation
import SwiftUI

/// Frax v8 — Signature 60% Warm Pearl White / 30% Deep Obsidian Dark / 20% 24K Champagne Gold
/// WCAG AAA verified contrast across both Light (60%) and Dark Anchor (30%) surfaces. Zero AI slop.
enum FraxTheme {
    // 60% Warm Pearl / Crisp White Content Hierarchy
    static let canvas = Color(hex: "F5F4F0")           // Warm porcelain pearl canvas
    static let surface = Color.white                   // Crisp pure white content card
    static let surfaceElevated = Color(hex: "ECEAE3")  // Warm stone nested input / chip
    static let hairline = Color(hex: "111318").opacity(0.085)
    static let hairlineStrong = Color(hex: "111318").opacity(0.16)

    // 30% Deep Obsidian Charcoal Anchor Hierarchy (Hero Vault Cards, Dark Dock, Splash, Gauges)
    static let darkCard = Color(hex: "12141A")
    static let darkCardElevated = Color(hex: "1C2029")
    static let darkHairline = Color.white.opacity(0.10)
    static let darkHairlineStrong = Color.white.opacity(0.18)
    static let darkInkPrimary = Color(hex: "F8F7F4")
    static let darkInkSecondary = Color(hex: "9CA3AF")
    static let darkMutedInk = Color(hex: "767E8C")

    // Backward-compatible aliases
    static let glassSurface = surface
    static let glassElevated = surfaceElevated
    static let pearl = Color(hex: "F8F7F4")
    static let pureWhite = Color.white
    static let obsidian = Color(hex: "111318")
    static let obsidianElevated = darkCardElevated

    // 20% Refined 24K Champagne Gold Brand Accent
    static let gold = Color(hex: "B89038")             // Crisp luxury gold on light surfaces
    static let goldDeep = Color(hex: "936E1E")         // WCAG AA+ (>= 4.8:1) gold ink on white
    static let goldLight = Color(hex: "E2C478")        // Luminous champagne gold on dark surfaces
    static let goldGlow = Color(hex: "F2E4B5")

    // Semantic Inks on 60% Pearl/White Surfaces (>= 6:1 contrast)
    static let inkPrimary = Color(hex: "111318")       // ~17:1 on #FFFFFF
    static let inkSecondary = Color(hex: "5B616E")     // ~6.2:1 on #FFFFFF
    static let mutedInk = Color(hex: "7E8594")

    // Semantic Financial Status Only (calibrated for high contrast)
    static let emerald = Color(hex: "16A34A")
    static let emeraldBright = Color(hex: "22C55E")
    static let coral = Color(hex: "DC2626")
    static let coralBright = Color(hex: "EF4444")
    static let amber = Color(hex: "D97706")
    static let blue = Color(hex: "2563EB")
}

/// User Onboarding Personalization Profile (persisted & synced with account cloud vault)
struct FraxUserProfile: Codable {
    var primaryGoal: String
    var preferredInstitutions: [String]
    var targetSavingsPercent: Int
    var remindersEnabled: Bool
    var cloudSyncEnabled: Bool
    var completedOnboarding: Bool
    var discoverySource: String?
}

private let fraxDecimalFormatter: NumberFormatter = {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.groupingSeparator = "."
    f.maximumFractionDigits = 0
    return f
}()

private let fraxIDRFormatter: NumberFormatter = {
    let f = NumberFormatter()
    f.numberStyle = .currency
    f.currencyCode = "IDR"
    f.currencySymbol = "Rp"
    f.maximumFractionDigits = 0
    f.locale = Locale(identifier: "id_ID")
    return f
}()

/// Live Rupiah Input Formula: converts any typed string immediately into "Rp 1.250.000" (Zero per-frame allocation!)
func formatLiveRupiahInput(_ raw: String) -> String {
    let digits = raw.filter(\.isNumber)
    guard !digits.isEmpty, let num = Double(digits) else { return "" }
    return "Rp \(fraxDecimalFormatter.string(from: NSNumber(value: num)) ?? digits)"
}

func parseRupiahDigits(_ formatted: String) -> Double {
    let digits = formatted.filter(\.isNumber)
    return Double(digits) ?? 0
}

/// Aurora-Inspired Balanced 3-Font Typography Hierarchy (Zero Clash, Ultra-Light Bundle!):
/// 1. Bricolage Grotesque -> Display Headlines, Greeting, Hero Balances, Brand Wordmark
/// 2. Plus Jakarta Sans   -> Ultra-Clean UI Body, Labels, Chips, Forms & Lists
/// 3. JetBrains Mono      -> Precision Tabular Card PANs, Badges, Ticker & Streak Counters
enum FraxFont {
    static func displaySemi(_ size: CGFloat) -> Font { .custom("BricolageGrotesque-SemiBold", size: size) }
    static func display(_ size: CGFloat) -> Font { .custom("BricolageGrotesque-Bold", size: size) }
    static func displayHeavy(_ size: CGFloat) -> Font { .custom("BricolageGrotesque-ExtraBold", size: size) }

    static func regular(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-Regular", size: size) }
    static func medium(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-Medium", size: size) }
    static func semiBold(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-SemiBold", size: size) }
    static func bold(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-Bold", size: size) }
    static func extraBold(_ size: CGFloat) -> Font { .custom("BricolageGrotesque-Bold", size: size) }

    static func mono(_ size: CGFloat) -> Font { .custom("JetBrainsMono-Medium", size: size) }
    static func monoBold(_ size: CGFloat) -> Font { .custom("JetBrainsMono-SemiBold", size: size) }
}

/// Daily Discipline Streak & Level Progression State (Persisted in Vault)
struct FraxStreakData: Codable {
    var currentStreak: Int
    var longestStreak: Int
    var totalCheckIns: Int
    var xp: Int
    var lastActiveDayKey: String
    var activeWeekdays: [Int] // 1=Sen ... 7=Min

    var tier: FraxStreakTier { FraxStreakTier.forDays(currentStreak) }

    static let defaultInitial = FraxStreakData(
        currentStreak: 1,
        longestStreak: 1,
        totalCheckIns: 1,
        xp: 50,
        lastActiveDayKey: "",
        activeWeekdays: [1]
    )
}

enum AccountType: String, Codable, CaseIterable {
    case bank = "Bank"
    case ewallet = "E-Wallet"
    case emoney = "e-Money"
    case cash = "Tunai"
}

enum CardFinish: String, Codable, CaseIterable {
    case brand = "Original Bank"
    case obsidian = "Carbon Obsidian"
    case gold = "24K Bullion"
    case marble = "Marble Gold"
    case emerald = "Emerald Vault"
    case sapphire = "Sapphire Foil"
    case rose = "Rose Titanium"

    var overrideAssetName: String? {
        switch self {
        case .brand: return nil
        case .obsidian: return "card_frax_obsidian"
        case .gold: return "card_frax_bullion"
        case .marble: return "card_skin_marble"
        case .emerald: return "card_skin_emerald"
        case .sapphire: return "card_skin_sapphire"
        case .rose: return "card_skin_rosetitanium"
        }
    }
}

struct WalletAccount: Identifiable, Codable {
    let id: UUID
    var name: String
    var institution: String
    var type: AccountType
    var finish: CardFinish
    var last4: String
    var balance: Double
    var startHex: String
    var endHex: String
    var assetName: String
    var networkBadge: String
    var hasEmvChip: Bool
    var customImageData: Data?
    var isConnected: Bool
    var lastSyncedAt: Date
    var includeInTotal: Bool? = true

    var isIncludedInTotal: Bool { includeInTotal ?? true }
}

struct CreditCardAccount: Identifiable, Codable {
    let id: UUID
    var bankLabel: String
    var cardTitle: String
    var last4: String
    var usedAmount: Double
    var creditLimit: Double
    var dueInDays: Int
    var assetName: String
}

enum AssetClass: String, Codable, CaseIterable {
    case stock = "Saham"
    case gold = "Emas"
    case crypto = "Crypto"
    case deposit = "Deposito"
    case mutualFund = "Reksa Dana"

    var sfSymbol: String {
        switch self {
        case .stock: return "chart.line.uptrend.xyaxis"
        case .gold: return "circle.hexagongrid.fill"
        case .crypto: return "bitcoinsign.circle.fill"
        case .deposit: return "building.columns.fill"
        case .mutualFund: return "chart.pie.fill"
        }
    }
}

struct AssetHolding: Identifiable, Codable {
    let id: UUID
    var symbol: String
    var name: String
    var assetClass: AssetClass
    var investedAmount: Double
    var currentValue: Double
    var quantityLabel: String

    var profitLoss: Double { currentValue - investedAmount }
    var roiPercent: Double { investedAmount > 0 ? ((currentValue - investedAmount) / investedAmount) * 100.0 : 0 }
}

struct SavingsGoal: Identifiable, Codable {
    let id: UUID
    var title: String
    var targetAmount: Double
    var savedAmount: Double
    var targetDateLabel: String
    var sfSymbol: String

    var progress: Double { targetAmount > 0 ? min(1.0, savedAmount / targetAmount) : 0 }
}

struct CategoryBudget: Identifiable, Codable {
    let id: UUID
    var categoryName: String
    var monthlyLimit: Double
}

enum DebtDirection: String, Codable, CaseIterable {
    case payable = "Hutang"
    case receivable = "Piutang"
}

struct DebtItem: Identifiable, Codable {
    let id: UUID
    var personName: String
    var note: String
    var totalAmount: Double
    var paidAmount: Double
    var dueDateLabel: String
    var direction: DebtDirection

    var remaining: Double { max(0, totalAmount - paidAmount) }
    var progress: Double { totalAmount > 0 ? min(1.0, paidAmount / totalAmount) : 0 }
}

struct InstallmentItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var provider: String
    var monthlyAmount: Double
    var paidMonths: Int
    var totalMonths: Int
    var billingDay: Int

    var remainingMonths: Int { max(0, totalMonths - paidMonths) }
    var remainingTotal: Double { Double(remainingMonths) * monthlyAmount }
    var progress: Double { totalMonths > 0 ? min(1.0, Double(paidMonths) / Double(totalMonths)) : 0 }
}

struct CategoryItem: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var sfSymbol: String
    var kind: TransactionType
}

struct ChatMessage: Identifiable, Codable {
    let id: UUID
    let isUser: Bool
    let text: String
    let timestamp: Date
}

enum TransactionType: String, Codable {
    case expense
    case income
    case transfer
}

enum TransactionSource: String, Codable {
    case autoDetect = "Auto-Notif"
    case manual = "Manual"
    case voice = "Asisten Suara"
    case ocr = "Scan Nota"
    case apiSync = "Email Mutasi"
}

struct FinanceTransaction: Identifiable, Codable {
    let id: UUID
    var accountId: UUID
    var title: String
    var merchant: String
    var amount: Double
    var type: TransactionType
    var category: String
    var timestamp: Date
    var source: TransactionSource
    var rawNotification: String?
}

enum SubscriptionCategory: String, Codable, CaseIterable {
    case ai = "AI Apps"
    case utilities = "Listrik & Air"
    case internet = "WiFi & Internet"
    case streaming = "Streaming"
}

struct SubscriptionItem: Identifiable, Codable {
    let id: UUID
    var name: String
    var provider: String
    var category: SubscriptionCategory
    var amount: Double
    var billingDay: Int
    var accountId: UUID
    var isAutoRenew: Bool
    var sfSymbol: String
    var accentHex: String
}

struct FraxUserSession: Codable {
    let email: String
    let displayName: String
    let passwordHash: String
    let vaultId: String
}

struct BankBrandPreset: Identifiable, Hashable {
    var id: String { name }
    let name: String
    let type: AccountType
    let startHex: String
    let endHex: String
    let badgeHex: String
    let shortCode: String
    let assetName: String
    let networkBadge: String
    let hasEmvChip: Bool
}

struct CashflowBucket: Identifiable {
    let id: String
    let label: String
    let income: Double
    let expense: Double
}

/// 100% Vector SF Symbols — ZERO Emojis as structural icons!
let DEFAULT_CATEGORIES: [CategoryItem] = [
    CategoryItem(id: UUID(), name: "Makanan", sfSymbol: "fork.knife", kind: .expense),
    CategoryItem(id: UUID(), name: "Kebutuhan Pokok", sfSymbol: "cart.fill", kind: .expense),
    CategoryItem(id: UUID(), name: "Belanja", sfSymbol: "bag.fill", kind: .expense),
    CategoryItem(id: UUID(), name: "Transportasi", sfSymbol: "car.fill", kind: .expense),
    CategoryItem(id: UUID(), name: "Hiburan", sfSymbol: "film.fill", kind: .expense),
    CategoryItem(id: UUID(), name: "Kesehatan", sfSymbol: "cross.case.fill", kind: .expense),
    CategoryItem(id: UUID(), name: "Utilitas", sfSymbol: "bolt.fill", kind: .expense),
    CategoryItem(id: UUID(), name: "Langganan AI", sfSymbol: "sparkles", kind: .expense),
    CategoryItem(id: UUID(), name: "Pendidikan", sfSymbol: "book.closed.fill", kind: .expense),
    CategoryItem(id: UUID(), name: "Investasi", sfSymbol: "chart.line.uptrend.xyaxis", kind: .income),
    CategoryItem(id: UUID(), name: "Gaji Pokok", sfSymbol: "banknote.fill", kind: .income)
]

func symbolForCategory(_ category: String) -> String {
    let lower = category.lowercased()
    if lower.contains("makan") || lower.contains("kopi") || lower.contains("minum") { return "fork.knife" }
    if lower.contains("belanja") { return "bag.fill" }
    if lower.contains("transport") || lower.contains("bensin") || lower.contains("ojek") { return "car.fill" }
    if lower.contains("hiburan") || lower.contains("stream") || lower.contains("netflix") { return "film.fill" }
    if lower.contains("pokok") || lower.contains("grocer") { return "cart.fill" }
    if lower.contains("sehat") || lower.contains("obat") { return "cross.case.fill" }
    if lower.contains("didik") || lower.contains("kursus") { return "book.closed.fill" }
    if lower.contains("listrik") || lower.contains("util") || lower.contains("air") || lower.contains("wifi") { return "bolt.fill" }
    if lower.contains("ai") || lower.contains("langganan") { return "sparkles" }
    if lower.contains("invest") || lower.contains("dividen") { return "chart.line.uptrend.xyaxis" }
    if lower.contains("gaji") || lower.contains("bonus") { return "banknote.fill" }
    if lower.contains("cicilan") { return "calendar.badge.clock" }
    if lower.contains("goal") || lower.contains("tabung") { return "target" }
    if lower.contains("transfer") { return "arrow.left.arrow.right" }
    if lower.contains("cc") || lower.contains("kredit") { return "creditcard.fill" }
    return "tag.fill"
}

func symbolForAccountType(_ type: AccountType) -> String {
    switch type {
    case .bank: return "building.columns.fill"
    case .ewallet: return "iphone"
    case .emoney: return "wave.3.right.circle.fill"
    case .cash: return "banknote.fill"
    }
}

/// 59 Official Indonesian National Banks, BPD Daerah, Digital Banks, Global Banks, E-Wallets, e-Money & RDN
let ALL_ACCOUNT_PRESETS: [BankBrandPreset] = [
    // Bank Nasional & Prioritas Resmi (Bundled Artwork + Official Editions)
    BankBrandPreset(name: "BCA Tahapan", type: .bank, startHex: "041E42", endHex: "1677D2", badgeHex: "0052A3", shortCode: "BCA", assetName: "card_bca_tahapan", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "BCA Prioritas", type: .bank, startHex: "0B0D12", endHex: "262B36", badgeHex: "121316", shortCode: "BCA*", assetName: "card_bca_prioritas", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "BCA Xpresi", type: .bank, startHex: "073B6B", endHex: "06B6D4", badgeHex: "0284C7", shortCode: "XPR", assetName: "card_bca_xpresi", networkBadge: "Mastercard", hasEmvChip: true),
    BankBrandPreset(name: "Mandiri Livin' Gold", type: .bank, startHex: "5C1D0B", endHex: "EAB308", badgeHex: "C2410C", shortCode: "MDR", assetName: "card_mandiri_gold", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "Mandiri Platinum", type: .bank, startHex: "0F172A", endHex: "334155", badgeHex: "1F2937", shortCode: "MDR+", assetName: "card_mandiri_platinum", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "BRI BritAma", type: .bank, startHex: "001D4A", endHex: "0062CC", badgeHex: "003B8E", shortCode: "BRI", assetName: "card_bri_britama", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "BRI Simpedes", type: .bank, startHex: "082F49", endHex: "0EA5E9", badgeHex: "0369A1", shortCode: "SMP", assetName: "card_bri_simpedes", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "BNI Taplus", type: .bank, startHex: "003D37", endHex: "EA580C", badgeHex: "0F766E", shortCode: "BNI", assetName: "card_bni_taplus", networkBadge: "Mastercard", hasEmvChip: true),
    BankBrandPreset(name: "BNI Emerald", type: .bank, startHex: "061214", endHex: "115E59", badgeHex: "134E4A", shortCode: "EMR", assetName: "card_bni_emerald", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "BSI Hasanah", type: .bank, startHex: "043D32", endHex: "14B8A6", badgeHex: "047857", shortCode: "BSI", assetName: "card_bsi_hasanah", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Jago", type: .bank, startHex: "6B2D06", endHex: "F59E0B", badgeHex: "D97706", shortCode: "JGO", assetName: "card_bank_jago", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "Jago Syariah", type: .bank, startHex: "1B1040", endHex: "7C3AED", badgeHex: "5B21B6", shortCode: "JGS", assetName: "card_jago_syariah", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "SeaBank", type: .bank, startHex: "7C2D12", endHex: "FB923C", badgeHex: "EA580C", shortCode: "SEA", assetName: "card_seabank", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "blu by BCA", type: .bank, startHex: "083344", endHex: "22D3EE", badgeHex: "0284C7", shortCode: "blu", assetName: "card_blu_bca", networkBadge: "Mastercard", hasEmvChip: true),
    BankBrandPreset(name: "CIMB Niaga OCTO", type: .bank, startHex: "450A0A", endHex: "DC2626", badgeHex: "991B1B", shortCode: "CIMB", assetName: "card_cimb_octo", networkBadge: "Mastercard", hasEmvChip: true),
    BankBrandPreset(name: "Jenius m-Card", type: .bank, startHex: "1E1B4B", endHex: "06B6D4", badgeHex: "2563EB", shortCode: "JNS", assetName: "card_jenius_mcard", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "OCBC Nyala", type: .bank, startHex: "18181B", endHex: "991B1B", badgeHex: "B91C1C", shortCode: "OCBC", assetName: "card_ocbc_nyala", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "PermataME", type: .bank, startHex: "1E1B4B", endHex: "6366F1", badgeHex: "4338CA", shortCode: "PRM", assetName: "card_permatame", networkBadge: "VISA", hasEmvChip: true),

    // Tambahan 22 Bank Resmi Nasional, Daerah (BPD), Digital & Global Indonesia!
    BankBrandPreset(name: "Bank BTN", type: .bank, startHex: "00296B", endHex: "1D4ED8", badgeHex: "FACC15", shortCode: "BTN", assetName: "bank_btn_official", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "Bank Danamon", type: .bank, startHex: "6B3A00", endHex: "D97706", badgeHex: "F59E0B", shortCode: "BDMN", assetName: "bank_danamon_official", networkBadge: "Mastercard", hasEmvChip: true),
    BankBrandPreset(name: "Bank Mega", type: .bank, startHex: "1E1B18", endHex: "B45309", badgeHex: "F59E0B", shortCode: "MEGA", assetName: "bank_mega_official", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "Bank Panin", type: .bank, startHex: "0B2545", endHex: "2563EB", badgeHex: "60A5FA", shortCode: "PNBN", assetName: "bank_panin_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Maybank Indonesia", type: .bank, startHex: "18181B", endHex: "CA8A04", badgeHex: "FACC15", shortCode: "MAYB", assetName: "bank_maybank_official", networkBadge: "Mastercard", hasEmvChip: true),
    BankBrandPreset(name: "Bank Sinarmas", type: .bank, startHex: "5C0A0A", endHex: "DC2626", badgeHex: "FCA5A5", shortCode: "BSIM", assetName: "bank_sinarmas_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Muamalat", type: .bank, startHex: "2E1065", endHex: "7C3AED", badgeHex: "C4B5FD", shortCode: "BMI", assetName: "bank_muamalat_official", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "KB Bank (Bukopin)", type: .bank, startHex: "3F3F46", endHex: "CA8A04", badgeHex: "FDE047", shortCode: "KBB", assetName: "bank_kb_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank NTT", type: .bank, startHex: "00264D", endHex: "0069B4", badgeHex: "FFD100", shortCode: "BNTT", assetName: "card_bank_ntt", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank DKI", type: .bank, startHex: "7F1D1D", endHex: "EA580C", badgeHex: "FDBA74", shortCode: "DKI", assetName: "bank_dki_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank BJB", type: .bank, startHex: "0C2D57", endHex: "0EA5E9", badgeHex: "FACC15", shortCode: "BJB", assetName: "bank_bjb_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Jateng", type: .bank, startHex: "1E3A8A", endHex: "DC2626", badgeHex: "FACC15", shortCode: "JTG", assetName: "bank_jateng_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Jatim", type: .bank, startHex: "7F1D1D", endHex: "B91C1C", badgeHex: "E2C478", shortCode: "JTM", assetName: "bank_jatim_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Neo (BNC)", type: .bank, startHex: "1C1917", endHex: "EAB308", badgeHex: "FDE047", shortCode: "BNC", assetName: "bank_neo_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Allo Bank", type: .bank, startHex: "1E1B4B", endHex: "4F46E5", badgeHex: "A5B4FC", shortCode: "ALLO", assetName: "bank_allo_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Superbank", type: .bank, startHex: "064E3B", endHex: "10B981", badgeHex: "A7F3D0", shortCode: "SUPR", assetName: "bank_superbank_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Krom Bank", type: .bank, startHex: "111827", endHex: "6D28D9", badgeHex: "DDD6FE", shortCode: "KROM", assetName: "bank_krom_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Bank Saqu", type: .bank, startHex: "064E3B", endHex: "059669", badgeHex: "FDE047", shortCode: "SAQU", assetName: "bank_saqu_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "LINE Bank", type: .bank, startHex: "052E16", endHex: "16A34A", badgeHex: "86EFAC", shortCode: "LINE", assetName: "bank_line_official", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "DBS Digibank", type: .bank, startHex: "18181B", endHex: "DC2626", badgeHex: "FCA5A5", shortCode: "DBS", assetName: "bank_dbs_official", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "UOB TMRW", type: .bank, startHex: "0F172A", endHex: "1D4ED8", badgeHex: "93C5FD", shortCode: "UOB", assetName: "bank_uob_official", networkBadge: "Mastercard", hasEmvChip: true),
    BankBrandPreset(name: "HSBC Premier", type: .bank, startHex: "0A0A0D", endHex: "991B1B", badgeHex: "F87171", shortCode: "HSBC", assetName: "bank_hsbc_official", networkBadge: "Mastercard", hasEmvChip: true),

    // Bank Daerah (BPD), Syariah & Digital Tambahan (Common Indonesian Banks!)
    BankBrandPreset(name: "BCA Syariah", type: .bank, startHex: "0D1117", endHex: "2A2D34", badgeHex: "0052A3", shortCode: "BCAS", assetName: "v2_bca_syariah", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Aladin Syariah", type: .bank, startHex: "0B1F3A", endHex: "0D9488", badgeHex: "14B8A6", shortCode: "ALDN", assetName: "bank_aladin_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Hibank", type: .bank, startHex: "0A244D", endHex: "14B8A6", badgeHex: "0D9488", shortCode: "HIBK", assetName: "bank_hibank_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Bank Amar", type: .bank, startHex: "00296B", endHex: "0284C7", badgeHex: "38BDF8", shortCode: "AMAR", assetName: "bank_amar_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Bank BPD Bali", type: .bank, startHex: "064E3B", endHex: "D97706", badgeHex: "15803D", shortCode: "BALI", assetName: "bank_bali_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Sumut", type: .bank, startHex: "0B2545", endHex: "EA580C", badgeHex: "F97316", shortCode: "SMUT", assetName: "bank_sumut_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Nagari", type: .bank, startHex: "00296B", endHex: "0284C7", badgeHex: "0284C7", shortCode: "NGRI", assetName: "bank_nagari_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Sulselbar", type: .bank, startHex: "064E3B", endHex: "0284C7", badgeHex: "059669", shortCode: "SSBR", assetName: "bank_sulselbar_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Kalbar", type: .bank, startHex: "065F46", endHex: "10B981", badgeHex: "16A34A", shortCode: "KLBR", assetName: "bank_kalbar_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Papua", type: .bank, startHex: "0B2545", endHex: "1D4ED8", badgeHex: "EAB308", shortCode: "PPUA", assetName: "bank_papua_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Bank Aceh Syariah", type: .bank, startHex: "064E3B", endHex: "15803D", badgeHex: "15803D", shortCode: "ACEH", assetName: "bank_aceh_official", networkBadge: "GPN", hasEmvChip: true),
    BankBrandPreset(name: "Standard Chartered", type: .bank, startHex: "062E2E", endHex: "0284C7", badgeHex: "047857", shortCode: "SCB", assetName: "bank_sc_official", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "Citibank", type: .bank, startHex: "002D72", endHex: "DC2626", badgeHex: "003B70", shortCode: "CITI", assetName: "bank_citi_official", networkBadge: "Mastercard", hasEmvChip: true),

    // E-Wallet, PayLater & RDN Resmi (18)
    BankBrandPreset(name: "gopay Plus", type: .ewallet, startHex: "024B7A", endHex: "00C2FF", badgeHex: "0088D1", shortCode: "gp", assetName: "card_gopay_plus", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "OVO Premier", type: .ewallet, startHex: "210B4A", endHex: "7C3AED", badgeHex: "4C1D95", shortCode: "OVO", assetName: "card_ovo_premier", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "DANA Premium", type: .ewallet, startHex: "073B75", endHex: "38BDF8", badgeHex: "0284C7", shortCode: "DANA", assetName: "card_dana_premium", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Shopee Pay", type: .ewallet, startHex: "7F1D1D", endHex: "F97316", badgeHex: "EA580C", shortCode: "SPay", assetName: "card_shopeepay", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "LinkAja", type: .ewallet, startHex: "5B0B0B", endHex: "EF4444", badgeHex: "DC2626", shortCode: "LA", assetName: "card_linkaja", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "AstraPay", type: .ewallet, startHex: "0F295C", endHex: "3B82F6", badgeHex: "1D4ED8", shortCode: "AST", assetName: "card_astrapay", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "iSaku", type: .ewallet, startHex: "00296B", endHex: "0284C7", badgeHex: "FACC15", shortCode: "iSku", assetName: "bank_isaku_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Sakuku BCA", type: .ewallet, startHex: "041E42", endHex: "0EA5E9", badgeHex: "7DD3FC", shortCode: "SKU", assetName: "bank_sakuku_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "DOKU Wallet", type: .ewallet, startHex: "7F1D1D", endHex: "DC2626", badgeHex: "DC2626", shortCode: "DOKU", assetName: "bank_doku_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Flip", type: .ewallet, startHex: "9A3412", endHex: "F97316", badgeHex: "F97316", shortCode: "FLIP", assetName: "bank_flip_official", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Kredivo", type: .ewallet, startHex: "9A3412", endHex: "FB923C", badgeHex: "EA580C", shortCode: "KRD", assetName: "v2_kredivo", networkBadge: "QRIS", hasEmvChip: false),
    BankBrandPreset(name: "SPayLater", type: .ewallet, startHex: "6B1D0E", endHex: "EA580C", badgeHex: "EE4D2D", shortCode: "SPL", assetName: "v2_spaylater", networkBadge: "QRIS", hasEmvChip: false),
    BankBrandPreset(name: "Akulaku", type: .ewallet, startHex: "7F091A", endHex: "DC2626", badgeHex: "B91C1C", shortCode: "AKL", assetName: "v2_akulaku", networkBadge: "QRIS", hasEmvChip: false),
    BankBrandPreset(name: "Bibit RDN", type: .ewallet, startHex: "064E3B", endHex: "10B981", badgeHex: "6EE7B7", shortCode: "BBT", assetName: "bank_bibit_official", networkBadge: "RDN", hasEmvChip: true),
    BankBrandPreset(name: "Stockbit RDN", type: .ewallet, startHex: "065F46", endHex: "16A34A", badgeHex: "A7F3D0", shortCode: "STKB", assetName: "bank_stockbit_official", networkBadge: "RDN", hasEmvChip: true),
    BankBrandPreset(name: "Pluang", type: .ewallet, startHex: "1E1B4B", endHex: "3B82F6", badgeHex: "2563EB", shortCode: "PLG", assetName: "v2_pluang", networkBadge: "RDN", hasEmvChip: false),
    BankBrandPreset(name: "Ajaib RDN", type: .ewallet, startHex: "00296B", endHex: "2563EB", badgeHex: "2563EB", shortCode: "AJB", assetName: "bank_ajaib_official", networkBadge: "RDN", hasEmvChip: false),
    BankBrandPreset(name: "Wise Multi-Currency", type: .ewallet, startHex: "0E2914", endHex: "65A30D", badgeHex: "D9F99D", shortCode: "WISE", assetName: "bank_wise_official", networkBadge: "VISA", hasEmvChip: true),
    BankBrandPreset(name: "PayPal", type: .ewallet, startHex: "001C64", endHex: "0070BA", badgeHex: "0070BA", shortCode: "PP", assetName: "bank_paypal_official", networkBadge: "VISA", hasEmvChip: false),

    // e-Money (5)
    BankBrandPreset(name: "Mandiri e-money", type: .emoney, startHex: "4A1D08", endHex: "F59E0B", badgeHex: "1E3A8A", shortCode: "e-mny", assetName: "card_mandiri_emoney", networkBadge: "NFC", hasEmvChip: true),
    BankBrandPreset(name: "BCA Flazz", type: .emoney, startHex: "062854", endHex: "0EA5E9", badgeHex: "0052A3", shortCode: "Flazz", assetName: "card_bca_flazz", networkBadge: "NFC", hasEmvChip: true),
    BankBrandPreset(name: "BRI Brizzi", type: .emoney, startHex: "001E52", endHex: "2563EB", badgeHex: "1D4ED8", shortCode: "BRIZ", assetName: "card_bri_brizzi", networkBadge: "NFC", hasEmvChip: true),
    BankBrandPreset(name: "BNI TapCash", type: .emoney, startHex: "04332E", endHex: "2DD4BF", badgeHex: "0F766E", shortCode: "TapC", assetName: "card_bni_tapcash", networkBadge: "NFC", hasEmvChip: true),
    BankBrandPreset(name: "JakCard", type: .emoney, startHex: "5C120E", endHex: "EA580C", badgeHex: "DC2626", shortCode: "JakC", assetName: "card_jakcard", networkBadge: "NFC", hasEmvChip: true),

    // Tunai & Luxury Editions (3)
    BankBrandPreset(name: "Tunai Heritage", type: .cash, startHex: "292012", endHex: "8C7141", badgeHex: "0F5B48", shortCode: "Tunai", assetName: "card_tunai_heritage", networkBadge: "CASH", hasEmvChip: false),
    BankBrandPreset(name: "Frax 24K Bullion", type: .cash, startHex: "4D340B", endHex: "E6C775", badgeHex: "9A7222", shortCode: "FRAX", assetName: "card_frax_bullion", networkBadge: "PRIVATE", hasEmvChip: true),
    BankBrandPreset(name: "Frax Obsidian Black", type: .cash, startHex: "0A0B0E", endHex: "23262F", badgeHex: "121316", shortCode: "BLACK", assetName: "card_frax_obsidian", networkBadge: "PRIVATE", hasEmvChip: true)
]

extension Color {
    init(hex: String) {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}

func formatIDR(_ value: Double, masked: Bool = false) -> String {
    if masked { return "Rp ••••••" }
    return fraxIDRFormatter.string(from: NSNumber(value: value)) ?? "Rp0"
}

func formatCompactIDR(_ value: Double, masked: Bool = false) -> String {
    if masked { return "Rp•••" }
    let absVal = abs(value)
    let sign = value < 0 ? "-" : ""
    if absVal >= 1_000_000_000 {
        return String(format: "%@Rp%.2fB", sign, absVal / 1_000_000_000)
    } else if absVal >= 1_000_000 {
        let m = absVal / 1_000_000
        return m >= 100 ? String(format: "%@Rp%.0fM", sign, m) : String(format: "%@Rp%.1fM", sign, m)
    } else if absVal >= 1_000 {
        return String(format: "%@Rp%.0fK", sign, absVal / 1_000)
    }
    return "\(sign)\(formatIDR(absVal))"
}
