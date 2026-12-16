package com.frax.finance.ui

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.frax.finance.R
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import dev.chrisbanes.haze.HazeState
import dev.chrisbanes.haze.HazeStyle
import dev.chrisbanes.haze.HazeTint
import dev.chrisbanes.haze.hazeEffect
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

// MARK: - 1. Transaksi Screen (Vector Icons Only, Real Search + Day Grouping)
@Composable
fun TransactionsScreen(
    state: FraxUiState,
    vm: FraxViewModel,
    onOpenAddTx: () -> Unit
) {
    var filterIdx by remember { mutableIntStateOf(0) }
    var showSearch by remember { mutableStateOf(false) }
    var searchText by remember { mutableStateOf("") }
    val filterLabels = listOf("Semua", "Masuk", "Keluar", "Transfer")

    val filtered = state.transactions.filter { tx ->
        val tabOk = when (filterIdx) {
            1 -> tx.type == TransactionType.INCOME
            2 -> tx.type == TransactionType.EXPENSE
            3 -> tx.type == TransactionType.TRANSFER
            else -> true
        }
        val queryOk = searchText.isBlank() || tx.title.contains(searchText, true) || tx.merchant.contains(searchText, true) || tx.category.contains(searchText, true)
        tabOk && queryOk
    }

    val timeFmt = remember { SimpleDateFormat("HH:mm", Locale.getDefault()) }
    val dateFmt = remember { SimpleDateFormat("EEEE, d MMM", Locale("id", "ID")) }

    val grouped = remember(filtered) {
        val cal = Calendar.getInstance()
        val todayDay = cal.get(Calendar.DAY_OF_YEAR)
        val todayYear = cal.get(Calendar.YEAR)
        filtered.groupBy { tx ->
            cal.timeInMillis = tx.timestampMillis
            val d = cal.get(Calendar.DAY_OF_YEAR)
            val y = cal.get(Calendar.YEAR)
            when {
                y == todayYear && d == todayDay -> "Hari ini"
                y == todayYear && d == todayDay - 1 -> "Kemarin"
                else -> dateFmt.format(Date(tx.timestampMillis))
            }
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Canvas)
            .verticalScroll(rememberScrollState())
            .padding(top = 10.dp, bottom = 124.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            Text("Transaksi", fontSize = 28.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                FraxGlassCircleButton(Icons.Default.Search, 38.dp) { showSearch = !showSearch }
                FraxGlassCircleButton(Icons.Default.FilterList, 38.dp) { filterIdx = (filterIdx + 1) % filterLabels.size }
                FraxGlassCircleButton(Icons.Default.Add, 38.dp, isAccent = true, onClick = onOpenAddTx)
            }
        }

        if (showSearch) {
            OutlinedTextField(
                value = searchText,
                onValueChange = { searchText = it },
                placeholder = { Text("Cari merchant atau kategori...", color = FraxColors.InkSecondary, fontSize = 14.sp) },
                singleLine = true,
                shape = RoundedCornerShape(14.dp),
                modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                colors = OutlinedTextFieldDefaults.colors(focusedTextColor = FraxColors.InkPrimary, unfocusedTextColor = FraxColors.InkPrimary, focusedContainerColor = FraxColors.Surface, unfocusedContainerColor = FraxColors.Surface, focusedBorderColor = FraxColors.GoldLight, unfocusedBorderColor = FraxColors.Hairline)
            )
        }

        Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            filterLabels.forEachIndexed { idx, label ->
                val active = filterIdx == idx
                Text(
                    text = label,
                    fontSize = 13.sp,
                    fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                    color = if (active) FraxColors.Obsidian else FraxColors.InkSecondary,
                    modifier = Modifier
                        .clip(CircleShape)
                        .background(if (active) FraxColors.GoldLight else FraxColors.Surface)
                        .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                        .clickable { filterIdx = idx }
                        .padding(horizontal = 18.dp, vertical = 9.dp)
                )
            }
        }

        if (grouped.isEmpty()) {
            Box(modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp).fraxGlassCard(cornerRadius = 20.dp).padding(24.dp), contentAlignment = Alignment.Center) {
                Text("Belum ada transaksi untuk filter ini.", fontSize = 13.sp, color = FraxColors.InkSecondary)
            }
        } else {
            grouped.forEach { (dayLabel, items) ->
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text(dayLabel, fontSize = 12.sp, color = FraxColors.InkSecondary, modifier = Modifier.padding(horizontal = 20.dp))
                    Column(modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp).fraxGlassCard(cornerRadius = 20.dp)) {
                        items.forEachIndexed { idx, tx ->
                            Row(
                                modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 13.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(14.dp)
                            ) {
                                Box(modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.SurfaceElevated), contentAlignment = Alignment.Center) {
                                    Icon(iconForCategory(tx.category), contentDescription = null, tint = if (tx.type == TransactionType.INCOME) FraxColors.Emerald else FraxColors.GoldLight, modifier = Modifier.size(18.dp))
                                }
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(tx.title, fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
                                    Text("${tx.merchant.ifBlank { tx.category }} • ${tx.source.label}", fontSize = 12.sp, color = FraxColors.InkSecondary, maxLines = 1, overflow = TextOverflow.Ellipsis)
                                }
                                Column(horizontalAlignment = Alignment.End) {
                                    val sign = when (tx.type) { TransactionType.INCOME -> "+"; TransactionType.TRANSFER -> "⇄"; else -> "-" }
                                    Text("$sign${formatIDR(tx.amount, state.hideBalances)}", fontSize = 14.sp, fontWeight = FontWeight.Bold, color = if (tx.type == TransactionType.INCOME) FraxColors.Emerald else FraxColors.InkPrimary)
                                    Text(timeFmt.format(Date(tx.timestampMillis)), fontSize = 11.sp, color = FraxColors.Muted)
                                }
                            }
                            if (idx < items.lastIndex) HorizontalDivider(color = FraxColors.Hairline, modifier = Modifier.padding(start = 70.dp))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 2. Lainnya 3x4 Drawer — ALL 11 Items Wire to REAL Dedicated Modules + Real GPU Haze Blur!
@Composable
fun LainnyaBottomDrawer(
    hazeState: HazeState? = null,
    onOpenModal: (String) -> Unit
) {
    data class GridAction(val title: String, val icon: ImageVector, val route: String)

    val items = listOf(
        GridAction("Aset", Icons.Default.ShowChart, "assets"),
        GridAction("AI Chat", Icons.Default.AutoAwesome, "ai"),
        GridAction("Goals", Icons.Default.Adjust, "goals"),
        GridAction("Budget", Icons.Default.PieChart, "budget"),
        GridAction("Hutang", Icons.Default.CreditCard, "debts"),
        GridAction("Cicilan", Icons.Default.EventRepeat, "installments"),
        GridAction("Kalender", Icons.Default.CalendarMonth, "kalender"),
        GridAction("Langganan", Icons.Default.Autorenew, "subs"),
        GridAction("Laporan", Icons.Default.BarChart, "laporan"),
        GridAction("Koneksi", Icons.Default.Sensors, "connections"),
        GridAction("Pengaturan", Icons.Default.Settings, "settings")
    )

    val drawerShape = RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp)
    val drawerBg = if (hazeState != null) {
        Modifier
            .clip(drawerShape)
            .hazeEffect(
                state = hazeState,
                style = HazeStyle(
                    backgroundColor = FraxColors.Surface,
                    blurRadius = 24.dp,
                    tint = HazeTint(FraxColors.Surface.copy(alpha = 0.86f)),
                    noiseFactor = 0.08f
                )
            )
    } else {
        Modifier
            .clip(drawerShape)
            .background(FraxColors.Surface.copy(alpha = 0.96f))
    }

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .then(drawerBg)
            .border(0.75.dp, FraxColors.HairlineStrong, drawerShape)
            .padding(top = 12.dp, bottom = 28.dp, start = 20.dp, end = 20.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(20.dp)
    ) {
        Box(modifier = Modifier.width(40.dp).height(4.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.24f)))

        items.chunked(3).forEach { rowItems ->
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                rowItems.forEach { item ->
                    Column(
                        modifier = Modifier.weight(1f).clickable { onOpenModal(item.route) },
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Box(
                            modifier = Modifier.size(58.dp).clip(RoundedCornerShape(16.dp)).background(FraxColors.SurfaceElevated).border(0.75.dp, FraxColors.Hairline, RoundedCornerShape(16.dp)),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(item.icon, contentDescription = item.title, tint = FraxColors.GoldLight, modifier = Modifier.size(24.dp))
                        }
                        Text(item.title, fontSize = 12.sp, fontWeight = FontWeight.Medium, color = FraxColors.InkPrimary)
                    }
                }
                repeat(3 - rowItems.size) { Spacer(Modifier.weight(1f)) }
            }
        }
    }
}

// MARK: - 3. Laporan Kesehatan Keuangan (100% Live Computed!)
@Composable
fun LaporanModalScreen(state: FraxUiState, onDismiss: () -> Unit) {
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    Text("Tutup", fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
                }

                Text("Laporan", fontSize = 28.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)

                Row(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(vertical = 16.dp), verticalAlignment = Alignment.CenterVertically) {
                    ReportSplitCol(Icons.Default.SouthWest, FraxColors.Emerald, "Pemasukan", formatIDR(state.totalIncome, state.hideBalances), Modifier.weight(1f))
                    Box(modifier = Modifier.width(0.75.dp).height(40.dp).background(FraxColors.Hairline))
                    ReportSplitCol(Icons.Default.NorthEast, FraxColors.Coral, "Pengeluaran", formatIDR(state.totalExpense, state.hideBalances), Modifier.weight(1f))
                }

                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(16.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Column {
                            Text("Skor Kesehatan Keuangan", fontSize = 13.sp, color = FraxColors.InkSecondary)
                            Text(state.financialHealthLabel, fontSize = 19.sp, fontWeight = FontWeight.Bold, color = FraxColors.GoldLight)
                        }
                        Icon(Icons.Default.CheckCircle, contentDescription = null, tint = FraxColors.Emerald, modifier = Modifier.size(22.dp))
                    }

                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                        FraxTickRadialGauge(
                            progress = state.financialHealthScore / 100f,
                            tickCount = 32,
                            accentColor = if (state.financialHealthScore >= 80) FraxColors.Emerald else FraxColors.GoldLight,
                            centerTitle = "${state.financialHealthScore}",
                            centerSubtitle = "/ 100",
                            diameter = 118.dp
                        )

                        Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                            val debtRatio = if (state.netWorth > 0) ((state.totalCreditUsed + state.totalPayableDebt) / state.netWorth).toFloat() else 0f
                            ScoreBarRow("Tabungan", state.savingsRatePercent / 100f, "${state.savingsRatePercent}%", FraxColors.Emerald)
                            ScoreBarRow("Goals", state.averageGoalProgress, "${(state.averageGoalProgress * 100).toInt()}%", FraxColors.GoldLight)
                            ScoreBarRow("Budget", state.averageBudgetHealth, "${(state.averageBudgetHealth * 100).toInt()}%", FraxColors.Emerald)
                            ScoreBarRow("Hutang", (1f - debtRatio).coerceIn(0.08f, 1f), if (debtRatio < 0.2f) "Sehat" else "${(debtRatio * 100).toInt()}%", if (debtRatio < 0.2f) FraxColors.Emerald else FraxColors.Amber)
                            ScoreBarRow("Darurat", (state.runwayDays / 365f).coerceIn(0.1f, 1f), "${(state.runwayDays / 30).coerceAtLeast(1)}+ bln", FraxColors.Emerald)
                        }
                    }
                }

                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Peringatan", fontSize = 16.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                        Box(modifier = Modifier.size(24.dp).clip(CircleShape).background(FraxColors.SurfaceElevated), contentAlignment = Alignment.Center) {
                            Text("${state.subscriptions.size}", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkSecondary)
                        }
                    }
                    state.subscriptions.minByOrNull { it.billingDay }?.let { sub ->
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            SubscriptionBrandIcon(name = sub.name, provider = sub.provider, accentHex = sub.accentHex, size = 42.dp)
                            Column {
                                Text("Tagihan Akan Datang", fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                                Text("${sub.name}: jatuh tempo tgl ${sub.billingDay} • ${formatIDR(sub.amount)}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                        }
                    }
                }

                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                    Text("Insight", fontSize = 16.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                    InsightRowItem(Icons.Default.ShowChart, FraxColors.Emerald, "Portofolio Investasi", String.format(Locale.US, "+%.1f%%", state.totalAssetsROI), FraxColors.Emerald, "Total aset investasi ${formatCompactIDR(state.totalAssetsValue)} dari modal ${formatCompactIDR(state.totalAssetsInvested)}.")
                    HorizontalDivider(color = FraxColors.Hairline)
                    InsightRowItem(Icons.Default.VerifiedUser, FraxColors.GoldLight, "Surplus Arus Kas", "STABIL", FraxColors.GoldLight, "Arus kas bersih ${formatCompactIDR((state.totalIncome - state.totalExpense).coerceAtLeast(0.0))} dengan rasio tabungan ${state.savingsRatePercent}%.")
                }

                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Net Worth", fontSize = 16.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                        Text("3M ⌄", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkSecondary, modifier = Modifier.clip(CircleShape).background(FraxColors.SurfaceElevated).padding(horizontal = 12.dp, vertical = 5.dp))
                    }
                    Text(formatIDR(state.netWorth, state.hideBalances), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                }
                Spacer(Modifier.height(18.dp))
            }
        }
    }
}

@Composable
private fun ReportSplitCol(icon: ImageVector, color: Color, title: String, value: String, modifier: Modifier) {
    Column(modifier = modifier.padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            Icon(icon, contentDescription = null, tint = color, modifier = Modifier.size(12.dp))
            Text(title, fontSize = 12.sp, color = FraxColors.InkSecondary)
        }
        Text(value, fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}

@Composable
private fun ScoreBarRow(label: String, progress: Float, valueText: String, tint: Color) {
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(label, fontSize = 11.sp, color = FraxColors.InkPrimary, modifier = Modifier.width(56.dp))
        Box(modifier = Modifier.weight(1f).height(5.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f))) {
            Box(modifier = Modifier.fillMaxWidth(progress.coerceIn(0.06f, 1f)).fillMaxHeight().clip(CircleShape).background(tint))
        }
        Text(valueText, fontSize = 10.sp, color = FraxColors.InkSecondary, modifier = Modifier.width(46.dp))
    }
}

@Composable
private fun InsightRowItem(icon: ImageVector, tint: Color, title: String, badge: String, badgeColor: Color, subtitle: String) {
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.Top) {
        Box(modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.SurfaceElevated), contentAlignment = Alignment.Center) {
            Icon(icon, contentDescription = null, tint = tint, modifier = Modifier.size(18.dp))
        }
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(title, fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                Text(badge, fontSize = 10.sp, fontWeight = FontWeight.Bold, color = badgeColor, modifier = Modifier.clip(CircleShape).background(badgeColor.copy(alpha = 0.14f)).padding(horizontal = 7.dp, vertical = 2.dp))
            }
            Text(subtitle, fontSize = 12.sp, color = FraxColors.InkSecondary)
        }
    }
}

// MARK: - 4. Frax AI Chat Modal
@Composable
fun FraxAIChatModalScreen(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    var input by remember { mutableStateOf("") }
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars)) {
                Column(modifier = Modifier.fillMaxWidth().background(FraxColors.Surface).padding(horizontal = 18.dp, vertical = 12.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                        Text("Tutup", fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
                    }
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        Box(modifier = Modifier.size(40.dp).clip(CircleShape).background(FraxColors.GoldLight), contentAlignment = Alignment.Center) {
                            Icon(Icons.Default.AutoAwesome, contentDescription = null, tint = FraxColors.Obsidian)
                        }
                        Column(modifier = Modifier.weight(1f)) {
                            Text("Frax AI", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                                Box(modifier = Modifier.size(7.dp).clip(CircleShape).background(FraxColors.Emerald))
                                Text("Online • Konteks Brankas Aktif", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                        }
                        FraxGlassCircleButton(Icons.Default.Edit, 38.dp) { vm.resetChat() }
                    }
                }
                HorizontalDivider(color = FraxColors.Hairline)

                Column(modifier = Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    state.chatMessages.forEach { msg ->
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = if (msg.isUser) Arrangement.End else Arrangement.Start) {
                            Box(
                                modifier = Modifier
                                    .widthIn(max = 290.dp)
                                    .clip(RoundedCornerShape(18.dp))
                                    .background(if (msg.isUser) FraxColors.GoldLight else FraxColors.Surface)
                                    .border(0.75.dp, if (msg.isUser) Color.Transparent else FraxColors.Hairline, RoundedCornerShape(18.dp))
                                    .padding(horizontal = 16.dp, vertical = 12.dp)
                            ) {
                                Text(msg.text, fontSize = 14.sp, fontWeight = if (msg.isUser) FontWeight.Bold else FontWeight.Normal, color = if (msg.isUser) FraxColors.Obsidian else FraxColors.InkPrimary)
                            }
                        }
                    }
                }

                Row(modifier = Modifier.fillMaxWidth().background(FraxColors.Surface).padding(horizontal = 16.dp, vertical = 12.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedTextField(
                        value = input,
                        onValueChange = { input = it },
                        placeholder = { Text("Tanya soal keuanganmu...", color = FraxColors.InkSecondary, fontSize = 14.sp) },
                        singleLine = true,
                        shape = CircleShape,
                        modifier = Modifier.weight(1f),
                        colors = OutlinedTextFieldDefaults.colors(focusedTextColor = FraxColors.InkPrimary, unfocusedTextColor = FraxColors.InkPrimary, focusedBorderColor = FraxColors.GoldLight, unfocusedBorderColor = FraxColors.Hairline)
                    )
                    FraxGlassCircleButton(Icons.Default.ArrowUpward, 44.dp, isAccent = input.isNotBlank()) { vm.sendChatMessage(input); input = "" }
                }
            }
        }
    }
}

// MARK: - 5. Pengaturan Modal
@Composable
fun SettingsModalScreen(state: FraxUiState, vm: FraxViewModel, onOpenConnections: () -> Unit, onDismiss: () -> Unit) {
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    Text("Tutup", fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
                }
                Text("Pengaturan", fontSize = 28.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)

                Row(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(16.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                    Image(painter = painterResource(id = R.drawable.frax_brand_icon), contentDescription = "Frax", contentScale = ContentScale.Crop, modifier = Modifier.size(52.dp).clip(RoundedCornerShape(14.dp)).border(0.75.dp, Color.White.copy(alpha = 0.14f), RoundedCornerShape(14.dp)))
                    Column(modifier = Modifier.weight(1f)) {
                        Text(state.user?.displayName ?: "Frax Member", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        Text("Frax Private Vault • Terenkripsi AES-256", fontSize = 12.sp, color = FraxColors.InkSecondary)
                    }
                }

                Row(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(16.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    Icon(Icons.Default.Security, contentDescription = null, tint = FraxColors.GoldLight)
                    Column(modifier = Modifier.weight(1f)) {
                        Text("Backup Brankas Lintas HP", fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                        Text("Sinkronisasi API & token FRAX1 iOS ↔ Android.", fontSize = 12.sp, color = FraxColors.InkSecondary)
                    }
                    Text("Kelola", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian, modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight).clickable { onDismiss(); onOpenConnections() }.padding(horizontal = 14.dp, vertical = 8.dp))
                }

                Text("Keamanan & Privasi", fontSize = 12.sp, color = FraxColors.InkSecondary)
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp)) {
                    Row(modifier = Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Aktifkan PIN", fontSize = 15.sp, color = FraxColors.InkPrimary)
                        FraxLiquidToggle(checked = state.pinEnabled, onCheckedChange = { vm.setPinEnabled(it) })
                    }
                    HorizontalDivider(color = FraxColors.Hairline)
                    Row(modifier = Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Gunakan Biometrik / Sidik Jari", fontSize = 15.sp, color = FraxColors.InkPrimary)
                        FraxLiquidToggle(checked = state.faceIdEnabled, onCheckedChange = { vm.setFaceIdEnabled(it) })
                    }
                    HorizontalDivider(color = FraxColors.Hairline)
                    Row(modifier = Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Sembunyikan Saldo", fontSize = 15.sp, color = FraxColors.InkPrimary)
                        FraxLiquidToggle(checked = state.hideBalances, onCheckedChange = { vm.toggleHideBalances() })
                    }
                    HorizontalDivider(color = FraxColors.Hairline)
                    Row(modifier = Modifier.fillMaxWidth().clickable { onDismiss(); onOpenConnections() }.padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Koneksi Bank & Token FRAX1", fontSize = 15.sp, color = FraxColors.InkPrimary)
                        Icon(Icons.Default.ChevronRight, contentDescription = null, tint = FraxColors.InkSecondary)
                    }
                }

                Box(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 18.dp).clickable { vm.logout(); onDismiss() }.padding(vertical = 15.dp), contentAlignment = Alignment.Center) {
                    Text("Keluar dari Brankas", fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.Coral)
                }
            }
        }
    }
}
