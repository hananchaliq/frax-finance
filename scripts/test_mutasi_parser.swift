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
    var recentTransferTwins: [String: Date] = [:]

    init(accounts: [TestAccount]) {
        self.accounts = accounts
    }

    private func findAccountIndex(matching institutionName: String, last4: String? = nil, excluding excludedIdx: Int? = nil) -> Int? {
        if let last4 {
            if let idx = accounts.enumerated().first(where: { $0.offset != excludedIdx && $0.element.last4 == last4 })?.offset {
                return idx
            }
        }
        let targetFamily = EmailMutasiParser.canonicalFamily(institutionName)
        guard !targetFamily.isEmpty, targetFamily != "akun" else { return nil }
        for (i, acc) in accounts.enumerated() where i != excludedIdx {
            let instFam = EmailMutasiParser.canonicalFamily(acc.institution)
            let nameFam = EmailMutasiParser.canonicalFamily(acc.name)
            if (!instFam.isEmpty && (instFam == targetFamily || instFam.contains(targetFamily) || targetFamily.contains(instFam)))
                || (!nameFam.isEmpty && (nameFam == targetFamily || nameFam.contains(targetFamily) || targetFamily.contains(nameFam))) {
                return i
            }
        }
        return nil
    }

    @discardableResult
    func ingest(_ rawText: String) -> Bool {
        guard let parsed = EmailMutasiParser.parse(rawText) else { return false }
        let now = Date()
        recentTransferTwins = recentTransferTwins.filter { now.timeIntervalSince($0.value) < 300 }

        if !parsed.dedupHash.isEmpty && processedHashes.contains(parsed.dedupHash) {
            return false
        }
        if let twinKey = parsed.transferTwinKey {
            let incomingExpectKey = "expect|\(parsed.type.rawValue)|\(twinKey)"
            if recentTransferTwins[incomingExpectKey] != nil {
                recentTransferTwins.removeValue(forKey: incomingExpectKey)
                processedHashes.insert(parsed.dedupHash)
                return false
            }
        }

        let matchedPrimaryIdx = findAccountIndex(matching: parsed.institution, last4: parsed.accountLast4)
        let matchedCounterpartyIdx: Int? = parsed.counterpartyInstitution.flatMap {
            findAccountIndex(matching: $0, excluding: matchedPrimaryIdx)
        }

        processedHashes.insert(parsed.dedupHash)

        if let idx = matchedPrimaryIdx, let cpIdx = matchedCounterpartyIdx, cpIdx != idx {
            let fromIdx = parsed.type == .expense ? idx : cpIdx
            let toIdx = parsed.type == .expense ? cpIdx : idx
            accounts[fromIdx].balance = max(0, accounts[fromIdx].balance - parsed.amount)
            accounts[toIdx].balance += parsed.amount
            transactions.insert(TestLedgerEntry(accountId: accounts[fromIdx].id, title: "Transfer ke \(accounts[toIdx].institution)", amount: parsed.amount, type: .expense), at: 0)
            transactions.insert(TestLedgerEntry(accountId: accounts[toIdx].id, title: "Masuk dari \(accounts[fromIdx].institution)", amount: parsed.amount, type: .income), at: 0)
            if let twinKey = parsed.transferTwinKey {
                let oppositeType: TransactionType = parsed.type == .expense ? .income : .expense
                recentTransferTwins["expect|\(oppositeType.rawValue)|\(twinKey)"] = now
            }
            return true
        }

        if matchedPrimaryIdx == nil, let cpIdx = matchedCounterpartyIdx {
            let inverted: TransactionType = parsed.type == .expense ? .income : .expense
            if inverted == .income { accounts[cpIdx].balance += parsed.amount }
            else { accounts[cpIdx].balance = max(0, accounts[cpIdx].balance - parsed.amount) }
            transactions.insert(TestLedgerEntry(accountId: accounts[cpIdx].id, title: parsed.institution, amount: parsed.amount, type: inverted), at: 0)
            return true
        }

        guard let idx = matchedPrimaryIdx ?? (accounts.isEmpty ? nil : 0) else { return false }
        if parsed.type == .income { accounts[idx].balance += parsed.amount }
        else { accounts[idx].balance = max(0, accounts[idx].balance - parsed.amount) }
        transactions.insert(TestLedgerEntry(accountId: accounts[idx].id, title: parsed.merchant, amount: parsed.amount, type: parsed.type), at: 0)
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

// 3. ShopeePay standalone "Dana masuk" (no DANA e-wallet involved!)
if let p = EmailMutasiParser.parse("ShopeePay: Dana masuk Rp 75.000 berhasil diterima.") {
    expect(p.institution == "Shopee Pay" && p.counterpartyInstitution == nil && p.amount == 75000 && p.type == .income,
           "3. ShopeePay standalone 'Dana masuk' (counterparty nil, NOT DANA)")
} else { expect(false, "3. ShopeePay standalone failed to parse") }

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

// 6. ShopeePay lowercase 'dari dana' incoming
if let p = EmailMutasiParser.parse("ShopeePay: Isi saldo Rp50.000 dari dana berhasil masuk") {
    expect(p.institution == "Shopee Pay" && p.counterpartyInstitution == "DANA" && p.amount == 50000 && p.type == .income && p.transferTwinKey == "xfr|dana|shopee|50000",
           "6. ShopeePay lowercase 'dari dana berhasil masuk' resolves ShopeePay <- DANA")
} else { expect(false, "6. ShopeePay lowercase dari dana failed to parse") }

// 7. BCA incoming CR with decimals & trailing Saldo akhir
if let p = EmailMutasiParser.parse("BCA: Transfer masuk Rp 1.250.000,00 dari PT Nusantara ke rek ****4821 berhasil (CR). Saldo akhir Rp 12.500.000,00") {
    expect(p.institution == "BCA" && p.amount == 1250000 && p.type == .income && p.accountLast4 == "4821",
           "7. BCA CR income Rp1.250.000,00 last4=4821 (ignores Saldo akhir)")
} else { expect(false, "7. BCA CR failed to parse") }

// 8. Mandiri Livin' QRIS payment
if let p = EmailMutasiParser.parse("Livin' by Mandiri: Pembayaran QRIS di Kopi Kenangan sebesar Rp 45.000,00 berhasil (DB).") {
    expect(p.institution == "Mandiri" && p.amount == 45000 && p.type == .expense,
           "8. Mandiri Livin' QRIS expense Rp45.000")
} else { expect(false, "8. Mandiri QRIS failed to parse") }

// 9. BCA Kartu Kredit anti-false-income
if let p = EmailMutasiParser.parse("BCA Kartu Kredit ****8842: Pembayaran berhasil di Tokopedia IDR 850,000.00.") {
    expect(p.institution == "BCA" && p.amount == 850000 && p.type == .expense && p.accountLast4 == "8842",
           "9. BCA Kartu Kredit expense Rp850.000 (never misread 'Kredit' as income)")
} else { expect(false, "9. BCA Kartu Kredit failed to parse") }

// 10. Bank NTT be-mobile debit
if let p = EmailMutasiParser.parse("Bank NTT be-mobile: Transaksi debet Rp 200.000 berhasil. Sisa saldo Rp 4.800.000") {
    expect(p.institution == "Bank NTT" && p.amount == 200000 && p.type == .expense,
           "10. Bank NTT be-mobile debit Rp200.000 (ignores Sisa saldo)")
} else { expect(false, "10. Bank NTT failed to parse") }

// 11. DANA -> GoPay ignoring BOTH Biaya admin & Sisa saldo
if let p = EmailMutasiParser.parse("DANA: Transfer Rp 100.000 ke GoPay berhasil. Biaya admin Rp 999. Sisa saldo Rp 400.000") {
    expect(p.institution == "DANA" && p.counterpartyInstitution == "GoPay" && p.amount == 100000 && p.type == .expense,
           "11. DANA -> GoPay Rp100.000 (ignores Biaya admin Rp999 & Sisa saldo)")
} else { expect(false, "11. DANA -> GoPay failed to parse") }

// 12. GoPay cashback income
if let p = EmailMutasiParser.parse("GoPay: Kamu menerima Rp 25.000 cashback dari promo") {
    expect(p.institution == "GoPay" && p.amount == 25000 && p.type == .income,
           "12. GoPay cashback income Rp25.000")
} else { expect(false, "12. GoPay cashback failed to parse") }

// 13-17. Stateful Dual-Wallet Transfer Engine Tests (Exact User Scenario: DANA -> ShopeePay 2x!)
let engine = TestDualWalletEngine(accounts: [
    TestAccount(name: "BCA Tahapan", institution: "BCA", last4: "4821", balance: 2_000_000),
    TestAccount(name: "DANA Utama", institution: "DANA", last4: "1102", balance: 500_000),
    TestAccount(name: "ShopeePay", institution: "Shopee Pay", last4: "3390", balance: 100_000)
])

let t1 = engine.ingest("DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN001). Sisa saldo Rp 450.000")
expect(t1 && engine.accounts[1].balance == 450_000 && engine.accounts[2].balance == 150_000 && engine.accounts[0].balance == 2_000_000 && engine.transactions.count == 2,
       "13. Transfer #1 (DANA -> ShopeePay Rp50k): DANA 500k->450k, ShopeePay 100k->150k, BCA untouched")

let t1Twin = engine.ingest("ShopeePay: Dana masuk Rp 50.000 dari DANA berhasil (Ref: SP001).")
expect(!t1Twin && engine.accounts[1].balance == 450_000 && engine.accounts[2].balance == 150_000 && engine.transactions.count == 2,
       "14. Matching Twin Notif (ShopeePay <- DANA Ref SP001): Deduplicated 0x double-count!")

let t2 = engine.ingest("DANA: Transfer Rp 50.000 ke ShopeePay berhasil (Ref: DN002). Sisa saldo Rp 400.000")
expect(t2 && engine.accounts[1].balance == 400_000 && engine.accounts[2].balance == 200_000 && engine.transactions.count == 4,
       "15. 2nd Back-to-Back Transfer (User 'cba 2x' Rp50k Ref DN002): DANA 450k->400k, ShopeePay 150k->200k")

let t2Twin = engine.ingest("ShopeePay: Dana masuk Rp 50.000 dari DANA berhasil (Ref: SP002).")
expect(!t2Twin && engine.accounts[1].balance == 400_000 && engine.accounts[2].balance == 200_000,
       "16. 2nd Matching Twin Notif (Ref SP002): Deduplicated cleanly!")

let t3First = engine.ingest("ShopeePay: Isi saldo Rp 30.000 dari DANA berhasil (Ref: SP003).")
let t3Second = engine.ingest("DANA: Transfer Rp 30.000 ke ShopeePay berhasil (Ref: DN003).")
expect(t3First && !t3Second && engine.accounts[1].balance == 370_000 && engine.accounts[2].balance == 230_000,
       "17. Reverse Arrival Order (ShopeePay first, DANA second Rp30k): DANA 370k, ShopeePay 230k, 0x double-count")

let tUnowned = engine.ingest("BRI: Transfer Rp 80.000 ke ShopeePay berhasil (Ref: BR991).")
expect(tUnowned && engine.accounts[0].balance == 2_000_000 && engine.accounts[2].balance == 310_000,
       "18. Unowned Sender (BRI -> ShopeePay Rp80k): Credits ShopeePay 230k->310k, BCA untouched!")

// 19. Silent Mode / DND / Locked-Screen File Protection Audit on REAL iOS Source Files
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
        print("  [FAIL] Could not read \(fullPath)")
        protectionClean = false
        continue
    }
    let hasStrictLockout = content.contains(".completeFileProtection]") || content.contains(".completeFileProtection,") || content.contains(".completeFileProtection)")
    let hasFirstUnlock = content.contains(".completeFileProtectionUntilFirstUserAuthentication")
    if hasStrictLockout || !hasFirstUnlock {
        print("  [FAIL] File protection check failed on \(rel): strict=\(hasStrictLockout), firstUnlock=\(hasFirstUnlock)")
        protectionClean = false
    }
}
expect(protectionClean, "19. Silent/DND/Locked-Screen Vault Protection (.completeFileProtectionUntilFirstUserAuthentication on all 3 stores)")

let intentContent = (try? String(contentsOfFile: cwd + "/ios/Intents/RecordTransactionIntent.swift", encoding: .utf8)) ?? ""
expect(intentContent.contains("openAppWhenRun: Bool = false") && intentContent.contains("immediateSave: true") && intentContent.contains("RecordFraxReceiptIntent"),
       "20. Headless AppIntents (openAppWhenRun = false, immediateSave = true, RecordFraxReceiptIntent OCR)")

        print("==========================================================")
        print("TOTAL: \(passed) PASSED / \(failed) FAILED")
        print("==========================================================")
        if failed > 0 {
            exit(1)
        }
    }
}
