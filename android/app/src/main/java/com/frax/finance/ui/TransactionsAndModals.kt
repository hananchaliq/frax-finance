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
import androidx.compose.ui.graphics.Brush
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
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// MARK: - 1. Exact Savvr "Transaksi" Screen (savvr_06.png top)
@Composable
fun TransactionsScreen(
    state: FraxUiState,
    onOpenAddTx: () -> Unit
) {
    var filterIdx by remember { mutableIntStateOf(0) }
    val filterLabels = listOf("Semua", "Masuk", "Keluar", "Transfer")

    val filtered = state.transactions.filter { tx ->
        when (filterIdx) {
            1 -> tx.type == TransactionType.INCOME
            2 -> tx.type == TransactionType.EXPENSE
            3 -> tx.type == TransactionType.TRANSFER
            else -> true
        }
    }

    val timeFmt = remember { SimpleDateFormat("HH:mm", Locale.getDefault()) }
    val dateFmt = remember { SimpleDateFormat("EEEE, dd MMM", Locale("id", "ID")) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Canvas)
            .verticalScroll(rememberScrollState())
            .padding(top = 10.dp, bottom = 124.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text("Transaksi", fontSize = 28.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FraxGlassCircleButton(Icons.Default.Search, 40.dp) {}
                FraxGlassCircleButton(Icons.Default.FilterList, 40.dp) { filterIdx = (filterIdx + 1) % filterLabels.size }
                FraxGlassCircleButton(Icons.Default.Add, 40.dp, isAccent = true, onClick = onOpenAddTx)
            }
        }

        // Exact Savvr 4 Filter Pills: Semua | Masuk | Keluar | Transfer
        Row(
            modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp),
            horizontalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            filterLabels.forEachIndexed { idx, label ->
                val active = filterIdx == idx
                Text(
                    text = label,
                    fontSize = 13.sp,
                    fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                    color = if (active) FraxColors.Obsidian else FraxColors.InkSecondary,
                    modifier = Modifier
                        .clip(CircleShape)
                        .background(if (active) FraxColors.GoldLight else FraxColors.GlassElevated)
                        .border(0.8.dp, Color.White.copy(alpha = if (active) 0.35f else 0.1f), CircleShape)
                        .clickable { filterIdx = idx }
                        .padding(horizontal = 18.dp, vertical = 10.dp)
                )
            }
        }

        Text(dateFmt.format(Date()), fontSize = 13.sp, color = FraxColors.InkSecondary, modifier = Modifier.padding(horizontal = 18.dp))

        // Grouped Liquid Glass Transaction List
        Column(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp).fraxGlassCard(cornerRadius = 22.dp)
        ) {
            if (filtered.isEmpty()) {
                Text("Belum ada transaksi untuk filter ini.", fontSize = 13.sp, color = FraxColors.InkSecondary, modifier = Modifier.padding(24.dp))
            } else {
                filtered.forEachIndexed { idx, tx ->
                    Row(
                        modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 14.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(14.dp)
                    ) {
                        Box(
                            modifier = Modifier.size(44.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.07f)).border(0.7.dp, Color.White.copy(alpha = 0.1f), CircleShape),
                            contentAlignment = Alignment.Center
                        ) { Text(emojiForCategory(tx.category), fontSize = 20.sp) }

                        Column(modifier = Modifier.weight(1f)) {
                            Text(tx.title, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
                            Text(tx.merchant.ifBlank { "—" }, fontSize = 12.sp, color = FraxColors.InkSecondary, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        }

                        Column(horizontalAlignment = Alignment.End) {
                            val sign = when (tx.type) { TransactionType.INCOME -> "+"; TransactionType.TRANSFER -> "⇄"; else -> "-" }
                            Text(
                                "$sign${formatIDR(tx.amount, state.hideBalances)}",
                                fontSize = 15.sp,
                                fontWeight = FontWeight.Bold,
                                color = if (tx.type == TransactionType.INCOME) FraxColors.Emerald else FraxColors.InkPrimary
                            )
                            Text(timeFmt.format(Date(tx.timestampMillis)), fontSize = 11.sp, color = FraxColors.InkSecondary)
                        }
                    }
                    if (idx < filtered.lastIndex) {
                        HorizontalDivider(color = Color.White.copy(alpha = 0.08f), modifier = Modifier.padding(horizontal = 16.dp))
                    }
                }
            }
        }
    }
}

// MARK: - 2. Exact Savvr 3x4 "Lainnya" Liquid Glass Bottom Drawer (savvr_06.png)
@Composable
fun LainnyaBottomDrawer(
    onOpenWallet: () -> Unit,
    onOpenModal: (String) -> Unit
) {
    data class GridAction(val title: String, val icon: ImageVector, val action: () -> Unit)

    val items = listOf(
        GridAction("Aset", Icons.Default.ShowChart, onOpenWallet),
        GridAction("AI Chat", Icons.Default.AutoAwesome) { onOpenModal("ai") },
        GridAction("Goals", Icons.Default.Adjust) { onOpenModal("laporan") },
        GridAction("Budget", Icons.Default.PieChart) { onOpenModal("laporan") },
        GridAction("Hutang", Icons.Default.CreditCard, onOpenWallet),
        GridAction("Cicilan", Icons.Default.EventRepeat) { onOpenModal("kalender") },
        GridAction("Kalender", Icons.Default.CalendarMonth) { onOpenModal("kalender") },
        GridAction("Langganan", Icons.Default.Autorenew) { onOpenModal("kalender") },
        GridAction("Laporan", Icons.Default.BarChart) { onOpenModal("laporan") },
        GridAction("Dukungan", Icons.Default.Help) { onOpenModal("connections") },
        GridAction("Pengaturan", Icons.Default.Settings) { onOpenModal("settings") }
    )

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(topStart = 30.dp, topEnd = 30.dp))
            .background(Color(0xFF111317).copy(alpha = 0.96f))
            .border(0.9.dp, Color.White.copy(alpha = 0.14f), RoundedCornerShape(topStart = 30.dp, topEnd = 30.dp))
            .padding(top = 12.dp, bottom = 28.dp, start = 20.dp, end = 20.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(20.dp)
    ) {
        Box(modifier = Modifier.width(42.dp).height(5.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.28f)))

        items.chunked(3).forEach { rowItems ->
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                rowItems.forEach { item ->
                    Column(
                        modifier = Modifier.weight(1f).clickable { item.action() },
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .size(60.dp)
                                .clip(RoundedCornerShape(18.dp))
                                .background(Color(0xFF1C1F26))
                                .border(0.9.dp, Brush.linearGradient(listOf(Color.White.copy(alpha = 0.18f), FraxColors.GoldLight.copy(alpha = 0.22f))), RoundedCornerShape(18.dp)),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(item.icon, contentDescription = item.title, tint = FraxColors.GoldLight, modifier = Modifier.size(26.dp))
                        }
                        Text(item.title, fontSize = 12.sp, fontWeight = FontWeight.Medium, color = FraxColors.InkPrimary)
                    }
                }
                repeat(3 - rowItems.size) { Spacer(Modifier.weight(1f)) }
            }
        }
    }
}

// MARK: - 3. Exact Savvr "Laporan" Health Score Modal (savvr_03.png)
@Composable
fun LaporanModalScreen(state: FraxUiState, onDismiss: () -> Unit) {
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .windowInsetsPadding(WindowInsets.systemBars)
                    .verticalScroll(rememberScrollState())
                    .padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    Text("Tutup", fontSize = 16.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
                }

                Text("Laporan", fontSize = 28.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)

                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    ReportMiniCard(Icons.Default.SouthWest, FraxColors.Emerald, "Pemasukan", formatIDR(state.totalIncome, state.hideBalances), Modifier.weight(1f))
                    ReportMiniCard(Icons.Default.NorthEast, FraxColors.Coral, "Pengeluaran", formatIDR(state.totalExpense, state.hideBalances), Modifier.weight(1f))
                }

                // Exact Savvr "Skor Kesehatan Keuangan" Circular Arc Ring + 5 Breakdown Bars
                Column(
                    modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 22.dp).padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Column {
                            Text("Skor Kesehatan Keuangan", fontSize = 13.sp, color = FraxColors.InkSecondary)
                            Text(state.financialHealthLabel, fontSize = 19.sp, fontWeight = FontWeight.Bold, color = FraxColors.GoldLight)
                        }
                        Box(modifier = Modifier.size(28.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f)), contentAlignment = Alignment.Center) {
                            Icon(Icons.Default.Check, contentDescription = null, tint = FraxColors.Emerald, modifier = Modifier.size(14.dp))
                        }
                    }

                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(18.dp)) {
                        Box(modifier = Modifier.size(106.dp), contentAlignment = Alignment.Center) {
                            val sweep = (state.financialHealthScore / 100f) * 360f
                            Canvas(modifier = Modifier.fillMaxSize()) {
                                drawArc(Color.White.copy(alpha = 0.1f), 0f, 360f, false, style = Stroke(24f, cap = StrokeCap.Round))
                                drawArc(
                                    brush = Brush.sweepGradient(listOf(FraxColors.GoldLight, FraxColors.Amber, FraxColors.Emerald)),
                                    startAngle = -90f,
                                    sweepAngle = sweep,
                                    useCenter = false,
                                    style = Stroke(24f, cap = StrokeCap.Round)
                                )
                            }
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                Text("${state.financialHealthScore}", fontSize = 27.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                                Text("/ 100", fontSize = 11.sp, color = FraxColors.InkSecondary)
                            }
                        }

                        Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(9.dp)) {
                            ScoreBarRow("Tabungan", state.savingsRatePercent / 100f, "${state.savingsRatePercent}%", FraxColors.Emerald)
                            ScoreBarRow("Goals", 0.92f, "92%", FraxColors.Emerald)
                            ScoreBarRow("Budget", 0.78f, "50/30/20", FraxColors.GoldLight)
                            ScoreBarRow("Hutang", 0.95f, "Rendah", FraxColors.Emerald)
                            ScoreBarRow("Darurat", (state.runwayDays / 365f).coerceIn(0.1f, 1f), "${(state.runwayDays / 30).coerceAtLeast(1)}+ mo", FraxColors.Emerald)
                        }
                    }
                }

                // Peringatan Card
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 22.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Peringatan", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        Box(modifier = Modifier.size(24.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f)), contentAlignment = Alignment.Center) {
                            Text("${state.subscriptions.size.coerceAtLeast(1)}", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkSecondary)
                        }
                    }
                    state.subscriptions.minByOrNull { it.billingDay }?.let { sub ->
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            SubscriptionBrandIcon(name = sub.name, provider = sub.provider, accentHex = sub.accentHex, size = 42.dp)
                            Column {
                                Text("Tagihan Akan Datang", fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                Text("${sub.name}: jatuh tempo tgl ${sub.billingDay} • ${formatIDR(sub.amount)}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                        }
                    }
                }

                // Insight Card
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 22.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                    Text("Insight", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    InsightRowItem(Icons.Default.TrendingDown, Color(0xFF1E293B), Color(0xFF60A5FA), "Pengeluaran Terkendali", "TINGGI", FraxColors.Coral, "Arus kas bulan ini surplus ${formatCompactIDR((state.totalIncome - state.totalExpense).coerceAtLeast(0.0))}.")
                    HorizontalDivider(color = Color.White.copy(alpha = 0.08f))
                    InsightRowItem(Icons.Default.AutoAwesome, FraxColors.Gold.copy(alpha = 0.18f), FraxColors.GoldLight, "Pengeluaran Konsisten", "RENDAH", FraxColors.InkSecondary, "Kamu mengelola uang dengan disiplin, teruskan!")
                }

                // Net Worth Card
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 22.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Net Worth", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        Text("3M ⌄", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkSecondary, modifier = Modifier.clip(CircleShape).background(Color.White.copy(alpha = 0.08f)).padding(horizontal = 12.dp, vertical = 5.dp))
                    }
                    Text(formatIDR(state.totalBalance, state.hideBalances), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                }
                Spacer(Modifier.height(18.dp))
            }
        }
    }
}

@Composable
private fun ReportMiniCard(icon: ImageVector, color: Color, title: String, value: String, modifier: Modifier) {
    Column(modifier = modifier.fraxGlassCard(cornerRadius = 18.dp).padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            Icon(icon, contentDescription = null, tint = color, modifier = Modifier.size(13.dp))
            Text(title, fontSize = 12.sp, color = FraxColors.InkSecondary)
        }
        Text(value, fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}

@Composable
private fun ScoreBarRow(label: String, progress: Float, valueText: String, tint: Color) {
    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        Text(label, fontSize = 11.sp, color = FraxColors.InkPrimary, modifier = Modifier.width(56.dp))
        Box(modifier = Modifier.weight(1f).height(5.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.09f))) {
            Box(modifier = Modifier.fillMaxWidth(progress.coerceIn(0.06f, 1f)).fillMaxHeight().clip(CircleShape).background(tint))
        }
        Text(valueText, fontSize = 10.sp, color = FraxColors.InkSecondary, modifier = Modifier.width(46.dp))
    }
}

@Composable
private fun InsightRowItem(icon: ImageVector, bg: Color, tint: Color, title: String, badge: String, badgeColor: Color, subtitle: String) {
    Row(horizontalArrangement = Arrangement.spacedBy(12.dp), verticalAlignment = Alignment.Top) {
        Box(modifier = Modifier.size(42.dp).clip(RoundedCornerShape(12.dp)).background(bg), contentAlignment = Alignment.Center) {
            Icon(icon, contentDescription = null, tint = tint, modifier = Modifier.size(20.dp))
        }
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Text(title, fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                Text(badge, fontSize = 9.sp, fontWeight = FontWeight.ExtraBold, color = badgeColor, modifier = Modifier.clip(CircleShape).background(badgeColor.copy(alpha = 0.16f)).padding(horizontal = 7.dp, vertical = 2.dp))
            }
            Text(subtitle, fontSize = 12.sp, color = FraxColors.InkSecondary)
        }
    }
}

// MARK: - 4. Exact Savvr "Frax AI" Chat Modal (savvr_09.png)
@Composable
fun FraxAIChatModalScreen(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    var input by remember { mutableStateOf("") }
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars)) {
                Column(modifier = Modifier.fillMaxWidth().background(Color(0xFF121419)).padding(horizontal = 18.dp, vertical = 12.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                        Text("Tutup", fontSize = 16.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
                    }
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        Box(modifier = Modifier.size(42.dp).clip(CircleShape).background(FraxColors.GoldLight), contentAlignment = Alignment.Center) {
                            Icon(Icons.Default.AutoAwesome, contentDescription = null, tint = FraxColors.Obsidian)
                        }
                        Column(modifier = Modifier.weight(1f)) {
                            Text("Frax AI", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                                Box(modifier = Modifier.size(7.dp).clip(CircleShape).background(FraxColors.Emerald))
                                Text("Online", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                        }
                        FraxGlassCircleButton(Icons.Default.Edit, 38.dp) { vm.resetChat() }
                    }
                }
                HorizontalDivider(color = Color.White.copy(alpha = 0.08f))

                Column(modifier = Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    state.chatMessages.forEach { msg ->
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = if (msg.isUser) Arrangement.End else Arrangement.Start) {
                            Box(
                                modifier = Modifier
                                    .widthIn(max = 290.dp)
                                    .clip(RoundedCornerShape(18.dp))
                                    .background(if (msg.isUser) FraxColors.GoldLight else Color(0xFF1B1E24))
                                    .border(0.8.dp, Color.White.copy(alpha = 0.1f), RoundedCornerShape(18.dp))
                                    .padding(horizontal = 16.dp, vertical = 12.dp)
                            ) {
                                Text(msg.text, fontSize = 14.sp, fontWeight = if (msg.isUser) FontWeight.Bold else FontWeight.Normal, color = if (msg.isUser) FraxColors.Obsidian else FraxColors.InkPrimary)
                            }
                        }
                    }
                }

                Row(modifier = Modifier.fillMaxWidth().background(Color(0xFF121419)).padding(horizontal = 16.dp, vertical = 12.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedTextField(
                        value = input,
                        onValueChange = { input = it },
                        placeholder = { Text("Tanya soal keuanganmu...", color = FraxColors.InkSecondary, fontSize = 14.sp) },
                        singleLine = true,
                        shape = CircleShape,
                        modifier = Modifier.weight(1f),
                        colors = OutlinedTextFieldDefaults.colors(focusedTextColor = FraxColors.InkPrimary, unfocusedTextColor = FraxColors.InkPrimary, focusedBorderColor = FraxColors.GoldLight, unfocusedBorderColor = Color.White.copy(alpha = 0.14f))
                    )
                    FraxGlassCircleButton(Icons.Default.ArrowUpward, 44.dp, isAccent = input.isNotBlank()) {
                        vm.sendChatMessage(input); input = ""
                    }
                }
            }
        }
    }
}

// MARK: - 5. Exact Savvr "Pengaturan" Modal with Liquid Glass Toggles (savvr_07.png)
@Composable
fun SettingsModalScreen(state: FraxUiState, vm: FraxViewModel, onOpenConnections: () -> Unit, onDismiss: () -> Unit) {
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                    Text("Tutup", fontSize = 16.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
                }
                Text("Pengaturan", fontSize = 28.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)

                Row(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 22.dp).padding(16.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                    Image(
                        painter = painterResource(id = R.drawable.frax_brand_icon),
                        contentDescription = "Frax",
                        contentScale = ContentScale.Crop,
                        modifier = Modifier.size(54.dp).clip(CircleShape).border(1.5.dp, FraxColors.GoldLight, CircleShape)
                    )
                    Column(modifier = Modifier.weight(1f)) {
                        Text(state.user?.displayName ?: "Frax Member", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        Text("Frax Vault Pro • Aktif", fontSize = 12.sp, color = FraxColors.InkSecondary)
                    }
                    Icon(Icons.Default.ChevronRight, contentDescription = null, tint = FraxColors.InkSecondary)
                }

                // Coral Alert Card
                Row(
                    modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(20.dp)).background(FraxColors.Coral.copy(alpha = 0.14f)).border(0.9.dp, FraxColors.Coral.copy(alpha = 0.35f), RoundedCornerShape(20.dp)).padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Icon(Icons.Default.Warning, contentDescription = null, tint = FraxColors.Coral)
                    Column(modifier = Modifier.weight(1f)) {
                        Text("Backup Brankas Lintas HP", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        Text("Koneksi API & token FRAX1 terenkripsi AES-256.", fontSize = 11.sp, color = FraxColors.InkSecondary)
                    }
                    Text("Kelola", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = Color.White, modifier = Modifier.clip(CircleShape).background(FraxColors.Coral).clickable { onDismiss(); onOpenConnections() }.padding(horizontal = 14.dp, vertical = 8.dp))
                }

                Text("Keamanan", fontSize = 13.sp, color = FraxColors.InkSecondary)
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp)) {
                    Row(modifier = Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Aktifkan PIN", fontSize = 15.sp, color = FraxColors.InkPrimary)
                        FraxLiquidToggle(checked = state.pinEnabled, onCheckedChange = { vm.setPinEnabled(it) })
                    }
                    HorizontalDivider(color = Color.White.copy(alpha = 0.08f))
                    Row(modifier = Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Gunakan Biometrik / Sidik Jari", fontSize = 15.sp, color = FraxColors.InkPrimary)
                        FraxLiquidToggle(checked = state.faceIdEnabled, onCheckedChange = { vm.setFaceIdEnabled(it) })
                    }
                    HorizontalDivider(color = Color.White.copy(alpha = 0.08f))
                    Row(modifier = Modifier.fillMaxWidth().clickable { onDismiss(); onOpenConnections() }.padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Privasi, Auto-Detect & Data", fontSize = 15.sp, color = FraxColors.InkPrimary)
                        Icon(Icons.Default.ChevronRight, contentDescription = null, tint = FraxColors.InkSecondary)
                    }
                }

                Box(
                    modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 18.dp).clickable { vm.logout(); onDismiss() }.padding(vertical = 14.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Text("Keluar dari Brankas", fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.Coral)
                }
            }
        }
    }
}
