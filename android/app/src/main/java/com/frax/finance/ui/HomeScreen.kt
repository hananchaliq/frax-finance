package com.frax.finance.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

@Composable
fun HomeScreen(
    state: FraxUiState,
    vm: FraxViewModel,
    onNavigateWallet: () -> Unit,
    onNavigateAnalytics: () -> Unit,
    onOpenQuickEntry: () -> Unit,
    onOpenConnections: () -> Unit
) {
    var selectedTx by remember { mutableStateOf<FinanceTransaction?>(null) }
    var filterType by remember { mutableStateOf("Semua") }

    val filtered = remember(state.transactions, filterType) {
        state.transactions.filter {
            when (filterType) {
                "Pemasukan" -> it.type == TransactionType.INCOME
                "Pengeluaran" -> it.type == TransactionType.EXPENSE
                else -> true
            }
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Pearl)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 16.dp)
            .padding(top = 12.dp, bottom = 104.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // Top Bar
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onOpenConnections, modifier = Modifier.size(40.dp).clip(CircleShape).background(FraxColors.PureWhite)) {
                Icon(Icons.Default.Settings, contentDescription = "Settings", tint = FraxColors.Obsidian, modifier = Modifier.size(20.dp))
            }
            Box(modifier = Modifier.clip(CircleShape).background(FraxColors.PureWhite).padding(horizontal = 16.dp, vertical = 8.dp)) {
                Text("Frax Wealth", fontSize = 13.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.Obsidian)
            }
            IconButton(onClick = { vm.toggleHideBalances() }, modifier = Modifier.size(40.dp).clip(CircleShape).background(FraxColors.PureWhite)) {
                Icon(if (state.hideBalances) Icons.Default.VisibilityOff else Icons.Default.Visibility, contentDescription = "Hide", tint = FraxColors.Obsidian, modifier = Modifier.size(20.dp))
            }
        }

        // 30% Obsidian Hero Vault Card + Gold Accents
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(RoundedCornerShape(26.dp))
                .background(FraxColors.Obsidian)
                .border(1.dp, FraxColors.Gold.copy(alpha = 0.45f), RoundedCornerShape(26.dp))
                .padding(20.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Column {
                    Text("TOTAL KEKAYAAN • FRAX", fontSize = 10.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.2.sp, color = FraxColors.GoldLight)
                    Text(formatIDR(state.totalBalance, state.hideBalances), fontSize = 30.sp, fontWeight = FontWeight.Bold, fontFamily = androidx.compose.ui.text.font.FontFamily.Serif, color = Color.White)
                }
                Box(modifier = Modifier.size(40.dp).clip(CircleShape).background(FraxColors.GoldLight), contentAlignment = Alignment.Center) {
                    Text("F", fontSize = 20.sp, fontWeight = FontWeight.Black, color = FraxColors.Obsidian)
                }
            }
            HorizontalDivider(color = Color.White.copy(alpha = 0.14f))
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Column {
                    Text("Safe-to-Spend Harian", fontSize = 11.sp, color = Color.White.copy(alpha = 0.7f))
                    Text(formatIDR(state.dailySafeToSpend, state.hideBalances), fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.GoldLight)
                }
                Box(
                    modifier = Modifier.clip(CircleShape).background(FraxColors.GoldLight).clickable { onNavigateAnalytics() }.padding(horizontal = 12.dp, vertical = 6.dp)
                ) {
                    Text("50 / 30 / 20 ›", fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.Obsidian)
                }
            }
        }

        // White Container: Keuangan Anda + Transaksi
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .clip(RoundedCornerShape(26.dp))
                .background(FraxColors.PureWhite)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text("Keuangan Anda", fontSize = 18.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                Text("Detail ›", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.Obsidian, modifier = Modifier.clip(CircleShape).background(FraxColors.Pearl).clickable { onNavigateAnalytics() }.padding(horizontal = 12.dp, vertical = 6.dp))
            }

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Column(modifier = Modifier.weight(1f).clip(RoundedCornerShape(18.dp)).background(FraxColors.Pearl).padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Icon(Icons.Default.ArrowDownward, contentDescription = null, tint = FraxColors.Emerald)
                    Text("Pemasukan", fontSize = 11.sp, color = FraxColors.Muted)
                    Text(formatIDR(state.totalIncome, state.hideBalances), fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                }
                Column(modifier = Modifier.weight(1f).clip(RoundedCornerShape(18.dp)).background(FraxColors.Pearl).padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Icon(Icons.Default.ArrowUpward, contentDescription = null, tint = FraxColors.Coral)
                    Text("Pengeluaran", fontSize = 11.sp, color = FraxColors.Muted)
                    Text(formatIDR(state.totalExpense, state.hideBalances), fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                }
            }

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text("Transaksi", fontSize = 18.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    listOf("Semua", "Pemasukan", "Pengeluaran").forEach { f ->
                        val active = filterType == f
                        Text(
                            text = f,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = if (active) FraxColors.Obsidian else FraxColors.Muted,
                            modifier = Modifier.clip(CircleShape).background(if (active) FraxColors.GoldLight else FraxColors.Pearl).clickable { filterType = f }.padding(horizontal = 10.dp, vertical = 5.dp)
                        )
                    }
                }
            }

            if (state.accounts.isEmpty()) {
                Column(modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(18.dp)).background(FraxColors.Pearl).padding(18.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Icon(Icons.Default.CreditCard, contentDescription = null, tint = FraxColors.Gold, modifier = Modifier.size(34.dp))
                    Text("Brankas Masih Bersih", fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                    Text("Tambahkan kartu bank, e-wallet, atau tunai aslimu untuk mulai memantau saldo secara real-time.", fontSize = 12.sp, color = FraxColors.Muted, textAlign = TextAlign.Center)
                    Button(onClick = onNavigateWallet, shape = CircleShape, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) {
                        Text("Tambah Kartu Pertama", fontWeight = FontWeight.SemiBold)
                    }
                }
            } else if (filtered.isEmpty()) {
                Column(modifier = Modifier.fillMaxWidth().padding(12.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("Belum ada transaksi", fontWeight = FontWeight.SemiBold, color = FraxColors.Obsidian)
                    OutlinedButton(onClick = onOpenQuickEntry, shape = CircleShape) { Text("Catat Sekarang", color = FraxColors.Obsidian) }
                }
            } else {
                val timeFmt = remember { SimpleDateFormat("HH:mm", Locale.getDefault()) }
                filtered.forEach { tx ->
                    val acc = state.accounts.find { it.id == tx.accountId }
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(16.dp))
                            .background(FraxColors.Pearl)
                            .clickable { selectedTx = tx }
                            .padding(12.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        Box(modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.Obsidian), contentAlignment = Alignment.Center) {
                            Icon(if (tx.type == TransactionType.INCOME) Icons.Default.ArrowDownward else Icons.Default.ShoppingBag, contentDescription = null, tint = if (tx.type == TransactionType.INCOME) FraxColors.Emerald else FraxColors.Gold, modifier = Modifier.size(18.dp))
                        }
                        Column(modifier = Modifier.weight(1f)) {
                            Text(tx.title, fontWeight = FontWeight.SemiBold, fontSize = 14.sp, color = FraxColors.Obsidian)
                            Text("${acc?.institution ?: "Akun"} • ${tx.category}", fontSize = 11.sp, color = FraxColors.Muted)
                        }
                        Column(horizontalAlignment = Alignment.End) {
                            Text("${if (tx.type == TransactionType.INCOME) "+" else "-"} ${formatIDR(tx.amount, state.hideBalances)}", fontWeight = FontWeight.Bold, fontSize = 13.sp, color = if (tx.type == TransactionType.INCOME) FraxColors.Emerald else FraxColors.Obsidian)
                            Text(timeFmt.format(Date(tx.timestampMillis)), fontSize = 10.sp, color = FraxColors.Muted)
                        }
                    }
                }
            }
        }
    }

    selectedTx?.let { tx ->
        var editTitle by remember(tx.id) { mutableStateOf(tx.title) }
        var editAmount by remember(tx.id) { mutableStateOf(tx.amount.toLong().toString()) }
        var editing by remember { mutableStateOf(false) }
        AlertDialog(
            onDismissRequest = { selectedTx = null },
            title = { Text("Detail Transaksi") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("${if (tx.type == TransactionType.INCOME) "+" else "-"} ${formatIDR(tx.amount)}", fontSize = 24.sp, fontWeight = FontWeight.Bold, color = if (tx.type == TransactionType.INCOME) FraxColors.Emerald else FraxColors.Coral)
                    Text("Kategori: ${tx.category} • ${tx.source.label}", fontSize = 12.sp, color = FraxColors.Muted)
                    if (editing) {
                        OutlinedTextField(value = editTitle, onValueChange = { editTitle = it }, label = { Text("Judul") })
                        OutlinedTextField(value = editAmount, onValueChange = { editAmount = it }, label = { Text("Nominal") })
                    }
                }
            },
            confirmButton = {
                if (editing) {
                    Button(onClick = {
                        vm.updateTransaction(tx.id, editTitle, editAmount.filter { it.isDigit() }.toDoubleOrNull() ?: tx.amount)
                        selectedTx = null
                    }) { Text("Simpan") }
                } else {
                    TextButton(onClick = { editing = true }) { Text("Edit") }
                }
            },
            dismissButton = {
                TextButton(onClick = { vm.deleteTransaction(tx.id); selectedTx = null }) { Text("Hapus", color = FraxColors.Coral) }
            }
        )
    }
}
