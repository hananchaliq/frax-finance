package com.frax.finance.model

import androidx.annotation.DrawableRes
import com.frax.finance.R
import java.text.NumberFormat
import java.util.Locale
import java.util.UUID

enum class AccountType(val label: String) {
    BANK("Bank"),
    EWALLET("E-Wallet"),
    EMONEY("e-Money"),
    CASH("Tunai")
}

enum class CardFinish(val label: String, val overrideAsset: String?) {
    BRAND("Original Bank", null),
    OBSIDIAN("Carbon Obsidian", "card_frax_obsidian"),
    GOLD("24K Bullion", "card_frax_bullion"),
    MARBLE("Marble Gold", "card_skin_marble"),
    EMERALD("Emerald Vault", "card_skin_emerald"),
    SAPPHIRE("Sapphire Foil", "card_skin_sapphire"),
    ROSE("Rose Titanium", "card_skin_rosetitanium")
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
    val assetName: String = "card_bca_tahapan",
    val networkBadge: String = "GPN",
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
    val assetName: String,
    val networkBadge: String,
    val hasEmvChip: Boolean
)

@DrawableRes
fun cardDrawableForAsset(assetName: String): Int = when (assetName) {
    "card_bca_tahapan" -> R.drawable.card_bca_tahapan
    "card_bca_prioritas" -> R.drawable.card_bca_prioritas
    "card_bca_xpresi" -> R.drawable.card_bca_xpresi
    "card_mandiri_gold" -> R.drawable.card_mandiri_gold
    "card_mandiri_platinum" -> R.drawable.card_mandiri_platinum
    "card_bri_britama" -> R.drawable.card_bri_britama
    "card_bri_simpedes" -> R.drawable.card_bri_simpedes
    "card_bni_taplus" -> R.drawable.card_bni_taplus
    "card_bni_emerald" -> R.drawable.card_bni_emerald
    "card_bsi_hasanah" -> R.drawable.card_bsi_hasanah
    "card_bank_jago" -> R.drawable.card_bank_jago
    "card_jago_syariah" -> R.drawable.card_jago_syariah
    "card_seabank" -> R.drawable.card_seabank
    "card_blu_bca" -> R.drawable.card_blu_bca
    "card_cimb_octo" -> R.drawable.card_cimb_octo
    "card_jenius_mcard" -> R.drawable.card_jenius_mcard
    "card_ocbc_nyala" -> R.drawable.card_ocbc_nyala
    "card_permatame" -> R.drawable.card_permatame
    "card_gopay_plus" -> R.drawable.card_gopay_plus
    "card_ovo_premier" -> R.drawable.card_ovo_premier
    "card_dana_premium" -> R.drawable.card_dana_premium
    "card_shopeepay" -> R.drawable.card_shopeepay
    "card_linkaja" -> R.drawable.card_linkaja
    "card_astrapay" -> R.drawable.card_astrapay
    "card_mandiri_emoney" -> R.drawable.card_mandiri_emoney
    "card_bca_flazz" -> R.drawable.card_bca_flazz
    "card_bri_brizzi" -> R.drawable.card_bri_brizzi
    "card_bni_tapcash" -> R.drawable.card_bni_tapcash
    "card_jakcard" -> R.drawable.card_jakcard
    "card_tunai_heritage" -> R.drawable.card_tunai_heritage
    "card_frax_bullion" -> R.drawable.card_frax_bullion
    "card_frax_obsidian" -> R.drawable.card_frax_obsidian
    "card_skin_marble" -> R.drawable.card_skin_marble
    "card_skin_emerald" -> R.drawable.card_skin_emerald
    "card_skin_sapphire" -> R.drawable.card_skin_sapphire
    "card_skin_rosetitanium" -> R.drawable.card_skin_rosetitanium
    else -> R.drawable.card_bca_tahapan
}

val ALL_ACCOUNT_PRESETS = listOf(
    BankBrandPreset("BCA Tahapan", AccountType.BANK, 0xFF041E42, 0xFF1677D2, 0xFF0052A3, "BCA", "card_bca_tahapan", "GPN", true),
    BankBrandPreset("BCA Prioritas", AccountType.BANK, 0xFF0B0D12, 0xFF262B36, 0xFF121316, "BCA*", "card_bca_prioritas", "VISA", true),
    BankBrandPreset("BCA Xpresi", AccountType.BANK, 0xFF073B6B, 0xFF06B6D4, 0xFF0284C7, "XPR", "card_bca_xpresi", "MC", true),
    BankBrandPreset("Mandiri Livin' Gold", AccountType.BANK, 0xFF5C1D0B, 0xFFEAB308, 0xFFC2410C, "MDR", "card_mandiri_gold", "VISA", true),
    BankBrandPreset("Mandiri Platinum", AccountType.BANK, 0xFF0F172A, 0xFF334155, 0xFF1F2937, "MDR+", "card_mandiri_platinum", "VISA", true),
    BankBrandPreset("BRI BritAma", AccountType.BANK, 0xFF001D4A, 0xFF0062CC, 0xFF003B8E, "BRI", "card_bri_britama", "GPN", true),
    BankBrandPreset("BRI Simpedes", AccountType.BANK, 0xFF082F49, 0xFF0EA5E9, 0xFF0369A1, "SMP", "card_bri_simpedes", "GPN", true),
    BankBrandPreset("BNI Taplus", AccountType.BANK, 0xFF003D37, 0xFFEA580C, 0xFF0F766E, "BNI", "card_bni_taplus", "MC", true),
    BankBrandPreset("BNI Emerald", AccountType.BANK, 0xFF061214, 0xFF115E59, 0xFF134E4A, "EMR", "card_bni_emerald", "VISA", true),
    BankBrandPreset("BSI Hasanah", AccountType.BANK, 0xFF043D32, 0xFF14B8A6, 0xFF047857, "BSI", "card_bsi_hasanah", "GPN", true),
    BankBrandPreset("Bank Jago", AccountType.BANK, 0xFF6B2D06, 0xFFF59E0B, 0xFFD97706, "JGO", "card_bank_jago", "VISA", true),
    BankBrandPreset("Jago Syariah", AccountType.BANK, 0xFF1B1040, 0xFF7C3AED, 0xFF5B21B6, "JGS", "card_jago_syariah", "GPN", true),
    BankBrandPreset("SeaBank", AccountType.BANK, 0xFF7C2D12, 0xFFFB923C, 0xFFEA580C, "SEA", "card_seabank", "QRIS", true),
    BankBrandPreset("blu by BCA", AccountType.BANK, 0xFF083344, 0xFF22D3EE, 0xFF0284C7, "blu", "card_blu_bca", "MC", true),
    BankBrandPreset("CIMB Niaga OCTO", AccountType.BANK, 0xFF450A0A, 0xFFDC2626, 0xFF991B1B, "CIMB", "card_cimb_octo", "MC", true),
    BankBrandPreset("Jenius m-Card", AccountType.BANK, 0xFF1E1B4B, 0xFF06B6D4, 0xFF2563EB, "JNS", "card_jenius_mcard", "VISA", true),
    BankBrandPreset("OCBC Nyala", AccountType.BANK, 0xFF18181B, 0xFF991B1B, 0xFFB91C1C, "OCBC", "card_ocbc_nyala", "VISA", true),
    BankBrandPreset("PermataME", AccountType.BANK, 0xFF1E1B4B, 0xFF6366F1, 0xFF4338CA, "PRM", "card_permatame", "VISA", true),
    BankBrandPreset("gopay Plus", AccountType.EWALLET, 0xFF024B7A, 0xFF00C2FF, 0xFF0088D1, "gp", "card_gopay_plus", "QRIS", true),
    BankBrandPreset("OVO Premier", AccountType.EWALLET, 0xFF210B4A, 0xFF7C3AED, 0xFF4C1D95, "OVO", "card_ovo_premier", "QRIS", true),
    BankBrandPreset("DANA Premium", AccountType.EWALLET, 0xFF073B75, 0xFF38BDF8, 0xFF0284C7, "DANA", "card_dana_premium", "QRIS", true),
    BankBrandPreset("Shopee Pay", AccountType.EWALLET, 0xFF7F1D1D, 0xFFF97316, 0xFFEA580C, "SPay", "card_shopeepay", "QRIS", true),
    BankBrandPreset("LinkAja", AccountType.EWALLET, 0xFF5B0B0B, 0xFFEF4444, 0xFFDC2626, "LA", "card_linkaja", "QRIS", true),
    BankBrandPreset("AstraPay", AccountType.EWALLET, 0xFF0F295C, 0xFF3B82F6, 0xFF1D4ED8, "AST", "card_astrapay", "QRIS", true),
    BankBrandPreset("Mandiri e-money", AccountType.EMONEY, 0xFF4A1D08, 0xFFF59E0B, 0xFF1E3A8A, "e-mny", "card_mandiri_emoney", "NFC", true),
    BankBrandPreset("BCA Flazz", AccountType.EMONEY, 0xFF062854, 0xFF0EA5E9, 0xFF0052A3, "Flazz", "card_bca_flazz", "NFC", true),
    BankBrandPreset("BRI Brizzi", AccountType.EMONEY, 0xFF001E52, 0xFF2563EB, 0xFF1D4ED8, "BRIZ", "card_bri_brizzi", "NFC", true),
    BankBrandPreset("BNI TapCash", AccountType.EMONEY, 0xFF04332E, 0xFF2DD4BF, 0xFF0F766E, "TapC", "card_bni_tapcash", "NFC", true),
    BankBrandPreset("JakCard", AccountType.EMONEY, 0xFF5C120E, 0xFFEA580C, 0xFFDC2626, "JakC", "card_jakcard", "NFC", true),
    BankBrandPreset("Tunai Heritage", AccountType.CASH, 0xFF292012, 0xFF8C7141, 0xFF0F5B48, "Tunai", "card_tunai_heritage", "CASH", false),
    BankBrandPreset("Frax 24K Bullion", AccountType.CASH, 0xFF4D340B, 0xFFE6C775, 0xFF9A7222, "FRAX", "card_frax_bullion", "PRIV", true),
    BankBrandPreset("Frax Obsidian Black", AccountType.CASH, 0xFF0A0B0E, 0xFF23262F, 0xFF121316, "BLK", "card_frax_obsidian", "PRIV", true)
)

fun formatIDR(amount: Double, masked: Boolean = false): String {
    if (masked) return "Rp ••••••"
    val fmt = NumberFormat.getCurrencyInstance(Locale("id", "ID"))
    fmt.maximumFractionDigits = 0
    return fmt.format(amount)
}
