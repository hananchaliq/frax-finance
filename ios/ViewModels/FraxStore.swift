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
        currentUser = AuthSyncService.shared.currentSession()
        loadVault()
        if !faceIDEnabled { isBiometricUnlocked = true }
    }

    // MARK: - Auth & Cross-Device Sync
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
        // Also allow logging into a fresh device with saved vault restore
        return false
    }

    func logout() {
        AuthSyncService.shared.logout()
        currentUser = nil
    }

    func exportVaultToken(passphrase: String) -> String? {
        guard let data = encodeVault() else { return nil }
        return AuthSyncService.shared.exportEncryptedVault(data, passphrase: passphrase)
    }

    func restoreVaultToken(_ token: String, passphrase: String) -> Bool {
        guard let data = AuthSyncService.shared.importEncryptedVault(token, passphrase: passphrase),
              let decoded = try? JSONDecoder().decode(FraxPersistedVault.self, from: data) else {
            return false
        }
        accounts = decoded.accounts
        transactions = decoded.transactions
        subscriptions = decoded.subscriptions
        faceIDEnabled = decoded.faceIDEnabled
        autoDetectEnabled = decoded.autoDetectEnabled
        hideBalances = decoded.hideBalances
        saveVault()
        return true
    }

    // MARK: - Metrics (Savvr-style Safe-to-Spend & 50/30/20)
    var totalBalance: Double { accounts.reduce(0) { $0 + $1.balance } }
    var totalIncome: Double { transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount } }
    var totalExpense: Double { transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount } }
    var monthlySubscriptionTotal: Double { subscriptions.reduce(0) { $0 + $1.amount } }

    var dailySafeToSpend: Double {
        let remaining = max(0, totalBalance - monthlySubscriptionTotal)
        let daysLeft = max(1, 31 - Calendar.current.component(.day, from: Date()) + 1)
        return remaining / Double(daysLeft)
    }

    func toggleHideBalances() {
        withAnimation(.easeInOut(duration: 0.2)) { hideBalances.toggle() }
        saveVault()
    }

    // MARK: - Accounts
    func addAccount(name: String, institution: String, type: AccountType, finish: CardFinish, last4: String, balance: Double, startHex: String, endHex: String) {
        let acc = WalletAccount(
            id: UUID(), name: name, institution: institution, type: type, finish: finish,
            last4: last4, balance: balance, startHex: startHex, endHex: endHex,
            customImageData: nil, isConnected: true, lastSyncedAt: Date()
        )
        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
            accounts.append(acc)
        }
        saveVault()
    }

    func updateCardStyle(accountId: UUID, finish: CardFinish?, startHex: String?, endHex: String?, imageData: Data?) {
        guard let idx = accounts.firstIndex(where: { $0.id == accountId }) else { return }
        if let finish { accounts[idx].finish = finish }
        if let startHex, let endHex {
            accounts[idx].startHex = startHex
            accounts[idx].endHex = endHex
        }
        accounts[idx].customImageData = imageData
        saveVault()
    }

    func deleteAccount(id: UUID) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
            accounts.removeAll { $0.id == id }
        }
        saveVault()
    }

    // MARK: - Transactions
    func addTransaction(accountId: UUID, merchant: String, amount: Double, type: TransactionType, category: String, source: TransactionSource, note: String? = nil) {
        guard let idx = accounts.firstIndex(where: { $0.id == accountId }) else { return }
        let tx = FinanceTransaction(
            id: UUID(), accountId: accountId, title: merchant, merchant: merchant,
            amount: amount, type: type, category: category, timestamp: Date(),
            source: source, rawNotification: note
        )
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
        transactions[txIdx].title = newTitle
        transactions[txIdx].merchant = newTitle
        transactions[txIdx].category = newCategory
        transactions[txIdx].amount = newAmount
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
        guard fromId != toId,
              let fromIdx = accounts.firstIndex(where: { $0.id == fromId }),
              let toIdx = accounts.firstIndex(where: { $0.id == toId }),
              amount > 0 else { return }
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
        let targetIdx: Int? = accounts.firstIndex {
            let cleanAcc = $0.institution.replacingOccurrences(of: " ", with: "").lowercased()
            return cleanAcc.contains(cleanParsed) || cleanParsed.contains(cleanAcc)
        } ?? (accounts.isEmpty ? nil : 0)
        guard let idx = targetIdx else { return }

        addTransaction(accountId: accounts[idx].id, merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: parsed.category, source: source, note: rawText)
    }

    // MARK: - Subscriptions
    func addSubscription(name: String, provider: String, category: SubscriptionCategory, amount: Double, billingDay: Int, accountId: UUID, isAutoRenew: Bool) {
        let symbol: String
        let hex: String
        switch category {
        case .ai: symbol = "sparkles"; hex = "121316"
        case .utilities:
            let isWater = name.localizedCaseInsensitiveContains("air") || name.localizedCaseInsensitiveContains("pdam")
            symbol = isWater ? "drop.fill" : "bolt.fill"
            hex = isWater ? "0284C7" : "C9A24D"
        case .internet: symbol = "wifi"; hex = "1E293B"
        case .streaming: symbol = "tv.fill"; hex = "991B1B"
        }
        let item = SubscriptionItem(id: UUID(), name: name, provider: provider, category: category, amount: amount, billingDay: billingDay, accountId: accountId, isAutoRenew: isAutoRenew, sfSymbol: symbol, accentHex: hex)
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { subscriptions.append(item) }
        saveVault()
    }

    func subscriptions(onDay day: Int) -> [SubscriptionItem] {
        subscriptions.filter { $0.billingDay == day }
    }

    // MARK: - Local Frax AI Insight
    func askFraxAI(_ question: String) -> String {
        let q = question.lowercased()
        if q.contains("aman") || q.contains("jajan") || q.contains("safe") {
            return "Safe-to-Spend harianmu saat ini \(formatIDR(dailySafeToSpend)) setelah menyisihkan tagihan bulanan \(formatIDR(monthlySubscriptionTotal))."
        }
        if q.contains("tagihan") || q.contains("langganan") {
            if let next = subscriptions.sorted(by: { $0.billingDay < $1.billingDay }).first {
                return "Total langgananmu \(formatIDR(monthlySubscriptionTotal))/bulan. Terdekat: \(next.name) tanggal \(next.billingDay) (\(formatIDR(next.amount)))."
            }
            return "Belum ada langganan rutin yang tercatat di kalendermu."
        }
        return "Total saldo Frax-mu \(formatIDR(totalBalance)) di \(accounts.count) kartu. Pemasukan tercatat \(formatIDR(totalIncome)) dan pengeluaran \(formatIDR(totalExpense))."
    }

    // MARK: - Persistence
    func setFaceIDEnabled(_ enabled: Bool) {
        faceIDEnabled = enabled
        saveVault()
    }

    func resetAllData() {
        accounts = []; transactions = []; subscriptions = []
        saveVault()
    }

    private func encodeVault() -> Data? {
        let v = FraxPersistedVault(accounts: accounts, transactions: transactions, subscriptions: subscriptions, faceIDEnabled: faceIDEnabled, autoDetectEnabled: autoDetectEnabled, hideBalances: hideBalances)
        return try? JSONEncoder().encode(v)
    }

    private func saveVault() {
        guard let data = encodeVault() else { return }
        try? data.write(to: vaultURL, options: [.atomic, .completeFileProtection])
        if let email = currentUser?.email {
            Task {
                let msg = await AuthSyncService.shared.pushCloudBackup(data, email: email)
                lastSyncBanner = msg
            }
        }
    }

    private func loadVault() {
        guard let data = try? Data(contentsOf: vaultURL),
              let v = try? JSONDecoder().decode(FraxPersistedVault.self, from: data) else {
            accounts = []; transactions = []; subscriptions = []
            return
        }
        accounts = v.accounts
        transactions = v.transactions
        subscriptions = v.subscriptions
        faceIDEnabled = v.faceIDEnabled
        autoDetectEnabled = v.autoDetectEnabled
        hideBalances = v.hideBalances
    }
}
