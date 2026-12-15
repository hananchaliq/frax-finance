package com.frax.finance.model

import java.text.NumberFormat
import java.util.Locale
import java.util.UUID

enum class AccountType(val label: String) {
    BANK("Bank"),
    EWALLET("E-Wallet"),
    EMONEY("Kartu Elektronik"),
    CASH("Tunai")
}

enum class CardFinish(val label: String) {
    BRAND("Original Brand"),
    OBSIDIAN("Obsidian Matte"),
    GOLD("24K Gold"),
    PEARL("Pearl Titanium")
}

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
    val shortCode: String
)

val ALL_ACCOUNT_PRESETS = listOf(
    BankBrandPreset("BCA", AccountType.BANK, 0xFF0052A3, 0xFF0A74DA, 0xFF0060AF, "BCA"),
    BankBrandPreset("Mandiri", AccountType.BANK, 0xFFD9480F, 0xFFF59F00, 0xFF003D79, "MDR"),
    BankBrandPreset("BRI", AccountType.BANK, 0xFF00357A, 0xFF0062CC, 0xFF00529C, "BRI"),
    BankBrandPreset("BNI", AccountType.BANK, 0xFFD84315, 0xFFFF6F00, 0xFFF15A23, "BNI"),
    BankBrandPreset("BSI", AccountType.BANK, 0xFF00796B, 0xFF26A69A, 0xFF00A39D, "BSI"),
    BankBrandPreset("Jago", AccountType.BANK, 0xFFB45309, 0xFFF59E0B, 0xFFF7B500, "JGO"),
    BankBrandPreset("SeaBank", AccountType.BANK, 0xFFEA580C, 0xFFFB923C, 0xFFF97316, "SEA"),
    BankBrandPreset("blu by BCA", AccountType.BANK, 0xFF0369A1, 0xFF38BDF8, 0xFF0EA5E9, "blu"),
    BankBrandPreset("CIMB Niaga", AccountType.BANK, 0xFF7F1D1D, 0xFFB91C1C, 0xFF991B1B, "CIMB"),
    BankBrandPreset("gopay", AccountType.EWALLET, 0xFF0088D1, 0xFF00B8F4, 0xFF00AED6, "gp"),
    BankBrandPreset("OVO", AccountType.EWALLET, 0xFF3B1E6D, 0xFF6D28D9, 0xFF4C3494, "OVO"),
    BankBrandPreset("DANA", AccountType.EWALLET, 0xFF0284C7, 0xFF2563EB, 0xFF118EEA, "DANA"),
    BankBrandPreset("Shopee Pay", AccountType.EWALLET, 0xFFD92B2B, 0xFFF97316, 0xFFEE4D2D, "S"),
    BankBrandPreset("LinkAja", AccountType.EWALLET, 0xFFB91C1C, 0xFFEF4444, 0xFFDC2626, "LA"),
    BankBrandPreset("Mandiri e-money", AccountType.EMONEY, 0xFFA8320D, 0xFFF59F00, 0xFF1E3A8A, "e-money"),
    BankBrandPreset("BCA Flazz", AccountType.EMONEY, 0xFF0052A3, 0xFF0284C7, 0xFF0060AF, "Flazz"),
    BankBrandPreset("BRI Brizzi", AccountType.EMONEY, 0xFF003B8E, 0xFF2563EB, 0xFF1D4ED8, "BRIZZI"),
    BankBrandPreset("BNI TapCash", AccountType.EMONEY, 0xFF00695C, 0xFF26A69A, 0xFF00897B, "TapCash"),
    BankBrandPreset("JakCard", AccountType.EMONEY, 0xFF991B1B, 0xFFEA580C, 0xFFDC2626, "JakCard"),
    BankBrandPreset("Tunai", AccountType.CASH, 0xFFDFC99B, 0xFFF5E6C4, 0xFF0F5B48, "Tunai")
)

fun formatIDR(amount: Double, masked: Boolean = false): String {
    if (masked) return "Rp ••••••"
    val fmt = NumberFormat.getCurrencyInstance(Locale("id", "ID"))
    fmt.maximumFractionDigits = 0
    return fmt.format(amount)
}
