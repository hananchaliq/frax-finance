import Foundation

struct ParsedMutasi {
    let institution: String
    let merchant: String
    let amount: Double
    let type: TransactionType
    let category: String
}

enum EmailMutasiParser {
    static func parse(_ rawText: String) -> ParsedMutasi? {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let lower = trimmed.lowercased()

        let institution: String
        if lower.contains("bca") { institution = "BCA" }
        else if lower.contains("mandiri") || lower.contains("livin") { institution = "Mandiri" }
        else if lower.contains("jago") { institution = "Jago" }
        else if lower.contains("bri") || lower.contains("brimo") { institution = "BRI" }
        else if lower.contains("bni") { institution = "BNI" }
        else if lower.contains("gopay") { institution = "gopay" }
        else if lower.contains("ovo") { institution = "OVO" }
        else if lower.contains("dana") { institution = "DANA" }
        else if lower.contains("shopee") { institution = "Shopee Pay" }
        else { institution = "Akun" }

        let incomeWords = ["masuk", "kredit", "diterima", "top up", "topup", "cashback", "refund", "cr "]
        let isIncome = incomeWords.contains { lower.contains($0) }
        let type: TransactionType = isIncome ? .income : .expense

        guard let amount = extractAmount(from: trimmed), amount > 0 else { return nil }
        let merchant = extractMerchant(from: trimmed) ?? (isIncome ? "Dana Masuk" : "Pembayaran")

        let category: String
        if isIncome { category = "Gaji Pokok" }
        else if lower.contains("pln") || lower.contains("listrik") || lower.contains("pdam") || lower.contains("air") { category = "Listrik & Air" }
        else if lower.contains("wifi") || lower.contains("biznet") || lower.contains("indihome") { category = "WiFi & Internet" }
        else if lower.contains("openai") || lower.contains("chatgpt") || lower.contains("claude") { category = "Langganan AI" }
        else { category = "Makan & Minum" }

        return ParsedMutasi(institution: institution, merchant: merchant, amount: amount, type: type, category: category)
    }

    private static func extractAmount(from text: String) -> Double? {
        let pattern = #"(?:Rp\.?|IDR)\s*([0-9][0-9\.,]*)"#
        if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
            let range = NSRange(text.startIndex..., in: text)
            if let match = regex.firstMatch(in: text, range: range),
               let numRange = Range(match.range(at: 1), in: text) {
                let rawNum = String(text[numRange]).replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "")
                return Double(rawNum)
            }
        }
        return nil
    }

    private static func extractMerchant(from text: String) -> String? {
        let pattern = #"(?:di|ke|dari|untuk)\s+([A-Za-z0-9\s\.\-\*]{2,32}?)(?:\s+(?:berhasil|sebesar|senilai|pada|tgl|rp|idr)|\.|$)"#
        if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
            let range = NSRange(text.startIndex..., in: text)
            if let match = regex.firstMatch(in: text, range: range),
               let mRange = Range(match.range(at: 1), in: text) {
                let cand = String(text[mRange]).trimmingCharacters(in: .whitespacesAndNewlines)
                if !cand.isEmpty { return cand }
            }
        }
        return nil
    }
}
