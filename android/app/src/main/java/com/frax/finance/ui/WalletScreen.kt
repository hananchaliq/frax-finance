package com.frax.finance.ui

import android.util.Base64
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.zIndex
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel

@Composable
fun WalletScreen(
    state: FraxUiState,
    vm: FraxViewModel,
    onNavigateCalendar: () -> Unit
) {
    var selectedCardId by remember { mutableStateOf<String?>(null) }
    var showAddSheet by remember { mutableStateOf(false) }
    var customizingAccount by remember { mutableStateOf<WalletAccount?>(null) }
    var showTransfer by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Pearl)
            .verticalScroll(rememberScrollState())
            .padding(top = 14.dp, bottom = 104.dp),
        verticalArrangement = Arrangement.spacedBy(20.dp)
    ) {
        // Header Saldo + 3 Squircle Action Buttons
        Row(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text("Total Saldo Kartu", fontSize = 12.sp, color = FraxColors.Muted)
                Text(formatIDR(state.totalBalance, state.hideBalances), fontSize = 28.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
            }
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                IconButton(onClick = { vm.toggleHideBalances() }, modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.PureWhite)) {
                    Icon(if (state.hideBalances) Icons.Default.VisibilityOff else Icons.Default.Visibility, contentDescription = null, tint = FraxColors.Obsidian)
                }
                IconButton(onClick = { if (state.accounts.size >= 2) showTransfer = true }, modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.PureWhite)) {
                    Icon(Icons.Default.SwapHoriz, contentDescription = null, tint = FraxColors.Obsidian)
                }
                IconButton(onClick = { showAddSheet = true }, modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.GoldLight)) {
                    Icon(Icons.Default.Add, contentDescription = null, tint = FraxColors.Obsidian)
                }
            }
        }

        // Langganan Horizontal Carousel
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text("Langganan", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                Text("${formatIDR(state.monthlySubTotal, state.hideBalances)}/bln ›", fontSize = 12.sp, color = FraxColors.Muted, modifier = Modifier.clickable { onNavigateCalendar() })
            }

            if (state.subscriptions.isEmpty()) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 16.dp)
                        .clip(RoundedCornerShape(16.dp))
                        .background(FraxColors.PureWhite)
                        .clickable { onNavigateCalendar() }
                        .padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Icon(Icons.Default.CalendarMonth, contentDescription = null, tint = FraxColors.Gold)
                    Text("Tambah langganan AI, Listrik PLN, Air PDAM, atau WiFi", fontSize = 12.sp, color = FraxColors.Muted)
                }
            } else {
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 16.dp),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    state.subscriptions.forEach { sub ->
                        Column(
                            modifier = Modifier.width(142.dp).height(94.dp).clip(RoundedCornerShape(18.dp)).background(Color(sub.accentHex)).padding(14.dp),
                            verticalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text(sub.name, fontWeight = FontWeight.Bold, fontSize = 13.sp, color = Color.White, maxLines = 1)
                            Column {
                                Text(formatIDR(sub.amount, state.hideBalances), fontWeight = FontWeight.Bold, fontSize = 13.sp, color = Color.White)
                                Text("Tgl ${sub.billingDay}", fontSize = 10.sp, color = Color.White.copy(alpha = 0.8f))
                            }
                        }
                    }
                }
            }
        }

        // Apple Wallet Stacked Cards
        Column(modifier = Modifier.padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text("Kartu Terkoneksi", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)

            if (state.accounts.isEmpty()) {
                Column(
                    modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(22.dp)).background(FraxColors.PureWhite).padding(22.dp),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Icon(Icons.Default.Wallet, contentDescription = null, tint = FraxColors.Gold, modifier = Modifier.size(44.dp))
                    Text("Belum Ada Kartu", fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                    Text("Pilih template resmi BCA, gopay, Tunai, BRI, mandiri, ShopeePay, e-money, atau styling Obsidian/24K Gold & foto asli.", fontSize = 12.sp, color = FraxColors.Muted, textAlign = TextAlign.Center)
                    Button(onClick = { showAddSheet = true }, shape = CircleShape, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) {
                        Text("Tambah Kartu Pertama", fontWeight = FontWeight.SemiBold)
                    }
                }
            } else {
                val stackHeight = if (selectedCardId != null) (210 + state.accounts.size * 52 + 60).dp else (184 + (state.accounts.size - 1).coerceAtLeast(0) * 52).dp
                Box(modifier = Modifier.fillMaxWidth().height(stackHeight)) {
                    state.accounts.forEachIndexed { index, account ->
                        val isSelected = selectedCardId == account.id
                        val hasSelection = selectedCardId != null
                        val targetOffset = when {
                            isSelected -> 0.dp
                            hasSelection -> (135 + index * 52).dp
                            else -> (index * 52).dp
                        }
                        val offsetY by animateDpAsState(
                            targetValue = targetOffset,
                            animationSpec = spring(dampingRatio = 0.82f, stiffness = Spring.StiffnessMediumLow),
                            label = "cardY"
                        )
                        CardTemplateCard(
                            institution = account.institution,
                            label = account.name,
                            last4 = account.last4,
                            type = account.type,
                            finish = account.finish,
                            balance = account.balance,
                            startHex = account.startHex,
                            endHex = account.endHex,
                            customImageBase64 = account.customImageBase64,
                            masked = state.hideBalances,
                            onCustomize = { customizingAccount = account },
                            onClick = { selectedCardId = if (isSelected) null else account.id },
                            modifier = Modifier.offset(y = offsetY).zIndex(if (isSelected) 100f else index.toFloat())
                        )
                    }
                }
            }
        }
    }

    if (showAddSheet) {
        AddAccountDialog(onDismiss = { showAddSheet = false }, vm = vm)
    }

    customizingAccount?.let { acc ->
        val ctx = LocalContext.current
        val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
            uri?.let {
                val bytes = ctx.contentResolver.openInputStream(it)?.readBytes()
                if (bytes != null) {
                    vm.updateCardStyle(acc.id, null, Base64.encodeToString(bytes, Base64.NO_WRAP))
                    customizingAccount = null
                }
            }
        }
        AlertDialog(
            onDismissRequest = { customizingAccount = null },
            title = { Text("Styling ${acc.institution}") },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    CardFinish.entries.forEach { f ->
                        Button(
                            onClick = { vm.updateCardStyle(acc.id, f, null); customizingAccount = null },
                            modifier = Modifier.fillMaxWidth(),
                            colors = ButtonDefaults.buttonColors(containerColor = FraxColors.Pearl, contentColor = FraxColors.Obsidian)
                        ) { Text(f.label) }
                    }
                    Button(
                        onClick = { picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) },
                        modifier = Modifier.fillMaxWidth(),
                        colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                    ) { Text("Upload Foto Kartu Asli") }
                }
            },
            confirmButton = { TextButton(onClick = { customizingAccount = null }) { Text("Tutup") } }
        )
    }

    if (showTransfer && state.accounts.size >= 2) {
        var amountStr by remember { mutableStateOf("") }
        AlertDialog(
            onDismissRequest = { showTransfer = false },
            title = { Text("Pindah Saldo (${state.accounts[0].institution} → ${state.accounts[1].institution})") },
            text = {
                OutlinedTextField(value = amountStr, onValueChange = { amountStr = it }, label = { Text("Nominal (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
            },
            confirmButton = {
                Button(onClick = {
                    val amt = amountStr.filter { it.isDigit() }.toDoubleOrNull() ?: 0.0
                    vm.transferFunds(state.accounts[0].id, state.accounts[1].id, amt)
                    showTransfer = false
                }) { Text("Transfer") }
            },
            dismissButton = { TextButton(onClick = { showTransfer = false }) { Text("Batal") } }
        )
    }
}

@Composable
fun AddAccountDialog(onDismiss: () -> Unit, vm: FraxViewModel) {
    var category by remember { mutableStateOf(AccountType.BANK) }
    var brand by remember { mutableStateOf(ALL_ACCOUNT_PRESETS.first()) }
    var finish by remember { mutableStateOf(CardFinish.BRAND) }
    var label by remember { mutableStateOf("Rekening Utama") }
    var last4 by remember { mutableStateOf("") }
    var balance by remember { mutableStateOf("") }
    var showPicker by remember { mutableStateOf(true) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Tambah Akun Baru") },
        text = {
            Column(modifier = Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                CardTemplateCard(
                    institution = brand.name,
                    label = label.ifBlank { "Rekening Utama" },
                    last4 = last4.ifBlank { "0000" },
                    type = brand.type,
                    finish = finish,
                    balance = balance.filter { it.isDigit() }.toDoubleOrNull() ?: 0.0,
                    startHex = brand.startHex,
                    endHex = brand.endHex
                )

                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    AccountType.entries.forEach { cat ->
                        val active = category == cat
                        Text(
                            text = cat.label,
                            fontSize = 10.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = if (active) FraxColors.Obsidian else FraxColors.Muted,
                            textAlign = TextAlign.Center,
                            modifier = Modifier.weight(1f).clip(CircleShape).background(if (active) FraxColors.GoldLight else FraxColors.Pearl).clickable {
                                category = cat
                                ALL_ACCOUNT_PRESETS.firstOrNull { it.type == cat }?.let { brand = it }
                                showPicker = cat != AccountType.CASH
                            }.padding(vertical = 6.dp)
                        )
                    }
                }

                if (showPicker && category != AccountType.CASH) {
                    ALL_ACCOUNT_PRESETS.filter { it.type == category }.forEach { preset ->
                        Row(
                            modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(if (preset == brand) FraxColors.GoldLight.copy(alpha = 0.25f) else FraxColors.Pearl).clickable {
                                brand = preset; showPicker = false
                            }.padding(10.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text(preset.name, fontWeight = FontWeight.SemiBold, fontSize = 13.sp)
                            if (preset == brand) Icon(Icons.Default.Check, contentDescription = null, tint = FraxColors.Gold)
                        }
                    }
                } else {
                    Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        CardFinish.entries.forEach { f ->
                            FilterChip(selected = finish == f, onClick = { finish = f }, label = { Text(f.label, fontSize = 11.sp) })
                        }
                    }
                    OutlinedTextField(value = label, onValueChange = { label = it }, label = { Text("Label Rekening") })
                    if (category != AccountType.CASH) {
                        OutlinedTextField(value = last4, onValueChange = { last4 = it.take(4) }, label = { Text("4 Digit Terakhir") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                    }
                    OutlinedTextField(value = balance, onValueChange = { balance = it }, label = { Text("Saldo Awal (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                }
            }
        },
        confirmButton = {
            if (!showPicker || category == AccountType.CASH) {
                Button(onClick = {
                    vm.addAccount(label.ifBlank { "Rekening Utama" }, brand.name, brand.type, finish, last4.ifBlank { "0000" }, balance.filter { it.isDigit() }.toDoubleOrNull() ?: 0.0, brand.startHex, brand.endHex)
                    onDismiss()
                }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Batal") } }
    )
}
