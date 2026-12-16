import Foundation
import SwiftUI

/// Frax 60 / 30 / 20 Luxury Palette (Guaranteed High Contrast):
/// 60% Pearl White (#F8F7F4 / #FFFFFF) -> Ink: Obsidian (#121316) & Muted (#52555E)
/// 30% Dark Obsidian (#121316 / #1C1E24) -> Ink: White (#FFFFFF) & Champagne Gold (#E6C775)
/// 20% Luxury Gold (#C9A24D / #E6C775) -> Ink: Obsidian (#121316)
enum FraxTheme {
    static let pearl = Color(hex: "F8F7F4")
    static let pureWhite = Color.white
    static let obsidian = Color(hex: "121316")
    static let obsidianElevated = Color(hex: "1C1E24")
    static let gold = Color(hex: "C9A24D")
    static let goldLight = Color(hex: "E6C775")
    static let mutedInk = Color(hex: "52555E")
    static let emerald = Color(hex: "15803D")
    static let coral = Color(hex: "DC2626")
}

/// Verified Modern Swiss Fintech Typography: Outfit (with tabular numbers across the entire app)
enum FraxFont {
    static func regular(_ size: CGFloat) -> Font { .custom("Outfit-Regular", size: size) }
    static func medium(_ size: CGFloat) -> Font { .custom("Outfit-Medium", size: size) }
    static func semiBold(_ size: CGFloat) -> Font { .custom("Outfit-SemiBold", size: size) }
    static func bold(_ size: CGFloat) -> Font { .custom("Outfit-Bold", size: size) }
    static func extraBold(_ size: CGFloat) -> Font { .custom("Outfit-ExtraBold", size: size) }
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
}

enum TransactionType: String, Codable {
    case expense
    case income
}

enum TransactionSource: String, Codable {
    case autoDetect = "Auto-Detect"
    case manual = "Manual"
    case voice = "Asisten Suara"
    case ocr = "Scan Nota"
    case apiSync = "API Sync"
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

/// 32 Unique Textured Physical Card Templates (Backed by Real Artwork Assets in Assets.xcassets)
let ALL_ACCOUNT_PRESETS: [BankBrandPreset] = [
    // Bank (18)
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

    // E-Wallet (6)
    BankBrandPreset(name: "gopay Plus", type: .ewallet, startHex: "024B7A", endHex: "00C2FF", badgeHex: "0088D1", shortCode: "gp", assetName: "card_gopay_plus", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "OVO Premier", type: .ewallet, startHex: "210B4A", endHex: "7C3AED", badgeHex: "4C1D95", shortCode: "OVO", assetName: "card_ovo_premier", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "DANA Premium", type: .ewallet, startHex: "073B75", endHex: "38BDF8", badgeHex: "0284C7", shortCode: "DANA", assetName: "card_dana_premium", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "Shopee Pay", type: .ewallet, startHex: "7F1D1D", endHex: "F97316", badgeHex: "EA580C", shortCode: "SPay", assetName: "card_shopeepay", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "LinkAja", type: .ewallet, startHex: "5B0B0B", endHex: "EF4444", badgeHex: "DC2626", shortCode: "LA", assetName: "card_linkaja", networkBadge: "QRIS", hasEmvChip: true),
    BankBrandPreset(name: "AstraPay", type: .ewallet, startHex: "0F295C", endHex: "3B82F6", badgeHex: "1D4ED8", shortCode: "AST", assetName: "card_astrapay", networkBadge: "QRIS", hasEmvChip: true),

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
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.locale = Locale(identifier: "id_ID")
    formatter.maximumFractionDigits = 0
    return formatter.string(from: NSNumber(value: value)) ?? "Rp 0"
}
