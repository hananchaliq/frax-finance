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
import java.util.Calendar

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
    var selectedDay by remember { mutableIntStateOf(if (state.subscriptions.any { it.billingDay == 20 }) 20 else Calendar.getInstance().get(Calendar.DAY_OF_MONTH)) }
    var showAdd by remember { mutableStateOf(false) }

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
                Text("Tutup", fontSize = 16.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
            }
        }

        // Exact Savvr Month Header + Circular Glass Arrows (savvr_05.png)
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            Text("Desember 2026", fontSize = 26.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FraxGlassCircleButton(Icons.Default.ChevronLeft, 36.dp) {}
                FraxGlassCircleButton(Icons.Default.ChevronRight, 36.dp) {}
            }
        }

        // 2-Col Pemasukan & Tagihan Summary
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
            Column(modifier = Modifier.weight(1f).fraxGlassCard(cornerRadius = 18.dp).padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text("↗ Pemasukan", fontSize = 12.sp, color = FraxColors.Emerald)
                Text(formatIDR(state.totalIncome, state.hideBalances), fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
            Column(modifier = Modifier.weight(1f).fraxGlassCard(cornerRadius = 18.dp).padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                Text("↘ Tagihan / Bln", fontSize = 12.sp, color = FraxColors.Coral)
                Text(formatIDR(state.monthlySubTotal, state.hideBalances), fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
            }
        }

        // Weekday labels
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            listOf("Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min").forEach { wd ->
                Text(wd, fontSize = 12.sp, color = FraxColors.InkSecondary, textAlign = TextAlign.Center, modifier = Modifier.weight(1f))
            }
        }

        // Dark OLED 1..31 Calendar Grid with Real CDN Brand Logos + Glowing Gold Active Day!
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            (1..31).chunked(7).forEach { week ->
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    week.forEach { day ->
                        val subs = state.subscriptions.filter { it.billingDay == day }
                        val selected = selectedDay == day
                        Column(
                            modifier = Modifier
                                .weight(1f)
                                .height(58.dp)
                                .clip(RoundedCornerShape(14.dp))
                                .then(
                                    when {
                                        selected -> Modifier.background(Brush.verticalGradient(listOf(FraxColors.GoldGlow, FraxColors.GoldLight)))
                                        subs.isNotEmpty() -> Modifier.background(Color(0xFF1B1E24)).border(0.9.dp, FraxColors.GoldLight.copy(alpha = 0.38f), RoundedCornerShape(14.dp))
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
                                Spacer(Modifier.height(2.dp))
                                SubscriptionBrandIcon(name = subs.first().name, provider = subs.first().provider, accentHex = subs.first().accentHex, size = 19.dp)
                                Spacer(Modifier.height(2.dp))
                                Box(modifier = Modifier.size(4.dp).clip(CircleShape).background(if (selected) FraxColors.Obsidian else FraxColors.GoldLight))
                            }
                        }
                    }
                    repeat(7 - week.size) { Spacer(Modifier.weight(1f)) }
                }
            }
        }

        // Exact Savvr Bottom "Tanggal X" Card with Glowing "+ Tambah" Pill
        Column(
            modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 22.dp).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text("Tanggal $selectedDay", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                Row(
                    modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight).clickable { showAdd = true }.padding(horizontal = 14.dp, vertical = 7.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Icon(Icons.Default.Add, contentDescription = null, tint = FraxColors.Obsidian, modifier = Modifier.size(15.dp))
                    Text("Tambah", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                }
            }

            val daySubs = state.subscriptions.filter { it.billingDay == selectedDay }
            if (daySubs.isEmpty()) {
                Text("Tidak ada tagihan jatuh tempo di tanggal $selectedDay.", fontSize = 13.sp, color = FraxColors.InkSecondary)
            } else {
                daySubs.forEach { sub -> SubscriptionDarkRow(sub = sub, state = state) }
            }
        }

        if (state.subscriptions.isNotEmpty()) {
            Text("Semua Langganan & Pengingat H-1", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
            state.subscriptions.sortedBy { it.billingDay }.forEach { sub ->
                Box(modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 18.dp).padding(14.dp)) {
                    SubscriptionDarkRow(sub = sub, state = state)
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
        var dayStr by remember { mutableStateOf(selectedDay.toString()) }
        var autoRenew by remember { mutableStateOf(true) }

        AlertDialog(
            onDismissRequest = { showAdd = false },
            containerColor = FraxColors.GlassSurface,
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
                    OutlinedTextField(value = amt, onValueChange = { amt = it }, label = { Text("Nominal/Bln (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    OutlinedTextField(value = dayStr, onValueChange = { dayStr = it }, label = { Text("Tanggal (1-31)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Pengingat H-1 & Auto-Renew", fontSize = 13.sp, color = FraxColors.InkPrimary)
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
                }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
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
            Text(sub.name, fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                Text("Tgl ${sub.billingDay} • ${acc?.institution ?: "Multi-Akun"}", fontSize = 11.sp, color = FraxColors.InkSecondary)
                Icon(Icons.Default.NotificationsActive, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(13.dp))
            }
        }
        Text(formatIDR(sub.amount, state.hideBalances), fontSize = 14.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
    }
}
