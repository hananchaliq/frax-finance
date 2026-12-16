package com.frax.finance.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import java.util.Calendar
import java.util.Locale

@Composable
private fun ModalTopHeader(title: String, onAdd: () -> Unit, onDismiss: () -> Unit) {
    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
            Text("Tutup", fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
        }
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            Text(title, fontSize = 26.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
            FraxGlassCircleButton(Icons.Default.Add, 40.dp, isAccent = true, onClick = onAdd)
        }
    }
}

// MARK: - 1. Real Portfolio Assets Modal (Saham, Emas, Crypto, Deposito)
@Composable
fun PortfolioAssetsModal(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    var showAdd by remember { mutableStateOf(false) }

    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                ModalTopHeader("Portofolio Aset", { showAdd = true }, onDismiss)

                val pl = state.totalAssetsValue - state.totalAssetsInvested
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text("Nilai Portofolio Saat Ini", fontSize = 13.sp, color = FraxColors.InkSecondary)
                    Text(formatIDR(state.totalAssetsValue, state.hideBalances), fontSize = 31.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        val tint = if (pl >= 0) FraxColors.Emerald else FraxColors.Coral
                        Row(
                            modifier = Modifier.clip(CircleShape).background(tint.copy(alpha = 0.14f)).padding(horizontal = 10.dp, vertical = 4.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(4.dp)
                        ) {
                            Icon(if (pl >= 0) Icons.Default.NorthEast else Icons.Default.SouthEast, contentDescription = null, tint = tint, modifier = Modifier.size(12.dp))
                            Text("${if (pl >= 0) "+" else ""}${formatCompactIDR(pl, state.hideBalances)} (${String.format(Locale.US, "%.1f%%", state.totalAssetsROI)})", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = tint)
                        }
                        Text("Modal ${formatCompactIDR(state.totalAssetsInvested, state.hideBalances)}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                    }
                }

                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp)) {
                    state.assets.forEachIndexed { idx, item ->
                        Row(
                            modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 14.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(14.dp)
                        ) {
                            Box(modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.SurfaceElevated), contentAlignment = Alignment.Center) {
                                Icon(iconForAssetClass(item.assetClass), contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(18.dp))
                            }
                            Column(modifier = Modifier.weight(1f)) {
                                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                    Text(item.symbol, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                    Text(item.assetClass.label, fontSize = 10.sp, color = FraxColors.InkSecondary, modifier = Modifier.clip(CircleShape).background(FraxColors.SurfaceElevated).padding(horizontal = 6.dp, vertical = 2.dp))
                                }
                                Text("${item.name} • ${item.quantityLabel}", fontSize = 12.sp, color = FraxColors.InkSecondary, maxLines = 1, overflow = TextOverflow.Ellipsis)
                            }
                            Column(horizontalAlignment = Alignment.End) {
                                Text(formatIDR(item.currentValue, state.hideBalances), fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                Text(String.format(Locale.US, "%s%.1f%%", if (item.roiPercent >= 0) "+" else "", item.roiPercent), fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = if (item.roiPercent >= 0) FraxColors.Emerald else FraxColors.Coral)
                            }
                        }
                        if (idx < state.assets.lastIndex) HorizontalDivider(color = FraxColors.Hairline, modifier = Modifier.padding(start = 70.dp))
                    }
                }
            }
        }
    }

    if (showAdd) {
        var sym by remember { mutableStateOf("") }
        var name by remember { mutableStateOf("") }
        var qty by remember { mutableStateOf("1 Lot") }
        var inv by remember { mutableStateOf("") }
        var cur by remember { mutableStateOf("") }
        AlertDialog(
            onDismissRequest = { showAdd = false },
            containerColor = FraxColors.Surface,
            title = { Text("Tambah Aset Investasi", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = sym, onValueChange = { sym = it }, label = { Text("Kode (BBCA, BTC, ANTM)") })
                    OutlinedTextField(value = name, onValueChange = { name = it }, label = { Text("Nama Aset") })
                    OutlinedTextField(value = qty, onValueChange = { qty = it }, label = { Text("Unit (10 Lot / 5 Gram)") })
                    OutlinedTextField(value = inv, onValueChange = { inv = it.filter { c -> c.isDigit() } }, label = { Text("Modal Awal (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    OutlinedTextField(value = cur, onValueChange = { cur = it.filter { c -> c.isDigit() } }, label = { Text("Nilai Saat Ini (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                }
            },
            confirmButton = {
                Button(onClick = {
                    val iVal = inv.toDoubleOrNull() ?: 0.0
                    val cVal = cur.toDoubleOrNull() ?: iVal
                    vm.addAsset(sym.ifBlank { "ASET" }, name.ifBlank { "Investasi" }, AssetClass.STOCK, iVal, cVal, qty)
                    showAdd = false
                }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAdd = false }) { Text("Batal") } }
        )
    }
}

// MARK: - 2. Real Savings Goals Modal
@Composable
fun GoalsModal(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    var showAdd by remember { mutableStateOf(false) }

    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                ModalTopHeader("Target Tabungan", { showAdd = true }, onDismiss)
                val saved = state.goals.sumOf { it.savedAmount }
                val target = state.goals.sumOf { it.targetAmount }
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text("Terkumpul di ${state.goals.size} Target", fontSize = 13.sp, color = FraxColors.InkSecondary)
                    Text(formatIDR(saved, state.hideBalances), fontSize = 29.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                    Text("Dari total target ${formatCompactIDR(target, state.hideBalances)}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                }

                state.goals.forEach { g ->
                    Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Row(modifier = Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            Box(modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.SurfaceElevated), contentAlignment = Alignment.Center) {
                                Icon(Icons.Default.Adjust, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(18.dp))
                            }
                            Column(modifier = Modifier.weight(1f)) {
                                Text(g.title, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                Text("Target ${g.targetDateLabel} • ${(g.progress * 100).toInt()}%", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                            Text(
                                "Setor",
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Bold,
                                color = FraxColors.Obsidian,
                                modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight).clickable {
                                    state.accounts.firstOrNull()?.let { vm.contributeToGoal(g.id, it.id, 500_000.0) }
                                }.padding(horizontal = 14.dp, vertical = 7.dp)
                            )
                        }
                        Box(modifier = Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f))) {
                            Box(modifier = Modifier.fillMaxWidth(g.progress.coerceAtLeast(0.05f)).fillMaxHeight().clip(CircleShape).background(FraxColors.GoldLight))
                        }
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                            Text(formatIDR(g.savedAmount, state.hideBalances), fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            Text("Target ${formatCompactIDR(g.targetAmount, state.hideBalances)}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                        }
                    }
                }
            }
        }
    }

    if (showAdd) {
        var title by remember { mutableStateOf("") }
        var target by remember { mutableStateOf("") }
        AlertDialog(
            onDismissRequest = { showAdd = false },
            containerColor = FraxColors.Surface,
            title = { Text("Tambah Target Tabungan", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = title, onValueChange = { title = it }, label = { Text("Nama Target") })
                    OutlinedTextField(value = target, onValueChange = { target = it.filter { c -> c.isDigit() } }, label = { Text("Nominal Target (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                }
            },
            confirmButton = {
                Button(onClick = { vm.addGoal(title.ifBlank { "Target Baru" }, target.toDoubleOrNull() ?: 5_000_000.0, 0.0, "Des 2027"); showAdd = false }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAdd = false }) { Text("Batal") } }
        )
    }
}

// MARK: - 3. Real Per-Category Monthly Budgets Modal (Finnit-Style 44-Tick Radial Gauge + Live "HARI INI" Needle!)
@Composable
fun BudgetModal(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    var selectedFilter by remember { mutableStateOf<String?>(null) }
    var showAdd by remember { mutableStateOf(false) }

    val activeTint = when {
        selectedFilter == null -> FraxColors.GoldLight
        selectedFilter!!.lowercase().contains("makan") -> FraxColors.Emerald
        selectedFilter!!.lowercase().contains("belanja") -> FraxColors.Amber
        selectedFilter!!.lowercase().contains("util") -> FraxColors.Coral
        else -> FraxColors.GoldLight
    }

    val filtered = if (selectedFilter == null) state.budgets else state.budgets.filter { it.categoryName == selectedFilter }
    val totalLim = filtered.sumOf { it.monthlyLimit }
    val totalSpent = filtered.sumOf { state.spentForCategory(it.categoryName) }
    val remaining = (totalLim - totalSpent).coerceAtLeast(0.0)
    val spentRatio = if (totalLim > 0) (totalSpent / totalLim).toFloat().coerceIn(0f, 1f) else 0f
    val leftPct = ((1f - spentRatio) * 100).toInt().coerceAtLeast(0)
    val cal = remember { Calendar.getInstance() }
    val dayOfMonth = cal.get(Calendar.DAY_OF_MONTH)
    val daysInMonth = cal.getActualMaximum(Calendar.DAY_OF_MONTH).coerceAtLeast(28)
    val daysLeft = (daysInMonth - dayOfMonth + 1).coerceAtLeast(1)
    val todayRatio = dayOfMonth.toFloat() / daysInMonth.toFloat()

    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Box(modifier = Modifier.fillMaxSize()) {
                // Subtle category-adaptive ambient top wash
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(260.dp)
                        .background(Brush.verticalGradient(listOf(activeTint.copy(alpha = 0.11f), Color.Transparent)))
                )

                Column(
                    modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    ModalTopHeader("Anggaran Bulanan", { showAdd = true }, onDismiss)

                    // Category Filter Pills
                    Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        val allActive = selectedFilter == null
                        Row(
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(if (allActive) activeTint else FraxColors.Surface)
                                .border(0.75.dp, if (allActive) Color.Transparent else FraxColors.Hairline, CircleShape)
                                .clickable { selectedFilter = null }
                                .padding(horizontal = 13.dp, vertical = 8.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(5.dp)
                        ) {
                            Icon(Icons.Default.GridView, contentDescription = null, tint = if (allActive) FraxColors.Obsidian else FraxColors.InkSecondary, modifier = Modifier.size(13.dp))
                            Text("Semua", fontSize = 12.sp, fontWeight = if (allActive) FontWeight.Bold else FontWeight.Medium, color = if (allActive) FraxColors.Obsidian else FraxColors.InkSecondary)
                        }
                        state.budgets.forEach { b ->
                            val active = selectedFilter == b.categoryName
                            Row(
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(if (active) activeTint else FraxColors.Surface)
                                    .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                    .clickable { selectedFilter = b.categoryName }
                                    .padding(horizontal = 13.dp, vertical = 8.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(5.dp)
                            ) {
                                Icon(iconForCategory(b.categoryName), contentDescription = null, tint = if (active) FraxColors.Obsidian else FraxColors.InkSecondary, modifier = Modifier.size(13.dp))
                                Text(b.categoryName, fontSize = 12.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium, color = if (active) FraxColors.Obsidian else FraxColors.InkSecondary)
                            }
                        }
                    }

                    // Finnit-Inspired 44-Tick Precision Semicircular Budget Gauge + Live "HARI INI" Needle
                    Column(
                        modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 22.dp).padding(16.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        FraxTickRadialGauge(
                            progress = spentRatio,
                            tickCount = 44,
                            accentColor = if (spentRatio >= 0.9f) FraxColors.Coral else activeTint,
                            todayMarkerRatio = todayRatio,
                            centerTitle = formatCompactIDR(remaining, state.hideBalances),
                            centerSubtitle = "${(spentRatio * 100).toInt()}% terpakai • Hari ke-$dayOfMonth/$daysInMonth",
                            topBadge = "$leftPct% tersisa",
                            diameter = 224.dp
                        )

                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(RoundedCornerShape(16.dp))
                                .background(FraxColors.SurfaceElevated)
                                .padding(vertical = 12.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Column(modifier = Modifier.weight(1f).padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                                Text("Aman / Hari", fontSize = 11.sp, color = FraxColors.InkSecondary)
                                Text(formatCompactIDR(remaining / daysLeft, state.hideBalances), fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            }
                            Box(modifier = Modifier.width(0.75.dp).height(34.dp).background(FraxColors.Hairline))
                            Column(modifier = Modifier.weight(1f).padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                                Text("Batas Bulanan", fontSize = 11.sp, color = FraxColors.InkSecondary)
                                Text(formatCompactIDR(totalLim, state.hideBalances), fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            }
                        }
                    }

                    Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp)) {
                        filtered.forEachIndexed { idx, b ->
                            val spent = state.spentForCategory(b.categoryName)
                            val ratio = if (b.monthlyLimit > 0) (spent / b.monthlyLimit).toFloat().coerceIn(0f, 1f) else 0f
                            val barColor = when { ratio >= 0.9f -> FraxColors.Coral; ratio >= 0.7f -> FraxColors.Amber; else -> FraxColors.Emerald }
                            Column(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Row(modifier = Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                                    Box(modifier = Modifier.size(32.dp).clip(RoundedCornerShape(10.dp)).background(FraxColors.SurfaceElevated), contentAlignment = Alignment.Center) {
                                        Icon(iconForCategory(b.categoryName), contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(16.dp))
                                    }
                                    Text(b.categoryName, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, modifier = Modifier.weight(1f))
                                    Text("${(ratio * 100).toInt()}%", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = barColor)
                                }
                                Box(modifier = Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f))) {
                                    Box(modifier = Modifier.fillMaxWidth(ratio.coerceAtLeast(0.04f)).fillMaxHeight().clip(CircleShape).background(barColor))
                                }
                                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                    Text("Terpakai ${formatCompactIDR(spent, state.hideBalances)}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                                    Text("Sisa ${formatCompactIDR((b.monthlyLimit - spent).coerceAtLeast(0.0), state.hideBalances)}", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                                }
                            }
                            if (idx < filtered.lastIndex) HorizontalDivider(color = FraxColors.Hairline, modifier = Modifier.padding(horizontal = 16.dp))
                        }
                    }
                    Spacer(Modifier.height(16.dp))
                }
            }
        }
    }

    if (showAdd) {
        var cat by remember { mutableStateOf("Makanan") }
        var lim by remember { mutableStateOf("") }
        AlertDialog(
            onDismissRequest = { showAdd = false },
            containerColor = FraxColors.Surface,
            title = { Text("Atur Anggaran Kategori", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = cat, onValueChange = { cat = it }, label = { Text("Kategori") })
                    OutlinedTextField(value = lim, onValueChange = { lim = it.filter { c -> c.isDigit() } }, label = { Text("Batas Bulanan (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                }
            },
            confirmButton = {
                Button(onClick = { vm.setBudget(cat, lim.toDoubleOrNull() ?: 1_000_000.0); showAdd = false }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAdd = false }) { Text("Batal") } }
        )
    }
}

// MARK: - 4. Real Debts & Receivables Modal
@Composable
fun DebtsModal(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    var seg by remember { mutableIntStateOf(0) }
    var showAdd by remember { mutableStateOf(false) }

    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                ModalTopHeader("Hutang & Piutang", { showAdd = true }, onDismiss)
                FraxGlassSegmentedControl(listOf("Hutang Saya", "Piutang"), seg, { seg = it })

                val dir = if (seg == 0) DebtDirection.PAYABLE else DebtDirection.RECEIVABLE
                val list = state.debts.filter { it.direction == dir }
                val totalRem = if (seg == 0) state.totalPayableDebt else state.totalReceivableDebt
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text(if (seg == 0) "Sisa Kewajiban Hutang" else "Sisa Piutang Belum Masuk", fontSize = 13.sp, color = FraxColors.InkSecondary)
                    Text(formatIDR(totalRem, state.hideBalances), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, color = if (seg == 0) FraxColors.Coral else FraxColors.Emerald)
                }

                list.forEach { d ->
                    Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(d.personName, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                Text("${d.note} • Tempo ${d.dueDateLabel}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                            if (d.remaining > 0) {
                                Text("Catat Bayar", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian, modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight).clickable { vm.recordDebtPayment(d.id, minOf(d.remaining, 500_000.0)) }.padding(horizontal = 12.dp, vertical = 6.dp))
                            }
                        }
                        Box(modifier = Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f))) {
                            Box(modifier = Modifier.fillMaxWidth(d.progress.coerceAtLeast(0.05f)).fillMaxHeight().clip(CircleShape).background(if (seg == 0) FraxColors.GoldLight else FraxColors.Emerald))
                        }
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                            Text("Sisa ${formatIDR(d.remaining, state.hideBalances)}", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            Text("Total ${formatCompactIDR(d.totalAmount, state.hideBalances)}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                        }
                    }
                }
            }
        }
    }

    if (showAdd) {
        var person by remember { mutableStateOf("") }
        var note by remember { mutableStateOf("") }
        var tot by remember { mutableStateOf("") }
        AlertDialog(
            onDismissRequest = { showAdd = false },
            containerColor = FraxColors.Surface,
            title = { Text("Tambah ${if (seg == 0) "Hutang" else "Piutang"}", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = person, onValueChange = { person = it }, label = { Text("Nama Pihak") })
                    OutlinedTextField(value = note, onValueChange = { note = it }, label = { Text("Keterangan") })
                    OutlinedTextField(value = tot, onValueChange = { tot = it.filter { c -> c.isDigit() } }, label = { Text("Total (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                }
            },
            confirmButton = {
                Button(onClick = { vm.addDebt(person.ifBlank { "Pihak Lain" }, note.ifBlank { "Catatan" }, tot.toDoubleOrNull() ?: 0.0, "Bulan Depan", if (seg == 0) DebtDirection.PAYABLE else DebtDirection.RECEIVABLE); showAdd = false }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAdd = false }) { Text("Batal") } }
        )
    }
}

// MARK: - 5. Real Installments Modal (Cicilan & Tenor)
@Composable
fun InstallmentsModal(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    var showAdd by remember { mutableStateOf(false) }

    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                ModalTopHeader("Cicilan & Tenor", { showAdd = true }, onDismiss)
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(18.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    Text("Komitmen Cicilan per Bulan", fontSize = 13.sp, color = FraxColors.InkSecondary)
                    Text(formatIDR(state.monthlyInstallmentTotal, state.hideBalances), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                }

                state.installments.forEach { inst ->
                    Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                            Column(modifier = Modifier.weight(1f)) {
                                Text(inst.title, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                Text("${inst.provider} • Tgl ${inst.billingDay} • ${inst.paidMonths}/${inst.totalMonths} bln", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                            if (inst.remainingMonths > 0) {
                                Text("Bayar 1 Bln", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian, modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight).clickable { state.accounts.firstOrNull()?.let { vm.payInstallmentMonth(inst.id, it.id) } }.padding(horizontal = 12.dp, vertical = 6.dp))
                            }
                        }
                        Box(modifier = Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f))) {
                            Box(modifier = Modifier.fillMaxWidth(inst.progress.coerceAtLeast(0.05f)).fillMaxHeight().clip(CircleShape).background(FraxColors.GoldLight))
                        }
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                            Text("${formatIDR(inst.monthlyAmount, state.hideBalances)}/bln", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            Text("Sisa ${inst.remainingMonths} bln (${formatCompactIDR(inst.remainingTotal)})", fontSize = 12.sp, color = FraxColors.InkSecondary)
                        }
                    }
                }
            }
        }
    }

    if (showAdd) {
        var title by remember { mutableStateOf("") }
        var prov by remember { mutableStateOf("BCA 0%") }
        var mo by remember { mutableStateOf("") }
        var ten by remember { mutableStateOf("12") }
        AlertDialog(
            onDismissRequest = { showAdd = false },
            containerColor = FraxColors.Surface,
            title = { Text("Tambah Cicilan", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = title, onValueChange = { title = it }, label = { Text("Nama Barang") })
                    OutlinedTextField(value = prov, onValueChange = { prov = it }, label = { Text("Penyedia") })
                    OutlinedTextField(value = mo, onValueChange = { mo = it.filter { c -> c.isDigit() } }, label = { Text("Cicilan/Bln (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    OutlinedTextField(value = ten, onValueChange = { ten = it.filter { c -> c.isDigit() } }, label = { Text("Tenor (Bln)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                }
            },
            confirmButton = {
                Button(onClick = { vm.addInstallment(title.ifBlank { "Cicilan" }, prov, mo.toDoubleOrNull() ?: 0.0, (ten.toIntOrNull() ?: 12).coerceAtLeast(1), 15); showAdd = false }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAdd = false }) { Text("Batal") } }
        )
    }
}

// MARK: - 6. Dedicated Subscriptions Manager Modal
@Composable
fun SubscriptionsManagerModal(state: FraxUiState, vm: FraxViewModel, onOpenCalendar: () -> Unit, onDismiss: () -> Unit) {
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                ModalTopHeader("Langganan Rutin", { onDismiss(); onOpenCalendar() }, onDismiss)
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    Column(modifier = Modifier.weight(1f).fraxGlassCard(cornerRadius = 18.dp).padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text("Per Bulan", fontSize = 12.sp, color = FraxColors.InkSecondary)
                        Text(formatIDR(state.monthlySubTotal, state.hideBalances), fontSize = 18.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    }
                    Column(modifier = Modifier.weight(1f).fraxGlassCard(cornerRadius = 18.dp).padding(16.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text("Proyeksi / Tahun", fontSize = 12.sp, color = FraxColors.InkSecondary)
                        Text(formatCompactIDR(state.monthlySubTotal * 12, state.hideBalances), fontSize = 18.sp, fontWeight = FontWeight.Bold, color = FraxColors.GoldLight)
                    }
                }
                Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp)) {
                    val sorted = state.subscriptions.sortedBy { it.billingDay }
                    sorted.forEachIndexed { idx, sub ->
                        Row(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                            SubscriptionBrandIcon(name = sub.name, provider = sub.provider, accentHex = sub.accentHex, size = 42.dp)
                            Column(modifier = Modifier.weight(1f)) {
                                Text(sub.name, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                Text("Tgl ${sub.billingDay} • ${formatIDR(sub.amount, state.hideBalances)}", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                            FraxLiquidToggle(checked = sub.isAutoRenew, onCheckedChange = { vm.toggleSubscriptionAutoRenew(sub.id) })
                        }
                        if (idx < sorted.lastIndex) HorizontalDivider(color = FraxColors.Hairline, modifier = Modifier.padding(start = 70.dp))
                    }
                }
            }
        }
    }
}
