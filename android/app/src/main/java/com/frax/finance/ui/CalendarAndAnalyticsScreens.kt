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
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

@Composable
fun CalendarModalScreen(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            CalendarScreen(state = state, vm = vm, onDismiss = onDismiss)
        }
    }
}

@Composable
fun CalendarScreen(state: FraxUiState, vm: FraxViewModel, onDismiss: (() -> Unit)? = null) {
    var monthOffset by remember { mutableIntStateOf(0) }
    var selectedDay by remember { mutableIntStateOf(if (state.subscriptions.any { it.billingDay == 20 }) 20 else Calendar.getInstance().get(Calendar.DAY_OF_MONTH)) }
    var showAdd by remember { mutableStateOf(false) }

    val monthMeta = remember(monthOffset) {
        val cal = Calendar.getInstance().apply {
            set(Calendar.DAY_OF_MONTH, 1)
            add(Calendar.MONTH, monthOffset)
        }
        val fmt = SimpleDateFormat("MMMM yyyy", Locale("id", "ID"))
        val rawTitle = fmt.format(cal.time)
        val title = rawTitle.replaceFirstChar { if (it.isLowerCase()) it.titlecase(Locale("id", "ID")) else it.toString() }
        val daysInMonth = cal.getActualMaximum(Calendar.DAY_OF_MONTH)
        // Monday-first grid (Sen=0 .. Min=6)
        val dow = cal.get(Calendar.DAY_OF_WEEK) // Sun=1, Mon=2 .. Sat=7
        val leadingBlanks = (dow + 5) % 7
        Triple(title, daysInMonth, leadingBlanks)
    }

    val monthTitle = monthMeta.first
    val daysInMonth = monthMeta.second
    val leadingBlanks = monthMeta.third
    val safeSelectedDay = selectedDay.coerceIn(1, daysInMonth)

    val gridCells = remember(daysInMonth, leadingBlanks) {
        List(leadingBlanks) { null } + (1..daysInMonth).toList()
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Canvas)
            .windowInsetsPadding(WindowInsets.systemBars)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 18.dp, vertical = 12.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        if (onDismiss != null) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) {
                Text(
                    "Tutup",
                    fontSize = 15.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = FraxColors.GoldLight,
                    modifier = Modifier.clickable { onDismiss() }
                )
            }
        }

        // Dynamic Month Header + Real Working < > Month Switchers
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(monthTitle, fontSize = 26.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                FraxGlassCircleButton(Icons.Default.ChevronLeft, 38.dp) { monthOffset -= 1 }
                FraxGlassCircleButton(Icons.Default.ChevronRight, 38.dp) { monthOffset += 1 }
            }
        }

        // Unified 2-Col Hairline Summary Strip (ui-unslop: 1 cohesive container, crisp vector icons!)
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .fraxGlassCard(cornerRadius = 18.dp)
                .padding(vertical = 14.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(
                modifier = Modifier.weight(1f).padding(horizontal = 16.dp),
                verticalArrangement = Arrangement.spacedBy(5.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                    Icon(Icons.Default.SouthWest, contentDescription = null, tint = FraxColors.Emerald, modifier = Modifier.size(12.dp))
                    Text("Pemasukan", fontSize = 12.sp, color = FraxColors.InkSecondary)
                }
                Text(
                    formatIDR(state.totalIncome, state.hideBalances),
                    fontSize = 16.sp,
                    fontWeight = FontWeight.Bold,
                    color = FraxColors.InkPrimary,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
            Box(modifier = Modifier.width(0.75.dp).height(36.dp).background(FraxColors.Hairline))
            Column(
                modifier = Modifier.weight(1f).padding(horizontal = 16.dp),
                verticalArrangement = Arrangement.spacedBy(5.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                    Icon(Icons.Default.NorthEast, contentDescription = null, tint = FraxColors.Coral, modifier = Modifier.size(12.dp))
                    Text("Tagihan / Bln", fontSize = 12.sp, color = FraxColors.InkSecondary)
                }
                Text(
                    formatIDR(state.monthlySubTotal, state.hideBalances),
                    fontSize = 16.sp,
                    fontWeight = FontWeight.Bold,
                    color = FraxColors.InkPrimary,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }
        }

        // Weekday Labels (Mon..Sun)
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            listOf("Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min").forEach { wd ->
                Text(wd, fontSize = 12.sp, color = FraxColors.InkSecondary, textAlign = TextAlign.Center, modifier = Modifier.weight(1f))
            }
        }

        // Clean Matte OLED Calendar Grid with Real CDN Brand Logos
        Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
            gridCells.chunked(7).forEach { week ->
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    week.forEach { day ->
                        if (day == null) {
                            Spacer(Modifier.weight(1f).height(56.dp))
                        } else {
                            val subs = state.subscriptions.filter { it.billingDay == day }
                            val selected = safeSelectedDay == day
                            Column(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(56.dp)
                                    .clip(RoundedCornerShape(14.dp))
                                    .then(
                                        when {
                                            selected -> Modifier.background(FraxColors.GoldLight)
                                            subs.isNotEmpty() -> Modifier
                                                .background(FraxColors.Surface)
                                                .border(0.75.dp, FraxColors.HairlineStrong, RoundedCornerShape(14.dp))
                                            else -> Modifier
                                        }
                                    )
                                    .clickable { selectedDay = day },
                                horizontalAlignment = Alignment.CenterHorizontally,
                                verticalArrangement = Arrangement.Center
                            ) {
                                Text(
                                    "$day",
                                    fontSize = 13.sp,
                                    fontWeight = if (selected) FontWeight.ExtraBold else FontWeight.SemiBold,
                                    color = if (selected) FraxColors.Obsidian else FraxColors.InkPrimary
                                )
                                if (subs.isNotEmpty()) {
                                    Spacer(Modifier.height(3.dp))
                                    SubscriptionBrandIcon(
                                        name = subs.first().name,
                                        provider = subs.first().provider,
                                        accentHex = subs.first().accentHex,
                                        size = 18.dp
                                    )
                                    Spacer(Modifier.height(2.dp))
                                    Box(
                                        modifier = Modifier
                                            .size(4.dp)
                                            .clip(CircleShape)
                                            .background(if (selected) FraxColors.Obsidian else FraxColors.GoldLight)
                                    )
                                }
                            }
                        }
                    }
                    repeat(7 - week.size) { Spacer(Modifier.weight(1f)) }
                }
            }
        }

        // Selected Day Card with "+ Tambah" Action Pill
        Column(
            modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text("Tanggal $safeSelectedDay", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                Row(
                    modifier = Modifier
                        .clip(CircleShape)
                        .background(FraxColors.GoldLight)
                        .clickable { showAdd = true }
                        .padding(horizontal = 14.dp, vertical = 7.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Icon(Icons.Default.Add, contentDescription = null, tint = FraxColors.Obsidian, modifier = Modifier.size(15.dp))
                    Text("Tambah", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                }
            }

            val daySubs = state.subscriptions.filter { it.billingDay == safeSelectedDay }
            if (daySubs.isEmpty()) {
                Text("Tidak ada tagihan jatuh tempo di tanggal $safeSelectedDay.", fontSize = 13.sp, color = FraxColors.InkSecondary)
            } else {
                daySubs.forEachIndexed { idx, sub ->
                    SubscriptionDarkRow(sub = sub, state = state)
                    if (idx < daySubs.lastIndex) HorizontalDivider(color = FraxColors.Hairline, modifier = Modifier.padding(start = 52.dp))
                }
            }
        }

        // Cohesive Hairline-Divided List for All Subscriptions (ui-unslop: NO individual box spam!)
        if (state.subscriptions.isNotEmpty()) {
            Text("Semua Langganan & Pengingat H-1", fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
            val sorted = state.subscriptions.sortedBy { it.billingDay }
            Column(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp)) {
                sorted.forEachIndexed { idx, sub ->
                    Box(modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 13.dp)) {
                        SubscriptionDarkRow(sub = sub, state = state)
                    }
                    if (idx < sorted.lastIndex) HorizontalDivider(color = FraxColors.Hairline, modifier = Modifier.padding(start = 68.dp))
                }
            }
        }
        Spacer(Modifier.height(24.dp))
    }

    if (showAdd) {
        var name by remember { mutableStateOf("") }
        var provider by remember { mutableStateOf("") }
        var cat by remember { mutableStateOf(SubscriptionCategory.AI) }
        var amt by remember { mutableStateOf("") }
        var dayStr by remember { mutableStateOf(safeSelectedDay.toString()) }
        var autoRenew by remember { mutableStateOf(true) }

        AlertDialog(
            onDismissRequest = { showAdd = false },
            containerColor = FraxColors.Surface,
            title = { Text("Tambah Tagihan / Langganan", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = name, onValueChange = { name = it }, label = { Text("Nama (ChatGPT, PLN, PDAM, WiFi)") })
                    OutlinedTextField(value = provider, onValueChange = { provider = it }, label = { Text("Provider") })
                    Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        SubscriptionCategory.entries.forEach { c ->
                            FilterChip(selected = cat == c, onClick = { cat = c }, label = { Text(c.label, fontSize = 11.sp) })
                        }
                    }
                    OutlinedTextField(value = amt, onValueChange = { amt = it.filter { ch -> ch.isDigit() } }, label = { Text("Nominal/Bln (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    OutlinedTextField(value = dayStr, onValueChange = { dayStr = it.filter { ch -> ch.isDigit() } }, label = { Text("Tanggal (1-31)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Pengingat H-1 & Auto-Renew", fontSize = 13.sp, color = FraxColors.InkPrimary)
                        FraxLiquidToggle(checked = autoRenew, onCheckedChange = { autoRenew = it })
                    }
                }
            },
            confirmButton = {
                Button(
                    onClick = {
                        val d = (dayStr.toIntOrNull() ?: safeSelectedDay).coerceIn(1, 31)
                        val a = amt.toDoubleOrNull() ?: 0.0
                        vm.addSubscription(name.ifBlank { cat.label }, provider, cat, a, d, state.accounts.firstOrNull()?.id ?: "", autoRenew)
                        showAdd = false
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                ) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAdd = false }) { Text("Batal") } }
        )
    }
}

@Composable
private fun SubscriptionDarkRow(sub: SubscriptionItem, state: FraxUiState) {
    val acc = state.accounts.find { it.id == sub.accountId }
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        SubscriptionBrandIcon(name = sub.name, provider = sub.provider, accentHex = sub.accentHex, size = 40.dp)
        Column(modifier = Modifier.weight(1f)) {
            Text(sub.name, fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                Text("Tgl ${sub.billingDay} • ${acc?.institution ?: "Multi-Akun"}", fontSize = 11.sp, color = FraxColors.InkSecondary)
                Icon(Icons.Default.NotificationsActive, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(12.dp))
            }
        }
        Text(formatIDR(sub.amount, state.hideBalances), fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
    }
}
