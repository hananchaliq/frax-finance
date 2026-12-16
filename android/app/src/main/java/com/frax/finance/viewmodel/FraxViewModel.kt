package com.frax.finance.viewmodel

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.frax.finance.model.*
import com.frax.finance.services.FraxRealtimeBus
import com.frax.finance.services.FraxVaultService
import com.frax.finance.services.ParsedMutasi
import com.frax.finance.services.ReminderService
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

data class WealthTierInfo(
    val badge: String,
    val startLabel: String,
    val remainingLabel: String,
    val nextTier: String,
    val progress: Float
)

data class FraxUiState(
    val user: FraxUserSession? = null,
    val isBiometricUnlocked: Boolean = true,
    val accounts: List<WalletAccount> = emptyList(),
    val creditCards: List<CreditCardAccount> = emptyList(),
    val transactions: List<FinanceTransaction> = emptyList(),
    val subscriptions: List<SubscriptionItem> = emptyList(),
    val categories: List<CategoryItem> = DEFAULT_CATEGORIES,
    val assets: List<AssetHolding> = emptyList(),
    val goals: List<SavingsGoal> = emptyList(),
    val budgets: List<CategoryBudget> = emptyList(),
    val debts: List<DebtItem> = emptyList(),
    val installments: List<InstallmentItem> = emptyList(),
    val chatMessages: List<ChatMessage> = listOf(
        ChatMessage(isUser = false, text = "Halo! Saya Frax AI, asisten keuanganmu. Tanyakan tentang net worth, budget, target tabungan, atau cicilanmu.")
    ),
    val hideBalances: Boolean = false,
    val faceIdEnabled: Boolean = false,
    val pinEnabled: Boolean = false,
    val autoDetectEnabled: Boolean = true,
    val syncStatus: String? = null
) {
    val totalBalance: Double get() = accounts.sumOf { it.balance }
    val totalAssetsValue: Double get() = assets.sumOf { it.currentValue }
    val totalAssetsInvested: Double get() = assets.sumOf { it.investedAmount }
    val totalAssetsROI: Double get() = if (totalAssetsInvested > 0) ((totalAssetsValue - totalAssetsInvested) / totalAssetsInvested) * 100.0 else 0.0
    val totalPayableDebt: Double get() = debts.filter { it.direction == DebtDirection.PAYABLE }.sumOf { it.remaining }
    val totalReceivableDebt: Double get() = debts.filter { it.direction == DebtDirection.RECEIVABLE }.sumOf { it.remaining }
    val totalCreditUsed: Double get() = creditCards.sumOf { it.usedAmount }
    val totalCreditLimit: Double get() = creditCards.sumOf { it.creditLimit }
    val monthlyInstallmentTotal: Double get() = installments.filter { it.remainingMonths > 0 }.sumOf { it.monthlyAmount }
    val netWorth: Double get() = (totalBalance + totalAssetsValue - totalCreditUsed - totalPayableDebt).coerceAtLeast(0.0)

    val totalIncome: Double get() = transactions.filter { it.type == TransactionType.INCOME }.sumOf { it.amount }
    val totalExpense: Double get() = transactions.filter { it.type == TransactionType.EXPENSE }.sumOf { it.amount }
    val monthlySubTotal: Double get() = subscriptions.sumOf { it.amount }

    val dailySafeToSpend: Double get() {
        val rem = (totalBalance - monthlySubTotal - monthlyInstallmentTotal).coerceAtLeast(0.0)
        val daysLeft = (31 - Calendar.getInstance().get(Calendar.DAY_OF_MONTH) + 1).coerceAtLeast(1)
        return rem / daysLeft
    }

    val dailyBurnRate: Double get() = maxOf(totalExpense + monthlySubTotal + monthlyInstallmentTotal, 1_500_000.0) / 30.0
    val runwayDays: Int get() = if (dailyBurnRate > 0) (totalBalance / dailyBurnRate).toInt().coerceIn(0, 99999) else 365
    val savingsRatePercent: Int get() = if (totalIncome > 0) (((totalIncome - totalExpense).coerceAtLeast(0.0) / totalIncome) * 100.0).toInt() else if (totalBalance > 0) 100 else 0

    fun spentForCategory(cat: String): Double =
        transactions.filter { it.type == TransactionType.EXPENSE && it.category.contains(cat, ignoreCase = true) }.sumOf { it.amount }

    val averageGoalProgress: Float get() = if (goals.isEmpty()) 0f else goals.map { it.progress }.average().toFloat()

    val averageBudgetHealth: Float get() {
        if (budgets.isEmpty()) return 1f
        return budgets.map { b ->
            val spent = spentForCategory(b.categoryName)
            if (b.monthlyLimit > 0) (1.0 - spent / b.monthlyLimit).coerceAtLeast(0.0) else 1.0
        }.average().toFloat()
    }

    fun cashflowBuckets(days: Int = 7): List<CashflowBucket> {
        val cal = Calendar.getInstance()
        cal.set(Calendar.HOUR_OF_DAY, 0); cal.set(Calendar.MINUTE, 0); cal.set(Calendar.SECOND, 0); cal.set(Calendar.MILLISECOND, 0)
        val todayStart = cal.timeInMillis
        val dayMs = 86_400_000L
        val fmt = SimpleDateFormat(if (days <= 7) "EEE" else "d/M", Locale("id", "ID"))

        return (days - 1 downTo 0).map { offset ->
            val start = todayStart - offset * dayMs
            val end = start + dayMs
            val dayTxs = transactions.filter { it.timestampMillis in start until end }
            val inc = dayTxs.filter { it.type == TransactionType.INCOME }.sumOf { it.amount }
            val exp = dayTxs.filter { it.type == TransactionType.EXPENSE }.sumOf { it.amount }
            val label = if (offset == 0) "Hari ini" else fmt.format(Date(start)).take(3)
            CashflowBucket(id = "$offset", label = label, income = inc, expense = exp)
        }
    }

    val wealthTierInfo: WealthTierInfo get() = when {
        netWorth >= 100_000_000.0 -> {
            val target = 1_000_000_000.0
            WealthTierInfo("Champion Lv.9", "Rp100M", "${formatCompactIDR((target - netWorth).coerceAtLeast(0.0))} lagi", "Billionaire", (netWorth / target).toFloat().coerceIn(0.10f, 1f))
        }
        netWorth >= 10_000_000.0 -> {
            val target = 100_000_000.0
            WealthTierInfo("Champion Lv.7", "Rp10M", "${formatCompactIDR((target - netWorth).coerceAtLeast(0.0))} lagi", "Sovereign", ((netWorth - 10_000_000.0) / (target - 10_000_000.0)).toFloat().coerceIn(0.12f, 1f))
        }
        else -> {
            val target = 10_000_000.0
            WealthTierInfo("Builder Lv.3", "Rp0", "${formatCompactIDR((target - netWorth).coerceAtLeast(0.0))} lagi", "Elite 10M", (netWorth / target).toFloat().coerceIn(0.08f, 1f))
        }
    }

    val financialHealthScore: Int get() {
        var score = 35
        if (savingsRatePercent >= 30) score += 20 else if (savingsRatePercent >= 15) score += 12
        if (runwayDays >= 180) score += 18 else if (runwayDays >= 60) score += 10
        score += (averageGoalProgress * 12f).toInt()
        val debtRatio = if (netWorth > 0) (totalCreditUsed + totalPayableDebt) / netWorth else 0.0
        if (debtRatio < 0.15) score += 15 else if (debtRatio < 0.35) score += 8
        return score.coerceAtMost(100)
    }

    val financialHealthLabel: String get() = when {
        financialHealthScore >= 80 -> "Sangat Sehat"
        financialHealthScore >= 60 -> "Cukup"
        else -> "Perlu Perhatian"
    }
}

class FraxViewModel(application: Application) : AndroidViewModel(application) {
    val vault = FraxVaultService(application)
    private val _state = MutableStateFlow(FraxUiState())
    val state = _state.asStateFlow()
    private var isCiShowcase = false

    init {
        val user = vault.currentSession()
        _state.value = _state.value.copy(user = user)
        if (user != null) loadVault(user.email)
        viewModelScope.launch {
            FraxRealtimeBus.events.collect { (parsed, raw) ->
                if (_state.value.autoDetectEnabled) ingestParsedMutasi(parsed, raw, TransactionSource.AUTO_DETECT)
            }
        }
    }

    fun enableCiShowcase() {
        if (isCiShowcase) return
        isCiShowcase = true
        val p1 = ALL_ACCOUNT_PRESETS[1]
        val p2 = ALL_ACCOUNT_PRESETS[3]
        val p3 = ALL_ACCOUNT_PRESETS[9]
        val p4 = ALL_ACCOUNT_PRESETS[21]
        val a1 = WalletAccount(name = "Prioritas", institution = p1.name, type = p1.type, last4 = "4821", balance = 18_500_000.0, startHex = p1.startHex, endHex = p1.endHex, assetName = p1.assetName, networkBadge = p1.networkBadge, hasEmvChip = p1.hasEmvChip)
        val a2 = WalletAccount(name = "Tabungan Emas", institution = p2.name, type = p2.type, last4 = "9012", balance = 7_250_000.0, startHex = p2.startHex, endHex = p2.endHex, assetName = p2.assetName, networkBadge = p2.networkBadge, hasEmvChip = p2.hasEmvChip)
        val a3 = WalletAccount(name = "Tabungan Syariah", institution = p3.name, type = p3.type, last4 = "7734", balance = 4_840_000.0, startHex = p3.startHex, endHex = p3.endHex, assetName = p3.assetName, networkBadge = p3.networkBadge, hasEmvChip = p3.hasEmvChip)
        val a4 = WalletAccount(name = "ShopeePay", institution = p4.name, type = p4.type, last4 = "3319", balance = 960_000.0, startHex = p4.startHex, endHex = p4.endHex, assetName = p4.assetName, networkBadge = p4.networkBadge, hasEmvChip = p4.hasEmvChip)
        val ccs = listOf(
            CreditCardAccount(bankLabel = "BCA PLATINUM", cardTitle = "BCA Platinum", last4 = "8842", usedAmount = 2_450_000.0, creditLimit = 30_000_000.0, dueInDays = 16, assetName = "card_bca_tahapan"),
            CreditCardAccount(bankLabel = "MANDIRI PRIORITAS", cardTitle = "Mandiri Signature", last4 = "4019", usedAmount = 1_120_000.0, creditLimit = 25_000_000.0, dueInDays = 9, assetName = "card_mandiri_platinum")
        )
        val assets = listOf(
            AssetHolding(symbol = "BBCA", name = "Bank Central Asia Tbk", assetClass = AssetClass.STOCK, investedAmount = 9_200_000.0, currentValue = 10_850_000.0, quantityLabel = "10 Lot"),
            AssetHolding(symbol = "ANTM", name = "Emas Antam 24K", assetClass = AssetClass.GOLD, investedAmount = 6_800_000.0, currentValue = 8_250_000.0, quantityLabel = "5 Gram"),
            AssetHolding(symbol = "BTC", name = "Bitcoin Vault", assetClass = AssetClass.CRYPTO, investedAmount = 4_500_000.0, currentValue = 5_900_000.0, quantityLabel = "0.0042 BTC"),
            AssetHolding(symbol = "DEP", name = "Deposito Berjangka 5.5%", assetClass = AssetClass.DEPOSIT, investedAmount = 5_000_000.0, currentValue = 5_275_000.0, quantityLabel = "6 Bulan")
        )
        val goals = listOf(
            SavingsGoal(title = "Dana Darurat 12 Bulan", targetAmount = 30_000_000.0, savedAmount = 21_500_000.0, targetDateLabel = "Des 2026"),
            SavingsGoal(title = "MacBook Pro M4", targetAmount = 26_000_000.0, savedAmount = 16_400_000.0, targetDateLabel = "Mar 2027"),
            SavingsGoal(title = "Liburan Tokyo", targetAmount = 18_000_000.0, savedAmount = 7_200_000.0, targetDateLabel = "Okt 2027")
        )
        val budgets = listOf(
            CategoryBudget(categoryName = "Makanan", monthlyLimit = 2_500_000.0),
            CategoryBudget(categoryName = "Kebutuhan Pokok", monthlyLimit = 2_000_000.0),
            CategoryBudget(categoryName = "Belanja", monthlyLimit = 1_500_000.0),
            CategoryBudget(categoryName = "Transportasi", monthlyLimit = 900_000.0),
            CategoryBudget(categoryName = "Hiburan", monthlyLimit = 800_000.0)
        )
        val debts = listOf(
            DebtItem(personName = "Raka Pratama", note = "Talangan tiket pesawat", totalAmount = 1_800_000.0, paidAmount = 600_000.0, dueDateLabel = "28 Des 2026", direction = DebtDirection.RECEIVABLE),
            DebtItem(personName = "Koperasi Kantor", note = "Pinjaman tanpa bunga", totalAmount = 3_000_000.0, paidAmount = 1_500_000.0, dueDateLabel = "15 Jan 2027", direction = DebtDirection.PAYABLE)
        )
        val installments = listOf(
            InstallmentItem(title = "iPhone 17 Pro 0%", provider = "BCA Cicilan", monthlyAmount = 1_750_000.0, paidMonths = 5, totalMonths = 12, billingDay = 22),
            InstallmentItem(title = "Monitor Studio 4K", provider = "Mandiri PowerBuy", monthlyAmount = 850_000.0, paidMonths = 4, totalMonths = 6, billingDay = 10)
        )
        val now = System.currentTimeMillis()
        val day = 86_400_000L
        val txs = listOf(
            FinanceTransaction(accountId = a1.id, title = "Dividen Saham BBCA", merchant = "RDN Stockbit", amount = 6_500_000.0, type = TransactionType.INCOME, category = "Investasi", timestampMillis = now, source = TransactionSource.API_SYNC),
            FinanceTransaction(accountId = a4.id, title = "Kopi Kenangan & Lunch", merchant = "Kopi Kenangan", amount = 145_000.0, type = TransactionType.EXPENSE, category = "Makanan", timestampMillis = now - 3600_000, source = TransactionSource.AUTO_DETECT),
            FinanceTransaction(accountId = a4.id, title = "Belanja Harian", merchant = "Grand Lucky", amount = 485_000.0, type = TransactionType.EXPENSE, category = "Kebutuhan Pokok", timestampMillis = now - day, source = TransactionSource.AUTO_DETECT),
            FinanceTransaction(accountId = a2.id, title = "Pembayaran Proyek", merchant = "Klien Studio", amount = 8_500_000.0, type = TransactionType.INCOME, category = "Gaji Pokok", timestampMillis = now - day * 2, source = TransactionSource.API_SYNC),
            FinanceTransaction(accountId = a3.id, title = "Makan Malam Tim", merchant = "Gyukaku", amount = 620_000.0, type = TransactionType.EXPENSE, category = "Makanan", timestampMillis = now - day * 3, source = TransactionSource.OCR),
            FinanceTransaction(accountId = a4.id, title = "Bensin & Tol", merchant = "Pertamina & e-Toll", amount = 310_000.0, type = TransactionType.EXPENSE, category = "Transportasi", timestampMillis = now - day * 4, source = TransactionSource.AUTO_DETECT),
            FinanceTransaction(accountId = a1.id, title = "Aksesoris Kerja", merchant = "Tokopedia", amount = 890_000.0, type = TransactionType.EXPENSE, category = "Belanja", timestampMillis = now - day * 5, source = TransactionSource.AUTO_DETECT)
        )
        val subs = listOf(
            SubscriptionItem(name = "ChatGPT Plus", provider = "OpenAI", category = SubscriptionCategory.AI, amount = 325_000.0, billingDay = 14, accountId = a1.id, isAutoRenew = true, accentHex = 0xFF121316),
            SubscriptionItem(name = "Netflix", provider = "Netflix", category = SubscriptionCategory.STREAMING, amount = 186_000.0, billingDay = 18, accountId = a1.id, isAutoRenew = true, accentHex = 0xFF991B1B),
            SubscriptionItem(name = "Listrik PLN", provider = "PLN", category = SubscriptionCategory.UTILITIES, amount = 350_000.0, billingDay = 20, accountId = a2.id, isAutoRenew = false, accentHex = 0xFFC9A24D),
            SubscriptionItem(name = "Spotify", provider = "Spotify", category = SubscriptionCategory.STREAMING, amount = 54_990.0, billingDay = 25, accountId = a3.id, isAutoRenew = true, accentHex = 0xFF15803D)
        )
        val chat = listOf(
            ChatMessage(isUser = false, text = "Halo! Saya Frax AI, asisten keuanganmu. Tanyakan tentang net worth, budget, target tabungan, atau cicilanmu."),
            ChatMessage(isUser = true, text = "Analisa aset saya"),
            ChatMessage(isUser = false, text = "Total kekayaan bersihmu Rp56.755.000 (Kas Rp31.55M + Investasi Rp30.28M − Kewajiban Rp5.07M). Portofolio investasi naik +18.7% dan runway aman.")
        )
        _state.value = FraxUiState(
            user = FraxUserSession("member@frax.app", "Frax Member", "ci", "ci"),
            isBiometricUnlocked = true,
            accounts = listOf(a1, a2, a3, a4),
            creditCards = ccs,
            transactions = txs,
            subscriptions = subs,
            assets = assets,
            goals = goals,
            budgets = budgets,
            debts = debts,
            installments = installments,
            chatMessages = chat
        )
    }

    fun register(email: String, name: String, password: String) {
        val session = vault.register(email, name, password)
        _state.value = _state.value.copy(user = session, isBiometricUnlocked = true)
        loadVault(session.email); persistVault()
    }

    fun login(email: String, password: String): Boolean {
        val session = vault.login(email, password) ?: return false
        _state.value = _state.value.copy(user = session, isBiometricUnlocked = true)
        loadVault(session.email); return true
    }

    fun logout() { vault.logout(); _state.value = FraxUiState(user = null) }
    fun unlockBiometric() { _state.value = _state.value.copy(isBiometricUnlocked = true) }
    fun toggleHideBalances() { _state.value = _state.value.copy(hideBalances = !_state.value.hideBalances); persistVault() }
    fun setAutoDetect(enabled: Boolean) { _state.value = _state.value.copy(autoDetectEnabled = enabled); persistVault() }
    fun setFaceIdEnabled(enabled: Boolean) { _state.value = _state.value.copy(faceIdEnabled = enabled); persistVault() }
    fun setPinEnabled(enabled: Boolean) { _state.value = _state.value.copy(pinEnabled = enabled); persistVault() }

    fun addAccount(name: String, preset: BankBrandPreset, finish: CardFinish, last4: String, balance: Double) {
        val acc = WalletAccount(name = name, institution = preset.name, type = preset.type, finish = finish, last4 = last4, balance = balance, startHex = preset.startHex, endHex = preset.endHex, assetName = preset.assetName, networkBadge = preset.networkBadge, hasEmvChip = preset.hasEmvChip)
        _state.value = _state.value.copy(accounts = _state.value.accounts + acc); persistVault()
    }

    fun addCreditCard(bankLabel: String, cardTitle: String, last4: String, limit: Double, used: Double, dueInDays: Int) {
        _state.value = _state.value.copy(creditCards = _state.value.creditCards + CreditCardAccount(bankLabel = bankLabel.uppercase(), cardTitle = cardTitle, last4 = last4, usedAmount = used, creditLimit = limit, dueInDays = dueInDays))
        persistVault()
    }

    fun payCreditCard(cardId: String, fromAccountId: String, amount: Double) {
        if (amount <= 0) return
        val cc = _state.value.creditCards.find { it.id == cardId } ?: return
        val updatedCCs = _state.value.creditCards.map { if (it.id == cardId) it.copy(usedAmount = (it.usedAmount - amount).coerceAtLeast(0.0)) else it }
        val updatedAccs = _state.value.accounts.map { if (it.id == fromAccountId) it.copy(balance = (it.balance - amount).coerceAtLeast(0.0)) else it }
        val tx = FinanceTransaction(accountId = fromAccountId, title = "Bayar ${cc.cardTitle}", merchant = cc.cardTitle, amount = amount, type = TransactionType.EXPENSE, category = "Bayar CC")
        _state.value = _state.value.copy(creditCards = updatedCCs, accounts = updatedAccs, transactions = listOf(tx) + _state.value.transactions)
        persistVault()
    }

    fun addAsset(symbol: String, name: String, assetClass: AssetClass, invested: Double, current: Double, qty: String) {
        _state.value = _state.value.copy(assets = _state.value.assets + AssetHolding(symbol = symbol.uppercase(), name = name, assetClass = assetClass, investedAmount = invested, currentValue = current, quantityLabel = qty))
        persistVault()
    }

    fun addGoal(title: String, target: Double, saved: Double, dateLabel: String) {
        _state.value = _state.value.copy(goals = _state.value.goals + SavingsGoal(title = title, targetAmount = target, savedAmount = saved, targetDateLabel = dateLabel))
        persistVault()
    }

    fun contributeToGoal(goalId: String, fromAccountId: String, amount: Double) {
        if (amount <= 0) return
        val g = _state.value.goals.find { it.id == goalId } ?: return
        val updatedGoals = _state.value.goals.map { if (it.id == goalId) it.copy(savedAmount = it.savedAmount + amount) else it }
        val updatedAccs = _state.value.accounts.map { if (it.id == fromAccountId) it.copy(balance = (it.balance - amount).coerceAtLeast(0.0)) else it }
        val tx = FinanceTransaction(accountId = fromAccountId, title = "Setor ${g.title}", merchant = "Target Tabungan", amount = amount, type = TransactionType.TRANSFER, category = "Goals")
        _state.value = _state.value.copy(goals = updatedGoals, accounts = updatedAccs, transactions = listOf(tx) + _state.value.transactions)
        persistVault()
    }

    fun setBudget(categoryName: String, limit: Double) {
        val exists = _state.value.budgets.any { it.categoryName.equals(categoryName, ignoreCase = true) }
        val updated = if (exists) _state.value.budgets.map { if (it.categoryName.equals(categoryName, ignoreCase = true)) it.copy(monthlyLimit = limit) else it }
        else _state.value.budgets + CategoryBudget(categoryName = categoryName, monthlyLimit = limit)
        _state.value = _state.value.copy(budgets = updated); persistVault()
    }

    fun addDebt(person: String, note: String, total: Double, due: String, direction: DebtDirection) {
        _state.value = _state.value.copy(debts = _state.value.debts + DebtItem(personName = person, note = note, totalAmount = total, paidAmount = 0.0, dueDateLabel = due, direction = direction))
        persistVault()
    }

    fun recordDebtPayment(debtId: String, amount: Double) {
        if (amount <= 0) return
        val updated = _state.value.debts.map { if (it.id == debtId) it.copy(paidAmount = (it.paidAmount + amount).coerceAtMost(it.totalAmount)) else it }
        _state.value = _state.value.copy(debts = updated); persistVault()
    }

    fun addInstallment(title: String, provider: String, monthly: Double, totalMonths: Int, billingDay: Int) {
        _state.value = _state.value.copy(installments = _state.value.installments + InstallmentItem(title = title, provider = provider, monthlyAmount = monthly, paidMonths = 0, totalMonths = totalMonths, billingDay = billingDay))
        persistVault()
    }

    fun payInstallmentMonth(installmentId: String, fromAccountId: String) {
        val inst = _state.value.installments.find { it.id == installmentId } ?: return
        if (inst.paidMonths >= inst.totalMonths) return
        val updatedInsts = _state.value.installments.map { if (it.id == installmentId) it.copy(paidMonths = it.paidMonths + 1) else it }
        val updatedAccs = _state.value.accounts.map { if (it.id == fromAccountId) it.copy(balance = (it.balance - inst.monthlyAmount).coerceAtLeast(0.0)) else it }
        val tx = FinanceTransaction(accountId = fromAccountId, title = "Cicilan ${inst.title}", merchant = inst.provider, amount = inst.monthlyAmount, type = TransactionType.EXPENSE, category = "Cicilan")
        _state.value = _state.value.copy(installments = updatedInsts, accounts = updatedAccs, transactions = listOf(tx) + _state.value.transactions)
        persistVault()
    }

    fun toggleSubscriptionAutoRenew(subId: String) {
        val updated = _state.value.subscriptions.map { if (it.id == subId) it.copy(isAutoRenew = !it.isAutoRenew) else it }
        _state.value = _state.value.copy(subscriptions = updated); persistVault()
    }

    fun addCategory(name: String, kind: TransactionType = TransactionType.EXPENSE) {
        val clean = name.trim(); if (clean.isEmpty()) return
        _state.value = _state.value.copy(categories = _state.value.categories + CategoryItem(name = clean, kind = kind))
        persistVault()
    }

    fun deleteCategory(id: String) {
        _state.value = _state.value.copy(categories = _state.value.categories.filterNot { it.id == id }); persistVault()
    }

    fun updateCardStyle(accountId: String, finish: CardFinish?, imageBase64: String?) {
        val updated = _state.value.accounts.map { if (it.id == accountId) it.copy(finish = finish ?: it.finish, customImageBase64 = imageBase64) else it }
        _state.value = _state.value.copy(accounts = updated); persistVault()
    }

    fun transferFunds(fromId: String, toId: String, amount: Double, timestampMillis: Long = System.currentTimeMillis()) {
        if (fromId == toId || amount <= 0) return
        val toAcc = _state.value.accounts.find { it.id == toId } ?: return
        val updated = _state.value.accounts.map {
            when (it.id) {
                fromId -> it.copy(balance = (it.balance - amount).coerceAtLeast(0.0))
                toId -> it.copy(balance = it.balance + amount)
                else -> it
            }
        }
        val tx = FinanceTransaction(accountId = fromId, title = "Transfer ke ${toAcc.institution}", merchant = toAcc.institution, amount = amount, type = TransactionType.TRANSFER, category = "Transfer", timestampMillis = timestampMillis, source = TransactionSource.MANUAL)
        _state.value = _state.value.copy(accounts = updated, transactions = listOf(tx) + _state.value.transactions)
        persistVault()
    }

    fun addTransaction(accountId: String, merchant: String, amount: Double, type: TransactionType, category: String, source: TransactionSource, note: String? = null, timestampMillis: Long = System.currentTimeMillis()) {
        val tx = FinanceTransaction(accountId = accountId, title = merchant, merchant = merchant, amount = amount, type = type, category = category, timestampMillis = timestampMillis, source = source, rawNotification = note)
        val delta = if (type == TransactionType.INCOME) amount else -amount
        val updated = _state.value.accounts.map { if (it.id == accountId) it.copy(balance = (it.balance + delta).coerceAtLeast(0.0)) else it }
        _state.value = _state.value.copy(accounts = updated, transactions = listOf(tx) + _state.value.transactions); persistVault()
    }

    fun deleteTransaction(txId: String) {
        val old = _state.value.transactions.find { it.id == txId } ?: return
        val updatedAccounts = _state.value.accounts.map {
            if (it.id == old.accountId) {
                val rev = if (old.type == TransactionType.INCOME) -old.amount else old.amount
                it.copy(balance = (it.balance + rev).coerceAtLeast(0.0))
            } else it
        }
        _state.value = _state.value.copy(accounts = updatedAccounts, transactions = _state.value.transactions.filterNot { it.id == txId }); persistVault()
    }

    fun ingestParsedMutasi(parsed: ParsedMutasi, raw: String, source: TransactionSource) {
        val accounts = _state.value.accounts; if (accounts.isEmpty()) return
        val cleanParsed = parsed.institution.replace(" ", "").lowercase()
        val target = accounts.firstOrNull { val cleanAcc = it.institution.replace(" ", "").lowercase(); cleanAcc.contains(cleanParsed) || cleanParsed.contains(cleanAcc) } ?: accounts.first()
        addTransaction(target.id, parsed.merchant, parsed.amount, parsed.type, parsed.category, source, raw)
    }

    fun addSubscription(name: String, provider: String, category: SubscriptionCategory, amount: Double, billingDay: Int, accountId: String, isAutoRenew: Boolean) {
        val hex = when (category) { SubscriptionCategory.AI -> 0xFF121316; SubscriptionCategory.UTILITIES -> 0xFFC9A24D; SubscriptionCategory.INTERNET -> 0xFF1E293B; SubscriptionCategory.STREAMING -> 0xFF991B1B }
        val item = SubscriptionItem(name = name, provider = provider, category = category, amount = amount, billingDay = billingDay, accountId = accountId, isAutoRenew = isAutoRenew, accentHex = hex)
        _state.value = _state.value.copy(subscriptions = _state.value.subscriptions + item)
        ReminderService.showScheduledConfirmation(getApplication(), item)
        persistVault()
    }

    fun syncApiNow() {
        viewModelScope.launch(Dispatchers.IO) {
            val items = vault.syncApiBlocking()
            launch(Dispatchers.Main) {
                items.forEach { ingestParsedMutasi(it, "API Sync: ${it.institution}", TransactionSource.API_SYNC) }
                _state.value = _state.value.copy(syncStatus = if (items.isEmpty()) "Terhubung, belum ada mutasi baru." else "Tersinkron ${items.size} transaksi real-time.")
            }
        }
    }

    fun askFraxAI(question: String): String {
        val s = _state.value; val q = question.lowercase()
        if (q.contains("aman") || q.contains("jajan")) return "Safe-to-Spend harianmu ${formatIDR(s.dailySafeToSpend)} dengan sisa runway ${s.runwayDays} hari."
        if (q.contains("tagihan") || q.contains("langganan")) { val n = s.subscriptions.minByOrNull { it.billingDay }; return if (n != null) "Total tagihan ${formatIDR(s.monthlySubTotal)}/bln. Terdekat: ${n.name} tgl ${n.billingDay}." else "Belum ada langganan." }
        if (q.contains("cicilan") || q.contains("hutang")) return "Cicilan bulanan ${formatIDR(s.monthlyInstallmentTotal)}. Hutang ${formatIDR(s.totalPayableDebt)}, piutang ${formatIDR(s.totalReceivableDebt)}."
        return "Kekayaan bersih Frax: ${formatIDR(s.netWorth)} (Kas ${formatCompactIDR(s.totalBalance)} + Investasi ${formatCompactIDR(s.totalAssetsValue)}). Skor kesehatan ${s.financialHealthScore}/100."
    }

    fun sendChatMessage(text: String) {
        val clean = text.trim(); if (clean.isEmpty()) return
        val reply = askFraxAI(clean)
        _state.value = _state.value.copy(chatMessages = _state.value.chatMessages + ChatMessage(isUser = true, text = clean) + ChatMessage(isUser = false, text = reply))
    }

    fun resetChat() {
        _state.value = _state.value.copy(chatMessages = listOf(ChatMessage(isUser = false, text = "Halo! Saya Frax AI, asisten keuanganmu. Tanyakan tentang net worth, budget, target tabungan, atau cicilanmu.")))
    }

    fun exportVaultToken(passphrase: String): String? {
        val email = _state.value.user?.email ?: return null
        val json = vault.loadVaultJson(email) ?: serializeVault()
        return vault.exportEncryptedToken(json, passphrase)
    }

    fun restoreVaultToken(token: String, passphrase: String): Boolean {
        val json = vault.importEncryptedToken(token, passphrase) ?: return false
        applyVaultJson(json); persistVault(); return true
    }

    private fun serializeVault(): String {
        val s = _state.value; val root = JSONObject()
        root.put("hideBalances", s.hideBalances); root.put("faceIdEnabled", s.faceIdEnabled); root.put("pinEnabled", s.pinEnabled); root.put("autoDetectEnabled", s.autoDetectEnabled)
        root.put("accounts", JSONArray().apply { s.accounts.forEach { a -> put(JSONObject().put("id", a.id).put("name", a.name).put("institution", a.institution).put("type", a.type.name).put("finish", a.finish.name).put("last4", a.last4).put("balance", a.balance).put("startHex", a.startHex).put("endHex", a.endHex).put("asset", a.assetName).put("net", a.networkBadge).put("chip", a.hasEmvChip).put("img", a.customImageBase64 ?: "")) } })
        root.put("creditCards", JSONArray().apply { s.creditCards.forEach { c -> put(JSONObject().put("id", c.id).put("bank", c.bankLabel).put("title", c.cardTitle).put("last4", c.last4).put("used", c.usedAmount).put("limit", c.creditLimit).put("due", c.dueInDays).put("asset", c.assetName)) } })
        root.put("assets", JSONArray().apply { s.assets.forEach { a -> put(JSONObject().put("id", a.id).put("sym", a.symbol).put("name", a.name).put("cls", a.assetClass.name).put("inv", a.investedAmount).put("cur", a.currentValue).put("qty", a.quantityLabel)) } })
        root.put("goals", JSONArray().apply { s.goals.forEach { g -> put(JSONObject().put("id", g.id).put("title", g.title).put("target", g.targetAmount).put("saved", g.savedAmount).put("date", g.targetDateLabel)) } })
        root.put("budgets", JSONArray().apply { s.budgets.forEach { b -> put(JSONObject().put("id", b.id).put("cat", b.categoryName).put("lim", b.monthlyLimit)) } })
        root.put("debts", JSONArray().apply { s.debts.forEach { d -> put(JSONObject().put("id", d.id).put("person", d.personName).put("note", d.note).put("tot", d.totalAmount).put("paid", d.paidAmount).put("due", d.dueDateLabel).put("dir", d.direction.name)) } })
        root.put("installments", JSONArray().apply { s.installments.forEach { i -> put(JSONObject().put("id", i.id).put("title", i.title).put("prov", i.provider).put("mo", i.monthlyAmount).put("paid", i.paidMonths).put("tot", i.totalMonths).put("day", i.billingDay)) } })
        root.put("transactions", JSONArray().apply { s.transactions.forEach { t -> put(JSONObject().put("id", t.id).put("accountId", t.accountId).put("title", t.title).put("merchant", t.merchant).put("amount", t.amount).put("type", t.type.name).put("category", t.category).put("ts", t.timestampMillis).put("source", t.source.name)) } })
        root.put("subscriptions", JSONArray().apply { s.subscriptions.forEach { sub -> put(JSONObject().put("id", sub.id).put("name", sub.name).put("provider", sub.provider).put("category", sub.category.name).put("amount", sub.amount).put("day", sub.billingDay).put("accountId", sub.accountId).put("auto", sub.isAutoRenew).put("hex", sub.accentHex)) } })
        return root.toString()
    }

    private fun persistVault() { if (isCiShowcase) return; val email = _state.value.user?.email ?: return; vault.saveVaultJson(email, serializeVault()) }
    private fun loadVault(email: String) { vault.loadVaultJson(email)?.let { applyVaultJson(it) } }

    private fun applyVaultJson(json: String) {
        try {
            val root = JSONObject(json)
            val accs = mutableListOf<WalletAccount>()
            root.optJSONArray("accounts")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); accs.add(WalletAccount(o.getString("id"), o.getString("name"), o.getString("institution"), AccountType.valueOf(o.getString("type")), runCatching { CardFinish.valueOf(o.optString("finish", "BRAND")) }.getOrDefault(CardFinish.BRAND), o.optString("last4", "0000"), o.getDouble("balance"), o.getLong("startHex"), o.getLong("endHex"), o.optString("asset", "card_bca_tahapan"), o.optString("net", "GPN"), o.optBoolean("chip", true), o.optString("img", "").takeIf { it.isNotEmpty() })) } }
            val ccs = mutableListOf<CreditCardAccount>()
            root.optJSONArray("creditCards")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); ccs.add(CreditCardAccount(o.getString("id"), o.getString("bank"), o.getString("title"), o.optString("last4", "0000"), o.getDouble("used"), o.getDouble("limit"), o.optInt("due", 15), o.optString("asset", "card_bca_tahapan"))) } }
            val assets = mutableListOf<AssetHolding>()
            root.optJSONArray("assets")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); assets.add(AssetHolding(o.getString("id"), o.getString("sym"), o.getString("name"), runCatching { AssetClass.valueOf(o.getString("cls")) }.getOrDefault(AssetClass.STOCK), o.getDouble("inv"), o.getDouble("cur"), o.optString("qty", "1"))) } }
            val goals = mutableListOf<SavingsGoal>()
            root.optJSONArray("goals")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); goals.add(SavingsGoal(o.getString("id"), o.getString("title"), o.getDouble("target"), o.getDouble("saved"), o.optString("date", ""))) } }
            val budgets = mutableListOf<CategoryBudget>()
            root.optJSONArray("budgets")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); budgets.add(CategoryBudget(o.getString("id"), o.getString("cat"), o.getDouble("lim"))) } }
            val debts = mutableListOf<DebtItem>()
            root.optJSONArray("debts")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); debts.add(DebtItem(o.getString("id"), o.getString("person"), o.optString("note", ""), o.getDouble("tot"), o.getDouble("paid"), o.optString("due", ""), runCatching { DebtDirection.valueOf(o.getString("dir")) }.getOrDefault(DebtDirection.PAYABLE))) } }
            val insts = mutableListOf<InstallmentItem>()
            root.optJSONArray("installments")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); insts.add(InstallmentItem(o.getString("id"), o.getString("title"), o.optString("prov", ""), o.getDouble("mo"), o.getInt("paid"), o.getInt("tot"), o.optInt("day", 15))) } }
            val txs = mutableListOf<FinanceTransaction>()
            root.optJSONArray("transactions")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); txs.add(FinanceTransaction(o.getString("id"), o.getString("accountId"), o.getString("title"), o.getString("merchant"), o.getDouble("amount"), runCatching { TransactionType.valueOf(o.getString("type")) }.getOrDefault(TransactionType.EXPENSE), o.getString("category"), o.getLong("ts"), TransactionSource.valueOf(o.getString("source")))) } }
            val subs = mutableListOf<SubscriptionItem>()
            root.optJSONArray("subscriptions")?.let { arr -> for (i in 0 until arr.length()) { val o = arr.getJSONObject(i); subs.add(SubscriptionItem(o.getString("id"), o.getString("name"), o.getString("provider"), SubscriptionCategory.valueOf(o.getString("category")), o.getDouble("amount"), o.getInt("day"), o.getString("accountId"), o.optBoolean("auto", true), o.getLong("hex"))) } }
            val faceId = root.optBoolean("faceIdEnabled", false)
            _state.value = _state.value.copy(accounts = accs, creditCards = ccs, assets = assets, goals = goals, budgets = budgets, debts = debts, installments = insts, transactions = txs, subscriptions = subs, hideBalances = root.optBoolean("hideBalances", false), faceIdEnabled = faceId, pinEnabled = root.optBoolean("pinEnabled", false), isBiometricUnlocked = !faceId, autoDetectEnabled = root.optBoolean("autoDetectEnabled", true))
        } catch (_: Exception) {}
    }
}
