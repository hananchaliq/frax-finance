package com.frax.finance.model

import java.text.NumberFormat
import java.util.Locale
import java.util.UUID

enum class AccountType(val label: String) {
    BANK("Bank"),
    EWALLET("E-Wallet"),
    EMONEY("e-Money"),
    CASH("Tunai")
}

enum class CardFinish(val label: String) {
    BRAND("Original Brand"),
    OBSIDIAN("Obsidian Matte"),
    GOLD("24K Gold"),
    PEARL("Pearl Titanium")
}

enum class CardPattern { WAVES, STRIPES, GUILLOCHE, RINGS, BAG, HERITAGE }

data class WalletAccount(
    val id: String = UUID.randomUUID().toString(),
    val name: String,
    val institution: String,
    val type: AccountType,
    val finish: CardFinish = CardFinish.BRAND,
    val last4: String = "0000",
    val balance: Double = 0.0,
    val startHex: Long,
    val endHex: Long,
    val networkBadge: String = "GPN",
    val pattern: CardPattern = CardPattern.WAVES,
    val hasEmvChip: Boolean = true,
    val customImageBase64: String? = null,
    val isConnected: Boolean = true
)

enum class TransactionType { EXPENSE, INCOME }

enum class TransactionSource(val label: String) {
    AUTO_DETECT("Auto-Detect"),
    MANUAL("Manual"),
    VOICE("Asisten Suara"),
    OCR("Scan Nota"),
    API_SYNC("API Sync")
}

data class FinanceTransaction(
    val id: String = UUID.randomUUID().toString(),
    val accountId: String,
    val title: String,
    val merchant: String,
    val amount: Double,
    val type: TransactionType,
    val category: String,
    val timestampMillis: Long = System.currentTimeMillis(),
    val source: TransactionSource,
    val rawNotification: String? = null
)

enum class SubscriptionCategory(val label: String) {
    AI("AI Apps"),
    UTILITIES("Listrik & Air"),
    INTERNET("WiFi & Internet"),
    STREAMING("Streaming")
}

data class SubscriptionItem(
    val id: String = UUID.randomUUID().toString(),
    val name: String,
    val provider: String,
    val category: SubscriptionCategory,
    val amount: Double,
    val billingDay: Int,
    val accountId: String,
    val isAutoRenew: Boolean,
    val accentHex: Long
)

data class FraxUserSession(
    val email: String,
    val displayName: String,
    val passwordHash: String,
    val vaultId: String
)

data class BankBrandPreset(
    val name: String,
    val type: AccountType,
    val startHex: Long,
    val endHex: Long,
    val badgeHex: Long,
    val shortCode: String,
    val networkBadge: String,
    val pattern: CardPattern,
    val hasEmvChip: Boolean
)

val ALL_ACCOUNT_PRESETS = listOf(
    // Bank (18)
    BankBrandPreset("BCA Tahapan", AccountType.BANK, 0xFF082454, 0xFF0A67C2, 0xFF0052A3, "BCA", "GPN", CardPattern.WAVES, true),
    BankBrandPreset("BCA Prioritas", AccountType.BANK, 0xFF0F1218, 0xFF1F2937, 0xFF121316, "BCA*", "VISA", CardPattern.GUILLOCHE, true),
    BankBrandPreset("BCA Xpresi", AccountType.BANK, 0xFF0D4F8B, 0xFF06B6D4, 0xFF0284C7, "XPR", "MC", CardPattern.RINGS, true),
    BankBrandPreset("Mandiri Livin' Gold", AccountType.BANK, 0xFF7C2D12, 0xFFEA8A1A, 0xFFC2410C, "MDR", "VISA", CardPattern.WAVES, true),
    BankBrandPreset("Mandiri Platinum", AccountType.BANK, 0xFF111827, 0xFF374151, 0xFF1F2937, "MDR+", "VISA", CardPattern.GUILLOCHE, true),
    BankBrandPreset("BRI BritAma", AccountType.BANK, 0xFF00296B, 0xFF0056B3, 0xFF003B8E, "BRI", "GPN", CardPattern.STRIPES, true),
    BankBrandPreset("BRI Simpedes", AccountType.BANK, 0xFF0C4A6E, 0xFF0284C7, 0xFF0369A1, "SMP", "GPN", CardPattern.WAVES, true),
    BankBrandPreset("BNI Taplus", AccountType.BANK, 0xFF005B52, 0xFF0D9488, 0xFF0F766E, "BNI", "MC", CardPattern.WAVES, true),
    BankBrandPreset("BNI Emerald", AccountType.BANK, 0xFF090D16, 0xFF115E59, 0xFF134E4A, "EMR", "VISA", CardPattern.GUILLOCHE, true),
    BankBrandPreset("BSI Hasanah", AccountType.BANK, 0xFF065F46, 0xFF14B8A6, 0xFF047857, "BSI", "GPN", CardPattern.HERITAGE, true),
    BankBrandPreset("Bank Jago", AccountType.BANK, 0xFF92400E, 0xFFF59E0B, 0xFFD97706, "JGO", "VISA", CardPattern.RINGS, true),
    BankBrandPreset("Jago Syariah", AccountType.BANK, 0xFF1E1B4B, 0xFF6D28D9, 0xFF5B21B6, "JGS", "GPN", CardPattern.HERITAGE, true),
    BankBrandPreset("SeaBank", AccountType.BANK, 0xFF9A3412, 0xFFFB923C, 0xFFEA580C, "SEA", "QRIS", CardPattern.WAVES, true),
    BankBrandPreset("blu by BCA", AccountType.BANK, 0xFF0369A1, 0xFF38BDF8, 0xFF0284C7, "blu", "MC", CardPattern.RINGS, true),
    BankBrandPreset("CIMB Niaga OCTO", AccountType.BANK, 0xFF690B0B, 0xFFB91C1C, 0xFF991B1B, "CIMB", "MC", CardPattern.STRIPES, true),
    BankBrandPreset("Jenius m-Card", AccountType.BANK, 0xFF1D4ED8, 0xFF06B6D4, 0xFF2563EB, "JNS", "VISA", CardPattern.GUILLOCHE, true),
    BankBrandPreset("OCBC Nyala", AccountType.BANK, 0xFF1F2937, 0xFF991B1B, 0xFFB91C1C, "OCBC", "VISA", CardPattern.STRIPES, true),
    BankBrandPreset("PermataME", AccountType.BANK, 0xFF312E81, 0xFF4F46E5, 0xFF4338CA, "PRM", "VISA", CardPattern.RINGS, true),
    // E-Wallet (6)
    BankBrandPreset("gopay Plus", AccountType.EWALLET, 0xFF026AA7, 0xFF00B8F4, 0xFF0088D1, "gp", "QRIS", CardPattern.WAVES, true),
    BankBrandPreset("OVO Premier", AccountType.EWALLET, 0xFF2E1065, 0xFF6D28D9, 0xFF4C1D95, "OVO", "QRIS", CardPattern.RINGS, true),
    BankBrandPreset("DANA Premium", AccountType.EWALLET, 0xFF0369A1, 0xFF2563EB, 0xFF0284C7, "DANA", "QRIS", CardPattern.WAVES, true),
    BankBrandPreset("Shopee Pay", AccountType.EWALLET, 0xFF991B1B, 0xFFF97316, 0xFFEA580C, "SPay", "QRIS", CardPattern.BAG, true),
    BankBrandPreset("LinkAja", AccountType.EWALLET, 0xFF7F1D1D, 0xFFEF4444, 0xFFDC2626, "LA", "QRIS", CardPattern.STRIPES, true),
    BankBrandPreset("AstraPay", AccountType.EWALLET, 0xFF1E3A8A, 0xFF3B82F6, 0xFF1D4ED8, "AST", "QRIS", CardPattern.GUILLOCHE, true),
    // Kartu Elektronik (5)
    BankBrandPreset("Mandiri e-money", AccountType.EMONEY, 0xFF7C2D12, 0xFFD97706, 0xFF1E3A8A, "e-mny", "NFC", CardPattern.WAVES, true),
    BankBrandPreset("BCA Flazz", AccountType.EMONEY, 0xFF004080, 0xFF0284C7, 0xFF0052A3, "Flazz", "NFC", CardPattern.RINGS, true),
    BankBrandPreset("BRI Brizzi", AccountType.EMONEY, 0xFF00296B, 0xFF2563EB, 0xFF1D4ED8, "BRIZ", "NFC", CardPattern.STRIPES, true),
    BankBrandPreset("BNI TapCash", AccountType.EMONEY, 0xFF004D40, 0xFF0D9488, 0xFF0F766E, "TapC", "NFC", CardPattern.GUILLOCHE, true),
    BankBrandPreset("JakCard", AccountType.EMONEY, 0xFF7F1D1D, 0xFFEA580C, 0xFFDC2626, "JakC", "NFC", CardPattern.HERITAGE, true),
    // Tunai & Luxury Editions (3)
    BankBrandPreset("Tunai Heritage", AccountType.CASH, 0xFF3D301A, 0xFF8A6D3B, 0xFF0F5B48, "Tunai", "CASH", CardPattern.HERITAGE, false),
    BankBrandPreset("Frax 24K Bullion", AccountType.CASH, 0xFF5E4211, 0xFFC9A24D, 0xFF9A7222, "FRAX", "PRIV", CardPattern.GUILLOCHE, true),
    BankBrandPreset("Frax Obsidian Black", AccountType.CASH, 0xFF0C0D10, 0xFF272A33, 0xFF121316, "BLK", "PRIV", CardPattern.GUILLOCHE, true)
)

fun formatIDR(amount: Double, masked: Boolean = false): String {
    if (masked) return "Rp ••••••"
    val fmt = NumberFormat.getCurrencyInstance(Locale("id", "ID"))
    fmt.maximumFractionDigits = 0
    return fmt.format(amount)
}
