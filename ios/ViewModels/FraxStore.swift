import Foundation
import SwiftUI

private struct FraxPersistedVault: Codable {
    var accounts: [WalletAccount]
    var transactions: [FinanceTransaction]
    var subscriptions: [SubscriptionItem]
    var faceIDEnabled: Bool
    var autoDetectEnabled: Bool
    var hideBalances: Bool
}

@MainActor
final class FraxStore: ObservableObject {
    static let shared = FraxStore()

    @Published var currentUser: FraxUserSession?
    @Published var isBiometricUnlocked: Bool = false

    @Published var accounts: [WalletAccount] = []
    @Published var transactions: [FinanceTransaction] = []
    @Published var subscriptions: [SubscriptionItem] = []
    @Published var faceIDEnabled: Bool = false
    @Published var autoDetectEnabled: Bool = true
    @Published var hideBalances: Bool = false
    @Published var lastSyncBanner: String?

    private var vaultURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let suffix = currentUser?.email.replacingOccurrences(of: "@", with: "_") ?? "guest"
        return dir.appendingPathComponent("frax_vault_\(suffix).json")
    }

    init() {
        if ProcessInfo.processInfo.arguments.contains("-UITestShowcase") {
            loadShowcaseForCI()
            return
        }
        currentUser = AuthSyncService.shared.currentSession()
        loadVault()
        if !faceIDEnabled { isBiometricUnlocked = true }
    }

    private func loadShowcaseForCI() {
        currentUser = FraxUserSession(email: "preview@frax.app", displayName: "Frax Member", passwordHash: "ci", vaultId: "ci")
        isBiometricUnlocked = true
        let p1 = ALL_ACCOUNT_PRESETS[1] // BCA Prioritas
        let p2 = ALL_ACCOUNT_PRESETS[3] // Mandiri Livin' Gold
        let p3 = ALL_ACCOUNT_PRESETS[18] // gopay Plus
        let p4 = ALL_ACCOUNT_PRESETS[21] // Shopee Pay
        let a1 = WalletAccount(id: UUID(), name: "Prioritas", institution: p1.name, type: p1.type, finish: .brand, last4: "4821", balance: 18_500_000, startHex: p1.startHex, endHex: p1.endHex, networkBadge: p1.networkBadge, pattern: p1.pattern, hasEmvChip: p1.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a2 = WalletAccount(id: UUID(), name: "Tabungan Emas", institution: p2.name, type: p2.type, finish: .brand, last4: "9012", balance: 7_250_000, startHex: p2.startHex, endHex: p2.endHex, networkBadge: p2.networkBadge, pattern: p2.pattern, hasEmvChip: p2.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a3 = WalletAccount(id: UUID(), name: "Dompet Harian", institution: p3.name, type: p3.type, finish: .brand, last4: "7734", balance: 1_840_000, startHex: p3.startHex, endHex: p3.endHex, networkBadge: p3.networkBadge, pattern: p3.pattern, hasEmvChip: p3.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a4 = WalletAccount(id: UUID(), name: "ShopeePay", institution: p4.name, type: p4.type, finish: .brand, last4: "3319", balance: 960_000, startHex: p4.startHex, endHex: p4.endHex, networkBadge: p4.networkBadge, pattern: p4.pattern, hasEmvChip: p4.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        accounts = [a1, a2, a3, a4]
        transactions = [
            FinanceTransaction(id: UUID(), accountId: a3.id, title: "Kopi Kenangan", merchant: "Kopi Kenangan", amount: 38_000, type: .expense, category: "Makan & Minum", timestamp: Date(), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Transfer Masuk", merchant: "Klien", amount: 5_000_000, type: .income, category: "Gaji Pokok", timestamp: Date().addingTimeInterval(-3600), source: .apiSync, rawNotification: nil)
        ]
        subscriptions = [
            SubscriptionItem(id: UUID(), name: "ChatGPT Plus", provider: "OpenAI", category: .ai, amount: 325_000, billingDay: 14, accountId: a1.id, isAutoRenew: true, sfSymbol: "sparkles", accentHex: "121316"),
            SubscriptionItem(id: UUID(), name: "Netflix", provider: "Netflix", category: .streaming, amount: 186_000, billingDay: 18, accountId: a1.id, isAutoRenew: true, sfSymbol: "tv.fill", accentHex: "991B1B"),
            SubscriptionItem(id: UUID(), name: "Listrik PLN", provider: "PLN", category: .utilities, amount: 350_000, billingDay: 20, accountId: a2.id, isAutoRenew: false, sfSymbol: "bolt.fill", accentHex: "C9A24D"),
            SubscriptionItem(id: UUID(), name: "Spotify", provider: "Spotify", category: .streaming, amount: 54_990, billingDay: 25, accountId: a3.id, isAutoRenew: true, sfSymbol: "music.note", accentHex: "15803D")
        ]
    }

    func register(email: String, name: String, password: String) {
        currentUser = AuthSyncService.shared.register(email: email, displayName: name, password: password)
        loadVault()
        isBiometricUnlocked = true
        saveVault()
    }

    func login(email: String, password: String) -> Bool {
        if let session = AuthSyncService.shared.login(email: email, password: password) {
            currentUser = session
            loadVault()
            isBiometricUnlocked = true
            return true
        }
        return false
    }

    func logout() { AuthSyncService.shared.logout(); currentUser = nil }

    func exportVaultToken(passphrase: String) -> String? {
        guard let data = encodeVault() else { return nil }
        return AuthSyncService.shared.exportEncryptedVault(data, passphrase: passphrase)
    }

    func restoreVaultToken(_ token: String, passphrase: String) -> Bool {
        guard let data = AuthSyncService.shared.importEncryptedVault(token, passphrase: passphrase),
              let decoded = try? JSONDecoder().decode(FraxPersistedVault.self, from: data) else { return false }
        accounts = decoded.accounts
        transactions = decoded.transactions
        subscriptions = decoded.subscriptions
        faceIDEnabled = decoded.faceIDEnabled
        autoDetectEnabled = decoded.autoDetectEnabled
        hideBalances = decoded.hideBalances
        saveVault()
        return true
    }

    var totalBalance: Double { accounts.reduce(0) { $0 + $1.balance } }
    var totalIncome: Double { transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount } }
    var totalExpense: Double { transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount } }
    var monthlySubscriptionTotal: Double { subscriptions.reduce(0) { $0 + $1.amount } }

    var dailySafeToSpend: Double {
        let remaining = max(0, totalBalance - monthlySubscriptionTotal)
        let daysLeft = max(1, 31 - Calendar.current.component(.day, from: Date()) + 1)
        return remaining / Double(daysLeft)
    }

    func toggleHideBalances() { withAnimation(.easeInOut(duration: 0.2)) { hideBalances.toggle() }; saveVault() }

    func addAccount(name: String, preset: BankBrandPreset, finish: CardFinish, last4: String, balance: Double) {
        let acc = WalletAccount(
            id: UUID(), name: name, institution: preset.name, type: preset.type, finish: finish,
            last4: last4, balance: balance, startHex: preset.startHex, endHex: preset.endHex,
            networkBadge: preset.networkBadge, pattern: preset.pattern, hasEmvChip: preset.hasEmvChip,
            customImageData: nil, isConnected: true, lastSyncedAt: Date()
        )
        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) { accounts.append(acc) }
        saveVault()
    }

    func updateCardStyle(accountId: UUID, finish: CardFinish?, startHex: String?, endHex: String?, imageData: Data?) {
        guard let idx = accounts.firstIndex(where: { $0.id == accountId }) else { return }
        if let finish { accounts[idx].finish = finish }
        if let startHex, let endHex { accounts[idx].startHex = startHex; accounts[idx].endHex = endHex }
        accounts[idx].customImageData = imageData
        saveVault()
    }

    func addTransaction(accountId: UUID, merchant: String, amount: Double, type: TransactionType, category: String, source: TransactionSource, note: String? = nil) {
        guard let idx = accounts.firstIndex(where: { $0.id == accountId }) else { return }
        let tx = FinanceTransaction(id: UUID(), accountId: accountId, title: merchant, merchant: merchant, amount: amount, type: type, category: category, timestamp: Date(), source: source, rawNotification: note)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
            transactions.insert(tx, at: 0)
            let delta = type == .income ? amount : -amount
            accounts[idx].balance = max(0, accounts[idx].balance + delta)
            accounts[idx].lastSyncedAt = Date()
        }
        saveVault()
    }

    func updateTransaction(id: UUID, newTitle: String, newCategory: String, newAmount: Double) {
        guard let txIdx = transactions.firstIndex(where: { $0.id == id }) else { return }
        let old = transactions[txIdx]
        if let accIdx = accounts.firstIndex(where: { $0.id == old.accountId }) {
            let revert = old.type == .income ? -old.amount : old.amount
            let apply = old.type == .income ? newAmount : -newAmount
            accounts[accIdx].balance = max(0, accounts[accIdx].balance + revert + apply)
        }
        transactions[txIdx].title = newTitle; transactions[txIdx].merchant = newTitle; transactions[txIdx].category = newCategory; transactions[txIdx].amount = newAmount
        saveVault()
    }

    func deleteTransaction(id: UUID) {
        guard let txIdx = transactions.firstIndex(where: { $0.id == id }) else { return }
        let old = transactions[txIdx]
        if let accIdx = accounts.firstIndex(where: { $0.id == old.accountId }) {
            let revert = old.type == .income ? -old.amount : old.amount
            accounts[accIdx].balance = max(0, accounts[accIdx].balance + revert)
        }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { transactions.remove(at: txIdx) }
        saveVault()
    }

    func transferFunds(from fromId: UUID, to toId: UUID, amount: Double) {
        guard fromId != toId, let fromIdx = accounts.firstIndex(where: { $0.id == fromId }), let toIdx = accounts.firstIndex(where: { $0.id == toId }), amount > 0 else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
            accounts[fromIdx].balance = max(0, accounts[fromIdx].balance - amount)
            accounts[toIdx].balance += amount
            transactions.insert(FinanceTransaction(id: UUID(), accountId: toId, title: "Transfer dari \(accounts[fromIdx].institution)", merchant: accounts[fromIdx].institution, amount: amount, type: .income, category: "Transfer", timestamp: Date(), source: .manual, rawNotification: nil), at: 0)
            transactions.insert(FinanceTransaction(id: UUID(), accountId: fromId, title: "Transfer ke \(accounts[toIdx].institution)", merchant: accounts[toIdx].institution, amount: amount, type: .expense, category: "Transfer", timestamp: Date(), source: .manual, rawNotification: nil), at: 0)
        }
        saveVault()
    }

    func ingestParsedMutasi(_ parsed: ParsedMutasi, rawText: String, source: TransactionSource = .autoDetect) {
        guard autoDetectEnabled else { return }
        let cleanParsed = parsed.institution.replacingOccurrences(of: " ", with: "").lowercased()
        let targetIdx = accounts.firstIndex {
            let cleanAcc = $0.institution.replacingOccurrences(of: " ", with: "").lowercased()
            return cleanAcc.contains(cleanParsed) || cleanParsed.contains(cleanAcc)
        } ?? (accounts.isEmpty ? nil : 0)
        guard let idx = targetIdx else { return }
        addTransaction(accountId: accounts[idx].id, merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: parsed.category, source: source, note: rawText)
    }

    func addSubscription(name: String, provider: String, category: SubscriptionCategory, amount: Double, billingDay: Int, accountId: UUID, isAutoRenew: Bool) {
        let symbol = category == .ai ? "sparkles" : (category == .internet ? "wifi" : (category == .streaming ? "tv.fill" : "bolt.fill"))
        let hex = category == .ai ? "121316" : (category == .internet ? "1E293B" : (category == .streaming ? "991B1B" : "C9A24D"))
        let item = SubscriptionItem(id: UUID(), name: name, provider: provider, category: category, amount: amount, billingDay: billingDay, accountId: accountId, isAutoRenew: isAutoRenew, sfSymbol: symbol, accentHex: hex)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { subscriptions.append(item) }
        Task {
            let granted = await ReminderService.requestPermission()
            if granted { ReminderService.scheduleSubscriptionReminder(for: item) }
        }
        saveVault()
    }

    func subscriptions(onDay day: Int) -> [SubscriptionItem] { subscriptions.filter { $0.billingDay == day } }

    func askFraxAI(_ question: String) -> String {
        let q = question.lowercased()
        if q.contains("aman") || q.contains("jajan") || q.contains("safe") {
            return "Safe-to-Spend harianmu saat ini \(formatIDR(dailySafeToSpend)) setelah menyisihkan tagihan bulanan \(formatIDR(monthlySubscriptionTotal))."
        }
        if q.contains("tagihan") || q.contains("langganan") {
            if let next = subscriptions.sorted(by: { $0.billingDay < $1.billingDay }).first {
                return "Total langgananmu \(formatIDR(monthlySubscriptionTotal))/bulan. Terdekat: \(next.name) tanggal \(next.billingDay) (\(formatIDR(next.amount)))."
            }
            return "Belum ada langganan rutin di kalendermu."
        }
        return "Total kekayaan Frax-mu \(formatIDR(totalBalance)) di \(accounts.count) kartu. Pemasukan \(formatIDR(totalIncome)) dan pengeluaran \(formatIDR(totalExpense))."
    }

    func setFaceIDEnabled(_ enabled: Bool) { faceIDEnabled = enabled; saveVault() }
    func resetAllData() { accounts = []; transactions = []; subscriptions = []; saveVault() }

    private func encodeVault() -> Data? {
        try? JSONEncoder().encode(FraxPersistedVault(accounts: accounts, transactions: transactions, subscriptions: subscriptions, faceIDEnabled: faceIDEnabled, autoDetectEnabled: autoDetectEnabled, hideBalances: hideBalances))
    }

    private func saveVault() {
        guard !ProcessInfo.processInfo.arguments.contains("-UITestShowcase"), let data = encodeVault() else { return }
        try? data.write(to: vaultURL, options: [.atomic, .completeFileProtection])
        if let email = currentUser?.email {
            Task { lastSyncBanner = await AuthSyncService.shared.pushCloudBackup(data, email: email) }
        }
    }

    private func loadVault() {
        guard let data = try? Data(contentsOf: vaultURL), let v = try? JSONDecoder().decode(FraxPersistedVault.self, from: data) else {
            accounts = []; transactions = []; subscriptions = []; return
        }
        accounts = v.accounts; transactions = v.transactions; subscriptions = v.subscriptions; faceIDEnabled = v.faceIDEnabled; autoDetectEnabled = v.autoDetectEnabled; hideBalances = v.hideBalances
    }
}
