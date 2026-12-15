package com.frax.finance.services

import com.frax.finance.model.TransactionType

data class ParsedMutasi(
    val institution: String,
    val merchant: String,
    val amount: Double,
    val type: TransactionType,
    val category: String
)

object FraxParsers {
    fun parseMutasi(rawText: String): ParsedMutasi? {
        val trimmed = rawText.trim()
        if (trimmed.isEmpty()) return null
        val lower = trimmed.lowercase()

        val institution = when {
            lower.contains("bca") -> "BCA"
            lower.contains("mandiri") || lower.contains("livin") -> "Mandiri"
            lower.contains("jago") -> "Jago"
            lower.contains("bri") || lower.contains("brimo") -> "BRI"
            lower.contains("bni") -> "BNI"
            lower.contains("gopay") -> "gopay"
            lower.contains("ovo") -> "OVO"
            lower.contains("dana") -> "DANA"
            lower.contains("shopee") -> "Shopee Pay"
            else -> "Akun"
        }

        val incomeWords = listOf("masuk", "kredit", "diterima", "top up", "topup", "cashback", "refund", "cr ")
        val isIncome = incomeWords.any { lower.contains(it) }
        val type = if (isIncome) TransactionType.INCOME else TransactionType.EXPENSE

        val amountRegex = Regex("(?:Rp\\.?|IDR)\\s*([0-9][0-9.,]*)", RegexOption.IGNORE_CASE)
        val match = amountRegex.find(trimmed) ?: return null
        val rawNum = match.groupValues[1].replace(".", "").replace(",", "")
        val amount = rawNum.toDoubleOrNull() ?: return null
        if (amount <= 0) return null

        val merchRegex = Regex("(?:di|ke|dari|untuk)\\s+([A-Za-z0-9\\s.\\-*]{2,32}?)(?:\\s+(?:berhasil|sebesar|senilai|pada|tgl|rp|idr)|\\.|$)", RegexOption.IGNORE_CASE)
        val merchant = merchRegex.find(trimmed)?.groupValues?.get(1)?.trim()?.takeIf { it.isNotEmpty() }
            ?: if (isIncome) "Dana Masuk" else "Pembayaran"

        val category = when {
            isIncome -> "Gaji Pokok"
            lower.contains("pln") || lower.contains("listrik") || lower.contains("pdam") -> "Listrik & Air"
            lower.contains("wifi") || lower.contains("biznet") || lower.contains("indihome") -> "WiFi & Internet"
            lower.contains("openai") || lower.contains("chatgpt") || lower.contains("claude") -> "Langganan AI"
            else -> "Makan & Minum"
        }

        return ParsedMutasi(institution, merchant, amount, type, category)
    }

    fun parseSpokenTransaction(text: String): Triple<String, Double, TransactionType>? {
        val lower = text.lowercase().trim()
        if (lower.isEmpty()) return null
        val incomeWords = listOf("gaji", "masuk", "transfer masuk", "bonus", "dapat", "terima")
        val type = if (incomeWords.any { lower.contains(it) }) TransactionType.INCOME else TransactionType.EXPENSE

        val mult = when {
            lower.contains("juta") || lower.contains("jt") -> 1_000_000.0
            lower.contains("ribu") || lower.contains("rb") -> 1_000.0
            else -> 1.0
        }

        val numMatch = Regex("([0-9][0-9.,]*)").find(lower)?.value ?: return null
        val base = numMatch.replace(".", "").replace(",", ".").toDoubleOrNull() ?: return null
        val amount = if (base < 1000 && mult > 1) base * mult else base
        if (amount <= 0) return null

        val cleaned = text.replace(Regex("\\b[0-9.,]+\\s*(?:ribu|rb|juta|jt|rupiah|rp)?\\b", RegexOption.IGNORE_CASE), "")
            .trim()
            .replaceFirstChar { it.uppercase() }

        return Triple(cleaned.ifEmpty { "Asisten Suara" }, amount, type)
    }
}
