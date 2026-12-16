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
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import java.util.Calendar

@Composable
fun CalendarScreen(state: FraxUiState, vm: FraxViewModel) {
    var selectedDay by remember { mutableIntStateOf(if (state.subscriptions.any { it.billingDay == 20 }) 20 else Calendar.getInstance().get(Calendar.DAY_OF_MONTH)) }
    var showAdd by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Pearl)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp)
            .padding(top = 14.dp, bottom = 104.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            Column {
                Text("Tagihan Bulanan", fontSize = 12.sp, color = FraxColors.Muted)
                Text(formatIDR(state.monthlySubTotal, state.hideBalances), fontSize = 24.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
            }
            IconButton(onClick = { showAdd = true }, modifier = Modifier.size(40.dp).clip(CircleShape).background(FraxColors.GoldLight)) {
                Icon(Icons.Default.Add, contentDescription = null, tint = FraxColors.Obsidian)
            }
        }

        // 1..31 Grid
        Column(modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(22.dp)).background(FraxColors.PureWhite).padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            val rows = (1..31).chunked(7)
            rows.forEach { week ->
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    week.forEach { day ->
                        val subs = state.subscriptions.filter { it.billingDay == day }
                        val selected = selectedDay == day
                        Column(
                            modifier = Modifier
                                .weight(1f)
                                .height(52.dp)
                                .clip(RoundedCornerShape(12.dp))
                                .background(if (selected) FraxColors.Obsidian else FraxColors.Pearl)
                                .border(1.dp, if (subs.isNotEmpty()) FraxColors.Gold else Color.Transparent, RoundedCornerShape(12.dp))
                                .clickable { selectedDay = day },
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.Center
                        ) {
                            Text("$day", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = if (selected) Color.White else FraxColors.Obsidian)
                            if (subs.isNotEmpty()) {
                                Spacer(Modifier.height(2.dp))
                                SubscriptionBrandIcon(name = subs.first().name, provider = subs.first().provider, accentHex = subs.first().accentHex, size = 18.dp)
                            }
                        }
                    }
                    repeat(7 - week.size) { Spacer(Modifier.weight(1f)) }
                }
            }
        }

        Text("Jatuh Tempo Tanggal $selectedDay", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
        val daySubs = state.subscriptions.filter { it.billingDay == selectedDay }
        if (daySubs.isEmpty()) {
            Text("Aman! Tidak ada tagihan di tanggal $selectedDay.", fontSize = 13.sp, color = FraxColors.Muted)
        } else {
            daySubs.forEach { sub ->
                SubscriptionRowCard(sub = sub, state = state)
            }
        }

        if (state.subscriptions.isNotEmpty()) {
            Text("Semua Langganan & Pengingat H-1", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
            state.subscriptions.sortedBy { it.billingDay }.forEach { sub ->
                SubscriptionRowCard(sub = sub, state = state)
            }
        }
    }

    if (showAdd) {
        var name by remember { mutableStateOf("") }
        var provider by remember { mutableStateOf("") }
        var cat by remember { mutableStateOf(SubscriptionCategory.AI) }
        var amt by remember { mutableStateOf("") }
        var dayStr by remember { mutableStateOf(selectedDay.toString()) }
        var autoRenew by remember { mutableStateOf(true) }

        AlertDialog(
            onDismissRequest = { showAdd = false },
            title = { Text("Tambah Tagihan / Langganan") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = name, onValueChange = { name = it }, label = { Text("Nama (ChatGPT, PLN, PDAM, WiFi)") })
                    OutlinedTextField(value = provider, onValueChange = { provider = it }, label = { Text("Provider") })
                    Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        SubscriptionCategory.entries.forEach { c ->
                            FilterChip(selected = cat == c, onClick = { cat = c }, label = { Text(c.label, fontSize = 11.sp) })
                        }
                    }
                    OutlinedTextField(value = amt, onValueChange = { amt = it }, label = { Text("Nominal/Bln (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    OutlinedTextField(value = dayStr, onValueChange = { dayStr = it }, label = { Text("Tanggal (1-31)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Perpanjang Otomatis", fontSize = 13.sp)
                        FraxLiquidToggle(checked = autoRenew, onCheckedChange = { autoRenew = it })
                    }
                }
            },
            confirmButton = {
                Button(onClick = {
                    val d = (dayStr.toIntOrNull() ?: selectedDay).coerceIn(1, 31)
                    val a = amt.filter { it.isDigit() }.toDoubleOrNull() ?: 0.0
                    vm.addSubscription(name.ifBlank { cat.label }, provider, cat, a, d, state.accounts.firstOrNull()?.id ?: "", autoRenew)
                    showAdd = false
                }) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAdd = false }) { Text("Batal") } }
        )
    }
}

@Composable
private fun SubscriptionRowCard(sub: SubscriptionItem, state: FraxUiState) {
    val acc = state.accounts.find { it.id == sub.accountId }
    Row(
        modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)).background(FraxColors.PureWhite).padding(14.dp),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        SubscriptionBrandIcon(name = sub.name, provider = sub.provider, accentHex = sub.accentHex, size = 42.dp)
        Column(modifier = Modifier.weight(1f)) {
            Text(sub.name, fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.Obsidian)
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                Text("Tgl ${sub.billingDay} • ${acc?.institution ?: "Multi-Akun"}", fontSize = 11.sp, color = FraxColors.Muted)
                Icon(Icons.Default.NotificationsActive, contentDescription = null, tint = FraxColors.Gold, modifier = Modifier.size(13.dp))
            }
        }
        Text(formatIDR(sub.amount, state.hideBalances), fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
    }
}

@Composable
fun AnalyticsScreen(state: FraxUiState, vm: FraxViewModel) {
    var question by remember { mutableStateOf("") }
    var answer by remember { mutableStateOf("Tanyakan apapun tentang Safe-to-Spend, tagihan terdekat, atau arus kas Frax-mu.") }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Pearl)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp)
            .padding(top = 14.dp, bottom = 104.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Text("Analitik & Frax AI", fontSize = 26.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)

        // Frax AI Obsidian Card
        Column(
            modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(24.dp)).background(FraxColors.Obsidian).border(1.dp, FraxColors.Gold.copy(alpha = 0.45f), RoundedCornerShape(24.dp)).padding(18.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Icon(Icons.Default.AutoAwesome, contentDescription = null, tint = FraxColors.GoldLight)
                Text("Frax AI Assistant", fontWeight = FontWeight.Bold, color = Color.White)
            }
            Text(answer, fontSize = 13.sp, color = Color.White.copy(alpha = 0.85f))
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(
                    value = question,
                    onValueChange = { question = it },
                    placeholder = { Text("Tanya: aman jajan berapa?", color = Color.White.copy(alpha = 0.5f), fontSize = 12.sp) },
                    singleLine = true,
                    modifier = Modifier.weight(1f),
                    colors = OutlinedTextFieldDefaults.colors(focusedTextColor = Color.White, unfocusedTextColor = Color.White)
                )
                IconButton(onClick = { answer = vm.askFraxAI(question); question = "" }, modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight)) {
                    Icon(Icons.Default.ArrowUpward, contentDescription = null, tint = FraxColors.Obsidian)
                }
            }
        }

        // 50 / 30 / 20 Budget Bar
        Column(modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(22.dp)).background(FraxColors.PureWhite).padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Column {
                    Text("Safe-to-Spend Harian", fontSize = 12.sp, color = FraxColors.Muted)
                    Text(formatIDR(state.dailySafeToSpend, state.hideBalances), fontSize = 20.sp, fontWeight = FontWeight.Bold, color = FraxColors.Emerald)
                }
                Text("50 / 30 / 20", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian, modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight).padding(horizontal = 10.dp, vertical = 5.dp))
            }
            Row(modifier = Modifier.fillMaxWidth().height(10.dp), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                Box(Modifier.weight(0.5f).fillMaxHeight().clip(RoundedCornerShape(4.dp)).background(FraxColors.Obsidian))
                Box(Modifier.weight(0.3f).fillMaxHeight().clip(RoundedCornerShape(4.dp)).background(FraxColors.Gold))
                Box(Modifier.weight(0.2f).fillMaxHeight().clip(RoundedCornerShape(4.dp)).background(FraxColors.Emerald))
            }
        }

        // Category Breakdown
        Column(modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(22.dp)).background(FraxColors.PureWhite).padding(18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Text("Pengeluaran per Kategori", fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
            val grouped = state.transactions.filter { it.type == TransactionType.EXPENSE }.groupBy { it.category }.mapValues { e -> e.value.sumOf { it.amount } }.entries.sortedByDescending { it.value }
            if (grouped.isEmpty()) {
                Text("Belum ada pengeluaran.", fontSize = 12.sp, color = FraxColors.Muted)
            } else {
                val maxVal = grouped.first().value.coerceAtLeast(1.0)
                grouped.forEach { (cat, amt) ->
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                            Text(cat, fontSize = 13.sp, fontWeight = FontWeight.Medium)
                            Text(formatIDR(amt, state.hideBalances), fontSize = 13.sp, fontWeight = FontWeight.Bold)
                        }
                        Box(modifier = Modifier.fillMaxWidth((amt / maxVal).toFloat().coerceIn(0.05f, 1f)).height(6.dp).clip(RoundedCornerShape(4.dp)).background(FraxColors.Gold))
                    }
                }
            }
        }
    }
}
