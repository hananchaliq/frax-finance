import Foundation

// Minimal model shim matching ios/Models/FraxModels.swift so we compile the REAL ios/Services/EmailMutasiParser.swift directly!
enum TransactionType: String, Codable {
    case expense
    case income
    case transfer
}

struct TestAccount {
    let id = UUID()
    var name: String
    var institution: String
    var last4: String
    var balance: Double
}

struct TestLedgerEntry {
    let accountId: UUID
    let title: String
    let amount: Double
    let type: TransactionType
}

// Mirrors FraxStore.findAccountIndex + FraxStore.ingestParsedMutasi dual-wallet logic verbatim to verify every state transition!
final class TestDualWalletEngine {
    var accounts: [TestAccount]
    var transactions: [TestLedgerEntry] = []
    var processedHashes: Set<String> = []
    var recentTransferTwins: [String: [Date]] = [:]

    init(accounts: [TestAccount]) {
        self.accounts = accounts
    }

    private func recordExpectedTwin(for parsed: ParsedMutasi, at now: Date) {
        guard let twinKey = parsed.transferTwinKey else { return }
        let oppositeType: TransactionType = parsed.type == .expense ? .income : .expense
        let key = "expect|\(oppositeType.rawValue)|\(twinKey)"
        var list = (recentTransferTwins[key] ?? []).filter { now.timeIntervalSince($0) < 300 }
        list.append(now)
        recentTransferTwins[key] = list
    }

    private func findAccountIndex(matching institutionName: String, last4: String? = nil, excluding excludedIdx: Int? = nil) -> Int? {
        let targetFamily = EmailMutasiParser.canonicalFamily(institutionName)
        let hasValidTarget = !targetFamily.isEmpty && targetFamily != "akun"

        if let last4 {
            if hasValidTarget,
               let exact = accounts.enumerated().first(where: {
                   $0.offset != excludedIdx && $0.element.last4 == last4
                       && EmailMutasiParser.canonicalFamily($0.element.institution) == targetFamily
               })?.offset {
                return exact
            }
            if !hasValidTarget,
               let idx = accounts.enumerated().first(where: { $0.offset != excludedIdx && $0.element.last4 == last4 })?.offset {
                return idx
            }
        }
        guard hasValidTarget else { return nil }
        for (i, acc) in accounts.enumerated() where i != excludedIdx {
            let instFam = EmailMutasiParser.canonicalFamily(acc.institution)
            if !instFam.isEmpty && instFam == targetFamily { return i }
        }
        if targetFamily != "dana" {
            for (i, acc) in accounts.enumerated() where i != excludedIdx {
                let nameFam = EmailMutasiParser.canonicalFamily(acc.name)
                if !nameFam.isEmpty && nameFam == targetFamily { return i }
            }
        }
        return nil
    }

    @discardableResult
    func ingest(_ rawText: String) -> Bool {
        guard !accounts.isEmpty, let parsed = EmailMutasiParser.parse(rawText) else { return false }
        let now = Date()
        recentTransferTwins = recentTransferTwins.compactMapValues { dates in
            let fresh = dates.filter { now.timeIntervalSince($0) < 300 }
            return fresh.isEmpty ? nil : fresh
        }

        if !parsed.dedupHash.isEmpty && processedHashes.contains(parsed.dedupHash) {
            return false
        }
        if let twinKey = parsed.transferTwinKey {
            let incomingExpectKey = "expect|\(parsed.type.rawValue)|\(twinKey)"
            if var queue = recentTransferTwins[incomingExpectKey], !queue.isEmpty {
                queue.removeFirst()
                if queue.isEmpty { recentTransferTwins.removeValue(forKey: incomingExpectKey) }
                else { recentTransferTwins[incomingExpectKey] = queue }
                processedHashes.insert(parsed.dedupHash)
                return false
            }
        }

        let matchedPrimaryIdx = findAccountIndex(matching: parsed.institution, last4: parsed.accountLast4)
        let matchedCounterpartyIdx: Int? = parsed.counterpartyInstitution.flatMap {
            findAccountIndex(matching: $0, excluding: matchedPrimaryIdx)
        }

        if let idx = matchedPrimaryIdx, let cpIdx = matchedCounterpartyIdx, cpIdx != idx {
            processedHashes.insert(parsed.dedupHash)
            let fromIdx = parsed.type == .expense ? idx : cpIdx
            let toIdx = parsed.type == .expense ? cpIdx : idx
            accounts[fromIdx].balance = max(0, accounts[fromIdx].balance - parsed.amount)
            accounts[toIdx].balance += parsed.amount
            transactions.insert(TestLedgerEntry(accountId: accounts[fromIdx].id, title: "Transfer ke \(accounts[toIdx].institution)", amount: parsed.amount, type: .expense), at: 0)
            transactions.insert(TestLedgerEntry(accountId: accounts[toIdx].id, title: "Masuk dari \(accounts[fromIdx].institution)", amount: parsed.amount, type: .income), at: 0)
            recordExpectedTwin(for: parsed, at: now)
            return true
        }

        if matchedPrimaryIdx == nil, let cpIdx = matchedCounterpartyIdx {
            processedHashes.insert(parsed.dedupHash)
            let inverted: TransactionType = parsed.type == .expense ? .income : .expense
            if inverted == .income { accounts[cpIdx].balance += parsed.amount }
            else { accounts[cpIdx].balance = max(0, accounts[cpIdx].balance - parsed.amount) }
            transactions.insert(TestLedgerEntry(accountId: accounts[cpIdx].id, title: parsed.institution, amount: parsed.amount, type: inverted), at: 0)
            recordExpectedTwin(for: parsed, at: now)
            return true
        }

        guard let idx = matchedPrimaryIdx ?? (accounts.isEmpty ? nil : 0) else { return false }
        processedHashes.insert(parsed.dedupHash)
        if parsed.type == .income { accounts[idx].balance += parsed.amount }
        else { accounts[idx].balance = max(0, accounts[idx].balance - parsed.amount) }
        transactions.insert(TestLedgerEntry(accountId: accounts[idx].id, title: parsed.merchant, amount: parsed.amount, type: parsed.type), at: 0)
        recordExpectedTwin(for: parsed, at: now)
        return true
    }
}

@main
struct FraxAutoCaptureTestRunner {
    static func main() {
        var passed = 0
        var failed = 0

        func expect(_ condition: @autoclosure () -> Bool, _ label: String) {
            if condition() {
                passed += 1
                print("  [PASS] \(label)")
            } else {
                failed += 1
                print("  [FAIL] \(label)")
            }
        }

        print("==========================================================")
        print("FRAX v15.1 AUTOMATED AUTO-CAPTURE & DUAL-WALLET TEST SUITE")
        print("==========================================================")

        // 1. DANA -> ShopeePay outgoing with trailing Sisa saldo
        if let p = EmailMutasiParser.parse("DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN001). Sisa saldo Rp 250.000") {
            expect(p.institution == "DANA" && p.counterpartyInstitution == "Shopee Pay" && p.amount == 50000 && p.type == .expense && p.transferTwinKey == "xfr|dana|shopee|50000",
                   "1. DANA -> ShopeePay outgoing (ignores Sisa saldo, twinKey exact)")
        } else { expect(false, "1. DANA -> ShopeePay failed to parse") }

        // 2. ShopeePay <- DANA incoming with Indonesian word "Dana masuk"
        if let p = EmailMutasiParser.parse("ShopeePay: Dana masuk Rp 50.000 dari DANA berhasil (Ref: SP001).") {
            expect(p.institution == "Shopee Pay" && p.counterpartyInstitution == "DANA" && p.amount == 50000 && p.type == .income && p.transferTwinKey == "xfr|dana|shopee|50000",
                   "2. ShopeePay <- DANA incoming ('Dana masuk' NOT misclassified as DANA, twinKey matches #1)")
        } else { expect(false, "2. ShopeePay <- DANA failed to parse") }

        // 3. ShopeePay standalone "Dana masuk" (including ALL-CAPS!)
        if let p = EmailMutasiParser.parse("SHOPEEPAY: DANA MASUK RP 75.000 BERHASIL DITERIMA.") {
            expect(p.institution == "Shopee Pay" && p.counterpartyInstitution == nil && p.amount == 75000 && p.type == .income,
                   "3. ALL-CAPS 'SHOPEEPAY: DANA MASUK' (counterparty nil, NOT DANA)")
        } else { expect(false, "3. ALL-CAPS ShopeePay failed to parse") }

        // 4. Leading "Dana masuk" noun phrase: BCA -> ShopeePay
        if let p = EmailMutasiParser.parse("Dana masuk Rp 120.000 dari BCA ke ShopeePay berhasil") {
            expect(p.institution == "Shopee Pay" && p.counterpartyInstitution == "BCA" && p.amount == 120000 && p.type == .income && p.transferTwinKey == "xfr|bca|shopee|120000",
                   "4. Leading noun 'Dana masuk Rp120.000 dari BCA ke ShopeePay' resolves ShopeePay <- BCA")
        } else { expect(false, "4. Leading Dana masuk failed to parse") }

        // 5. DANA top up saldo ShopeePay (no 'ke' keyword!)
        if let p = EmailMutasiParser.parse("DANA: Berhasil top up saldo ShopeePay Rp 50.000") {
            expect(p.institution == "DANA" && p.counterpartyInstitution == "Shopee Pay" && p.amount == 50000 && p.type == .expense && p.transferTwinKey == "xfr|dana|shopee|50000",
                   "5. DANA 'Berhasil top up saldo ShopeePay' classified as .expense (NOT .income)")
        } else { expect(false, "5. DANA top up ShopeePay failed to parse") }

        // 6. ShopeePay lowercase 'dari dana' & 'Terima transfer' & 'via DANA'
        if let p1 = EmailMutasiParser.parse("ShopeePay: Isi saldo Rp50.000 dari dana berhasil masuk"),
           let p2 = EmailMutasiParser.parse("ShopeePay: Terima transfer Rp 50.000 dari DANA"),
           let p3 = EmailMutasiParser.parse("Top up ShopeePay Rp 50.000 via DANA berhasil") {
            expect(p1.institution == "Shopee Pay" && p1.counterpartyInstitution == "DANA" && p1.type == .income
                   && p2.institution == "Shopee Pay" && p2.counterpartyInstitution == "DANA" && p2.type == .income
                   && p3.institution == "Shopee Pay" && p3.counterpartyInstitution == "DANA" && p3.type == .income,
                   "6. ShopeePay variants ('dari dana', 'Terima transfer', 'via DANA') all resolve ShopeePay <- DANA .income")
        } else { expect(false, "6. ShopeePay variants failed to parse") }

        // 7. Multiline OCR receipt: Rp 50.000 followed by date on next line ("17 Des 2026")
        if let p = EmailMutasiParser.parse("DANA\nTransfer Berhasil\nRp 50.000\n17 Des 2026 14:30\nKe ShopeePay") {
            expect(p.institution == "DANA" && p.counterpartyInstitution == "Shopee Pay" && p.amount == 50000 && p.type == .expense,
                   "7. Multiline OCR ('Rp 50.000\\n17 Des 2026') parses exact Rp50.000 (NEVER Rp5.000.017!)")
        } else { expect(false, "7. Multiline OCR failed to parse") }

        // 8. Overlapping sub-brand protection: "blu by BCA" QRIS NEVER creates phantom blu -> BCA transfer!
        if let p = EmailMutasiParser.parse("blu by BCA: Pembayaran QRIS di Fore Coffee Rp 25.000 berhasil") {
            expect(p.institution == "blu by BCA" && p.counterpartyInstitution == nil && p.amount == 25000 && p.type == .expense,
                   "8. 'blu by BCA' QRIS has counterparty == nil (no phantom BCA transfer!)")
        } else { expect(false, "8. blu by BCA failed to parse") }

        // 9. Marketplace purchase at Shopee with DANA NEVER creates phantom transfer to ShopeePay!
        if let p = EmailMutasiParser.parse("DANA: Pembayaran di Shopee sebesar Rp 100.000 berhasil") {
            expect(p.institution == "DANA" && p.counterpartyInstitution == nil && p.amount == 100000 && p.type == .expense,
                   "9. 'DANA: Pembayaran di Shopee' stays DANA expense (counterparty nil, NOT ShopeePay transfer!)")
        } else { expect(false, "9. DANA Shopee marketplace failed to parse") }

        // 10. ALL-CAPS noun "MANDIRI: TRANSFER DANA KE BCA" & "ke dana darurat" NEVER trigger DANA e-wallet!
        if let p1 = EmailMutasiParser.parse("MANDIRI: TRANSFER DANA RP 500.000 KE BCA BERHASIL"),
           let p2 = EmailMutasiParser.parse("Mandiri: Setor ke dana darurat Rp 500.000 berhasil") {
            expect(p1.institution == "Mandiri" && p1.counterpartyInstitution == "BCA" && p1.amount == 500000
                   && p2.institution == "Mandiri" && p2.counterpartyInstitution == nil && p2.amount == 500000,
                   "10. ALL-CAPS 'TRANSFER DANA' & 'ke dana darurat' never falsely match DANA e-wallet")
        } else { expect(false, "10. ALL-CAPS/dana darurat failed to parse") }

        // 11. BCA incoming CR with decimals & trailing Saldo akhir
        if let p = EmailMutasiParser.parse("BCA: Transfer masuk Rp 1.250.000,00 dari PT Nusantara ke rek ****4821 berhasil (CR). Saldo akhir Rp 12.500.000,00") {
            expect(p.institution == "BCA" && p.amount == 1250000 && p.type == .income && p.accountLast4 == "4821",
                   "11. BCA CR income Rp1.250.000,00 last4=4821 (ignores Saldo akhir)")
        } else { expect(false, "11. BCA CR failed to parse") }

        // 12. Mandiri Livin' QRIS & BCA Kartu Kredit & Bank NTT & DANA->GoPay ignoring Biaya admin
        if let m = EmailMutasiParser.parse("Livin' by Mandiri: Pembayaran QRIS di Kopi Kenangan sebesar Rp 45.000,00 berhasil (DB)."),
           let cc = EmailMutasiParser.parse("BCA Kartu Kredit ****8842: Pembayaran berhasil di Tokopedia IDR 850,000.00."),
           let ntt = EmailMutasiParser.parse("Bank NTT be-mobile: Transaksi debet Rp 200.000 berhasil. Sisa saldo Rp 4.800.000"),
           let fee = EmailMutasiParser.parse("DANA: Transfer Rp 100.000 ke GoPay berhasil. Biaya admin Rp 999. Sisa saldo Rp 400.000") {
            expect(m.institution == "Mandiri" && m.amount == 45000 && m.type == .expense
                   && cc.institution == "BCA" && cc.amount == 850000 && cc.type == .expense && cc.accountLast4 == "8842"
                   && ntt.institution == "Bank NTT" && ntt.amount == 200000 && ntt.type == .expense
                   && fee.institution == "DANA" && fee.counterpartyInstitution == "GoPay" && fee.amount == 100000,
                   "12. Mandiri QRIS, BCA Kartu Kredit, Bank NTT & Biaya admin exclusion all accurate")
        } else { expect(false, "12. Multi-bank batch failed to parse") }

        // 13-19. Stateful Dual-Wallet Engine Tests (Including Bank Danamon, "Dana Darurat" wallet, & rapid back-to-back!)
        let engine = TestDualWalletEngine(accounts: [
            TestAccount(name: "Dana Darurat", institution: "Bank Danamon", last4: "9001", balance: 3_000_000),
            TestAccount(name: "BCA Tahapan", institution: "BCA", last4: "4821", balance: 2_000_000),
            TestAccount(name: "DANA Utama", institution: "DANA", last4: "1102", balance: 500_000),
            TestAccount(name: "ShopeePay", institution: "Shopee Pay", last4: "3390", balance: 100_000)
        ])

        let t1 = engine.ingest("DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN001). Sisa saldo Rp 450.000")
        expect(t1 && engine.accounts[0].balance == 3_000_000 && engine.accounts[2].balance == 450_000 && engine.accounts[3].balance == 150_000,
               "13. Transfer #1 (DANA -> ShopeePay Rp50k): Bank Danamon/'Dana Darurat' untouched, DANA 450k, ShopeePay 150k")

        let t1Twin = engine.ingest("ShopeePay: Dana masuk Rp 50.000 dari DANA berhasil (Ref: SP001).")
        expect(!t1Twin && engine.accounts[2].balance == 450_000 && engine.accounts[3].balance == 150_000,
               "14. Matching Twin Notif (ShopeePay <- DANA Ref SP001): Deduplicated 0x double-count!")

        // Rapid out-of-order back-to-back: 2 DANA alerts arrive BEFORE both ShopeePay alerts!
        let r1 = engine.ingest("DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN002).")
        let r2 = engine.ingest("DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN003).")
        let s1 = engine.ingest("ShopeePay: Dana masuk Rp 50.000 dari DANA berhasil (Ref: SP002).")
        let s2 = engine.ingest("ShopeePay: Dana masuk Rp 50.000 dari DANA berhasil (Ref: SP003).")
        expect(r1 && r2 && !s1 && !s2 && engine.accounts[2].balance == 350_000 && engine.accounts[3].balance == 250_000,
               "15. 2 Rapid DANA alerts followed by 2 ShopeePay twins (FIFO queue): DANA 350k, ShopeePay 250k, 0x double-count!")

        // Reverse arrival order: ShopeePay arrives first, DANA second
        let rev1 = engine.ingest("ShopeePay: Isi saldo Rp 30.000 dari DANA berhasil (Ref: SP004).")
        let rev2 = engine.ingest("DANA: Transfer Rp 30.000 ke ShopeePay berhasil (Ref: DN004).")
        expect(rev1 && !rev2 && engine.accounts[2].balance == 320_000 && engine.accounts[3].balance == 280_000,
               "16. Reverse Arrival (ShopeePay first, DANA second Rp30k): DANA 320k, ShopeePay 280k")

        // Unowned Sender + Twin Dedup (Case B followed by Case C must NOT double-credit ShopeePay!)
        let u1 = engine.ingest("BRI: Transfer Rp 80.000 ke ShopeePay berhasil (Ref: BR991).")
        let u2 = engine.ingest("ShopeePay: Dana masuk Rp 80.000 dari BRI berhasil (Ref: SP991).")
        expect(u1 && !u2 && engine.accounts[1].balance == 2_000_000 && engine.accounts[3].balance == 360_000,
               "17. Unowned Sender (BRI -> ShopeePay + twin): Credits ShopeePay ONCE (280k->360k), BCA untouched!")

        // 18-20. Security & Silent/DND Source Regression Audits on REAL iOS Files
        let cwd = FileManager.default.currentDirectoryPath
        let protectedFiles = [
            "ios/ViewModels/FraxStore.swift",
            "ios/Services/KeychainService.swift",
            "ios/Services/AuthSyncService.swift"
        ]
        var protectionClean = true
        for rel in protectedFiles {
            let fullPath = cwd + "/" + rel
            guard let content = try? String(contentsOfFile: fullPath, encoding: .utf8) else {
                print("  [FAIL] Could not read \(fullPath)"); protectionClean = false; continue
            }
            let hasStrictLockout = content.contains(".completeFileProtection]") || content.contains(".completeFileProtection,") || content.contains(".completeFileProtection)")
            let hasFirstUnlock = content.contains(".completeFileProtectionUntilFirstUserAuthentication")
            if hasStrictLockout || !hasFirstUnlock { protectionClean = false }
        }
        expect(protectionClean, "18. Silent/DND/Locked-Screen Vault Protection (.completeFileProtectionUntilFirstUserAuthentication on all 3 stores)")

        let intentContent = (try? String(contentsOfFile: cwd + "/ios/Intents/RecordTransactionIntent.swift", encoding: .utf8)) ?? ""
        expect(intentContent.contains("openAppWhenRun: Bool = false") && intentContent.contains("immediateSave: true") && intentContent.contains("RecordFraxReceiptIntent"),
               "19. Headless AppIntents (openAppWhenRun = false, immediateSave = true, RecordFraxReceiptIntent OCR)")

        let contentViewText = (try? String(contentsOfFile: cwd + "/ios/Views/ContentView.swift", encoding: .utf8)) ?? ""
        expect(contentViewText.contains("isUnlockedActiveSession") && !contentViewText.contains("if let pending = store.pendingClipboardMutasi, store.lastCapturedToast == nil, !showLaunchSplash"),
               "20. Lock-Screen Security Guard (Clipboard banner & Toast blocked behind Face ID/PIN lock)")

        print("==========================================================")
        print("TOTAL: \(passed) PASSED / \(failed) FAILED")
        print("==========================================================")
        if failed > 0 {
            exit(1)
        }
    }
}
