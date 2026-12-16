package com.frax.finance.model

import androidx.annotation.DrawableRes
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.ui.graphics.vector.ImageVector
import com.frax.finance.R
import java.text.NumberFormat
import java.util.Locale
import java.util.UUID
import kotlin.math.abs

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
    val customImageBase64: String? = null
)

data class CreditCardAccount(
    val id: String = UUID.randomUUID().toString(),
    val bankLabel: String,
    val cardTitle: String,
    val last4: String,
    val usedAmount: Double,
    val creditLimit: Double,
    val dueInDays: Int,
    val assetName: String = "card_bca_tahapan"
)

enum class AssetClass(val label: String) {
    STOCK("Saham"),
    GOLD("Emas"),
    CRYPTO("Crypto"),
    DEPOSIT("Deposito"),
    MUTUAL_FUND("Reksa Dana")
}

data class AssetHolding(
    val id: String = UUID.randomUUID().toString(),
    val symbol: String,
    val name: String,
    val assetClass: AssetClass,
    val investedAmount: Double,
    val currentValue: Double,
    val quantityLabel: String
) {
    val profitLoss: Double get() = currentValue - investedAmount
    val roiPercent: Double get() = if (investedAmount > 0) ((currentValue - investedAmount) / investedAmount) * 100.0 else 0.0
}

data class SavingsGoal(
    val id: String = UUID.randomUUID().toString(),
    val title: String,
    val targetAmount: Double,
    val savedAmount: Double,
    val targetDateLabel: String
) {
    val progress: Float get() = if (targetAmount > 0) (savedAmount / targetAmount).toFloat().coerceIn(0f, 1f) else 0f
}

data class CategoryBudget(
    val id: String = UUID.randomUUID().toString(),
    val categoryName: String,
    val monthlyLimit: Double
)

enum class DebtDirection(val label: String) { PAYABLE("Hutang"), RECEIVABLE("Piutang") }

data class DebtItem(
    val id: String = UUID.randomUUID().toString(),
    val personName: String,
    val note: String,
    val totalAmount: Double,
    val paidAmount: Double,
    val dueDateLabel: String,
    val direction: DebtDirection
) {
    val remaining: Double get() = (totalAmount - paidAmount).coerceAtLeast(0.0)
    val progress: Float get() = if (totalAmount > 0) (paidAmount / totalAmount).toFloat().coerceIn(0f, 1f) else 0f
}

data class InstallmentItem(
    val id: String = UUID.randomUUID().toString(),
    val title: String,
    val provider: String,
    val monthlyAmount: Double,
    val paidMonths: Int,
    val totalMonths: Int,
    val billingDay: Int
) {
    val remainingMonths: Int get() = (totalMonths - paidMonths).coerceAtLeast(0)
    val remainingTotal: Double get() = remainingMonths * monthlyAmount
    val progress: Float get() = if (totalMonths > 0) (paidMonths.toFloat() / totalMonths.toFloat()).coerceIn(0f, 1f) else 0f
}

data class CategoryItem(
    val id: String = UUID.randomUUID().toString(),
    val name: String,
    val kind: TransactionType = TransactionType.EXPENSE
)

data class ChatMessage(
    val id: String = UUID.randomUUID().toString(),
    val isUser: Boolean,
    val text: String,
    val timestampMillis: Long = System.currentTimeMillis()
)

data class CashflowBucket(
    val id: String,
    val label: String,
    val income: Double,
    val expense: Double
)

enum class TransactionType { EXPENSE, INCOME, TRANSFER }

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
    val source: TransactionSource = TransactionSource.MANUAL,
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
    val accentHex: Long = 0xFFC9A24D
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
    val shortCode: String,
    val assetName: String,
    val networkBadge: String,
    val hasEmvChip: Boolean = true
)

val DEFAULT_CATEGORIES = listOf(
    CategoryItem(name = "Makanan", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Kebutuhan Pokok", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Belanja", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Transportasi", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Hiburan", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Kesehatan", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Utilitas", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Langganan AI", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Pendidikan", kind = TransactionType.EXPENSE),
    CategoryItem(name = "Investasi", kind = TransactionType.INCOME),
    CategoryItem(name = "Gaji Pokok", kind = TransactionType.INCOME)
)

/// 100% Vector Material Icons — ZERO Emojis as structural icons!
fun iconForCategory(category: String): ImageVector {
    val l = category.lowercase()
    return when {
        l.contains("makan") || l.contains("kopi") || l.contains("minum") -> Icons.Default.Restaurant
        l.contains("belanja") -> Icons.Default.ShoppingBag
        l.contains("transport") || l.contains("bensin") -> Icons.Default.DirectionsCar
        l.contains("hiburan") || l.contains("stream") -> Icons.Default.Movie
        l.contains("pokok") -> Icons.Default.ShoppingCart
        l.contains("sehat") -> Icons.Default.MedicalServices
        l.contains("didik") -> Icons.Default.MenuBook
        l.contains("listrik") || l.contains("util") || l.contains("air") -> Icons.Default.Bolt
        l.contains("ai") || l.contains("langganan") -> Icons.Default.AutoAwesome
        l.contains("invest") -> Icons.Default.ShowChart
        l.contains("gaji") -> Icons.Default.Payments
        l.contains("cicilan") -> Icons.Default.EventRepeat
        l.contains("goal") -> Icons.Default.Adjust
        l.contains("transfer") -> Icons.Default.SwapHoriz
        l.contains("cc") || l.contains("kredit") -> Icons.Default.CreditCard
        else -> Icons.Default.LocalOffer
    }
}

fun iconForAccountType(type: AccountType): ImageVector = when (type) {
    AccountType.BANK -> Icons.Default.AccountBalance
    AccountType.EWALLET -> Icons.Default.Smartphone
    AccountType.EMONEY -> Icons.Default.Contactless
    AccountType.CASH -> Icons.Default.Payments
}

fun iconForAssetClass(assetClass: AssetClass): ImageVector = when (assetClass) {
    AssetClass.STOCK -> Icons.Default.ShowChart
    AssetClass.GOLD -> Icons.Default.Hexagon
    AssetClass.CRYPTO -> Icons.Default.CurrencyBitcoin
    AssetClass.DEPOSIT -> Icons.Default.AccountBalance
    AssetClass.MUTUAL_FUND -> Icons.Default.PieChart
}

val ALL_ACCOUNT_PRESETS = listOf(
    BankBrandPreset("BCA Tahapan", AccountType.BANK, 0xFF041E42, 0xFF1677D2, "BCA", "card_bca_tahapan", "GPN"),
    BankBrandPreset("BCA Prioritas", AccountType.BANK, 0xFF0B0D12, 0xFF262B36, "BCA*", "card_bca_prioritas", "VISA"),
    BankBrandPreset("BCA Xpresi", AccountType.BANK, 0xFF073B6B, 0xFF06B6D4, "XPR", "card_bca_xpresi", "Mastercard"),
    BankBrandPreset("Mandiri Livin' Gold", AccountType.BANK, 0xFF5C1D0B, 0xFFEAB308, "MDR", "card_mandiri_gold", "VISA"),
    BankBrandPreset("Mandiri Platinum", AccountType.BANK, 0xFF0F172A, 0xFF334155, "MDR+", "card_mandiri_platinum", "VISA"),
    BankBrandPreset("BRI BritAma", AccountType.BANK, 0xFF001D4A, 0xFF0062CC, "BRI", "card_bri_britama", "GPN"),
    BankBrandPreset("BRI Simpedes", AccountType.BANK, 0xFF082F49, 0xFF0EA5E9, "SMP", "card_bri_simpedes", "GPN"),
    BankBrandPreset("BNI Taplus", AccountType.BANK, 0xFF003D37, 0xFFEA580C, "BNI", "card_bni_taplus", "Mastercard"),
    BankBrandPreset("BNI Emerald", AccountType.BANK, 0xFF061214, 0xFF115E59, "EMR", "card_bni_emerald", "VISA"),
    BankBrandPreset("BSI Hasanah", AccountType.BANK, 0xFF043D32, 0xFF14B8A6, "BSI", "card_bsi_hasanah", "GPN"),
    BankBrandPreset("Bank Jago", AccountType.BANK, 0xFF6B2D06, 0xFFF59E0B, "JGO", "card_bank_jago", "VISA"),
    BankBrandPreset("Jago Syariah", AccountType.BANK, 0xFF1B1040, 0xFF7C3AED, "JGS", "card_jago_syariah", "GPN"),
    BankBrandPreset("SeaBank", AccountType.BANK, 0xFF7C2D12, 0xFFFB923C, "SEA", "card_seabank", "QRIS"),
    BankBrandPreset("blu by BCA", AccountType.BANK, 0xFF083344, 0xFF22D3EE, "blu", "card_blu_bca", "Mastercard"),
    BankBrandPreset("CIMB Niaga OCTO", AccountType.BANK, 0xFF450A0A, 0xFFDC2626, "CIMB", "card_cimb_octo", "Mastercard"),
    BankBrandPreset("Jenius m-Card", AccountType.BANK, 0xFF1E1B4B, 0xFF06B6D4, "JNS", "card_jenius_mcard", "VISA"),
    BankBrandPreset("OCBC Nyala", AccountType.BANK, 0xFF18181B, 0xFF991B1B, "OCBC", "card_ocbc_nyala", "VISA"),
    BankBrandPreset("PermataME", AccountType.BANK, 0xFF1E1B4B, 0xFF6366F1, "PRM", "card_permatame", "VISA"),

    BankBrandPreset("gopay Plus", AccountType.EWALLET, 0xFF024B7A, 0xFF00C2FF, "gp", "card_gopay_plus", "QRIS"),
    BankBrandPreset("OVO Premier", AccountType.EWALLET, 0xFF210B4A, 0xFF7C3AED, "OVO", "card_ovo_premier", "QRIS"),
    BankBrandPreset("DANA Premium", AccountType.EWALLET, 0xFF073B75, 0xFF38BDF8, "DANA", "card_dana_premium", "QRIS"),
    BankBrandPreset("Shopee Pay", AccountType.EWALLET, 0xFF7F1D1D, 0xFFF97316, "SPay", "card_shopeepay", "QRIS"),
    BankBrandPreset("LinkAja", AccountType.EWALLET, 0xFF5B0B0B, 0xFFEF4444, "LA", "card_linkaja", "QRIS"),
    BankBrandPreset("AstraPay", AccountType.EWALLET, 0xFF0F295C, 0xFF3B82F6, "AST", "card_astrapay", "QRIS"),

    BankBrandPreset("Mandiri e-money", AccountType.EMONEY, 0xFF4A1D08, 0xFFF59E0B, "e-mny", "card_mandiri_emoney", "NFC"),
    BankBrandPreset("BCA Flazz", AccountType.EMONEY, 0xFF062854, 0xFF0EA5E9, "Flazz", "card_bca_flazz", "NFC"),
    BankBrandPreset("BRI Brizzi", AccountType.EMONEY, 0xFF001E52, 0xFF2563EB, "BRIZ", "card_bri_brizzi", "NFC"),
    BankBrandPreset("BNI TapCash", AccountType.EMONEY, 0xFF04332E, 0xFF2DD4BF, "TapC", "card_bni_tapcash", "NFC"),
    BankBrandPreset("JakCard", AccountType.EMONEY, 0xFF5C120E, 0xFFEA580C, "JakC", "card_jakcard", "NFC"),

    BankBrandPreset("Tunai Heritage", AccountType.CASH, 0xFF292012, 0xFF8C7141, "Tunai", "card_tunai_heritage", "CASH", false),
    BankBrandPreset("Frax 24K Bullion", AccountType.CASH, 0xFF4D340B, 0xFFE6C775, "FRAX", "card_frax_bullion", "PRIVATE", true),
    BankBrandPreset("Frax Obsidian Black", AccountType.CASH, 0xFF0A0B0E, 0xFF23262F, "BLACK", "card_frax_obsidian", "PRIVATE", true)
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

fun formatIDR(value: Double, masked: Boolean = false): String {
    if (masked) return "Rp ••••••"
    val fmt = NumberFormat.getCurrencyInstance(Locale("id", "ID"))
    fmt.maximumFractionDigits = 0
    return fmt.format(value).replace(",00", "")
}

fun formatCompactIDR(value: Double, masked: Boolean = false): String {
    if (masked) return "Rp•••"
    val absVal = abs(value)
    val sign = if (value < 0) "-" else ""
    return when {
        absVal >= 1_000_000_000.0 -> String.format(Locale.US, "%sRp%.2fB", sign, absVal / 1_000_000_000.0)
        absVal >= 1_000_000.0 -> {
            val m = absVal / 1_000_000.0
            if (m >= 100.0) String.format(Locale.US, "%sRp%.0fM", sign, m)
            else String.format(Locale.US, "%sRp%.1fM", sign, m)
        }
        absVal >= 1_000.0 -> String.format(Locale.US, "%sRp%.0fK", sign, absVal / 1_000.0)
        else -> "$sign${formatIDR(absVal)}"
    }
}
