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
import java.util.Calendar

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
    val chatMessages: List<ChatMessage> = listOf(
        ChatMessage(isUser = false, text = "Halo! Saya Frax AI, asisten keuanganmu. Tanya apa saja soal keuanganmu 💰")
    ),
    val hideBalances: Boolean = false,
    val faceIdEnabled: Boolean = false,
    val pinEnabled: Boolean = false,
    val autoDetectEnabled: Boolean = true,
    val syncStatus: String? = null
) {
    val totalBalance: Double get() = accounts.sumOf { it.balance }
    val totalIncome: Double get() = transactions.filter { it.type == TransactionType.INCOME }.sumOf { it.amount }
    val totalExpense: Double get() = transactions.filter { it.type == TransactionType.EXPENSE }.sumOf { it.amount }
    val monthlySubTotal: Double get() = subscriptions.sumOf { it.amount }
    val totalCreditUsed: Double get() = creditCards.sumOf { it.usedAmount }
    val totalCreditLimit: Double get() = creditCards.sumOf { it.creditLimit }

    val dailySafeToSpend: Double get() {
        val rem = (totalBalance - monthlySubTotal).coerceAtLeast(0.0)
        val daysLeft = (31 - Calendar.getInstance().get(Calendar.DAY_OF_MONTH) + 1).coerceAtLeast(1)
        return rem / daysLeft
    }

    val dailyBurnRate: Double get() = maxOf(totalExpense + monthlySubTotal, 3_600_000.0) / 30.0
    val runwayDays: Int get() = if (dailyBurnRate > 0) (totalBalance / dailyBurnRate).toInt().coerceIn(0, 99999) else 365
    val savingsRatePercent: Int get() = if (totalIncome > 0) (((totalIncome - totalExpense).coerceAtLeast(0.0) / totalIncome) * 100.0).toInt() else if (totalBalance > 0) 100 else 0

    val wealthTierInfo: WealthTierInfo get() = when {
        totalBalance >= 100_000_000.0 -> {
            val target = 1_000_000_000.0
            WealthTierInfo("Champion Lv.9/10", "Rp100M", "${formatCompactIDR((target - totalBalance).coerceAtLeast(0.0))} lagi", "Billionaire", (totalBalance / target).toFloat().coerceIn(0.12f, 1f))
        }
        totalBalance >= 10_000_000.0 -> {
            val target = 50_000_000.0
            WealthTierInfo("Champion Lv.7/10", "Rp10M", "${formatCompactIDR((target - totalBalance).coerceAtLeast(0.0))} lagi", "Sovereign", ((totalBalance - 10_000_000.0) / (target - 10_000_000.0)).toFloat().coerceIn(0.15f, 1f))
        }
        else -> {
            val target = 10_000_000.0
            WealthTierInfo("Builder Lv.3/10", "Rp0", "${formatCompactIDR((target - totalBalance).coerceAtLeast(0.0))} lagi", "Elite 10M", (totalBalance / target).toFloat().coerceIn(0.08f, 1f))
        }
    }

    val financialHealthScore: Int get() {
        var score = 45
        if (savingsRatePercent >= 30) score += 20 else if (savingsRatePercent >= 15) score += 12
        if (runwayDays >= 180) score += 18 else if (runwayDays >= 60) score += 10
        val ccRatio = if (totalCreditLimit > 0) totalCreditUsed / totalCreditLimit else 0.0
        if (ccRatio < 0.25) score += 12 else if (ccRatio < 0.5) score += 6
        if (accounts.isNotEmpty()) score += 5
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
        val now = System.currentTimeMillis()
        val txs = listOf(
            FinanceTransaction(accountId = a1.id, title = "Investasi", merchant = "Dividen Portofolio", amount = 12_500_000.0, type = TransactionType.INCOME, category = "Investasi", timestampMillis = now, source = TransactionSource.API_SYNC),
            FinanceTransaction(accountId = a4.id, title = "Kebutuhan Pokok", merchant = "Grand Lucky", amount = 185_000.0, type = TransactionType.EXPENSE, category = "Kebutuhan Pokok", timestampMillis = now - 1800_000, source = TransactionSource.AUTO_DETECT),
            FinanceTransaction(accountId = a4.id, title = "Makanan", merchant = "Kopi Kenangan & Omakase", amount = 420_000.0, type = TransactionType.EXPENSE, category = "Makanan", timestampMillis = now - 3600_000, source = TransactionSource.AUTO_DETECT),
            FinanceTransaction(accountId = a2.id, title = "Gaji Pokok", merchant = "Transfer Klien", amount = 8_500_000.0, type = TransactionType.INCOME, category = "Gaji Pokok", timestampMillis = now - 86_400_000, source = TransactionSource.API_SYNC)
        )
        val subs = listOf(
            SubscriptionItem(name = "ChatGPT Plus", provider = "OpenAI", category = SubscriptionCategory.AI, amount = 325_000.0, billingDay = 14, accountId = a1.id, isAutoRenew = true, accentHex = 0xFF121316),
            SubscriptionItem(name = "Netflix", provider = "Netflix", category = SubscriptionCategory.STREAMING, amount = 186_000.0, billingDay = 18, accountId = a1.id, isAutoRenew = true, accentHex = 0xFF991B1B),
            SubscriptionItem(name = "Listrik PLN", provider = "PLN", category = SubscriptionCategory.UTILITIES, amount = 350_000.0, billingDay = 20, accountId = a2.id, isAutoRenew = false, accentHex = 0xFFC9A24D),
            SubscriptionItem(name = "Spotify", provider = "Spotify", category = SubscriptionCategory.STREAMING, amount = 54_990.0, billingDay = 25, accountId = a3.id, isAutoRenew = true, accentHex = 0xFF15803D)
        )
        val chat = listOf(
            ChatMessage(isUser = false, text = "Halo! Saya Frax AI, asisten keuanganmu. Tanya apa saja soal keuanganmu 💰"),
            ChatMessage(isUser = true, text = "Analisa aset saya"),
            ChatMessage(isUser = false, text = "Total asetmu Rp31.550.000 tersebar di 4 kartu (BCA Prioritas 59%, Mandiri Gold 23%). Sisa runway 262 hari dengan skor kesehatan 84/100 — sangat aman!")
        )
        _state.value = FraxUiState(
            user = FraxUserSession("member@frax.app", "Frax Member", "ci", "ci"),
            isBiometricUnlocked = true,
            accounts = listOf(a1, a2, a3, a4),
            creditCards = ccs,
            transactions = txs,
            subscriptions = subs,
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
        val acc = WalletAccount(
            name = name, institution = preset.name, type = preset.type, finish = finish,
            last4 = last4, balance = balance, startHex = preset.startHex, endHex = preset.endHex,
            assetName = preset.assetName, networkBadge = preset.networkBadge, hasEmvChip = preset.hasEmvChip
        )
        _state.value = _state.value.copy(accounts = _state.value.accounts + acc)
        persistVault()
    }

    fun addCreditCard(bankLabel: String, cardTitle: String, last4: String, limit: Double, used: Double, dueInDays: Int) {
        val cc = CreditCardAccount(bankLabel = bankLabel.uppercase(), cardTitle = cardTitle, last4 = last4, usedAmount = used, creditLimit = limit, dueInDays = dueInDays)
        _state.value = _state.value.copy(creditCards = _state.value.creditCards + cc); persistVault()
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

    fun addCategory(name: String, emoji: String, kind: TransactionType = TransactionType.EXPENSE) {
        val clean = name.trim(); if (clean.isEmpty()) return
        _state.value = _state.value.copy(categories = _state.value.categories + CategoryItem(name = clean, emoji = emoji.ifBlank { "🏷️" }, kind = kind))
        persistVault()
    }

    fun updateCardStyle(accountId: String, finish: CardFinish?, imageBase64: String?) {
        val updated = _state.value.accounts.map {
            if (it.id == accountId) it.copy(finish = finish ?: it.finish, customImageBase64 = imageBase64) else it
        }
        _state.value = _state.value.copy(accounts = updated); persistVault()
    }

    fun transferFunds(fromId: String, toId: String, amount: Double) {
        if (fromId == toId || amount <= 0) return
        val toAcc = _state.value.accounts.find { it.id == toId } ?: return
        val updated = _state.value.accounts.map {
            when (it.id) {
                fromId -> it.copy(balance = (it.balance - amount).coerceAtLeast(0.0))
                toId -> it.copy(balance = it.balance + amount)
                else -> it
            }
        }
        val tx = FinanceTransaction(accountId = fromId, title = "Transfer ke ${toAcc.institution}", merchant = toAcc.institution, amount = amount, type = TransactionType.TRANSFER, category = "Transfer", source = TransactionSource.MANUAL)
        _state.value = _state.value.copy(accounts = updated, transactions = listOf(tx) + _state.value.transactions)
        persistVault()
    }

    fun addTransaction(accountId: String, merchant: String, amount: Double, type: TransactionType, category: String, source: TransactionSource, note: String? = null) {
        val tx = FinanceTransaction(accountId = accountId, title = merchant, merchant = merchant, amount = amount, type = type, category = category, source = source, rawNotification = note)
        val delta = if (type == TransactionType.INCOME) amount else -amount
        val updated = _state.value.accounts.map { if (it.id == accountId) it.copy(balance = (it.balance + delta).coerceAtLeast(0.0)) else it }
        _state.value = _state.value.copy(accounts = updated, transactions = listOf(tx) + _state.value.transactions); persistVault()
    }

    fun updateTransaction(txId: String, newTitle: String, newAmount: Double) {
        val old = _state.value.transactions.find { it.id == txId } ?: return
        val updatedAccounts = _state.value.accounts.map {
            if (it.id == old.accountId) {
                val rev = if (old.type == TransactionType.INCOME) -old.amount else old.amount
                val app = if (old.type == TransactionType.INCOME) newAmount else -newAmount
                it.copy(balance = (it.balance + rev + app).coerceAtLeast(0.0))
            } else it
        }
        val updatedTxs = _state.value.transactions.map { if (it.id == txId) it.copy(title = newTitle, merchant = newTitle, amount = newAmount) else it }
        _state.value = _state.value.copy(accounts = updatedAccounts, transactions = updatedTxs); persistVault()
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
        if (q.contains("aset") || q.contains("analisa")) return "Total aset Frax-mu ${formatIDR(s.totalBalance)} di ${s.accounts.size} kartu. Skor kesehatan ${s.financialHealthScore}/100 (${s.financialHealthLabel}), runway ${s.runwayDays} hari."
        return "Total saldo Frax ${formatIDR(s.totalBalance)} di ${s.accounts.size} kartu."
    }

    fun sendChatMessage(text: String) {
        val clean = text.trim(); if (clean.isEmpty()) return
        val reply = askFraxAI(clean)
        _state.value = _state.value.copy(
            chatMessages = _state.value.chatMessages + ChatMessage(isUser = true, text = clean) + ChatMessage(isUser = false, text = reply)
        )
    }

    fun resetChat() {
        _state.value = _state.value.copy(
            chatMessages = listOf(ChatMessage(isUser = false, text = "Halo! Saya Frax AI, asisten keuanganmu. Tanya apa saja soal keuanganmu 💰"))
        )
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
            val accArr = root.optJSONArray("accounts") ?: JSONArray()
            for (i in 0 until accArr.length()) {
                val o = accArr.getJSONObject(i)
                val fin = runCatching { CardFinish.valueOf(o.optString("finish", "BRAND")) }.getOrDefault(CardFinish.BRAND)
                accs.add(WalletAccount(o.getString("id"), o.getString("name"), o.getString("institution"), AccountType.valueOf(o.getString("type")), fin, o.optString("last4", "0000"), o.getDouble("balance"), o.getLong("startHex"), o.getLong("endHex"), o.optString("asset", "card_bca_tahapan"), o.optString("net", "GPN"), o.optBoolean("chip", true), o.optString("img", "").takeIf { it.isNotEmpty() }))
            }
            val ccs = mutableListOf<CreditCardAccount>()
            val ccArr = root.optJSONArray("creditCards") ?: JSONArray()
            for (i in 0 until ccArr.length()) {
                val o = ccArr.getJSONObject(i)
                ccs.add(CreditCardAccount(o.getString("id"), o.getString("bank"), o.getString("title"), o.optString("last4", "0000"), o.getDouble("used"), o.getDouble("limit"), o.optInt("due", 15), o.optString("asset", "card_bca_tahapan")))
            }
            val txs = mutableListOf<FinanceTransaction>()
            val txArr = root.optJSONArray("transactions") ?: JSONArray()
            for (i in 0 until txArr.length()) {
                val o = txArr.getJSONObject(i)
                val txType = runCatching { TransactionType.valueOf(o.getString("type")) }.getOrDefault(TransactionType.EXPENSE)
                txs.add(FinanceTransaction(o.getString("id"), o.getString("accountId"), o.getString("title"), o.getString("merchant"), o.getDouble("amount"), txType, o.getString("category"), o.getLong("ts"), TransactionSource.valueOf(o.getString("source"))))
            }
            val subs = mutableListOf<SubscriptionItem>()
            val subArr = root.optJSONArray("subscriptions") ?: JSONArray()
            for (i in 0 until subArr.length()) {
                val o = subArr.getJSONObject(i)
                subs.add(SubscriptionItem(o.getString("id"), o.getString("name"), o.getString("provider"), SubscriptionCategory.valueOf(o.getString("category")), o.getDouble("amount"), o.getInt("day"), o.getString("accountId"), o.optBoolean("auto", true), o.getLong("hex")))
            }
            val faceId = root.optBoolean("faceIdEnabled", false)
            _state.value = _state.value.copy(accounts = accs, creditCards = ccs, transactions = txs, subscriptions = subs, hideBalances = root.optBoolean("hideBalances", false), faceIdEnabled = faceId, pinEnabled = root.optBoolean("pinEnabled", false), isBiometricUnlocked = !faceId, autoDetectEnabled = root.optBoolean("autoDetectEnabled", true))
        } catch (_: Exception) {}
    }
}
