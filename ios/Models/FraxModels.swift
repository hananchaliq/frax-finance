import Foundation
import SwiftUI

/// Frax 60 / 30 / 20 Luxury Palette:
/// 60% Pearl White (#F8F7F4 / #FFFFFF)
/// 30% Dark Obsidian (#121316 / #1C1E24)
/// 20% Luxury Gold (#C9A24D / #E5C56F)
enum FraxTheme {
    static let pearl = Color(hex: "F8F7F4")
    static let pureWhite = Color.white
    static let obsidian = Color(hex: "121316")
    static let obsidianElevated = Color(hex: "1C1E24")
    static let gold = Color(hex: "C9A24D")
    static let goldLight = Color(hex: "E6C775")
    static let emerald = Color(hex: "15803D")
    static let coral = Color(hex: "DC2626")
}

enum AccountType: String, Codable, CaseIterable {
    case bank = "Bank"
    case ewallet = "E-Wallet"
    case emoney = "Kartu Elektronik"
    case cash = "Tunai"
}

enum CardFinish: String, Codable, CaseIterable {
    case brand = "Original Brand"
    case obsidian = "Obsidian Matte"
    case gold = "24K Gold"
    case pearl = "Pearl Titanium"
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
}

let ALL_ACCOUNT_PRESETS: [BankBrandPreset] = [
    BankBrandPreset(name: "BCA", type: .bank, startHex: "0052A3", endHex: "0A74DA", badgeHex: "0060AF", shortCode: "BCA"),
    BankBrandPreset(name: "Mandiri", type: .bank, startHex: "D9480F", endHex: "F59F00", badgeHex: "003D79", shortCode: "MDR"),
    BankBrandPreset(name: "BRI", type: .bank, startHex: "00357A", endHex: "0062CC", badgeHex: "00529C", shortCode: "BRI"),
    BankBrandPreset(name: "BNI", type: .bank, startHex: "D84315", endHex: "FF6F00", badgeHex: "F15A23", shortCode: "BNI"),
    BankBrandPreset(name: "BSI", type: .bank, startHex: "00796B", endHex: "26A69A", badgeHex: "00A39D", shortCode: "BSI"),
    BankBrandPreset(name: "Jago", type: .bank, startHex: "B45309", endHex: "F59E0B", badgeHex: "F7B500", shortCode: "JGO"),
    BankBrandPreset(name: "SeaBank", type: .bank, startHex: "EA580C", endHex: "FB923C", badgeHex: "F97316", shortCode: "SEA"),
    BankBrandPreset(name: "blu by BCA", type: .bank, startHex: "0369A1", endHex: "38BDF8", badgeHex: "0EA5E9", shortCode: "blu"),
    BankBrandPreset(name: "CIMB Niaga", type: .bank, startHex: "7F1D1D", endHex: "B91C1C", badgeHex: "991B1B", shortCode: "CIMB"),
    BankBrandPreset(name: "gopay", type: .ewallet, startHex: "0088D1", endHex: "00B8F4", badgeHex: "00AED6", shortCode: "gp"),
    BankBrandPreset(name: "OVO", type: .ewallet, startHex: "3B1E6D", endHex: "6D28D9", badgeHex: "4C3494", shortCode: "OVO"),
    BankBrandPreset(name: "DANA", type: .ewallet, startHex: "0284C7", endHex: "2563EB", badgeHex: "118EEA", shortCode: "DANA"),
    BankBrandPreset(name: "Shopee Pay", type: .ewallet, startHex: "D92B2B", endHex: "F97316", badgeHex: "EE4D2D", shortCode: "S"),
    BankBrandPreset(name: "LinkAja", type: .ewallet, startHex: "B91C1C", endHex: "EF4444", badgeHex: "DC2626", shortCode: "LA"),
    BankBrandPreset(name: "Mandiri e-money", type: .emoney, startHex: "A8320D", endHex: "F59F00", badgeHex: "1E3A8A", shortCode: "e-money"),
    BankBrandPreset(name: "BCA Flazz", type: .emoney, startHex: "0052A3", endHex: "0284C7", badgeHex: "0060AF", shortCode: "Flazz"),
    BankBrandPreset(name: "BRI Brizzi", type: .emoney, startHex: "003B8E", endHex: "2563EB", badgeHex: "1D4ED8", shortCode: "BRIZZI"),
    BankBrandPreset(name: "BNI TapCash", type: .emoney, startHex: "00695C", endHex: "26A69A", badgeHex: "00897B", shortCode: "TapCash"),
    BankBrandPreset(name: "JakCard", type: .emoney, startHex: "991B1B", endHex: "EA580C", badgeHex: "DC2626", shortCode: "JakCard"),
    BankBrandPreset(name: "Tunai", type: .cash, startHex: "DFC99B", endHex: "F5E6C4", badgeHex: "0F5B48", shortCode: "Tunai")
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
