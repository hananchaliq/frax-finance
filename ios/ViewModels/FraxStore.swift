import Foundation
import SwiftUI

private struct FraxPersistedVault: Codable {
    var accounts: [WalletAccount]
    var creditCards: [CreditCardAccount]?
    var transactions: [FinanceTransaction]
    var subscriptions: [SubscriptionItem]
    var categories: [CategoryItem]?
    var assets: [AssetHolding]?
    var goals: [SavingsGoal]?
    var budgets: [CategoryBudget]?
    var debts: [DebtItem]?
    var installments: [InstallmentItem]?
    var faceIDEnabled: Bool
    var pinEnabled: Bool?
    var autoDetectEnabled: Bool
    var hideBalances: Bool
    var userProfile: FraxUserProfile?
    var profilePhotoData: Data?
    var streak: FraxStreakData?
    var savedAt: Date?
    var processedMutasiHashes: [String]?
    var recentTransferTwins: [String: [Date]]?
    var legacyTransferTwins: [String: Date]?
}

struct AccountCardMetrics {
    let totalIncome: Double
    let totalExpense: Double
    let netFlow: Double
    let dailyBuckets: [CashflowBucket]
    let recentTransactions: [FinanceTransaction]
}

@MainActor
final class FraxStore: ObservableObject {
    static let shared = FraxStore()

    @Published var currentUser: FraxUserSession?
    @Published var isBiometricUnlocked: Bool = false
    @Published var lastCapturedToast: String? = nil

    @Published var accounts: [WalletAccount] = []
    @Published var creditCards: [CreditCardAccount] = []
    @Published var transactions: [FinanceTransaction] = []
    @Published var subscriptions: [SubscriptionItem] = []
    @Published var categories: [CategoryItem] = DEFAULT_CATEGORIES
    @Published var assets: [AssetHolding] = []
    @Published var goals: [SavingsGoal] = []
    @Published var budgets: [CategoryBudget] = []
    @Published var debts: [DebtItem] = []
    @Published var installments: [InstallmentItem] = []

    @Published var chatMessages: [ChatMessage] = [
        ChatMessage(id: UUID(), isUser: false, text: "Halo! Saya Frax AI, asisten keuanganmu. Tanyakan tentang net worth, budget, target tabungan, atau cicilanmu.", timestamp: Date())
    ]

    @Published var faceIDEnabled: Bool = false
    @Published var pinEnabled: Bool = false
    @Published var autoDetectEnabled: Bool = true
    @Published var hideBalances: Bool = false
    @Published var userProfile: FraxUserProfile?
    @Published var profilePhotoData: Data? = nil
    @Published var streak: FraxStreakData = .defaultInitial
    @Published var needsOnboarding: Bool = false
    @Published var isSyncingVault: Bool = false
    @Published var lastSyncBanner: String?
    @Published var pendingClipboardMutasi: (parsed: ParsedMutasi, rawText: String)? = nil
    private var processedMutasiHashOrder: [String] = []
    private var processedMutasiHashes: Set<String> = []
    private var recentTransferTwins: [String: [Date]] = [:]
    private var lastCheckedClipboardHash: String = ""
    private var lastLoadedVaultDate: Date = .distantPast

    private var vaultURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let suffix = (currentUser?.email.lowercased() ?? "guest")
            .replacingOccurrences(of: "@", with: "_")
            .replacingOccurrences(of: "/", with: "_")
        return dir.appendingPathComponent("frax_vault_v6_\(suffix).json")
    }

    init() {
        if ProcessInfo.processInfo.arguments.contains("-UITestShowcase") {
            loadShowcaseForCI()
            return
        }
        currentUser = AuthSyncService.shared.currentSession()
        loadVault()
        if !faceIDEnabled && !pinEnabled {
            isBiometricUnlocked = true
        }
    }

    private let vaultIOQueue = DispatchQueue(label: "com.frax.vault.io", qos: .utility)

    func lockIfProtected() {
        guard !ProcessInfo.processInfo.arguments.contains("-UITestShowcase") else { return }
        if currentUser != nil {
            saveVault(immediate: true)
        }
        if currentUser != nil && (faceIDEnabled || (pinEnabled && FraxPinVault.hasPin)) {
            isBiometricUnlocked = false
        }
    }

    private func loadShowcaseForCI() {
        currentUser = FraxUserSession(email: "member@frax.app", displayName: "Frax Member", passwordHash: "ci", vaultId: "ci")
        isBiometricUnlocked = true
        let p1 = ALL_ACCOUNT_PRESETS.first { $0.name == "BCA Prioritas" } ?? ALL_ACCOUNT_PRESETS[1]
        let p2 = ALL_ACCOUNT_PRESETS.first { $0.name == "Mandiri Livin' Gold" } ?? ALL_ACCOUNT_PRESETS[3]
        let p3 = ALL_ACCOUNT_PRESETS.first { $0.name == "Bank NTT" } ?? ALL_ACCOUNT_PRESETS[9]
        let p4 = ALL_ACCOUNT_PRESETS.first { $0.name == "Shopee Pay" } ?? ALL_ACCOUNT_PRESETS[0]
        let a1 = WalletAccount(id: UUID(), name: "Prioritas", institution: p1.name, type: p1.type, finish: .brand, last4: "4821", balance: 18_500_000, startHex: p1.startHex, endHex: p1.endHex, assetName: p1.assetName, networkBadge: p1.networkBadge, hasEmvChip: p1.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a2 = WalletAccount(id: UUID(), name: "Tabungan Emas", institution: p2.name, type: p2.type, finish: .brand, last4: "9012", balance: 7_250_000, startHex: p2.startHex, endHex: p2.endHex, assetName: p2.assetName, networkBadge: p2.networkBadge, hasEmvChip: p2.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a3 = WalletAccount(id: UUID(), name: "Tabungan Flobamora", institution: p3.name, type: p3.type, finish: .brand, last4: "7734", balance: 4_840_000, startHex: p3.startHex, endHex: p3.endHex, assetName: p3.assetName, networkBadge: p3.networkBadge, hasEmvChip: p3.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        let a4 = WalletAccount(id: UUID(), name: "ShopeePay", institution: p4.name, type: p4.type, finish: .brand, last4: "3319", balance: 960_000, startHex: p4.startHex, endHex: p4.endHex, assetName: p4.assetName, networkBadge: p4.networkBadge, hasEmvChip: p4.hasEmvChip, customImageData: nil, isConnected: true, lastSyncedAt: Date())
        accounts = [a1, a2, a3, a4]

        creditCards = [
            CreditCardAccount(id: UUID(), bankLabel: "BCA PLATINUM", cardTitle: "BCA Platinum", last4: "8842", usedAmount: 2_450_000, creditLimit: 30_000_000, dueInDays: 16, assetName: "card_bca_tahapan"),
            CreditCardAccount(id: UUID(), bankLabel: "MANDIRI PRIORITAS", cardTitle: "Mandiri Signature", last4: "4019", usedAmount: 1_120_000, creditLimit: 25_000_000, dueInDays: 9, assetName: "card_mandiri_platinum")
        ]

        assets = [
            AssetHolding(id: UUID(), symbol: "BBCA", name: "Bank Central Asia Tbk", assetClass: .stock, investedAmount: 9_200_000, currentValue: 10_850_000, quantityLabel: "10 Lot"),
            AssetHolding(id: UUID(), symbol: "ANTM", name: "Emas Antam 24K", assetClass: .gold, investedAmount: 6_800_000, currentValue: 8_250_000, quantityLabel: "5 Gram"),
            AssetHolding(id: UUID(), symbol: "BTC", name: "Bitcoin Vault", assetClass: .crypto, investedAmount: 4_500_000, currentValue: 5_900_000, quantityLabel: "0.0042 BTC"),
            AssetHolding(id: UUID(), symbol: "DEP", name: "Deposito Berjangka 5.5%", assetClass: .deposit, investedAmount: 5_000_000, currentValue: 5_275_000, quantityLabel: "6 Bulan")
        ]

        goals = [
            SavingsGoal(id: UUID(), title: "Dana Darurat 12 Bulan", targetAmount: 30_000_000, savedAmount: 21_500_000, targetDateLabel: "Des 2026", sfSymbol: "shield.lefthalf.filled"),
            SavingsGoal(id: UUID(), title: "MacBook Pro M4", targetAmount: 26_000_000, savedAmount: 16_400_000, targetDateLabel: "Mar 2027", sfSymbol: "laptopcomputer"),
            SavingsGoal(id: UUID(), title: "Liburan Tokyo", targetAmount: 18_000_000, savedAmount: 7_200_000, targetDateLabel: "Okt 2027", sfSymbol: "airplane")
        ]

        budgets = [
            CategoryBudget(id: UUID(), categoryName: "Makanan", monthlyLimit: 2_500_000),
            CategoryBudget(id: UUID(), categoryName: "Kebutuhan Pokok", monthlyLimit: 2_000_000),
            CategoryBudget(id: UUID(), categoryName: "Belanja", monthlyLimit: 1_500_000),
            CategoryBudget(id: UUID(), categoryName: "Transportasi", monthlyLimit: 900_000),
            CategoryBudget(id: UUID(), categoryName: "Hiburan", monthlyLimit: 800_000)
        ]

        debts = [
            DebtItem(id: UUID(), personName: "Raka Pratama", note: "Talangan tiket pesawat", totalAmount: 1_800_000, paidAmount: 600_000, dueDateLabel: "28 Des 2026", direction: .receivable),
            DebtItem(id: UUID(), personName: "Koperasi Kantor", note: "Pinjaman tanpa bunga", totalAmount: 3_000_000, paidAmount: 1_500_000, dueDateLabel: "15 Jan 2027", direction: .payable)
        ]

        installments = [
            InstallmentItem(id: UUID(), title: "iPhone 17 Pro 0%", provider: "BCA Cicilan", monthlyAmount: 1_750_000, paidMonths: 5, totalMonths: 12, billingDay: 22),
            InstallmentItem(id: UUID(), title: "Monitor Studio 4K", provider: "Mandiri PowerBuy", monthlyAmount: 850_000, paidMonths: 4, totalMonths: 6, billingDay: 10)
        ]

        let now = Date()
        streak = FraxStreakData(
            currentStreak: 14,
            longestStreak: 21,
            totalCheckIns: 48,
            xp: 1420,
            lastActiveDayKey: Self.dayKeyFormatter.string(from: now),
            activeWeekdays: [1, 2, 3, 4, 5, 6]
        )
        transactions = [
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Dividen Saham BBCA", merchant: "RDN Stockbit", amount: 6_500_000, type: .income, category: "Investasi", timestamp: now, source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Bonus Proyek Desain", merchant: "PT Nusantara Digital", amount: 4_200_000, type: .income, category: "Gaji Pokok", timestamp: now.addingTimeInterval(-86_400 * 2), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Belanja Perangkat Studio", merchant: "iBox Indonesia", amount: 2_150_000, type: .expense, category: "Belanja", timestamp: now.addingTimeInterval(-86_400 * 1), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Tagihan ChatGPT & Cloud", merchant: "OpenAI & iCloud", amount: 520_000, type: .expense, category: "Langganan AI", timestamp: now.addingTimeInterval(-86_400 * 4), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Aksesoris Kerja", merchant: "Tokopedia", amount: 890_000, type: .expense, category: "Belanja", timestamp: now.addingTimeInterval(-86_400 * 6), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Freelance UI System", merchant: "Studio Kreatif ID", amount: 3_400_000, type: .income, category: "Gaji Pokok", timestamp: now.addingTimeInterval(-86_400 * 9), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Belanja Bulanan", merchant: "Ranch Market", amount: 1_240_000, type: .expense, category: "Kebutuhan Pokok", timestamp: now.addingTimeInterval(-86_400 * 12), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Tiket Pesawat & Hotel", merchant: "Traveloka", amount: 2_450_000, type: .expense, category: "Transportasi", timestamp: now.addingTimeInterval(-86_400 * 16), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Gaji Bulanan", merchant: "PT Nusantara Digital", amount: 9_800_000, type: .income, category: "Gaji Pokok", timestamp: now.addingTimeInterval(-86_400 * 20), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Perawatan & Gym", merchant: "Celebrity Fitness", amount: 780_000, type: .expense, category: "Kesehatan", timestamp: now.addingTimeInterval(-86_400 * 24), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a1.id, title: "Makan Malam Keluarga", merchant: "Sate Khas Senayan", amount: 640_000, type: .expense, category: "Makanan", timestamp: now.addingTimeInterval(-86_400 * 27), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a4.id, title: "Kopi Kenangan & Lunch", merchant: "Kopi Kenangan", amount: 145_000, type: .expense, category: "Makanan", timestamp: now.addingTimeInterval(-3600), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a4.id, title: "Top Up ShopeePay", merchant: "BCA Virtual Account", amount: 1_500_000, type: .income, category: "Transfer", timestamp: now.addingTimeInterval(-86_400 * 1), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a4.id, title: "Belanja Harian", merchant: "Grand Lucky", amount: 485_000, type: .expense, category: "Kebutuhan Pokok", timestamp: now.addingTimeInterval(-86_400 * 2), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a2.id, title: "Pembayaran Proyek", merchant: "Klien Studio", amount: 8_500_000, type: .income, category: "Gaji Pokok", timestamp: now.addingTimeInterval(-86_400 * 2), source: .autoDetect, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a3.id, title: "Makan Malam Tim", merchant: "Gyukaku", amount: 620_000, type: .expense, category: "Makanan", timestamp: now.addingTimeInterval(-86_400 * 3), source: .ocr, rawNotification: nil),
            FinanceTransaction(id: UUID(), accountId: a4.id, title: "Bensin & Tol", merchant: "Pertamina & e-Toll", amount: 310_000, type: .expense, category: "Transportasi", timestamp: now.addingTimeInterval(-86_400 * 4), source: .autoDetect, rawNotification: nil)
        ]

        subscriptions = [
            SubscriptionItem(id: UUID(), name: "ChatGPT Plus", provider: "OpenAI", category: .ai, amount: 325_000, billingDay: 14, accountId: a1.id, isAutoRenew: true, sfSymbol: "sparkles", accentHex: "121316"),
            SubscriptionItem(id: UUID(), name: "Netflix", provider: "Netflix", category: .streaming, amount: 186_000, billingDay: 18, accountId: a1.id, isAutoRenew: true, sfSymbol: "tv.fill", accentHex: "991B1B"),
            SubscriptionItem(id: UUID(), name: "Listrik PLN", provider: "PLN", category: .utilities, amount: 350_000, billingDay: 20, accountId: a2.id, isAutoRenew: false, sfSymbol: "bolt.fill", accentHex: "C9A24D"),
            SubscriptionItem(id: UUID(), name: "Spotify", provider: "Spotify", category: .streaming, amount: 54_990, billingDay: 25, accountId: a3.id, isAutoRenew: true, sfSymbol: "music.note", accentHex: "15803D")
        ]

        chatMessages = [
            ChatMessage(id: UUID(), isUser: false, text: "Halo! Saya Frax AI, asisten keuanganmu. Tanyakan tentang net worth, budget, target tabungan, atau cicilanmu.", timestamp: now.addingTimeInterval(-120)),
            ChatMessage(id: UUID(), isUser: true, text: "Analisa aset saya", timestamp: now.addingTimeInterval(-60)),
            ChatMessage(id: UUID(), isUser: false, text: "Total kekayaan bersihmu Rp56.755.000 (Kas Rp31.55M + Investasi Rp30.28M − Kewajiban Rp5.07M). Portofolio investasi naik +18.7% dan runway aman 262 hari.", timestamp: now)
        ]
    }

    // MARK: - Auth, Onboarding & Zero-Loss Account Persistence (Logout NEVER Loses Data!)
    func register(email: String, name: String, password: String) {
        // If user already registered this account & entered matching credentials, preserve their vault!
        if login(email: email, password: password) {
            return
        }
        isSyncingVault = true
        let session = AuthSyncService.shared.register(email: email, displayName: name, password: password)
        currentUser = session
        resetInMemoryForAccountSwitch()
        loadVault()
        isBiometricUnlocked = true
        needsOnboarding = !(userProfile?.completedOnboarding ?? false)
        saveVault()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) { [weak self] in
            self?.isSyncingVault = false
        }
    }

    func login(email: String, password: String) -> Bool {
        guard let result = AuthSyncService.shared.login(email: email, password: password) else { return false }
        isSyncingVault = true
        currentUser = result.session
        resetInMemoryForAccountSwitch()
        loadVault()
        if let cloudData = result.cloudVaultData {
            applyDecodedVaultIfNewer(from: cloudData)
            lastSyncBanner = "Semua kartu, saldo & riwayat dipulihkan utuh."
        }
        isBiometricUnlocked = true
        needsOnboarding = !(userProfile?.completedOnboarding ?? false)
        saveVault() // refresh all 3 backup layers immediately
        Task {
            if let remoteData = await AuthSyncService.shared.pullRemoteCloudBackup(session: result.session) {
                applyDecodedVaultIfNewer(from: remoteData)
                lastSyncBanner = "Sinkronisasi Cloud Akun terbaru selesai."
            }
            try? await Task.sleep(nanoseconds: 500_000_000)
            isSyncingVault = false
        }
        return true
    }

    func completeOnboarding(profile: FraxUserProfile, enableFaceID: Bool, enablePin: Bool = false) {
        isSyncingVault = true
        userProfile = profile
        faceIDEnabled = enableFaceID
        pinEnabled = enablePin && FraxPinVault.hasPin
        needsOnboarding = false
        saveVault()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) { [weak self] in
            self?.isSyncingVault = false
        }
    }

    func triggerManualCloudSync() {
        guard let session = currentUser, let data = encodeVault() else { return }
        isSyncingVault = true
        Task {
            lastSyncBanner = await AuthSyncService.shared.pushCloudBackup(data, session: session)
            try? await Task.sleep(nanoseconds: 500_000_000)
            isSyncingVault = false
        }
    }

    /// ZERO-LOSS LOGOUT: Flushes all cards, balances, transactions & settings synchronously across
    /// Application Support + Documents Encrypted Mirror + iCloud KV BEFORE ending the session!
    func logout() {
        if let session = currentUser {
            saveVault(immediate: true)
            AuthSyncService.shared.saveAccountSummary(
                email: session.email,
                displayName: session.displayName,
                accountCount: accounts.count,
                txCount: transactions.count
            )
        }
        AuthSyncService.shared.logout()
        currentUser = nil
        needsOnboarding = false
        resetInMemoryForAccountSwitch()
    }

    private func resetInMemoryForAccountSwitch() {
        accounts = []
        creditCards = []
        transactions = []
        subscriptions = []
        categories = DEFAULT_CATEGORIES
        assets = []
        goals = []
        budgets = []
        debts = []
        installments = []
        userProfile = nil
        profilePhotoData = nil
        streak = .defaultInitial
        pendingClipboardMutasi = nil
        lastCheckedClipboardHash = ""
        processedMutasiHashOrder = []
        processedMutasiHashes = []
        recentTransferTwins = [:]
        lastLoadedVaultDate = .distantPast
    }

    func exportVaultToken(passphrase: String) -> String? {
        guard let data = encodeVault() else { return nil }
        return AuthSyncService.shared.exportEncryptedVault(data, passphrase: passphrase)
    }

    func restoreVaultToken(_ token: String, passphrase: String) -> Bool {
        guard let data = AuthSyncService.shared.importEncryptedVault(token, passphrase: passphrase) else { return false }
        applyDecodedVault(from: data)
        saveVault(); return true
    }

    private func applyDecodedVaultIfNewer(from data: Data) {
        guard let decoded = try? JSONDecoder().decode(FraxPersistedVault.self, from: data) else { return }
        let candidateDate = decoded.savedAt ?? .distantPast
        let candidateHasData = !decoded.accounts.isEmpty || !decoded.transactions.isEmpty
        let localIsEmpty = accounts.isEmpty && transactions.isEmpty
        if localIsEmpty || (candidateHasData && candidateDate > lastLoadedVaultDate) {
            applyDecodedVault(from: data)
        }
    }

    private func applyDecodedVault(from data: Data) {
        guard let decoded = try? JSONDecoder().decode(FraxPersistedVault.self, from: data) else { return }
        accounts = decoded.accounts
        creditCards = decoded.creditCards ?? []
        transactions = decoded.transactions
        subscriptions = decoded.subscriptions
        categories = decoded.categories ?? DEFAULT_CATEGORIES
        assets = decoded.assets ?? []
        goals = decoded.goals ?? []
        budgets = decoded.budgets ?? []
        debts = decoded.debts ?? []
        installments = decoded.installments ?? []
        faceIDEnabled = decoded.faceIDEnabled
        pinEnabled = decoded.pinEnabled ?? false
        autoDetectEnabled = decoded.autoDetectEnabled
        hideBalances = decoded.hideBalances
        userProfile = decoded.userProfile
        profilePhotoData = decoded.profilePhotoData
        if let st = decoded.streak { streak = st }
        processedMutasiHashOrder = decoded.processedMutasiHashes ?? []
        processedMutasiHashes = Set(processedMutasiHashOrder)
        if let twins = decoded.recentTransferTwins {
            recentTransferTwins = twins
        } else if let legacy = decoded.legacyTransferTwins {
            recentTransferTwins = legacy.mapValues { [$0] }
        } else {
            recentTransferTwins = [:]
        }
        lastLoadedVaultDate = decoded.savedAt ?? Date()
    }

    // MARK: - Live Computed Wealth & Forecasting Metrics (Zero Hardcoded Numbers!)
    var totalBalance: Double { accounts.filter(\.isIncludedInTotal).reduce(0) { $0 + $1.balance } }
    var totalAssetsValue: Double { assets.reduce(0) { $0 + $1.currentValue } }
    var totalAssetsInvested: Double { assets.reduce(0) { $0 + $1.investedAmount } }
    var totalAssetsROI: Double { totalAssetsInvested > 0 ? ((totalAssetsValue - totalAssetsInvested) / totalAssetsInvested) * 100.0 : 0 }
    var totalPayableDebt: Double { debts.filter { $0.direction == .payable }.reduce(0) { $0 + $1.remaining } }
    var totalReceivableDebt: Double { debts.filter { $0.direction == .receivable }.reduce(0) { $0 + $1.remaining } }
    var totalCreditUsed: Double { creditCards.reduce(0) { $0 + $1.usedAmount } }
    var totalCreditLimit: Double { creditCards.reduce(0) { $0 + $1.creditLimit } }
    var monthlyInstallmentTotal: Double { installments.filter { $0.remainingMonths > 0 }.reduce(0) { $0 + $1.monthlyAmount } }
    var netWorth: Double { max(0, totalBalance + totalAssetsValue - totalCreditUsed - totalPayableDebt) }

    var totalIncome: Double { transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount } }
    var totalExpense: Double { transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount } }
    var monthlySubscriptionTotal: Double { subscriptions.reduce(0) { $0 + $1.amount } }

    var dailySafeToSpend: Double {
        let obligations = monthlySubscriptionTotal + monthlyInstallmentTotal
        let remaining = max(0, totalBalance - obligations)
        let daysLeft = max(1, 31 - Calendar.current.component(.day, from: Date()) + 1)
        return remaining / Double(daysLeft)
    }

    var dailyBurnRate: Double {
        let monthlyOut = max(totalExpense + monthlySubscriptionTotal + monthlyInstallmentTotal, 1_500_000)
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

    private static let weekdayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "EEE"
        return f
    }()

    private static let shortDayMonthFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "d/M"
        return f
    }()

    /// Real 7-day cashflow buckets computed directly from `transactions` (Zero per-frame DateFormatter allocation!)
    func cashflowBuckets(days: Int = 7) -> [CashflowBucket] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let fmt = days <= 7 ? Self.weekdayFormatter : Self.shortDayMonthFormatter

        return (0..<days).reversed().map { offset in
            let dayDate = cal.date(byAdding: .day, value: -offset, to: today) ?? today
            let nextDay = cal.date(byAdding: .day, value: 1, to: dayDate) ?? dayDate
            let dayTxs = transactions.filter { $0.timestamp >= dayDate && $0.timestamp < nextDay }
            let inc = dayTxs.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
            let exp = dayTxs.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
            let label = offset == 0 ? "Hari ini" : String(fmt.string(from: dayDate).prefix(3))
            return CashflowBucket(id: "\(offset)", label: label, income: inc, expense: exp)
        }
    }

    func spentForCategory(_ categoryName: String) -> Double {
        transactions
            .filter { $0.type == .expense && $0.category.localizedCaseInsensitiveContains(categoryName) }
            .reduce(0) { $0 + $1.amount }
    }

    var averageGoalProgress: Double {
        guard !goals.isEmpty else { return 0 }
        return goals.reduce(0) { $0 + $1.progress } / Double(goals.count)
    }

    var averageBudgetHealth: Double {
        guard !budgets.isEmpty else { return 1.0 }
        let ratios = budgets.map { b -> Double in
            let spent = spentForCategory(b.categoryName)
            return b.monthlyLimit > 0 ? max(0, 1.0 - (spent / b.monthlyLimit)) : 1.0
        }
        return ratios.reduce(0, +) / Double(ratios.count)
    }

    var wealthTierInfo: (badge: String, startLabel: String, remainingLabel: String, nextTier: String, progress: Double) {
        let val = netWorth
        if val >= 100_000_000 {
            let target = 1_000_000_000.0
            let prog = min(1.0, max(0.10, val / target))
            return ("Champion Lv.9", "Rp100M", "\(formatCompactIDR(max(0, target - val))) lagi", "Billionaire", prog)
        } else if val >= 10_000_000 {
            let target = 100_000_000.0
            let prog = min(1.0, max(0.12, (val - 10_000_000) / (target - 10_000_000)))
            return ("Champion Lv.7", "Rp10M", "\(formatCompactIDR(max(0, target - val))) lagi", "Sovereign", prog)
        } else {
            let target = 10_000_000.0
            let prog = min(1.0, max(0.08, val / target))
            return ("Builder Lv.3", "Rp0", "\(formatCompactIDR(max(0, target - val))) lagi", "Elite 10M", prog)
        }
    }

    var financialHealthScore: Int {
        var score = 35
        if savingsRatePercent >= 30 { score += 20 } else if savingsRatePercent >= 15 { score += 12 }
        if runwayDays >= 180 { score += 18 } else if runwayDays >= 60 { score += 10 }
        score += Int(averageGoalProgress * 12.0)
        let debtRatio = netWorth > 0 ? (totalCreditUsed + totalPayableDebt) / netWorth : 0
        if debtRatio < 0.15 { score += 15 } else if debtRatio < 0.35 { score += 8 }
        return min(100, score)
    }

    var financialHealthLabel: String {
        switch financialHealthScore {
        case 80...100: return "Sangat Sehat"
        case 60..<80: return "Cukup"
        default: return "Perlu Perhatian"
        }
    }

    // MARK: - Actions (Accounts, Cards, Assets, Goals, Budgets, Debts, Installments, Subs)
    func toggleHideBalances() { withAnimation(.easeInOut(duration: 0.2)) { hideBalances.toggle() }; saveVault() }

    func addAccount(name: String, preset: BankBrandPreset, finish: CardFinish, last4: String, balance: Double, designAssetId: String? = nil, customImageData: Data? = nil, includeInTotal: Bool = true) {
        let chosenAsset = designAssetId ?? preset.assetName
        let designMeta = FraxCardDesignCatalog.item(for: chosenAsset)
        let acc = WalletAccount(
            id: UUID(), name: name, institution: preset.name, type: preset.type, finish: finish,
            last4: last4, balance: balance,
            startHex: designMeta?.startHex ?? preset.startHex,
            endHex: designMeta?.endHex ?? preset.endHex,
            assetName: chosenAsset,
            networkBadge: preset.networkBadge, hasEmvChip: preset.hasEmvChip,
            customImageData: customImageData, isConnected: true, lastSyncedAt: Date(),
            includeInTotal: includeInTotal
        )
        withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) { accounts.append(acc) }
        saveVault()
    }

    func addCreditCard(bankLabel: String, cardTitle: String, last4: String, limit: Double, used: Double, dueInDays: Int, assetName: String) {
        let cc = CreditCardAccount(id: UUID(), bankLabel: bankLabel.uppercased(), cardTitle: cardTitle, last4: last4, usedAmount: used, creditLimit: limit, dueInDays: dueInDays, assetName: assetName)
        creditCards.append(cc); saveVault()
    }

    func payCreditCard(cardId: UUID, fromAccountId: UUID, amount: Double) {
        guard let ccIdx = creditCards.firstIndex(where: { $0.id == cardId }),
              let accIdx = accounts.firstIndex(where: { $0.id == fromAccountId }), amount > 0 else { return }
        creditCards[ccIdx].usedAmount = max(0, creditCards[ccIdx].usedAmount - amount)
        accounts[accIdx].balance = max(0, accounts[accIdx].balance - amount)
        transactions.insert(FinanceTransaction(id: UUID(), accountId: fromAccountId, title: "Bayar \(creditCards[ccIdx].cardTitle)", merchant: creditCards[ccIdx].cardTitle, amount: amount, type: .expense, category: "Bayar CC", timestamp: Date(), source: .manual, rawNotification: nil), at: 0)
        saveVault()
    }

    func addAsset(symbol: String, name: String, assetClass: AssetClass, invested: Double, current: Double, qty: String) {
        assets.append(AssetHolding(id: UUID(), symbol: symbol.uppercased(), name: name, assetClass: assetClass, investedAmount: invested, currentValue: current, quantityLabel: qty))
        saveVault()
    }

    func addGoal(title: String, target: Double, saved: Double, dateLabel: String, symbol: String) {
        goals.append(SavingsGoal(id: UUID(), title: title, targetAmount: target, savedAmount: saved, targetDateLabel: dateLabel, sfSymbol: symbol))
        saveVault()
    }

    func contributeToGoal(goalId: UUID, fromAccountId: UUID, amount: Double) {
        guard let gIdx = goals.firstIndex(where: { $0.id == goalId }),
              let accIdx = accounts.firstIndex(where: { $0.id == fromAccountId }), amount > 0 else { return }
        goals[gIdx].savedAmount += amount
        accounts[accIdx].balance = max(0, accounts[accIdx].balance - amount)
        transactions.insert(FinanceTransaction(id: UUID(), accountId: fromAccountId, title: "Setor \(goals[gIdx].title)", merchant: "Target Tabungan", amount: amount, type: .transfer, category: "Goals", timestamp: Date(), source: .manual, rawNotification: nil), at: 0)
        saveVault()
    }

    func setBudget(categoryName: String, limit: Double) {
        if let idx = budgets.firstIndex(where: { $0.categoryName.lowercased() == categoryName.lowercased() }) {
            budgets[idx].monthlyLimit = limit
        } else {
            budgets.append(CategoryBudget(id: UUID(), categoryName: categoryName, monthlyLimit: limit))
        }
        saveVault()
    }

    func addDebt(person: String, note: String, total: Double, due: String, direction: DebtDirection) {
        debts.append(DebtItem(id: UUID(), personName: person, note: note, totalAmount: total, paidAmount: 0, dueDateLabel: due, direction: direction))
        saveVault()
    }

    func recordDebtPayment(debtId: UUID, amount: Double) {
        guard let idx = debts.firstIndex(where: { $0.id == debtId }), amount > 0 else { return }
        debts[idx].paidAmount = min(debts[idx].totalAmount, debts[idx].paidAmount + amount)
        saveVault()
    }

    func addInstallment(title: String, provider: String, monthly: Double, paid: Int, total: Int, billingDay: Int) {
        installments.append(InstallmentItem(id: UUID(), title: title, provider: provider, monthlyAmount: monthly, paidMonths: paid, totalMonths: total, billingDay: billingDay))
        saveVault()
    }

    func payInstallmentMonth(installmentId: UUID, fromAccountId: UUID) {
        guard let idx = installments.firstIndex(where: { $0.id == installmentId }),
              installments[idx].paidMonths < installments[idx].totalMonths,
              let accIdx = accounts.firstIndex(where: { $0.id == fromAccountId }) else { return }
        let amt = installments[idx].monthlyAmount
        installments[idx].paidMonths += 1
        accounts[accIdx].balance = max(0, accounts[accIdx].balance - amt)
        transactions.insert(FinanceTransaction(id: UUID(), accountId: fromAccountId, title: "Cicilan \(installments[idx].title)", merchant: installments[idx].provider, amount: amt, type: .expense, category: "Cicilan", timestamp: Date(), source: .manual, rawNotification: nil), at: 0)
        saveVault()
    }

    func addCategory(name: String, sfSymbol: String, kind: TransactionType) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        categories.append(CategoryItem(id: UUID(), name: clean, sfSymbol: sfSymbol.isEmpty ? "tag.fill" : sfSymbol, kind: kind))
        saveVault()
    }

    func deleteCategory(id: UUID) {
        categories.removeAll { $0.id == id }
        saveVault()
    }

    func toggleSubscriptionAutoRenew(id: UUID) {
        guard let idx = subscriptions.firstIndex(where: { $0.id == id }) else { return }
        subscriptions[idx].isAutoRenew.toggle()
        saveVault()
    }

    func updateCardStyle(accountId: UUID, finish: CardFinish?, startHex: String?, endHex: String?, imageData: Data?, designAssetId: String? = nil) {
        guard let idx = accounts.firstIndex(where: { $0.id == accountId }) else { return }
        if let finish { accounts[idx].finish = finish }
        if let designAssetId {
            accounts[idx].assetName = designAssetId
            accounts[idx].finish = .brand
        }
        if let startHex, let endHex { accounts[idx].startHex = startHex; accounts[idx].endHex = endHex }
        accounts[idx].customImageData = imageData
        saveVault()
    }

    /// Full Card Editor (called from Edit Mode on Floating Card)
    func updateAccount(
        accountId: UUID,
        name: String,
        institution: String,
        type: AccountType,
        last4: String,
        balance: Double,
        assetName: String,
        startHex: String,
        endHex: String,
        networkBadge: String,
        hasEmvChip: Bool,
        customImageData: Data?
    ) {
        guard let idx = accounts.firstIndex(where: { $0.id == accountId }) else { return }
        accounts[idx].name = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? accounts[idx].name : name
        accounts[idx].institution = institution
        accounts[idx].type = type
        accounts[idx].last4 = last4.isEmpty ? "0000" : String(last4.filter(\.isNumber).suffix(4))
        accounts[idx].balance = max(0, balance)
        accounts[idx].assetName = assetName
        accounts[idx].startHex = startHex
        accounts[idx].endHex = endHex
        accounts[idx].networkBadge = networkBadge
        accounts[idx].hasEmvChip = hasEmvChip
        accounts[idx].customImageData = customImageData
        accounts[idx].lastSyncedAt = Date()
        saveVault()
    }

    /// Delete Card (ONLY exposed inside Edit Card Mode!)
    func deleteAccount(id: UUID) {
        accounts.removeAll { $0.id == id }
        saveVault()
    }

    /// Toggle whether a card's balance counts toward Total Saldo (Kelola Dompet eye button!)
    func toggleIncludeInTotal(accountId: UUID) {
        guard let idx = accounts.firstIndex(where: { $0.id == accountId }) else { return }
        let nextVal = !accounts[idx].isIncludedInTotal
        accounts[idx].includeInTotal = nextVal
        saveVault()
        let msg = nextVal ? "Saldo dimasukkan ke total" : "Saldo dikecualikan dari total"
        lastCapturedToast = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) { [weak self] in
            if self?.lastCapturedToast == msg { self?.lastCapturedToast = nil }
        }
    }

    /// Reorder stacked wallet cards (Kelola Dompet drag-to-reorder!)
    func moveAccounts(from source: IndexSet, to destination: Int) {
        accounts.move(fromOffsets: source, toOffset: destination)
        saveVault()
    }

    private static let dayKeyFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    private static let dayMonthLabelFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "d MMM"
        return f
    }()

    /// Upload / Change / Remove User Profile Photo (Persisted in Vault across devices!)
    func updateProfilePhoto(_ data: Data?) {
        profilePhotoData = data
        saveVault()
    }

    /// Automatic Daily Streak Check-In & XP Level Progression!
    func recordDailyStreakActivity(xpBonus: Int = 25, deferSave: Bool = false) {
        guard !ProcessInfo.processInfo.arguments.contains("-UITestShowcase") else { return }
        let cal = Calendar.current
        let today = Date()
        let todayKey = Self.dayKeyFormatter.string(from: today)
        let weekdaySun1 = cal.component(.weekday, from: today) // 1=Sun, 2=Mon...7=Sat
        let mon1 = weekdaySun1 == 1 ? 7 : weekdaySun1 - 1

        if streak.lastActiveDayKey == todayKey {
            streak.xp += xpBonus
            if !streak.activeWeekdays.contains(mon1) { streak.activeWeekdays.append(mon1) }
            if !deferSave { saveVault() }
            return
        }

        if let prevDate = Self.dayKeyFormatter.date(from: streak.lastActiveDayKey),
           let diff = cal.dateComponents([.day], from: cal.startOfDay(for: prevDate), to: cal.startOfDay(for: today)).day {
            if diff == 1 {
                streak.currentStreak += 1
            } else if diff > 1 {
                streak.currentStreak = 1
                streak.activeWeekdays = []
            }
        } else {
            streak.currentStreak = max(1, streak.currentStreak)
        }

        streak.longestStreak = max(streak.longestStreak, streak.currentStreak)
        streak.totalCheckIns += 1
        streak.xp += xpBonus + 50
        streak.lastActiveDayKey = todayKey
        if !streak.activeWeekdays.contains(mon1) {
            streak.activeWeekdays.append(mon1)
        }
        if !deferSave { saveVault() }
    }

    /// Detailed Per-Card Monthly (30-Day Dense!) Income & Expense Metrics — Powers 180° Flipped Card Back!
    func accountMetrics(for accountId: UUID) -> AccountCardMetrics {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let monthStart = cal.date(byAdding: .day, value: -29, to: today) ?? today
        let cardTxs = transactions.filter { $0.accountId == accountId }
        let monthTxs = cardTxs.filter { $0.timestamp >= monthStart }
        let inc = monthTxs.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
        let exp = monthTxs.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }

        let fmt = Self.dayMonthLabelFormatter
        let buckets: [CashflowBucket] = (0..<30).reversed().map { offset in
            let day = cal.date(byAdding: .day, value: -offset, to: today) ?? today
            let nextDay = cal.date(byAdding: .day, value: 1, to: day) ?? day
            let dayTxs = monthTxs.filter { $0.timestamp >= day && $0.timestamp < nextDay }
            let dInc = dayTxs.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
            let dExp = dayTxs.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
            let label = offset == 0 ? "Hari ini" : fmt.string(from: day)
            return CashflowBucket(id: "\(accountId.uuidString)_\(offset)", label: label, income: dInc, expense: dExp)
        }

        return AccountCardMetrics(
            totalIncome: inc,
            totalExpense: exp,
            netFlow: inc - exp,
            dailyBuckets: buckets,
            recentTransactions: Array(cardTxs.prefix(3))
        )
    }

    func addTransaction(accountId: UUID, merchant: String, amount: Double, type: TransactionType, category: String, source: TransactionSource, note: String? = nil, date: Date = Date(), deferSave: Bool = false) {
        guard let idx = accounts.firstIndex(where: { $0.id == accountId }) else { return }
        let tx = FinanceTransaction(id: UUID(), accountId: accountId, title: merchant, merchant: merchant, amount: amount, type: type, category: category, timestamp: date, source: source, rawNotification: note)
        transactions.insert(tx, at: 0)
        let delta = type == .income ? amount : -amount
        accounts[idx].balance = max(0, accounts[idx].balance + delta)
        accounts[idx].lastSyncedAt = Date()
        recordDailyStreakActivity(xpBonus: 25, deferSave: true)
        if !deferSave { saveVault() }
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
        transactions.remove(at: txIdx)
        saveVault()
    }

    func transferFunds(from fromId: UUID, to toId: UUID, amount: Double, date: Date = Date()) {
        guard fromId != toId, let fromIdx = accounts.firstIndex(where: { $0.id == fromId }), let toIdx = accounts.firstIndex(where: { $0.id == toId }), amount > 0 else { return }
        accounts[fromIdx].balance = max(0, accounts[fromIdx].balance - amount)
        accounts[toIdx].balance += amount
        transactions.insert(FinanceTransaction(id: UUID(), accountId: fromId, title: "Transfer ke \(accounts[toIdx].institution)", merchant: accounts[toIdx].institution, amount: amount, type: .transfer, category: "Transfer", timestamp: date, source: .manual, rawNotification: nil), at: 0)
        recordDailyStreakActivity(xpBonus: 15)
        saveVault()
    }

    /// Ensures vault & accounts are ALWAYS freshly loaded when iOS wakes Frax headless in background (Shortcuts / DND / Locked Screen!)
    func ensureVaultLoadedForBackgroundIntent() {
        if currentUser == nil, let session = AuthSyncService.shared.currentSession() {
            currentUser = session
        }
        guard currentUser != nil else { return }
        if let data = try? Data(contentsOf: vaultURL) {
            applyDecodedVaultIfNewer(from: data)
        }
        if accounts.isEmpty {
            loadVault()
        }
    }

    /// Refreshes in-memory state when app returns to foreground so headless background Shortcut updates appear instantly!
    func refreshFromDiskIfNewer() {
        guard !ProcessInfo.processInfo.arguments.contains("-UITestShowcase"), currentUser != nil else { return }
        if let data = try? Data(contentsOf: vaultURL) {
            applyDecodedVaultIfNewer(from: data)
        }
    }

    /// Smart Foreground Clipboard Check: offers 1-tap banner ONLY when unlocked & onboarded!
    func inspectClipboardForPendingMutasi() {
        let isLocked = (faceIDEnabled || (pinEnabled && FraxPinVault.hasPin)) && !isBiometricUnlocked
        guard autoDetectEnabled, currentUser != nil, !needsOnboarding, !isLocked,
              !ProcessInfo.processInfo.arguments.contains("-UITestShowcase") else { return }
        guard UIPasteboard.general.hasStrings,
              let raw = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines),
              raw.count >= 12, raw.count <= 600 else { return }
        guard raw != lastCheckedClipboardHash else { return }
        lastCheckedClipboardHash = raw
        if let parsed = EmailMutasiParser.parse(raw),
           !processedMutasiHashes.contains(parsed.dedupHash) {
            let now = Date()
            if let twin = parsed.transferTwinKey {
                let expectedKey = "expect|\(parsed.type.rawValue)|\(twin)"
                if let timestamps = recentTransferTwins[expectedKey], timestamps.contains(where: { now.timeIntervalSince($0) < 300 }) {
                    return
                }
            }
            pendingClipboardMutasi = (parsed, raw)
        }
    }

    private func recordProcessedHash(_ hash: String) {
        guard !hash.isEmpty, !processedMutasiHashes.contains(hash) else { return }
        processedMutasiHashes.insert(hash)
        processedMutasiHashOrder.append(hash)
        if processedMutasiHashOrder.count > 300 {
            let overflow = processedMutasiHashOrder.count - 300
            let evicted = processedMutasiHashOrder.prefix(overflow)
            processedMutasiHashOrder.removeFirst(overflow)
            for h in evicted { processedMutasiHashes.remove(h) }
        }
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
            // Prefer exact last4 + institution family match so destination "ke rek ****3319" never collides with another bank's card
            if hasValidTarget,
               let exact = accounts.enumerated().first(where: {
                   $0.offset != excludedIdx
                       && $0.element.last4 == last4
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
        // Exact canonical family equality on institution first (NEVER .contains() so "danamon" NEVER matches "dana"!)
        for (i, acc) in accounts.enumerated() where i != excludedIdx {
            let instFam = EmailMutasiParser.canonicalFamily(acc.institution)
            if !instFam.isEmpty && instFam == targetFamily {
                return i
            }
        }
        // Fallback to card name exact family equality ONLY for non-"dana" targets (so custom wallet "Dana Darurat" never steals DANA!)
        if targetFamily != "dana" {
            for (i, acc) in accounts.enumerated() where i != excludedIdx {
                let nameFam = EmailMutasiParser.canonicalFamily(acc.name)
                if !nameFam.isEmpty && nameFam == targetFamily {
                    return i
                }
            }
        }
        return nil
    }

    /// Dual-Wallet Aware Mutation Ingestion (Handles DANA -> ShopeePay in 1 OR 2 Notifications, ZERO Double-Count, Safe in Silent/DND!)
    @discardableResult
    func ingestParsedMutasi(_ parsed: ParsedMutasi, rawText: String, source: TransactionSource = .autoDetect, immediateSave: Bool = false) -> Bool {
        ensureVaultLoadedForBackgroundIntent()
        guard autoDetectEnabled, !accounts.isEmpty else { return false }

        let now = Date()
        recentTransferTwins = recentTransferTwins.compactMapValues { dates in
            let fresh = dates.filter { now.timeIntervalSince($0) < 300 }
            return fresh.isEmpty ? nil : fresh
        }

        if !parsed.dedupHash.isEmpty && processedMutasiHashes.contains(parsed.dedupHash) {
            return false
        }
        // 1-to-1 FIFO Directional Twin Dedup (supports rapid back-to-back identical transfers before twin alerts arrive!):
        if let twinKey = parsed.transferTwinKey {
            let incomingExpectKey = "expect|\(parsed.type.rawValue)|\(twinKey)"
            if var queue = recentTransferTwins[incomingExpectKey], !queue.isEmpty {
                queue.removeFirst()
                if queue.isEmpty {
                    recentTransferTwins.removeValue(forKey: incomingExpectKey)
                } else {
                    recentTransferTwins[incomingExpectKey] = queue
                }
                recordProcessedHash(parsed.dedupHash)
                if immediateSave { saveVault(immediate: true) }
                return false
            }
        }

        // Priority 1: Match primary institution (by last4 or exact canonical brand family)
        let matchedPrimaryIdx = findAccountIndex(matching: parsed.institution, last4: parsed.accountLast4)
        // Priority 2: Match counterparty institution (e.g. "Shopee Pay" in "DANA: Transfer ke ShopeePay Rp50.000")
        let matchedCounterpartyIdx: Int? = parsed.counterpartyInstitution.flatMap { cp in
            findAccountIndex(matching: cp, excluding: matchedPrimaryIdx)
        }

        // CASE A — DUAL-WALLET TRANSFER: User owns BOTH source & destination wallets (e.g. DANA & ShopeePay!)
        if let idx = matchedPrimaryIdx, let cpIdx = matchedCounterpartyIdx, cpIdx != idx {
            recordProcessedHash(parsed.dedupHash)
            let fromIdx = parsed.type == .expense ? idx : cpIdx
            let toIdx = parsed.type == .expense ? cpIdx : idx
            let fromAcc = accounts[fromIdx]
            let toAcc = accounts[toIdx]

            accounts[fromIdx].balance = max(0, accounts[fromIdx].balance - parsed.amount)
            accounts[fromIdx].lastSyncedAt = now
            accounts[toIdx].balance += parsed.amount
            accounts[toIdx].lastSyncedAt = now

            // Record both sides cleanly so BOTH DANA & ShopeePay activity feeds & 30-day charts reflect the real move!
            transactions.insert(
                FinanceTransaction(
                    id: UUID(), accountId: fromAcc.id,
                    title: "Transfer ke \(toAcc.institution)", merchant: "Ke \(toAcc.institution)",
                    amount: parsed.amount, type: .expense, category: "Transfer",
                    timestamp: now, source: source, rawNotification: rawText
                ),
                at: 0
            )
            transactions.insert(
                FinanceTransaction(
                    id: UUID(), accountId: toAcc.id,
                    title: "Masuk dari \(fromAcc.institution)", merchant: "Dari \(fromAcc.institution)",
                    amount: parsed.amount, type: .income, category: "Transfer",
                    timestamp: now, source: source, rawNotification: rawText
                ),
                at: 0
            )

            recordExpectedTwin(for: parsed, at: now)
            recordDailyStreakActivity(xpBonus: 25, deferSave: true)
            saveVault(immediate: immediateSave)

            let toastMsg = "\(fromAcc.institution) → \(toAcc.institution) · \(formatIDR(parsed.amount)) tercatat"
            showToast(toastMsg)
            return true
        }

        // CASE B — ONLY COUNTERPARTY WALLET IS OWNED (e.g. "DANA: Transfer Rp50.000 ke ShopeePay", user only tracks ShopeePay)
        if matchedPrimaryIdx == nil, let cpIdx = matchedCounterpartyIdx {
            recordProcessedHash(parsed.dedupHash)
            let invertedType: TransactionType = parsed.type == .expense ? .income : .expense
            let merchantLabel = invertedType == .income ? "Dari \(parsed.institution)" : "Ke \(parsed.institution)"
            addTransaction(accountId: accounts[cpIdx].id, merchant: merchantLabel, amount: parsed.amount, type: invertedType, category: "Transfer", source: source, note: rawText, deferSave: true)
            recordExpectedTwin(for: parsed, at: now)
            saveVault(immediate: immediateSave)
            let sign = invertedType == .income ? "+" : "-"
            showToast("\(merchantLabel) · \(sign)\(formatIDR(parsed.amount)) (\(accounts[cpIdx].institution))")
            return true
        }

        // CASE C — SINGLE-WALLET TRANSACTION (primary wallet matched, or fallback to first wallet if unrecognized institution)
        guard let idx = matchedPrimaryIdx ?? (accounts.isEmpty ? nil : 0) else { return false }
        recordProcessedHash(parsed.dedupHash)
        addTransaction(accountId: accounts[idx].id, merchant: parsed.merchant, amount: parsed.amount, type: parsed.type, category: parsed.category, source: source, note: rawText, deferSave: true)
        recordExpectedTwin(for: parsed, at: now)
        saveVault(immediate: immediateSave)
        let sign = parsed.type == .income ? "+" : "-"
        showToast("\(parsed.merchant) · \(sign)\(formatIDR(parsed.amount)) (\(accounts[idx].institution))")
        return true
    }

    private func showToast(_ msg: String) {
        lastCapturedToast = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.8) { [weak self] in
            if self?.lastCapturedToast == msg {
                self?.lastCapturedToast = nil
            }
        }
    }

    func addSubscription(name: String, provider: String, category: SubscriptionCategory, amount: Double, billingDay: Int, accountId: UUID, isAutoRenew: Bool) {
        let symbol = category == .ai ? "sparkles" : (category == .internet ? "wifi" : (category == .streaming ? "tv.fill" : "bolt.fill"))
        let hex = category == .ai ? "121316" : (category == .internet ? "1E293B" : (category == .streaming ? "991B1B" : "C9A24D"))
        let item = SubscriptionItem(id: UUID(), name: name, provider: provider, category: category, amount: amount, billingDay: billingDay, accountId: accountId, isAutoRenew: isAutoRenew, sfSymbol: symbol, accentHex: hex)
        subscriptions.append(item)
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
            return "Safe-to-Spend harianmu \(formatIDR(dailySafeToSpend)) dengan sisa runway \(runwayDays) hari (setelah tagihan \(formatIDR(monthlySubscriptionTotal)) & cicilan \(formatIDR(monthlyInstallmentTotal)))."
        }
        if q.contains("tagihan") || q.contains("langganan") {
            if let next = subscriptions.sorted(by: { $0.billingDay < $1.billingDay }).first {
                return "Total langganan \(formatIDR(monthlySubscriptionTotal))/bln. Terdekat: \(next.name) tanggal \(next.billingDay) (\(formatIDR(next.amount)))."
            }
            return "Belum ada langganan rutin tercatat."
        }
        if q.contains("goal") || q.contains("target") {
            return "Kamu punya \(goals.count) target aktif dengan rata-rata progres \(Int(averageGoalProgress * 100))%."
        }
        if q.contains("cicilan") || q.contains("hutang") {
            return "Total cicilan bulanan \(formatIDR(monthlyInstallmentTotal)) di \(installments.count) kontrak. Hutang berjalan \(formatIDR(totalPayableDebt)), piutang \(formatIDR(totalReceivableDebt))."
        }
        return "Kekayaan bersih Frax: \(formatIDR(netWorth)) (Kas \(formatCompactIDR(totalBalance)) + Investasi \(formatCompactIDR(totalAssetsValue)), ROI \(String(format: "+%.1f%%", totalAssetsROI))). Skor kesehatan: \(financialHealthScore)/100."
    }

    func sendChatMessage(_ text: String) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        chatMessages.append(ChatMessage(id: UUID(), isUser: true, text: clean, timestamp: Date()))
        chatMessages.append(ChatMessage(id: UUID(), isUser: false, text: askFraxAI(clean), timestamp: Date()))
    }

    func resetChat() {
        chatMessages = [ChatMessage(id: UUID(), isUser: false, text: "Halo! Saya Frax AI, asisten keuanganmu. Tanyakan tentang net worth, budget, target tabungan, atau cicilanmu.", timestamp: Date())]
    }

    func setFaceIDEnabled(_ enabled: Bool) { faceIDEnabled = enabled; saveVault() }
    func setPinEnabled(_ enabled: Bool) { pinEnabled = enabled; saveVault() }
    func setAutoDetectEnabled(_ enabled: Bool) { autoDetectEnabled = enabled; saveVault(immediate: true) }
    func resetAllData() {
        accounts = []; creditCards = []; transactions = []; subscriptions = []
        assets = []; goals = []; budgets = []; debts = []; installments = []
        pendingClipboardMutasi = nil; lastCheckedClipboardHash = ""
        processedMutasiHashOrder = []; processedMutasiHashes = []; recentTransferTwins = [:]
        saveVault(immediate: true)
    }

    private func encodeVault() -> Data? {
        try? JSONEncoder().encode(FraxPersistedVault(
            accounts: accounts, creditCards: creditCards, transactions: transactions,
            subscriptions: subscriptions, categories: categories, assets: assets, goals: goals,
            budgets: budgets, debts: debts, installments: installments, faceIDEnabled: faceIDEnabled,
            pinEnabled: pinEnabled, autoDetectEnabled: autoDetectEnabled, hideBalances: hideBalances,
            userProfile: userProfile, profilePhotoData: profilePhotoData, streak: streak,
            savedAt: Date(), processedMutasiHashes: Array(processedMutasiHashOrder.suffix(300)),
            recentTransferTwins: recentTransferTwins, legacyTransferTwins: nil
        ))
    }

    private func saveVault(immediate: Bool = false) {
        guard !ProcessInfo.processInfo.arguments.contains("-UITestShowcase"), let data = encodeVault() else { return }
        lastLoadedVaultDate = Date()
        var url = vaultURL
        let session = currentUser
        let accCount = accounts.count
        let txCount = transactions.count

        let persistBlock = {
            // completeFileProtectionUntilFirstUserAuthentication keeps hardware encryption at rest
            // while ALLOWING background iOS Shortcuts AppIntents to read/write in Silent Mode, DND & Locked Screen!
            try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            var rv = URLResourceValues()
            rv.isExcludedFromBackup = true
            try? url.setResourceValues(rv)
            if let session {
                AuthSyncService.shared.saveAccountSummary(
                    email: session.email,
                    displayName: session.displayName,
                    accountCount: accCount,
                    txCount: txCount
                )
                _ = AuthSyncService.shared.syncAccountCloudVault(data, session: session)
            }
        }

        if immediate {
            // Synchronous zero-loss flush on logout or app background
            vaultIOQueue.sync { persistBlock() }
        } else {
            // Off-main serial background persistence — ZERO UI frame drops on tap/toggle!
            vaultIOQueue.async { persistBlock() }
        }

        if let session {
            Task.detached(priority: .utility) {
                let banner = await AuthSyncService.shared.pushCloudBackup(data, session: session)
                await MainActor.run { [weak self] in
                    self?.lastSyncBanner = banner
                }
            }
        }
    }

    private func loadVault() {
        if let data = try? Data(contentsOf: vaultURL) {
            applyDecodedVault(from: data)
        }
        if let session = currentUser {
            if let docData = AuthSyncService.shared.pullDocumentsEncryptedVault(email: session.email, passwordHash: session.passwordHash) {
                applyDecodedVaultIfNewer(from: docData)
            }
            if let cloudData = AuthSyncService.shared.pullAccountCloudVault(email: session.email, passwordHash: session.passwordHash) {
                applyDecodedVaultIfNewer(from: cloudData)
            }
        }
    }
}
