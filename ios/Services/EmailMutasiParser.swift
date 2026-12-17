import CryptoKit
import Foundation

struct ParsedMutasi {
    let institution: String
    let counterpartyInstitution: String? // e.g. "Shopee Pay" when notification says "DANA: Transfer ke ShopeePay Rp50.000"
    let merchant: String
    let amount: Double
    let type: TransactionType
    let category: String
    let accountLast4: String?
    let confidence: Double
    let matchedSignal: String
    let dedupHash: String
    let transferTwinKey: String? // Matches incoming & outgoing halves of the same cross-wallet transfer (e.g. DANA <-> ShopeePay)
}

/// Indonesian Bank, Digital Bank & E-Wallet Notification/Email/SMS Mutation Parser (Frax v15.1)
/// - Context-aware Indonesian "dana" (noun: "dana masuk") vs "DANA" (e-wallet brand) disambiguation!
/// - Position & preposition-aware Source vs Counterparty extractor ("DANA transfer ke ShopeePay" vs "ShopeePay isi saldo dari DANA")!
/// - Automatic Dual-Wallet Transfer pairing + Twin-Leg anti-double-count fingerprint!
/// - Multi-candidate decimal-safe extractor (ignores trailing "Saldo akhir Rp...").
enum EmailMutasiParser {
    private static let institutionCatalog: [(keyword: String, name: String, requireWordBoundary: Bool)] = [
        ("blu by bca", "blu by BCA", false), ("blubca", "blu by BCA", false),
        ("bca syariah", "BCA Syariah", false), ("bca prioritas", "BCA Prioritas", false),
        ("mybca", "BCA", false), ("bca mobile", "BCA", false), ("m-bca", "BCA", false),
        ("klikbca", "BCA", false), ("flazz", "BCA Flazz", false), ("sakuku", "Sakuku BCA", false), ("bca", "BCA", true),
        ("livin", "Mandiri", false), ("e-money", "Mandiri e-money", false), ("mandiri", "Mandiri", false),
        ("brimo", "BRI", false), ("britama", "BRI", false), ("simpedes", "BRI", false), ("brizzi", "BRI Brizzi", false), ("bri", "BRI", true),
        ("wondr", "BNI", false), ("taplus", "BNI", false), ("tapcash", "BNI TapCash", false), ("bni", "BNI", true),
        ("byond", "BSI", false), ("syariah indonesia", "BSI", false), ("bsi", "BSI", true),
        ("bank ntt", "Bank NTT", false), ("bpd ntt", "Bank NTT", false), ("be-mobile", "Bank NTT", false),
        ("bank dki", "Bank DKI", false), ("jakone", "Bank DKI", false),
        ("bank bjb", "Bank BJB", false), ("digi bjb", "Bank BJB", false),
        ("bank jateng", "Bank Jateng", false), ("bank jatim", "Bank Jatim", false),
        ("jago syariah", "Jago Syariah", false), ("bank jago", "Bank Jago", false), ("jago", "Bank Jago", true),
        ("seabank", "SeaBank", false),
        ("cimb", "CIMB Niaga", false), ("octo", "CIMB Niaga", true),
        ("jenius", "Jenius", false), ("btpn", "Jenius", true),
        ("ocbc", "OCBC", false), ("nyala", "OCBC", true),
        ("permata", "PermataME", false),
        ("btn", "Bank BTN", true), ("danamon", "Bank Danamon", false), ("bank mega", "Bank Mega", false),
        ("panin", "Bank Panin", false), ("maybank", "Maybank", false), ("sinarmas", "Bank Sinarmas", false),
        ("muamalat", "Bank Muamalat", false), ("neobank", "Bank Neo", false), ("bank neo", "Bank Neo", false),
        ("allo bank", "Allo Bank", false), ("superbank", "Superbank", false),
        ("krom", "Krom Bank", true), ("bank saqu", "Bank Saqu", false),
        ("line bank", "LINE Bank", false), ("digibank", "DBS Digibank", false), ("dbs", "DBS Digibank", true),
        ("tmrw", "UOB TMRW", false), ("uob", "UOB TMRW", true), ("hsbc", "HSBC", false),
        ("gopay", "GoPay", false), ("go-pay", "GoPay", false),
        ("ovo", "OVO", true),
        ("shopeepay", "Shopee Pay", false), ("shopee pay", "Shopee Pay", false),
        ("spaylater", "SPayLater", false), ("spay", "Shopee Pay", true),
        ("linkaja", "LinkAja", false), ("astrapay", "AstraPay", false), ("isaku", "iSaku", false),
        ("doku", "DOKU Wallet", true), ("flip", "Flip", true),
        ("kredivo", "Kredivo", false), ("akulaku", "Akulaku", false),
        ("bibit", "Bibit RDN", true), ("stockbit", "Stockbit RDN", false), ("pluang", "Pluang", false),
        ("ajaib", "Ajaib RDN", true), ("wise", "Wise", true), ("paypal", "PayPal", false)
    ]

    static func parse(_ rawText: String) -> ParsedMutasi? {
        let trimmed = rawText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\r", with: " ")
            .replacingOccurrences(of: "\t", with: " ")
        let lower = normalized.lowercased()

        guard let amount = extractExactAmount(from: normalized), amount > 0 else { return nil }

        let (institution, counterparty) = detectInstitutions(normalized: normalized, lower: lower)
        let (type, confidence, signal) = classifyDirection(normalized: normalized, lower: lower, institution: institution, counterparty: counterparty)
        let last4 = extractLast4(from: normalized)
        let extractedMerchant = extractMerchant(from: normalized, isIncome: type == .income)
        let merchant: String = {
            if let cp = counterparty, !cp.isEmpty, cp.lowercased() != institution.lowercased() {
                return type == .income ? "Dari \(cp)" : "Ke \(cp)"
            }
            if let m = extractedMerchant { return m }
            return type == .income ? "Dana Masuk \(institution)" : "Transaksi \(institution)"
        }()
        let category: String = {
            if let cp = counterparty, !cp.isEmpty { return "Transfer" }
            return classifyCategory(lower: lower, merchant: merchant, type: type)
        }()

        // Smart dedup hash: uses explicit Ref/Trx ID if present, otherwise a 90-second rolling window
        // Includes institution + type + amount so distinct notifications (e.g. DANA out vs ShopeePay in) NEVER collide!
        let refId = extractReferenceId(from: normalized)
        let windowKey: String
        if let refId {
            windowKey = "ref_\(refId.lowercased())"
        } else {
            let bucket90s = Int(Date().timeIntervalSince1970 / 90.0)
            windowKey = "t_\(bucket90s)"
        }
        let fpRaw = "\(institution.lowercased())|\(counterparty?.lowercased() ?? "")|\(type.rawValue)|\(Int(amount))|\(merchant.lowercased())|\(last4 ?? "")|\(windowKey)"
        let digest = SHA256.hash(data: Data(fpRaw.utf8))
        let dedupHash = digest.prefix(10).map { String(format: "%02x", $0) }.joined()

        // Cross-wallet transfer twin key (e.g. "DANA -> ShopeePay 50000" matches "ShopeePay <- DANA 50000" within 5 min!)
        let twinKey: String? = {
            guard let cp = counterparty, !cp.isEmpty else { return nil }
            let srcKey = canonicalFamily(type == .expense ? institution : cp)
            let dstKey = canonicalFamily(type == .expense ? cp : institution)
            guard !srcKey.isEmpty, !dstKey.isEmpty, srcKey != dstKey else { return nil }
            return "xfr|\(srcKey)|\(dstKey)|\(Int(amount))"
        }()

        return ParsedMutasi(
            institution: institution,
            counterpartyInstitution: counterparty,
            merchant: merchant,
            amount: amount,
            type: type,
            category: category,
            accountLast4: last4,
            confidence: confidence,
            matchedSignal: signal,
            dedupHash: dedupHash,
            transferTwinKey: twinKey
        )
    }

    static func canonicalFamily(_ text: String) -> String {
        let lower = text.lowercased().replacingOccurrences(of: " ", with: "")
        // Order matters: more specific sub-brands BEFORE parent brands so "blubybca", "bcasyariah", "spaylater", "danamon" NEVER collide!
        let families: [(String, String)] = [
            ("blubybca", "blu"), ("blubca", "blu"), ("bcasyariah", "bcasyariah"), ("sakuku", "sakuku"),
            ("spaylater", "spaylater"), ("shopeepay", "shopee"), ("spay", "shopee"),
            ("danamon", "danamon"), ("danadarurat", ""),
            ("bca", "bca"), ("mandiri", "mandiri"), ("livin", "mandiri"),
            ("bri", "bri"), ("bni", "bni"), ("bsi", "bsi"), ("ntt", "ntt"),
            ("jagosyariah", "jagosyariah"), ("jago", "jago"), ("seabank", "seabank"),
            ("cimb", "cimb"), ("jenius", "jenius"), ("ocbc", "ocbc"), ("permata", "permata"),
            ("maybank", "maybank"), ("mega", "mega"), ("btn", "btn"), ("panin", "panin"),
            ("sinarmas", "sinarmas"), ("muamalat", "muamalat"), ("dki", "dki"), ("bjb", "bjb"),
            ("jateng", "jateng"), ("jatim", "jatim"), ("krom", "krom"), ("allo", "allo"),
            ("superbank", "superbank"), ("saqu", "saqu"), ("line", "line"), ("dbs", "dbs"),
            ("uob", "uob"), ("hsbc", "hsbc"), ("gopay", "gopay"), ("ovo", "ovo"),
            ("dana", "dana"), ("linkaja", "linkaja"), ("astrapay", "astrapay"),
            ("isaku", "isaku"), ("doku", "doku"), ("flip", "flip"), ("wise", "wise"), ("paypal", "paypal")
        ]
        for (needle, canonical) in families where lower.contains(needle) {
            return canonical
        }
        return lower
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

        let explicitPatterns: [(String, Int)] = [
            // Structured digit groups WITHOUT interior whitespace so multiline OCR ("Rp 50.000\n17 Des 2026") NEVER merges date digits into the amount!
            (#"(?:[+\-]\s*)?(?:Rp\.?|IDR)\s*([0-9]{1,3}(?:[.,][0-9]{3})+(?:[.,][0-9]{1,2})?|[0-9]+(?:[.,][0-9]{1,2})?)(?:\s*,\-)?"#, 1),
            (#"([0-9]{1,3}(?:[.,][0-9]{3})+(?:[.,][0-9]{1,2})?|[0-9]+(?:[.,][0-9]{1,2})?)\s*(?:IDR|Rupiah)\b"#, 2),
            (#"(?:nominal|jumlah|total|sebesar|senilai|amount|transaksi|bayar|transfer|terima|kirim)\s*[:=]?\s*(?:Rp\.?|IDR)?\s*([0-9]{1,3}(?:[.,][0-9]{3})+(?:[.,][0-9]{1,2})?|[0-9]{3,})(?:\s*,\-)?"#, 3)
        ]

        let balanceKeywords = ["saldo akhir", "sisa saldo", "saldo anda", "saldo sekarang", "saldo tersedia", "saldo saat ini", "saldo kamu", "balance", "sisa limit", "limit tersedia"]
        let feeKeywords = ["biaya admin", "biaya transaksi", "biaya transfer", "admin fee", "fee "]

        for (pat, prio) in explicitPatterns {
            guard let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) else { continue }
            for match in regex.matches(in: text, range: fullRange) {
                guard let numRange = Range(match.range(at: 1), in: text) else { continue }
                let rawToken = String(text[numRange])
                    .replacingOccurrences(of: " ", with: "")
                    .trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
                guard let parsed = parseLocaleAwareNumber(rawToken), parsed >= 100 else { continue }

                let prefixStart = max(0, match.range.location - 28)
                let prefixLen = match.range.location - prefixStart
                let prefixStr = nsText.substring(with: NSRange(location: prefixStart, length: prefixLen)).lowercased()
                let isBalance = balanceKeywords.contains { prefixStr.contains($0) }
                let isFee = feeKeywords.contains { prefixStr.contains($0) }

                candidates.append(AmountCandidate(value: parsed, isBalanceContext: isBalance, isFeeContext: isFee, priority: prio))
            }
        }

        if let primary = candidates.first(where: { !$0.isBalanceContext && !$0.isFeeContext }) {
            return primary.value
        }
        if let nonBal = candidates.first(where: { !$0.isBalanceContext }) {
            return nonBal.value
        }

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

        return candidates.first?.value
    }

    private static func parseLocaleAwareNumber(_ token: String) -> Double? {
        if let commaIdx = token.lastIndex(of: ",") {
            let afterComma = token[token.index(after: commaIdx)...]
            if afterComma.count == 2 && afterComma.allSatisfy(\.isNumber) {
                let integerPart = token[..<commaIdx].replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "")
                return Double("\(integerPart).\(afterComma)")
            }
        }
        if let dotIdx = token.lastIndex(of: ".") {
            let afterDot = token[token.index(after: dotIdx)...]
            if afterDot.count == 2 && afterDot.allSatisfy(\.isNumber) {
                let integerPart = token[..<dotIdx].replacingOccurrences(of: ",", with: "").replacingOccurrences(of: ".", with: "")
                return Double("\(integerPart).\(afterDot)")
            }
        }
        let digitsOnly = token.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "")
        return Double(digitsOnly)
    }

    // MARK: - 2. Position & Context-Aware Source + Counterparty Institution Detector!
    /// Fixes the Indonesian `"dana"` (common noun: "dana masuk") vs `"DANA"` (e-wallet brand) collision,
    /// AND distinguishes the originating notification app (`institution`) from the transfer target/sender (`counterparty`)!
    private static func detectInstitutions(normalized: String, lower: String) -> (source: String, counterparty: String?) {
        struct Hit {
            let name: String
            let family: String
            let location: Int
            let isTargetPreposition: Bool // preceded by "ke ", "menuju ", "tujuan ", "to "
            let isSenderPreposition: Bool // preceded by "dari ", "from ", "via "
        }

        let nsLower = lower as NSString
        let nsOrig = normalized as NSString
        let fullRange = NSRange(location: 0, length: nsLower.length)
        var hits: [Hit] = []

        func prepositionFlags(at loc: Int) -> (to: Bool, from: Bool) {
            let pStart = max(0, loc - 18)
            let prefix = nsLower.substring(with: NSRange(location: pStart, length: loc - pStart))
            let isTo = prefix.range(of: #"(?:ke|menuju|tujuan|ke\s+saldo|ke\s+akun|to)\s+$"#, options: .regularExpression) != nil
            let isFrom = prefix.range(of: #"(?:dari|melalui|lewat|via|from)\s+$"#, options: .regularExpression) != nil
            return (isTo, isFrom)
        }

        // 1. Scan all non-DANA institutions longest-keyword-first with occupied character-range masking
        //    so "blu by BCA", "BCA Syariah", "Sakuku BCA", "Jago Syariah", "SPayLater" NEVER double-match "BCA"/"Jago"/"SPay"!
        var occupiedRanges: [NSRange] = []
        func overlapsOccupied(_ r: NSRange) -> Bool {
            occupiedRanges.contains { NSIntersectionRange($0, r).length > 0 }
        }

        let longestFirstCatalog = institutionCatalog.sorted { $0.keyword.count > $1.keyword.count }
        for entry in longestFirstCatalog {
            let escaped = NSRegularExpression.escapedPattern(for: entry.keyword)
            let pattern = entry.requireWordBoundary ? "\\b\(escaped)\\b" : escaped
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { continue }
            for m in regex.matches(in: lower, range: fullRange) {
                guard !overlapsOccupied(m.range) else { continue }
                occupiedRanges.append(m.range)
                let flags = prepositionFlags(at: m.range.location)
                hits.append(Hit(
                    name: entry.name,
                    family: canonicalFamily(entry.name),
                    location: m.range.location,
                    isTargetPreposition: flags.to,
                    isSenderPreposition: flags.from
                ))
            }
        }

        // 2. Context-aware DANA e-wallet detector (NEVER fooled by Indonesian noun "DANA MASUK" / "TRANSFER DANA" / "ke dana darurat" — even in ALL-CAPS!)
        if let danaRegex = try? NSRegularExpression(pattern: #"\bdana\b"#, options: .caseInsensitive) {
            let strictNounAfter = ["masuk", "keluar", "dikembalikan", "diterima", "telah", "darurat", "tunai", "sebesar", "senilai", "rp", "idr", "ke rekening"]
            let softNounAfter = ["anda", "kamu", "sudah", "berhasil", "dari"]
            let genericNounBefore = ["terima", "menerima", "penerimaan", "transfer", "kirim", "pengiriman", "tarik", "penarikan", "sumber", "isi", "pencairan", "pengembalian", "alokasi", "mutasi"]

            for m in danaRegex.matches(in: normalized, range: fullRange) {
                guard !overlapsOccupied(m.range) else { continue }
                let exactToken = nsOrig.substring(with: m.range)
                let afterStart = m.range.location + m.range.length
                let afterLen = min(22, nsLower.length - afterStart)
                let afterStr = afterLen > 0 ? nsLower.substring(with: NSRange(location: afterStart, length: afterLen)).trimmingCharacters(in: .whitespaces) : ""
                let beforeStart = max(0, m.range.location - 20)
                let beforeStr = nsLower.substring(with: NSRange(location: beforeStart, length: m.range.location - beforeStart)).trimmingCharacters(in: .whitespaces)

                let hasHeaderPunct = afterStr.hasPrefix(":") || afterStr.hasPrefix("-") || afterStr.hasPrefix("•") || afterStr.hasPrefix("|")
                let hasWalletPrefix = beforeStr.hasSuffix("saldo")
                    || beforeStr.hasSuffix("akun")
                    || beforeStr.hasSuffix("aplikasi")
                    || beforeStr.hasSuffix("dompet")
                    || beforeStr.hasSuffix("dari")
                    || beforeStr.hasSuffix("ke")
                    || beforeStr.hasSuffix("via")
                let hasWalletSuffix = afterStr.hasPrefix("kaget")
                    || afterStr.hasPrefix("id")
                    || afterStr.hasPrefix("premium")
                    || afterStr.hasPrefix("plus")

                // Even in ALL-CAPS, "DANA MASUK" / "TRANSFER DANA" / "ke dana darurat" is the Indonesian noun "dana", NOT the DANA e-wallet!
                let isStrictNounPhrase = !hasHeaderPunct && !hasWalletSuffix && (
                    strictNounAfter.contains { afterStr.hasPrefix($0) }
                    || genericNounBefore.contains { beforeStr.hasSuffix($0) }
                )
                let isSoftNounPhrase = !hasHeaderPunct && !hasWalletPrefix && !hasWalletSuffix && exactToken != "DANA" && softNounAfter.contains { afterStr.hasPrefix($0) }

                let startsHeader = hasHeaderPunct || (m.range.location <= 3 && exactToken == "DANA" && !isStrictNounPhrase)
                let explicitDanaBrand = exactToken == "DANA" || startsHeader || hasWalletPrefix || hasWalletSuffix

                if explicitDanaBrand && !isStrictNounPhrase && !isSoftNounPhrase {
                    occupiedRanges.append(m.range)
                    let flags = prepositionFlags(at: m.range.location)
                    hits.append(Hit(
                        name: "DANA",
                        family: "dana",
                        location: m.range.location,
                        isTargetPreposition: flags.to,
                        isSenderPreposition: flags.from
                    ))
                }
            }
        }

        // Deduplicate by brand family keeping earliest occurrence
        let sorted = hits.sorted { $0.location < $1.location }
        var uniqueHits: [Hit] = []
        for h in sorted {
            if !uniqueHits.contains(where: { $0.family == h.family }) {
                uniqueHits.append(h)
            }
        }

        guard !uniqueHits.isEmpty else { return ("Akun", nil) }
        if uniqueHits.count == 1 {
            return (uniqueHits[0].name, nil)
        }

        // Primary institution:
        // 1) Prefer the FIRST brand NOT preceded by "ke " / "dari " (typically the notification header e.g. "DANA: ..." or "ShopeePay: ...")
        if let headerBrand = uniqueHits.first(where: { !$0.isTargetPreposition && !$0.isSenderPreposition }) {
            let secondary = uniqueHits.first(where: { $0.family != headerBrand.family })
            return (headerBrand.name, secondary?.name)
        }
        // 2) If all detected brands have prepositions (e.g. "Dana masuk Rp50.000 dari BCA ke ShopeePay" or "Transfer Rp50.000 dari DANA ke ShopeePay"):
        let senderHit = uniqueHits.first(where: { $0.isSenderPreposition })
        let targetHit = uniqueHits.first(where: { $0.isTargetPreposition })
        if let sender = senderHit, let target = targetHit, sender.family != target.family {
            let incomingPhrase = lower.contains("dana masuk") || lower.contains("uang masuk") || lower.contains("saldo masuk") || lower.contains("diterima") || lower.contains("terima ")
            return incomingPhrase ? (target.name, sender.name) : (sender.name, target.name)
        }
        return (uniqueHits[0].name, uniqueHits[1].name)
    }

    // MARK: - 3. Context-Aware Income vs Expense Classifier
    private static func classifyDirection(normalized: String, lower: String, institution: String, counterparty: String?) -> (TransactionType, Double, String) {
        let sanitized = lower
            .replacingOccurrences(of: "kartu kredit", with: "card_cc")
            .replacingOccurrences(of: "credit card", with: "card_cc")
            .replacingOccurrences(of: "limit kredit", with: "limit_cc")
            .replacingOccurrences(of: "tagihan kredit", with: "bill_cc")
            .replacingOccurrences(of: "kreditur", with: "lender_cc")

        if normalized.range(of: #"\+\s*(?:Rp\.?|IDR)"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return (.income, 0.99, "Tanda +Rp")
        }
        if normalized.range(of: #"(?:^|\s)\-\s*(?:Rp\.?|IDR)"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return (.expense, 0.99, "Tanda -Rp")
        }

        // Explicit incoming top-up / transfer received signals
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
            ("berhasil masuk", "Dana Masuk"),
            ("diterima dari", "Diterima dari Pengirim"),
            ("terima transfer", "Transfer Diterima"),
            ("terima saldo", "Saldo Diterima"),
            ("terima dari", "Diterima dari Pengirim"),
            ("terima uang", "Terima Uang"),
            ("terima dana", "Terima Dana"),
            ("penerimaan dana", "Penerimaan Dana"),
            ("penerimaan transfer", "Penerimaan Transfer"),
            ("saldo bertambah", "Saldo Bertambah"),
            ("bertambah sebesar", "Saldo Bertambah"),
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

        // Strong outgoing / transfer-out signals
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
            ("berhasil dikirim", "Transfer Keluar"),
            ("transfer berhasil ke", "Transfer Keluar"),
            ("berhasil transfer ke", "Transfer Keluar"),
            ("transfer ke ", "Transfer Keluar"),
            ("kirim ke ", "Transfer Keluar"),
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

        // Smart Top-Up / Isi Saldo Disambiguation
        if sanitized.contains("top up") || sanitized.contains("topup") || sanitized.contains("top-up") || sanitized.contains("isi saldo") {
            let hasTarget = sanitized.contains(" ke ")
            let hasSender = sanitized.contains(" dari ") || sanitized.contains(" via ") || sanitized.contains(" melalui ") || sanitized.contains(" lewat ") || sanitized.contains(" from ")
            if hasSender && !hasTarget {
                return (.income, 0.95, "Isi Saldo / Top Up Masuk")
            }
            // e.g. "DANA: Berhasil top up saldo ShopeePay Rp50.000" -> outgoing to counterparty!
            if hasTarget || (counterparty != nil && !hasSender) {
                return (.expense, 0.94, "Top Up ke Dompet Lain")
            }
            let isEwalletHeader = ["gopay", "ovo", "dana", "shopee", "linkaja", "astrapay"].contains(canonicalFamily(institution))
            if isEwalletHeader {
                return (.income, 0.92, "Isi Saldo E-Wallet")
            }
            return (.expense, 0.90, "Top Up dari Bank")
        }

        // Cross-wallet "Transfer Rp50.000 ke ShopeePay berhasil" (amount sits between "transfer" and "ke")
        if (sanitized.contains("transfer") || sanitized.contains("kirim")) && sanitized.contains(" ke ") {
            return (.expense, 0.96, "Transfer Keluar")
        }

        if sanitized.contains("masuk") && !sanitized.contains("keluar") {
            return (.income, 0.86, "Kata Kunci Masuk")
        }
        return (.expense, 0.84, "Transaksi Debet")
    }

    // MARK: - 4. Last-4 Account Number & Reference ID Extractors
    private static func extractLast4(from text: String) -> String? {
        let pat = #"(?:\*{2,}|x{2,}|rek(?:ening)?\.?\s*(?:no\.?)?\s*|akhiran\s*|kartu\s*)([0-9]{4})\b"#
        guard let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        if let m = regex.firstMatch(in: text, range: range), let r = Range(m.range(at: 1), in: text) {
            return String(text[r])
        }
        return nil
    }

    private static func extractReferenceId(from text: String) -> String? {
        // Must contain at least one digit so plain Indonesian words like "berhasil" are never mistaken for a Ref ID!
        let pat = #"(?:no\.?\s*ref(?:erensi)?|ref(?:erence)?\s*(?:no|id)?|trx\s*id|id\s*transaksi)\s*[:#=\-]?\s*([A-Za-z0-9\-]{5,24})"#
        guard let regex = try? NSRegularExpression(pattern: pat, options: .caseInsensitive) else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        if let m = regex.firstMatch(in: text, range: range), let r = Range(m.range(at: 1), in: text) {
            let cand = String(text[r])
            if cand.rangeOfCharacter(from: .decimalDigits) != nil {
                return cand
            }
        }
        return nil
    }

    // MARK: - 5. Merchant / Counterparty Extractor
    private static func extractMerchant(from text: String, isIncome: Bool) -> String? {
        let patterns = isIncome
            ? [#"(?:dari|pengirim|oleh|from)\s*[:\-]?\s*([A-Za-z0-9\s\.\-\&\*]{2,36}?)(?:\s+(?:sebesar|senilai|berhasil|pada|tgl|rp|idr|ke\s+rek|nominal|saldo)|\.|,|$)"#]
            : [#"(?:merchant|di|ke|kepada|untuk|tujuan|to|at)\s*[:\-]?\s*([A-Za-z0-9\s\.\-\&\*]{2,36}?)(?:\s+(?:berhasil|sebesar|senilai|pada|tgl|rp|idr|dengan|via|nominal|saldo)|\.|,|$)"#]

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
