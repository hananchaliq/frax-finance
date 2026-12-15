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

/// Unified Modern Fintech Typography: Plus Jakarta Sans (zero ugly serif defaults!)
enum FraxFont {
    static func regular(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-Regular", size: size) }
    static func medium(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-Medium", size: size) }
    static func semiBold(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-SemiBold", size: size) }
    static func bold(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-Bold", size: size) }
    static func extraBold(_ size: CGFloat) -> Font { .custom("PlusJakartaSans-ExtraBold", size: size) }
}

enum AccountType: String, Codable, CaseIterable {
    case bank = "Bank"
    case ewallet = "E-Wallet"
    case emoney = "e-Money"
    case cash = "Tunai"
}

enum CardFinish: String, Codable, CaseIterable {
    case brand = "Original Brand"
    case obsidian = "Obsidian Matte"
    case gold = "24K Gold"
    case pearl = "Pearl Titanium"
}

enum CardPattern: String, Codable {
    case waves
    case stripes
    case guilloche
    case rings
    case bag
    case heritage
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
    var networkBadge: String
    var pattern: CardPattern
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
    let networkBadge: String
    let pattern: CardPattern
    let hasEmvChip: Bool
}

/// 32 Authentic Indonesian & Global Bank / E-Wallet / E-Money / Luxury Card Templates
let ALL_ACCOUNT_PRESETS: [BankBrandPreset] = [
    // Bank (18 Templates)
    BankBrandPreset(name: "BCA Tahapan", type: .bank, startHex: "082454", endHex: "0A67C2", badgeHex: "0052A3", shortCode: "BCA", networkBadge: "GPN", pattern: .waves, hasEmvChip: true),
    BankBrandPreset(name: "BCA Prioritas", type: .bank, startHex: "0F1218", endHex: "1F2937", badgeHex: "121316", shortCode: "BCA*", networkBadge: "VISA", pattern: .guilloche, hasEmvChip: true),
    BankBrandPreset(name: "BCA Xpresi", type: .bank, startHex: "0D4F8B", endHex: "06B6D4", badgeHex: "0284C7", shortCode: "XPR", networkBadge: "Mastercard", pattern: .rings, hasEmvChip: true),
    BankBrandPreset(name: "Mandiri Livin' Gold", type: .bank, startHex: "7C2D12", endHex: "EA8A1A", badgeHex: "C2410C", shortCode: "MDR", networkBadge: "VISA", pattern: .waves, hasEmvChip: true),
    BankBrandPreset(name: "Mandiri Platinum", type: .bank, startHex: "111827", endHex: "374151", badgeHex: "1F2937", shortCode: "MDR+", networkBadge: "VISA", pattern: .guilloche, hasEmvChip: true),
    BankBrandPreset(name: "BRI BritAma", type: .bank, startHex: "00296B", endHex: "0056B3", badgeHex: "003B8E", shortCode: "BRI", networkBadge: "GPN", pattern: .stripes, hasEmvChip: true),
    BankBrandPreset(name: "BRI Simpedes", type: .bank, startHex: "0C4A6E", endHex: "0284C7", badgeHex: "0369A1", shortCode: "SMP", networkBadge: "GPN", pattern: .waves, hasEmvChip: true),
    BankBrandPreset(name: "BNI Taplus", type: .bank, startHex: "005B52", endHex: "0D9488", badgeHex: "0F766E", shortCode: "BNI", networkBadge: "Mastercard", pattern: .waves, hasEmvChip: true),
    BankBrandPreset(name: "BNI Emerald", type: .bank, startHex: "090D16", endHex: "115E59", badgeHex: "134E4A", shortCode: "EMR", networkBadge: "VISA", pattern: .guilloche, hasEmvChip: true),
    BankBrandPreset(name: "BSI Hasanah", type: .bank, startHex: "065F46", endHex: "14B8A6", badgeHex: "047857", shortCode: "BSI", networkBadge: "GPN", pattern: .heritage, hasEmvChip: true),
    BankBrandPreset(name: "Bank Jago", type: .bank, startHex: "92400E", endHex: "F59E0B", badgeHex: "D97706", shortCode: "JGO", networkBadge: "VISA", pattern: .rings, hasEmvChip: true),
    BankBrandPreset(name: "Jago Syariah", type: .bank, startHex: "1E1B4B", endHex: "6D28D9", badgeHex: "5B21B6", shortCode: "JGS", networkBadge: "GPN", pattern: .heritage, hasEmvChip: true),
    BankBrandPreset(name: "SeaBank", type: .bank, startHex: "9A3412", endHex: "FB923C", badgeHex: "EA580C", shortCode: "SEA", networkBadge: "QRIS", pattern: .waves, hasEmvChip: true),
    BankBrandPreset(name: "blu by BCA", type: .bank, startHex: "0369A1", endHex: "38BDF8", badgeHex: "0284C7", shortCode: "blu", networkBadge: "Mastercard", pattern: .rings, hasEmvChip: true),
    BankBrandPreset(name: "CIMB Niaga OCTO", type: .bank, startHex: "690B0B", endHex: "B91C1C", badgeHex: "991B1B", shortCode: "CIMB", networkBadge: "Mastercard", pattern: .stripes, hasEmvChip: true),
    BankBrandPreset(name: "Jenius m-Card", type: .bank, startHex: "1D4ED8", endHex: "06B6D4", badgeHex: "2563EB", shortCode: "JNS", networkBadge: "VISA", pattern: .guilloche, hasEmvChip: true),
    BankBrandPreset(name: "OCBC Nyala", type: .bank, startHex: "1F2937", endHex: "991B1B", badgeHex: "B91C1C", shortCode: "OCBC", networkBadge: "VISA", pattern: .stripes, hasEmvChip: true),
    BankBrandPreset(name: "PermataME", type: .bank, startHex: "312E81", endHex: "4F46E5", badgeHex: "4338CA", shortCode: "PRM", networkBadge: "VISA", pattern: .rings, hasEmvChip: true),

    // E-Wallet (6 Templates)
    BankBrandPreset(name: "gopay Plus", type: .ewallet, startHex: "026AA7", endHex: "00B8F4", badgeHex: "0088D1", shortCode: "gp", networkBadge: "QRIS", pattern: .waves, hasEmvChip: true),
    BankBrandPreset(name: "OVO Premier", type: .ewallet, startHex: "2E1065", endHex: "6D28D9", badgeHex: "4C1D95", shortCode: "OVO", networkBadge: "QRIS", pattern: .rings, hasEmvChip: true),
    BankBrandPreset(name: "DANA Premium", type: .ewallet, startHex: "0369A1", endHex: "2563EB", badgeHex: "0284C7", shortCode: "DANA", networkBadge: "QRIS", pattern: .waves, hasEmvChip: true),
    BankBrandPreset(name: "Shopee Pay", type: .ewallet, startHex: "991B1B", endHex: "F97316", badgeHex: "EA580C", shortCode: "SPay", networkBadge: "QRIS", pattern: .bag, hasEmvChip: true),
    BankBrandPreset(name: "LinkAja", type: .ewallet, startHex: "7F1D1D", endHex: "EF4444", badgeHex: "DC2626", shortCode: "LA", networkBadge: "QRIS", pattern: .stripes, hasEmvChip: true),
    BankBrandPreset(name: "AstraPay", type: .ewallet, startHex: "1E3A8A", endHex: "3B82F6", badgeHex: "1D4ED8", shortCode: "AST", networkBadge: "QRIS", pattern: .guilloche, hasEmvChip: true),

    // Kartu Elektronik (5 Templates)
    BankBrandPreset(name: "Mandiri e-money", type: .emoney, startHex: "7C2D12", endHex: "D97706", badgeHex: "1E3A8A", shortCode: "e-money", networkBadge: "NFC", pattern: .waves, hasEmvChip: true),
    BankBrandPreset(name: "BCA Flazz", type: .emoney, startHex: "004080", endHex: "0284C7", badgeHex: "0052A3", shortCode: "Flazz", networkBadge: "NFC", pattern: .rings, hasEmvChip: true),
    BankBrandPreset(name: "BRI Brizzi", type: .emoney, startHex: "00296B", endHex: "2563EB", badgeHex: "1D4ED8", shortCode: "BRIZZI", networkBadge: "NFC", pattern: .stripes, hasEmvChip: true),
    BankBrandPreset(name: "BNI TapCash", type: .emoney, startHex: "004D40", endHex: "0D9488", badgeHex: "0F766E", shortCode: "TapCash", networkBadge: "NFC", pattern: .guilloche, hasEmvChip: true),
    BankBrandPreset(name: "JakCard", type: .emoney, startHex: "7F1D1D", endHex: "EA580C", badgeHex: "DC2626", shortCode: "JakCard", networkBadge: "NFC", pattern: .heritage, hasEmvChip: true),

    // Tunai & Frax Editions (3 Templates)
    BankBrandPreset(name: "Tunai Heritage", type: .cash, startHex: "3D301A", endHex: "8A6D3B", badgeHex: "0F5B48", shortCode: "Tunai", networkBadge: "CASH", pattern: .heritage, hasEmvChip: false),
    BankBrandPreset(name: "Frax 24K Bullion", type: .cash, startHex: "5E4211", endHex: "C9A24D", badgeHex: "9A7222", shortCode: "FRAX", networkBadge: "PRIVATE", pattern: .guilloche, hasEmvChip: true),
    BankBrandPreset(name: "Frax Obsidian Black", type: .cash, startHex: "0C0D10", endHex: "272A33", badgeHex: "121316", shortCode: "BLACK", networkBadge: "PRIVATE", pattern: .guilloche, hasEmvChip: true)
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
