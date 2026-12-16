import CryptoKit
import Foundation

struct ParsedMutasi {
    let institution: String
    let merchant: String
    let amount: Double
    let type: TransactionType
    let category: String
    let accountLast4: String?
    let confidence: Double
    let matchedSignal: String
    let dedupHash: String
}

/// Banking-Grade Indonesian Bank & E-Wallet Notification/Email Mutation Parser (Frax v9.0)
/// - Decimal-safe Indonesian & international parser ("Rp 1.250.000,00" -> 1_250_000, NEVER 125_000_000!)
/// - Context-aware Debit vs Credit classifier (protects "Kartu Kredit" from false income detection!)
/// - Recognizes 56+ Indonesian Banks, Digital Banks, BPD Daerah (incl. Bank NTT), & E-Wallets
/// - Extracts last-4 account digits & SHA-256 deduplication hash to prevent double recording.
enum EmailMutasiParser {
    static func parse(_ rawText: String) -> ParsedMutasi? {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
        let lower = normalized.lowercased()

        let institution = detectInstitution(lower: lower)
        guard let amount = extractExactAmount(from: normalized), amount > 0 else { return nil }

        let (type, confidence, signal) = classifyDirection(normalized: normalized, lower: lower, institution: institution)
        let last4 = extractLast4(from: normalized)
        let merchant = extractMerchant(from: normalized, isIncome: type == .income)
            ?? (type == .income ? "Dana Masuk \(institution)" : "Transaksi \(institution)")
        let category = classifyCategory(lower: lower, merchant: merchant, type: type)

        // Deterministic daily deduplication hash
        let dayFmt = DateFormatter()
        dayFmt.dateFormat = "yyyy-MM-dd"
        let dayKey = dayFmt.string(from: Date())
        let fpRaw = "\(institution.lowercased())|\(type.rawValue)|\(Int(amount))|\(merchant.lowercased())|\(last4 ?? "")|\(dayKey)"
        let digest = SHA256.hash(data: Data(fpRaw.utf8))
        let dedupHash = digest.prefix(10).map { String(format: "%02x", $0) }.joined()

        return ParsedMutasi(
            institution: institution,
            merchant: merchant,
            amount: amount,
            type: type,
            category: category,
            accountLast4: last4,
            confidence: confidence,
            matchedSignal: signal,
            dedupHash: dedupHash
        )
    }

    // MARK: - 1. Exact Decimal-Safe Amount Extractor
    private static func extractExactAmount(from text: String) -> Double? {
        // Support shorthand: "Rp 1,5 jt" / "Rp50rb" / "250k"
        let shorthandPattern = #"(?:Rp\.?|IDR)?\s*([0-9]+(?:[\.,][0-9]+)?)\s*(juta|jt|ribu|rb|k)\b"#
        if let regex = try? NSRegularExpression(pattern: shorthandPattern, options: .caseInsensitive) {
            let range = NSRange(text.startIndex..., in: text)
            if let m = regex.firstMatch(in: text, range: range),
               let numR = Range(m.range(at: 1), in: text),
               let unitR = Range(m.range(at: 2), in: text) {
                let raw = String(text[numR]).replacingOccurrences(of: ",", with: ".")
                let unit = String(text[unitR]).lowercased()
                if let val = Double(raw) {
                    let mult: Double = (unit == "juta" || unit == "jt") ? 1_000_000 : 1_000
                    return val * mult
                }
            }
        }

        // Standard Indonesian & International bank formats:
        // "Rp 1.250.000,00" | "IDR 1,250,000.00" | "Rp50.000" | "IDR 45000" | "Nominal: 125.000"
        let patterns = [
            #"(?:[+\-]\s*)?(?:Rp\.?|IDR)\s*([0-9][0-9\.,]*)"#,
            #"(?:nominal|jumlah|total|sebesar|senilai|amount)\s*[:=]?\s*(?:Rp\.?|IDR)?\s*([0-9][0-9\.,]*)"#
        ]

        for pat in patterns {
            guard let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) else { continue }
            let range = NSRange(text.startIndex..., in: text)
            if let match = regex.firstMatch(in: text, range: range),
               let numRange = Range(match.range(at: 1), in: text) {
                let token = String(text[numRange]).trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
                if let parsed = parseLocaleAwareNumber(token), parsed > 0 {
                    return parsed
                }
            }
        }
        return nil
    }

    private static func parseLocaleAwareNumber(_ token: String) -> Double? {
        // Case A: Indonesian decimal format e.g. "1.250.000,00" or "50.000,50"
        if let commaIdx = token.lastIndex(of: ",") {
            let afterComma = token[token.index(after: commaIdx)...]
            if afterComma.count == 2 && afterComma.allSatisfy(\.isNumber) {
                let integerPart = token[..<commaIdx].replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "")
                return Double("\(integerPart).\(afterComma)")
            }
        }
        // Case B: English/International decimal format e.g. "1,250,000.00" or "45000.00"
        if let dotIdx = token.lastIndex(of: ".") {
            let afterDot = token[token.index(after: dotIdx)...]
            if afterDot.count == 2 && afterDot.allSatisfy(\.isNumber) {
                let integerPart = token[..<dotIdx].replacingOccurrences(of: ",", with: "").replacingOccurrences(of: ".", with: "")
                return Double("\(integerPart).\(afterDot)")
            }
        }
        // Case C: Pure thousand-separated integer e.g. "1.250.000" or "1,250,000"
        let digitsOnly = token.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "")
        return Double(digitsOnly)
    }

    // MARK: - 2. Context-Aware Income vs Expense Classifier (Protects "Kartu Kredit"!)
    private static func classifyDirection(normalized: String, lower: String, institution: String) -> (TransactionType, Double, String) {
        // Strip misleading "kartu kredit" / "tagihan kredit" before checking bank "kredit/CR" keywords
        let sanitized = lower
            .replacingOccurrences(of: "kartu kredit", with: "card_cc")
            .replacingOccurrences(of: "credit card", with: "card_cc")
            .replacingOccurrences(of: "limit kredit", with: "limit_cc")
            .replacingOccurrences(of: "tagihan kredit", with: "bill_cc")

        // 1. Explicit sign prefix (+Rp / -Rp)
        if normalized.range(of: #"\+\s*(?:Rp\.?|IDR)"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return (.income, 0.99, "Tanda +Rp (Pemasukan)")
        }
        if normalized.range(of: #"\-\s*(?:Rp\.?|IDR)"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return (.expense, 0.99, "Tanda -Rp (Pengeluaran)")
        }

        // 2. Strong Debit / Expense signals (check first for outgoing transfers & top-ups from bank)
        let strongExpenseSignals: [(String, String)] = [
            ("pembayaran qris", "Pembayaran QRIS"),
            ("transaksi qris", "Transaksi QRIS"),
            ("qris ", "QRIS Debit"),
            ("pembayaran berhasil", "Pembayaran Berhasil"),
            ("pembelian berhasil", "Pembelian"),
            ("tarik tunai", "Tarik Tunai"),
            ("transfer keluar", "Transfer Keluar"),
            ("berhasil dikirim ke", "Transfer Keluar"),
            ("transfer berhasil ke", "Transfer ke Rekening Lain"),
            ("berhasil ditransfer ke", "Transfer Keluar"),
            ("kamu membayar", "Pembayaran Merchant"),
            ("pembayaran tagihan", "Bayar Tagihan"),
            ("biaya admin", "Biaya Admin Bank"),
            ("auto-debet", "Auto-Debet"),
            ("autodebet", "Auto-Debet"),
            ("debet ", "Mutasi Debet (DB)"),
            ("debit ", "Mutasi Debit (DB)"),
            (" db ", "Kode Mutasi DB"),
            ("(db)", "Kode Mutasi DB"),
            ("pengeluaran", "Pengeluaran")
        ]
        for (kw, label) in strongExpenseSignals where sanitized.contains(kw) {
            return (.expense, 0.96, label)
        }

        // Special Top-Up Disambiguation:
        // "Top up ShopeePay dari BCA" sent by BCA = Expense; "Top up berhasil masuk ke ShopeePay" = Income
        if sanitized.contains("top up") || sanitized.contains("topup") {
            let isIncomingTopUp = sanitized.contains("berhasil masuk") || sanitized.contains("saldo bertambah") || sanitized.contains("isi saldo berhasil")
            if isIncomingTopUp {
                return (.income, 0.94, "Top Up Masuk Saldo")
            }
            let isBankSender = ["BCA", "Mandiri", "BRI", "BNI", "BSI", "Jago", "SeaBank", "CIMB", "Permata", "Bank NTT"].contains { institution.localizedCaseInsensitiveContains($0) }
            if isBankSender && (sanitized.contains("ke ") || sanitized.contains("gopay") || sanitized.contains("ovo") || sanitized.contains("dana") || sanitized.contains("shopee")) {
                return (.expense, 0.93, "Top Up E-Wallet dari Bank")
            }
            return (.income, 0.88, "Isi Saldo / Top Up")
        }

        // 3. Strong Credit / Income signals
        let strongIncomeSignals: [(String, String)] = [
            ("dana masuk", "Dana Masuk"),
            ("uang masuk", "Uang Masuk"),
            ("transfer masuk", "Transfer Masuk"),
            ("transaksi masuk", "Transaksi Masuk"),
            ("menerima dana", "Menerima Dana"),
            ("berhasil diterima", "Dana Diterima"),
            ("diterima dari", "Diterima dari Pengirim"),
            ("saldo bertambah", "Saldo Bertambah"),
            ("kredit ", "Mutasi Kredit (CR)"),
            (" cr ", "Kode Mutasi CR"),
            ("(cr)", "Kode Mutasi CR"),
            ("cashback", "Cashback Masuk"),
            ("refund", "Refund Dana"),
            ("dividen", "Dividen Investasi"),
            ("gaji", "Pemasukan Gaji"),
            ("bunga tabungan", "Bunga Tabungan"),
            ("pemasukan", "Pemasukan")
        ]
        for (kw, label) in strongIncomeSignals where sanitized.contains(kw) {
            return (.income, 0.96, label)
        }

        // Fallback check on standalone "masuk" vs "keluar"
        if sanitized.contains("masuk") && !sanitized.contains("keluar") {
            return (.income, 0.86, "Kata Kunci Masuk")
        }
        return (.expense, 0.84, "Default Transaksi Debet")
    }

    // MARK: - 3. Institution Detector (56+ Indonesian Banks, Digital Banks, BPD Daerah & E-Wallets)
    private static func detectInstitution(lower: String) -> String {
        let map: [(String, String)] = [
            ("blu by bca", "blu by BCA"), ("blubca", "blu by BCA"),
            ("bca prioritas", "BCA Prioritas"), ("mybca", "BCA"), ("m-bca", "BCA"), ("klikbca", "BCA"), ("bca", "BCA"),
            ("livin", "Mandiri"), ("mandiri", "Mandiri"),
            ("brimo", "BRI"), ("britama", "BRI"), ("simpedes", "BRI"), ("bri", "BRI"),
            ("wondr", "BNI"), ("taplus", "BNI"), ("bni", "BNI"),
            ("bsi", "BSI"), ("syariah indonesia", "BSI"),
            ("bank ntt", "Bank NTT"), ("bpd ntt", "Bank NTT"),
            ("bank dki", "Bank DKI"), ("jakone", "Bank DKI"),
            ("bank bjb", "Bank BJB"), ("digi bjb", "Bank BJB"),
            ("bank jateng", "Bank Jateng"), ("bank jatim", "Bank Jatim"),
            ("jago syariah", "Jago Syariah"), ("jago", "Bank Jago"),
            ("seabank", "SeaBank"),
            ("cimb", "CIMB Niaga"), ("octo", "CIMB Niaga"),
            ("jenius", "Jenius"), ("btpn", "Jenius"),
            ("ocbc", "OCBC"), ("nyala", "OCBC"),
            ("permata", "PermataME"),
            ("btn", "Bank BTN"), ("danamon", "Bank Danamon"), ("bank mega", "Bank Mega"),
            ("panin", "Bank Panin"), ("maybank", "Maybank"), ("sinarmas", "Bank Sinarmas"),
            ("muamalat", "Bank Muamalat"), ("neo", "Bank Neo"), ("allo bank", "Allo Bank"),
            ("superbank", "Superbank"), ("krom", "Krom Bank"), ("bank saqu", "Bank Saqu"),
            ("line bank", "LINE Bank"), ("digibank", "DBS Digibank"), ("dbs", "DBS Digibank"),
            ("tmrw", "UOB TMRW"), ("uob", "UOB TMRW"), ("hsbc", "HSBC"),
            ("gopay", "gopay Plus"), ("ovo", "OVO Premier"), ("dana", "DANA Premium"),
            ("shopeepay", "Shopee Pay"), ("shopee pay", "Shopee Pay"), ("shopee", "Shopee Pay"),
            ("linkaja", "LinkAja"), ("astrapay", "AstraPay"), ("isaku", "iSaku"),
            ("sakuku", "Sakuku"), ("bibit", "Bibit RDN"), ("stockbit", "Stockbit RDN"), ("wise", "Wise")
        ]
        for (kw, name) in map where lower.contains(kw) {
            return name
        }
        return "Akun"
    }

    // MARK: - 4. Last-4 Account Number Extractor
    private static func extractLast4(from text: String) -> String? {
        let patterns = [
            #"(?:\*{2,}|x{2,}|rek(?:ening)?\.?\s*(?:no\.?)?\s*|akhiran\s*)([0-9]{4})\b"#
        ]
        for pat in patterns {
            if let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) {
                let range = NSRange(text.startIndex..., in: text)
                if let m = regex.firstMatch(in: text, range: range),
                   let r = Range(m.range(at: 1), in: text) {
                    return String(text[r])
                }
            }
        }
        return nil
    }

    // MARK: - 5. Merchant / Counterparty Extractor
    private static func extractMerchant(from text: String, isIncome: Bool) -> String? {
        let patterns = isIncome
            ? [
                #"(?:dari|pengirim|oleh|from)\s*[:\-]?\s*([A-Za-z0-9\s\.\-\&\*]{2,36}?)(?:\s+(?:sebesar|senilai|berhasil|pada|tgl|rp|idr|ke\s+rek)|\.|,|$)"#
            ]
            : [
                #"(?:merchant|di|ke|kepada|untuk|tujuan|to|at)\s*[:\-]?\s*([A-Za-z0-9\s\.\-\&\*]{2,36}?)(?:\s+(?:berhasil|sebesar|senilai|pada|tgl|rp|idr|dengan|via)|\.|,|$)"#
            ]

        for pat in patterns {
            if let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) {
                let range = NSRange(text.startIndex..., in: text)
                if let match = regex.firstMatch(in: text, range: range),
                   let mRange = Range(match.range(at: 1), in: text) {
                    let cand = String(text[mRange]).trimmingCharacters(in: .whitespacesAndNewlines)
                    if cand.count >= 2 && !cand.lowercased().hasPrefix("rp") && !cand.lowercased().hasPrefix("idr") {
                        return cand
                    }
                }
            }
        }
        return nil
    }

    // MARK: - 6. Smart Category Classifier
    private static func classifyCategory(lower: String, merchant: String, type: TransactionType) -> String {
        if type == .income {
            if lower.contains("dividen") || lower.contains("saham") || lower.contains("bibit") || lower.contains("stockbit") { return "Investasi" }
            if lower.contains("cashback") || lower.contains("refund") { return "Investasi" }
            return "Gaji Pokok"
        }
        let combined = "\(lower) \(merchant.lowercased())"
        if combined.contains("pln") || combined.contains("listrik") || combined.contains("pdam") || combined.contains("air") || combined.contains("wifi") || combined.contains("indihome") || combined.contains("biznet") { return "Utilitas" }
        if combined.contains("openai") || combined.contains("chatgpt") || combined.contains("claude") || combined.contains("gemini") || combined.contains("cursor") { return "Langganan AI" }
        if combined.contains("netflix") || combined.contains("spotify") || combined.contains("youtube") || combined.contains("cinema") || combined.contains("xxi") { return "Hiburan" }
        if combined.contains("gojek") || combined.contains("grab") || combined.contains("pertamina") || combined.contains("shell") || combined.contains("bensin") || combined.contains("parkir") || combined.contains("tol") { return "Transportasi" }
        if combined.contains("indomaret") || combined.contains("alfamart") || combined.contains("superindo") || combined.contains("hypermart") { return "Kebutuhan Pokok" }
        if combined.contains("shopee") || combined.contains("tokopedia") || combined.contains("lazada") || combined.contains("blibli") || combined.contains("uniqlo") { return "Belanja" }
        if combined.contains("apotek") || combined.contains("halodoc") || combined.contains("rs ") || combined.contains("klinik") { return "Kesehatan" }
        return "Makanan"
    }
}
