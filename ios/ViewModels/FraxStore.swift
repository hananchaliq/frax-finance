import Foundation
import SwiftUI

private struct FraxPersistedVault: Codable {
    var accounts: [WalletAccount]
    var creditCards: [CreditCardAccount]?
    var transactions: [FinanceTransaction]
    var subscriptions: [SubscriptionItem]
    var categories: [CategoryItem]?
    var faceIDEnabled: Bool
    var pinEnabled: Bool?
    var autoDetectEnabled: Bool
    var hideBalances: Bool
}

@MainActor
final class FraxStore: ObservableObject {
    static let shared = FraxStore()

    @Published var currentUser: FraxUserSession?
    @Published var isBiometricUnlocked: Bool = false

    @Published var accounts: [WalletAccount] = []
    @Published var creditCards: [CreditCardAccount] = []
    @Published var transactions: [FinanceTransaction] = []
    @Published var subscriptions: [SubscriptionItem] = []
    @Published var categories: [CategoryItem] = DEFAULT_CATEGORIES
    @Published var chatMessages: [ChatMessage] = [
        ChatMessage(id: UUID(), isUser: false, text: "Halo! Saya Frax AI, asisten keuanganmu. Tanya apa saja soal keuanganmu 💰", timestamp: Date())
    ]

    @Published var faceIDEnabled: Bool = false
    @Published var pinEnabled: Bool = false
    @Published var autoDetectEnabled: Bool = true
    @Published var hideBalances: Bool = false
    @Published var lastSyncBanner: String?

    private var vaultURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let suffix = currentUser?.email.replacingOccurrences(of: "@", with: "_") ?? "guest"
        return dir.appendingPathComponent("frax_vault_v5_\(suffix).json")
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
        currentUser = FraxUserSession(email: "member@frax.app", displayName: "Frax Member", passwordHash: "ci", vaultId: "ci")
        isBiometricUnlocked = true
        let p1 = ALL_ACCOUNT_PRESETS[1]  // BCA Prioritas (Carbon)
        let p2 = ALL_ACCOUNT_PRESETS[3]  // Mandiri Livin' Gold (Gold Waves)
        let p3 = ALL_ACCOUNT_PRESETS[9]  // BSI Hasanah (Batik Emerald)
        let p4 = ALL_ACCOUNT_PRESETS[21] // Shopee Pay (Scarlet Bag)
        let a1 = WalletAccount(id: UUID(), name: "Prioritas", institution: p1.name, type: p1.type, finish: .brand, last4: "4821", balance: 18_500_000, startHex: p1.startHex, endHex: p1.endHex, assetName: p1.assetName, networkBadge: p1.networkBadge, hasEmvChip: p1.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a2 = WalletAccount(id: UUID(), name: "Tabungan Emas", institution: p2.name, type: p2.type, finish: .brand, last4: "9012", balance: 7_250_000, startHex: p2.startHex, endHex: p2.endHex, assetName: p2.assetName, networkBadge: p2.networkBadge, hasEmvChip: p2.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a3 = WalletAccount(id: UUID(), name: "Tabungan Syariah", institution: p3.name, type: p3.type, finish: .brand, last4: "7734", balance: 4_840_000, startHex: p3.startHex, endHex: p3.endHex, assetName: p3.assetName, networkBadge: p3.networkBadge, hasEmvChip: p3.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a4 = WalletAccount(id: UUID(), name: "ShopeePay", institution: p4.name, type: p4.type, finish: .brand, last4: "3319", balance: 960_000, startHex: p4.startHex, endHex: p4.endHex, assetName: p4.assetName, networkBadge: p4.networkBadge, hasEmvChip: p4.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        accounts = [a1, a2, a3, a4]

        creditCards = [
            CreditCardAccount(id: UUID(), bankLabel: "BCA PLATINUM", cardTitle: "BCA Platinum", last4: "8842", usedAmount: 2_450_000, creditLimit: 30_000_000, dueInDays: 16, assetName: "card_bca_tahapan"),
            CreditCardAccount(id: UUID(), bankLabel: "MANDIRI PRIORITAS", cardTitle: "Mandiri Signature", last4: "4019", usedAmount: 1_120_000, creditLimit: 25_000_000, dueInDays: 9, assetName: "card_mandiri_platinum")
        ]

        transactions = [
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Investasi", merchant: "Dividen Portofolio", amount: 12_500_000, type: .income, category: "Investasi", timestamp: Date(), source: .apiSync, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a4.id, title: "Kebutuhan Pokok", merchant: "Grand Lucky", amount: 185_000, type: .expense, category: "Kebutuhan Pokok", timestamp: Date().addingTimeInterval(-1800), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a4.id, title: "Makanan", merchant: "Kopi Kenangan & Omakase", amount: 420_000, type: .expense, category: "Makanan", timestamp: Date().addingTimeInterval(-3600), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a2.id, title: "Gaji Pokok", merchant: "Transfer Klien", amount: 8_500_000, type: .income, category: "Gaji Pokok", timestamp: Date().addingTimeInterval(-86400), source: .apiSync, rawNotification: nil)
        ]

        subscriptions = [
            SubscriptionItem(id: UUID(), name: "ChatGPT Plus", provider: "OpenAI", category: .ai, amount: 325_000, billingDay: 14, accountId: a1.id, isAutoRenew: true, sfSymbol: "sparkles", accentHex: "121316"),
            SubscriptionItem(id: UUID(), name: "Netflix", provider: "Netflix", category: .streaming, amount: 186_000, billingDay: 18, accountId: a1.id, isAutoRenew: true, sfSymbol: "tv.fill", accentHex: "991B1B"),
            SubscriptionItem(id: UUID(), name: "Listrik PLN", provider: "PLN", category: .utilities, amount: 350_000, billingDay: 20, accountId: a2.id, isAutoRenew: false, sfSymbol: "bolt.fill", accentHex: "C9A24D"),
            SubscriptionItem(id: UUID(), name: "Spotify", provider: "Spotify", category: .streaming, amount: 54_990, billingDay: 25, accountId: a3.id, isAutoRenew: true, sfSymbol: "music.note", accentHex: "15803D")
        ]

        chatMessages = [
            ChatMessage(id: UUID(), isUser: false, text: "Halo! Saya Frax AI, asisten keuanganmu. Tanya apa saja soal keuanganmu 💰", timestamp: Date().addingTimeInterval(-120)),
            ChatMessage(id: UUID(), isUser: true, text: "Analisa aset saya", timestamp: Date().addingTimeInterval(-60)),
            ChatMessage(id: UUID(), isUser: false, text: "Total asetmu Rp31.550.000 tersebar di 4 kartu (BCA Prioritas 59%, Mandiri Gold 23%). Sisa runway 262 hari dengan skor kesehatan 84/100 — sangat aman!", timestamp: Date())
        ]
    }

    func register(email: String, name: String, password: String) {
        currentUser = AuthSyncService.shared.register(email: email, displayName: name, password: password)
        loadVault(); isBiometricUnlocked = true; saveVault()
    }

    func login(email: String, password: String) -> Bool {
        if let session = AuthSyncService.shared.login(email: email, password: password) {
            currentUser = session; loadVault(); isBiometricUnlocked = true; return true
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
        creditCards = decoded.creditCards ?? []
        transactions = decoded.transactions
        subscriptions = decoded.subscriptions
        categories = decoded.categories ?? DEFAULT_CATEGORIES
        faceIDEnabled = decoded.faceIDEnabled
        pinEnabled = decoded.pinEnabled ?? false
        autoDetectEnabled = decoded.autoDetectEnabled
        hideBalances = decoded.hideBalances
        saveVault(); return true
    }

    // MARK: - Core Financial & Savvr Forecasting Metrics
    var totalBalance: Double { accounts.reduce(0) { $0 + $1.balance } }
    var totalIncome: Double { transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount } }
    var totalExpense: Double { transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount } }
    var monthlySubscriptionTotal: Double { subscriptions.reduce(0) { $0 + $1.amount } }
    var totalCreditUsed: Double { creditCards.reduce(0) { $0 + $1.usedAmount } }
    var totalCreditLimit: Double { creditCards.reduce(0) { $0 + $1.creditLimit } }

    var dailySafeToSpend: Double {
        let remaining = max(0, totalBalance - monthlySubscriptionTotal)
        let daysLeft = max(1, 31 - Calendar.current.component(.day, from: Date()) + 1)
        return remaining / Double(daysLeft)
    }

    var dailyBurnRate: Double {
        let monthlyOut = max(totalExpense + monthlySubscriptionTotal, 3_600_000)
        return monthlyOut / 30.0
    }

    var runwayDays: Int {
        guard dailyBurnRate > 0 else { return 365 }
        return min(99999, Int(totalBalance / dailyBurnRate))
    }

    var savingsRatePercent: Int {
        guard totalIncome > 0 else { return totalBalance > 0 ? 100 : 0 }
        let saved = max(0, totalIncome - totalExpense)
        return Int((saved / totalIncome) * 100)
    }

    var wealthTierInfo: (badge: String, startLabel: String, remainingLabel: String, nextTier: String, progress: Double) {
        let val = totalBalance
        if val >= 100_000_000 {
            let target = 1_000_000_000.0
            let prog = min(1.0, max(0.12, val / target))
            return ("Champion Lv.9/10", "Rp100M", "\(formatCompactIDR(max(0, target - val))) lagi", "Billionaire", prog)
        } else if val >= 10_000_000 {
            let target = 50_000_000.0
            let prog = min(1.0, max(0.15, (val - 10_000_000) / (target - 10_000_000)))
            return ("Champion Lv.7/10", "Rp10M", "\(formatCompactIDR(max(0, target - val))) lagi", "Sovereign", prog)
        } else {
            let target = 10_000_000.0
            let prog = min(1.0, max(0.08, val / target))
            return ("Builder Lv.3/10", "Rp0", "\(formatCompactIDR(max(0, target - val))) lagi", "Elite 10M", prog)
        }
    }

    var financialHealthScore: Int {
        var score = 45
        if savingsRatePercent >= 30 { score += 20 } else if savingsRatePercent >= 15 { score += 12 }
        if runwayDays >= 180 { score += 18 } else if runwayDays >= 60 { score += 10 }
        let ccRatio = totalCreditLimit > 0 ? totalCreditUsed / totalCreditLimit : 0
        if ccRatio < 0.25 { score += 12 } else if ccRatio < 0.5 { score += 6 }
        if !accounts.isEmpty { score += 5 }
        return min(100, score)
    }

    var financialHealthLabel: String {
        switch financialHealthScore {
        case 80...100: return "Sangat Sehat"
        case 60..<80: return "Cukup"
        default: return "Perlu Perhatian"
        }
    }

    func toggleHideBalances() { withAnimation(.easeInOut(duration: 0.2)) { hideBalances.toggle() }; saveVault() }

    func addAccount(name: String, preset: BankBrandPreset, finish: CardFinish, last4: String, balance: Double) {
        let acc = WalletAccount(
            id: UUID(), name: name, institution: preset.name, type: preset.type, finish: finish,
            last4: last4, balance: balance, startHex: preset.startHex, endHex: preset.endHex,
            assetName: preset.assetName, networkBadge: preset.networkBadge, hasEmvChip: preset.hasEmvChip,
            customImageData: nil, isConnected: true, lastSyncedAt: Date()
        )
        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) { accounts.append(acc) }
        saveVault()
    }

    func addCreditCard(bankLabel: String, cardTitle: String, last4: String, limit: Double, used: Double, dueInDays: Int, assetName: String) {
        let cc = CreditCardAccount(id: UUID(), bankLabel: bankLabel.uppercased(), cardTitle: cardTitle, last4: last4, usedAmount: used, creditLimit: limit, dueInDays: dueInDays, assetName: assetName)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) { creditCards.append(cc) }
        saveVault()
    }

    func payCreditCard(cardId: UUID, fromAccountId: UUID, amount: Double) {
        guard let ccIdx = creditCards.firstIndex(where: { $0.id == cardId }),
              let accIdx = accounts.firstIndex(where: { $0.id == fromAccountId }), amount > 0 else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            creditCards[ccIdx].usedAmount = max(0, creditCards[ccIdx].usedAmount - amount)
            accounts[accIdx].balance = max(0, accounts[accIdx].balance - amount)
            transactions.insert(FinanceTransaction(id: UUID(), accountId: fromAccountId, title: "Bayar \(creditCards[ccIdx].cardTitle)", merchant: creditCards[ccIdx].cardTitle, amount: amount, type: .expense, category: "Bayar CC", timestamp: Date(), source: .manual, rawNotification: nil), at: 0)
        }
        saveVault()
    }

    func addCategory(name: String, emoji: String, kind: TransactionType) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        categories.append(CategoryItem(id: UUID(), name: clean, emoji: emoji.isEmpty ? "🏷️" : emoji, kind: kind))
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
            transactions.insert(FinanceTransaction(id: UUID(), accountId: fromId, title: "Transfer ke \(accounts[toIdx].institution)", merchant: accounts[toIdx].institution, amount: amount, type: .transfer, category: "Transfer", timestamp: Date(), source: .manual, rawNotification: nil), at: 0)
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
            return "Safe-to-Spend harianmu saat ini \(formatIDR(dailySafeToSpend)) dengan sisa runway \(runwayDays) hari setelah menyisihkan tagihan bulanan \(formatIDR(monthlySubscriptionTotal))."
        }
        if q.contains("tagihan") || q.contains("langganan") {
            if let next = subscriptions.sorted(by: { $0.billingDay < $1.billingDay }).first {
                return "Total langgananmu \(formatIDR(monthlySubscriptionTotal))/bulan. Terdekat: \(next.name) tanggal \(next.billingDay) (\(formatIDR(next.amount)))."
            }
            return "Belum ada langganan rutin di kalendermu."
        }
        if q.contains("aset") || q.contains("analisa") || q.contains("skor") {
            return "Total aset Frax-mu \(formatIDR(totalBalance)) di \(accounts.count) dompet. Skor kesehatan keuangan: \(financialHealthScore)/100 (\(financialHealthLabel)), tabungan \(savingsRatePercent)%, runway \(runwayDays) hari."
        }
        return "Total kekayaan Frax-mu \(formatIDR(totalBalance)) di \(accounts.count) kartu. Pemasukan \(formatIDR(totalIncome)) dan pengeluaran \(formatIDR(totalExpense))."
    }

    func sendChatMessage(_ text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        chatMessages.append(ChatMessage(id: UUID(), isUser: true, text: clean, timestamp: Date()))
        let reply = askFraxAI(clean)
        chatMessages.append(ChatMessage(id: UUID(), isUser: false, text: reply, timestamp: Date()))
    }

    func resetChat() {
        chatMessages = [ChatMessage(id: UUID(), isUser: false, text: "Halo! Saya Frax AI, asisten keuanganmu. Tanya apa saja soal keuanganmu 💰", timestamp: Date())]
    }

    func setFaceIDEnabled(_ enabled: Bool) { faceIDEnabled = enabled; saveVault() }
    func setPinEnabled(_ enabled: Bool) { pinEnabled = enabled; saveVault() }
    func resetAllData() { accounts = []; creditCards = []; transactions = []; subscriptions = []; saveVault() }

    private func encodeVault() -> Data? {
        try? JSONEncoder().encode(FraxPersistedVault(
            accounts: accounts, creditCards: creditCards, transactions: transactions,
            subscriptions: subscriptions, categories: categories, faceIDEnabled: faceIDEnabled,
            pinEnabled: pinEnabled, autoDetectEnabled: autoDetectEnabled, hideBalances: hideBalances
        ))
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
            accounts = []; creditCards = []; transactions = []; subscriptions = []; return
        }
        accounts = v.accounts
        creditCards = v.creditCards ?? []
        transactions = v.transactions
        subscriptions = v.subscriptions
        categories = v.categories ?? DEFAULT_CATEGORIES
        faceIDEnabled = v.faceIDEnabled
        pinEnabled = v.pinEnabled ?? false
        autoDetectEnabled = v.autoDetectEnabled
        hideBalances = v.hideBalances
    }
}
