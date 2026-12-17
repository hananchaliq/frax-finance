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

/// Indonesian Bank, Digital Bank & E-Wallet Notification/Email/SMS Mutation Parser (Frax v12.0)
/// - Multi-candidate decimal-safe extractor (ignores trailing "Saldo akhir Rp..." when transaction amount is present!)
/// - Full Indonesian push notification vocabulary for BCA/myBCA, Mandiri/Livin', BRI/BRImo, BNI/wondr, BSI/BYOND,
///   Bank NTT/Be-Mobile, Jago, SeaBank, blu, CIMB/OCTO, Jenius, OCBC/Nyala, GoPay, OVO, DANA, ShopeePay, QRIS.
/// - Context-aware Debit vs Credit classifier (protects "Kartu Kredit" & correctly captures "Transfer dari", "Kamu menerima", "Dikredit").
/// - Reference-aware 2-minute anti-duplicate window (blocks rapid double alerts without swallowing legitimate same-day repeat purchases).
enum EmailMutasiParser {
    static func parse(_ rawText: String) -> ParsedMutasi? {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "\t", with: " ")
        let lower = normalized.lowercased()

        let institution = detectInstitution(lower: lower)
        guard let amount = extractExactAmount(from: normalized), amount > 0 else { return nil }

        let (type, confidence, signal) = classifyDirection(normalized: normalized, lower: lower, institution: institution)
        let last4 = extractLast4(from: normalized)
        let merchant = extractMerchant(from: normalized, isIncome: type == .income)
            ?? (type == .income ? "Dana Masuk \(institution)" : "Transaksi \(institution)")
        let category = classifyCategory(lower: lower, merchant: merchant, type: type)

        // Smart dedup hash: uses explicit Ref/Trx ID if present, otherwise a 2-minute rolling window
        // so duplicate push+email alerts dedupe cleanly while same-day repeat purchases NEVER get dropped!
        let refId = extractReferenceId(from: normalized)
        let windowKey: String
        if let refId {
            windowKey = "ref_\(refId.lowercased())"
        } else {
            let twoMinBucket = Int(Date().timeIntervalSince1970 / 120.0)
            windowKey = "t_\(twoMinBucket)"
        }
        let fpRaw = "\(institution.lowercased())|\(type.rawValue)|\(Int(amount))|\(merchant.lowercased())|\(last4 ?? "")|\(windowKey)"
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

    // MARK: - 1. Multi-Candidate Balance-Aware Decimal-Safe Amount Extractor
    private static func extractExactAmount(from text: String) -> Double? {
        struct AmountCandidate {
            let value: Double
            let isBalanceContext: Bool
            let isFeeContext: Bool
            let priority: Int
        }

        var candidates: [AmountCandidate] = []
        let nsText = text as NSString
        let fullRange = NSRange(location: 0, length: nsText.length)

        // Pattern 1: Explicit currency prefix ("Rp 1.250.000,00", "Rp. 50.000,-", "Rp50.000", "IDR 1,250,000.00", "Rp 50 000")
        let explicitPatterns: [(String, Int)] = [
            (#"(?:[+\-]\s*)?(?:Rp\.?|IDR)\s*([0-9][0-9\.,\s]*[0-9]|[0-9]+)(?:\s*,\-)?"#, 1),
            (#"([0-9][0-9\.,]*)\s*(?:IDR|Rupiah)\b"#, 2),
            (#"(?:nominal|jumlah|total|sebesar|senilai|amount|transaksi|bayar|transfer|terima)\s*[:=]?\s*(?:Rp\.?|IDR)?\s*([0-9][0-9\.,]{2,})(?:\s*,\-)?"#, 3)
        ]

        let balanceKeywords = ["saldo akhir", "sisa saldo", "saldo anda", "saldo sekarang", "saldo tersedia", "saldo saat ini", "saldo ", "balance", "sisa limit", "limit tersedia"]
        let feeKeywords = ["biaya admin", "biaya transaksi", "admin fee", "fee "]

        for (pat, prio) in explicitPatterns {
            guard let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) else { continue }
            for match in regex.matches(in: text, range: fullRange) {
                guard let numRange = Range(match.range(at: 1), in: text) else { continue }
                let rawToken = String(text[numRange])
                    .replacingOccurrences(of: " ", with: "")
                    .trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
                guard let parsed = parseLocaleAwareNumber(rawToken), parsed >= 100 else { continue }

                // Inspect up to 28 chars immediately preceding this match to detect balance/fee context
                let prefixStart = max(0, match.range.location - 28)
                let prefixLen = match.range.location - prefixStart
                let prefixStr = nsText.substring(with: NSRange(location: prefixStart, length: prefixLen)).lowercased()
                let isBalance = balanceKeywords.contains { prefixStr.contains($0) }
                let isFee = feeKeywords.contains { prefixStr.contains($0) }

                candidates.append(AmountCandidate(value: parsed, isBalanceContext: isBalance, isFeeContext: isFee, priority: prio))
            }
        }

        // Prefer non-balance, non-fee transaction amounts first!
        if let primary = candidates.first(where: { !$0.isBalanceContext && !$0.isFeeContext }) {
            return primary.value
        }
        if let nonBal = candidates.first(where: { !$0.isBalanceContext }) {
            return nonBal.value
        }

        // Pattern 2: Currency-qualified shorthand ONLY ("Rp 1,5 jt", "Rp50rb", "Rp 25k", "50rb", "1,5jt")
        // Requires either currency prefix OR full Indonesian word (jt/juta/rb/ribu) so random codes like "4821k" don't false-match
        let shorthandPatterns = [
            #"(?:Rp\.?|IDR)\s*([0-9]+(?:[\.,][0-9]+)?)\s*(juta|jt|ribu|rb|k)\b"#,
            #"\b([0-9]+(?:[\.,][0-9]+)?)\s*(juta|jt|ribu|rb)\b"#
        ]
        for pat in shorthandPatterns {
            guard let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) else { continue }
            if let m = regex.firstMatch(in: text, range: fullRange),
               let numR = Range(m.range(at: 1), in: text),
               let unitR = Range(m.range(at: 2), in: text) {
                let raw = String(text[numR]).replacingOccurrences(of: ",", with: ".")
                let unit = String(text[unitR]).lowercased()
                if let val = Double(raw), val > 0 {
                    let mult: Double = (unit == "juta" || unit == "jt") ? 1_000_000 : 1_000
                    return val * mult
                }
            }
        }

        // Last resort: return balance candidate if it was the only monetary figure
        return candidates.first?.value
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
        // Case C: Pure thousand-separated integer e.g. "1.250.000" or "1,250,000" or "50000"
        let digitsOnly = token.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "")
        return Double(digitsOnly)
    }

    // MARK: - 2. Context-Aware Income vs Expense Classifier (Full Indonesian Banking & E-Wallet Push Vocabulary!)
    private static func classifyDirection(normalized: String, lower: String, institution: String) -> (TransactionType, Double, String) {
        // Strip misleading "kartu kredit" / "tagihan kredit" before checking bank "kredit/CR" keywords
        let sanitized = lower
            .replacingOccurrences(of: "kartu kredit", with: "card_cc")
            .replacingOccurrences(of: "credit card", with: "card_cc")
            .replacingOccurrences(of: "limit kredit", with: "limit_cc")
            .replacingOccurrences(of: "tagihan kredit", with: "bill_cc")
            .replacingOccurrences(of: "kreditur", with: "lender_cc")

        // 1. Explicit sign prefix (+Rp / -Rp)
        if normalized.range(of: #"\+\s*(?:Rp\.?|IDR)"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return (.income, 0.99, "Tanda +Rp")
        }
        if normalized.range(of: #"(?:^|\s)\-\s*(?:Rp\.?|IDR)"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return (.expense, 0.99, "Tanda -Rp")
        }

        // 2. Unambiguous Incoming / Credit signals (checked BEFORE generic "berhasil" so "Transfer dari Budi berhasil" is ALWAYS income!)
        let unambiguousIncomeSignals: [(String, String)] = [
            ("transfer masuk", "Transfer Masuk"),
            ("transfer dari", "Transfer Masuk"),
            ("dana masuk", "Dana Masuk"),
            ("dana telah masuk", "Dana Masuk"),
            ("uang masuk", "Uang Masuk"),
            ("saldo masuk", "Saldo Masuk"),
            ("transaksi masuk", "Transaksi Masuk"),
            ("kamu menerima", "Dana Diterima"),
            ("kamu baru saja menerima", "Dana Diterima"),
            ("kamu telah menerima", "Dana Diterima"),
            ("anda menerima", "Dana Diterima"),
            ("menerima dana", "Dana Diterima"),
            ("menerima transfer", "Transfer Diterima"),
            ("berhasil diterima", "Dana Diterima"),
            ("diterima dari", "Diterima dari Pengirim"),
            ("terima uang", "Terima Uang"),
            ("terima dana", "Terima Dana"),
            ("penerimaan dana", "Penerimaan Dana"),
            ("penerimaan transfer", "Penerimaan Transfer"),
            ("saldo bertambah", "Saldo Bertambah"),
            ("dikredit", "Rekening Dikredit"),
            ("mutasi kredit", "Mutasi Kredit"),
            ("kredit sebesar", "Mutasi Kredit"),
            ("transaksi kredit", "Transaksi Kredit"),
            ("kredit ", "Mutasi Kredit (CR)"),
            (" cr ", "Kode CR"),
            ("(cr)", "Kode CR"),
            ("cashback", "Cashback"),
            ("refund", "Refund"),
            ("dana dikembalikan", "Refund"),
            ("dividen", "Dividen"),
            ("bunga cair", "Bunga Tabungan"),
            ("bunga tabungan", "Bunga Tabungan"),
            ("gaji", "Gaji"),
            ("dana kaget", "DANA Kaget"),
            ("pemasukan", "Pemasukan")
        ]
        for (kw, label) in unambiguousIncomeSignals where sanitized.contains(kw) {
            return (.income, 0.97, label)
        }

        // 3. Strong Outgoing / Debit signals
        let strongExpenseSignals: [(String, String)] = [
            ("pembayaran qris", "Pembayaran QRIS"),
            ("transaksi qris", "Transaksi QRIS"),
            ("bayar qris", "Bayar QRIS"),
            ("qris", "QRIS"),
            ("kamu baru saja bayar", "Pembayaran"),
            ("kamu berhasil bayar", "Pembayaran"),
            ("kamu membayar", "Pembayaran"),
            ("pembayaran berhasil", "Pembayaran"),
            ("bayar berhasil", "Pembayaran"),
            ("pembayaran ke", "Pembayaran"),
            ("pembayaran di", "Pembayaran"),
            ("bayar di", "Pembayaran"),
            ("bayar ke", "Pembayaran"),
            ("beli di", "Pembelian"),
            ("pembelian berhasil", "Pembelian"),
            ("pembelian ", "Pembelian"),
            ("tarik tunai", "Tarik Tunai"),
            ("transfer keluar", "Transfer Keluar"),
            ("uang keluar", "Uang Keluar"),
            ("saldo berkurang", "Saldo Berkurang"),
            ("terpotong", "Terpotong"),
            ("berhasil kirim", "Kirim Uang"),
            ("kirim uang", "Kirim Uang"),
            ("berhasil dikirim ke", "Transfer Keluar"),
            ("transfer berhasil ke", "Transfer Keluar"),
            ("berhasil transfer ke", "Transfer Keluar"),
            ("transfer ke ", "Transfer Keluar"),
            ("berhasil ditransfer ke", "Transfer Keluar"),
            ("pembayaran tagihan", "Bayar Tagihan"),
            ("tagihan ", "Tagihan"),
            ("biaya admin", "Biaya Admin"),
            ("auto-debet", "Auto-Debet"),
            ("autodebet", "Auto-Debet"),
            ("didebet", "Rekening Didebet"),
            ("didebit", "Rekening Didebit"),
            ("mutasi debet", "Mutasi Debet"),
            ("debet sebesar", "Mutasi Debet"),
            ("debit sebesar", "Mutasi Debit"),
            ("transaksi debet", "Transaksi Debet"),
            ("transaksi debit", "Transaksi Debit"),
            ("debet ", "Mutasi Debet (DB)"),
            ("debit ", "Mutasi Debit (DB)"),
            (" db ", "Kode DB"),
            ("(db)", "Kode DB"),
            ("pengeluaran", "Pengeluaran")
        ]
        for (kw, label) in strongExpenseSignals where sanitized.contains(kw) {
            return (.expense, 0.96, label)
        }

        // 4. Smart Top-Up / Isi Saldo Disambiguation
        if sanitized.contains("top up") || sanitized.contains("topup") || sanitized.contains("top-up") || sanitized.contains("isi saldo") {
            let isIncomingTopUp = sanitized.contains("berhasil masuk")
                || sanitized.contains("saldo bertambah")
                || sanitized.contains("isi saldo berhasil")
                || sanitized.contains("top up berhasil")
                || sanitized.contains("top-up berhasil")
            let isBankSender = ["BCA", "Mandiri", "BRI", "BNI", "BSI", "Jago", "SeaBank", "CIMB", "Permata", "Bank NTT"].contains {
                institution.localizedCaseInsensitiveContains($0)
            }
            if isBankSender && (sanitized.contains("ke ") || sanitized.contains("gopay") || sanitized.contains("ovo") || sanitized.contains("dana") || sanitized.contains("shopee")) {
                return (.expense, 0.93, "Top Up dari Bank")
            }
            if isIncomingTopUp || !isBankSender {
                return (.income, 0.92, "Isi Saldo / Top Up")
            }
            return (.expense, 0.88, "Top Up")
        }

        // 5. Fallback check on standalone "masuk" vs "keluar"
        if sanitized.contains("masuk") && !sanitized.contains("keluar") {
            return (.income, 0.86, "Kata Kunci Masuk")
        }
        return (.expense, 0.84, "Transaksi Debet")
    }

    // MARK: - 3. Institution Detector (60+ Indonesian Banks, Mobile Banking Apps, BPD & E-Wallets)
    private static func detectInstitution(lower: String) -> String {
        let map: [(String, String)] = [
            ("blu by bca", "blu by BCA"), ("blubca", "blu by BCA"),
            ("bca prioritas", "BCA Prioritas"), ("mybca", "BCA"), ("bca mobile", "BCA"), ("m-bca", "BCA"), ("klikbca", "BCA"), ("flazz", "BCA Flazz"), ("bca", "BCA"),
            ("livin", "Mandiri"), ("e-money", "Mandiri e-Money"), ("mandiri", "Mandiri"),
            ("brimo", "BRI"), ("britama", "BRI"), ("simpedes", "BRI"), ("brizzi", "BRI Brizzi"), ("bri", "BRI"),
            ("wondr", "BNI"), ("taplus", "BNI"), ("tapcash", "BNI TapCash"), ("bni", "BNI"),
            ("byond", "BSI"), ("bsi", "BSI"), ("syariah indonesia", "BSI"),
            ("bank ntt", "Bank NTT"), ("bpd ntt", "Bank NTT"), ("be-mobile", "Bank NTT"),
            ("bank dki", "Bank DKI"), ("jakone", "Bank DKI"),
            ("bank bjb", "Bank BJB"), ("digi bjb", "Bank BJB"),
            ("bank jateng", "Bank Jateng"), ("bank jatim", "Bank Jatim"),
            ("jago syariah", "Jago Syariah"), ("bank jago", "Bank Jago"), ("jago", "Bank Jago"),
            ("seabank", "SeaBank"),
            ("cimb", "CIMB Niaga"), ("octo", "CIMB Niaga"),
            ("jenius", "Jenius"), ("btpn", "Jenius"),
            ("ocbc", "OCBC"), ("nyala", "OCBC"),
            ("permata", "PermataME"),
            ("btn", "Bank BTN"), ("danamon", "Bank Danamon"), ("bank mega", "Bank Mega"),
            ("panin", "Bank Panin"), ("maybank", "Maybank"), ("sinarmas", "Bank Sinarmas"),
            ("muamalat", "Bank Muamalat"), ("neobank", "Bank Neo"), ("bank neo", "Bank Neo"), ("allo bank", "Allo Bank"),
            ("superbank", "Superbank"), ("krom", "Krom Bank"), ("bank saqu", "Bank Saqu"),
            ("line bank", "LINE Bank"), ("digibank", "DBS Digibank"), ("dbs", "DBS Digibank"),
            ("tmrw", "UOB TMRW"), ("uob", "UOB TMRW"), ("hsbc", "HSBC"),
            ("gopay", "GoPay"), ("gojek", "GoPay"),
            ("ovo", "OVO"),
            ("dana", "DANA"),
            ("shopeepay", "Shopee Pay"), ("shopee pay", "Shopee Pay"), ("spay", "Shopee Pay"), ("shopee", "Shopee Pay"),
            ("linkaja", "LinkAja"), ("astrapay", "AstraPay"), ("isaku", "iSaku"),
            ("sakuku", "Sakuku"), ("flip", "Flip"), ("bibit", "Bibit RDN"), ("stockbit", "Stockbit RDN"), ("wise", "Wise")
        ]
        for (kw, name) in map where lower.contains(kw) {
            return name
        }
        return "Akun"
    }

    // MARK: - 4. Last-4 Account Number & Reference ID Extractors
    private static func extractLast4(from text: String) -> String? {
        let patterns = [
            #"(?:\*{2,}|x{2,}|rek(?:ening)?\.?\s*(?:no\.?)?\s*|akhiran\s*|kartu\s*)([0-9]{4})\b"#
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

    private static func extractReferenceId(from text: String) -> String? {
        let pat = #"(?:no\.?\s*ref(?:erensi)?|ref(?:erence)?\s*(?:no|id)?|trx\s*id|id\s*transaksi)\s*[:#=\-]?\s*([A-Za-z0-9\-]{5,24})"#
        guard let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        if let m = regex.firstMatch(in: text, range: range), let r = Range(m.range(at: 1), in: text) {
            return String(text[r])
        }
        return nil
    }

    // MARK: - 5. Merchant / Counterparty Extractor
    private static func extractMerchant(from text: String, isIncome: Bool) -> String? {
        let patterns = isIncome
            ? [
                #"(?:dari|pengirim|oleh|from)\s*[:\-]?\s*([A-Za-z0-9\s\.\-\&\*]{2,36}?)(?:\s+(?:sebesar|senilai|berhasil|pada|tgl|rp|idr|ke\s+rek|nominal|saldo)|\.|,|$)"#
            ]
            : [
                #"(?:merchant|di|ke|kepada|untuk|tujuan|to|at)\s*[:\-]?\s*([A-Za-z0-9\s\.\-\&\*]{2,36}?)(?:\s+(?:berhasil|sebesar|senilai|pada|tgl|rp|idr|dengan|via|nominal|saldo)|\.|,|$)"#
            ]

        for pat in patterns {
            if let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) {
                let range = NSRange(text.startIndex..., in: text)
                if let match = regex.firstMatch(in: text, range: range),
                   let mRange = Range(match.range(at: 1), in: text) {
                    let cand = String(text[mRange]).trimmingCharacters(in: .whitespacesAndNewlines)
                    let low = cand.lowercased()
                    if cand.count >= 2 && !low.hasPrefix("rp") && !low.hasPrefix("idr") && low != "rekening" && low != "rek" {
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
            if lower.contains("cashback") || lower.contains("refund") || lower.contains("dikembalikan") { return "Investasi" }
            return "Gaji Pokok"
        }
        let combined = "\(lower) \(merchant.lowercased())"
        if combined.contains("pln") || combined.contains("listrik") || combined.contains("pdam") || combined.contains("air") || combined.contains("wifi") || combined.contains("indihome") || combined.contains("biznet") || combined.contains("telkomsel") || combined.contains("pulsa") { return "Utilitas" }
        if combined.contains("openai") || combined.contains("chatgpt") || combined.contains("claude") || combined.contains("gemini") || combined.contains("cursor") { return "Langganan AI" }
        if combined.contains("netflix") || combined.contains("spotify") || combined.contains("youtube") || combined.contains("cinema") || combined.contains("xxi") { return "Hiburan" }
        if combined.contains("gojek") || combined.contains("grab") || combined.contains("pertamina") || combined.contains("shell") || combined.contains("bensin") || combined.contains("parkir") || combined.contains("tol") { return "Transportasi" }
        if combined.contains("indomaret") || combined.contains("alfamart") || combined.contains("superindo") || combined.contains("hypermart") { return "Kebutuhan Pokok" }
        if combined.contains("shopee") || combined.contains("tokopedia") || combined.contains("lazada") || combined.contains("blibli") || combined.contains("uniqlo") { return "Belanja" }
        if combined.contains("apotek") || combined.contains("halodoc") || combined.contains("rs ") || combined.contains("klinik") { return "Kesehatan" }
        return "Makanan"
    }
}
