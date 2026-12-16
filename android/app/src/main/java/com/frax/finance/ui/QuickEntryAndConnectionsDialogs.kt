package com.frax.finance.ui

import android.app.Activity
import android.content.Intent
import android.provider.Settings
import android.speech.RecognizerIntent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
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
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.frax.finance.model.*
import com.frax.finance.services.FraxParsers
import com.frax.finance.theme.FraxColors
import com.frax.finance.theme.OutfitFont
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions

/// Frax v6 "Tambah Transaksi" Full-Screen Modal — ZERO Emojis, Real Transfer (Dari -> Ke), Real Bayar CC, Voice AI & ML Kit OCR!
@Composable
fun QuickEntryDialog(
    initialMode: Int,
    state: FraxUiState,
    vm: FraxViewModel,
    onDismiss: () -> Unit
) {
    var txKind by remember { mutableIntStateOf(initialMode.coerceIn(0, 3)) } // 0=Pengeluaran, 1=Pemasukan, 2=Transfer, 3=Bayar CC
    var sourceSegment by remember { mutableIntStateOf(0) } // 0=Dompet, 1=Kartu Kredit
    var amountStr by remember { mutableStateOf("") }
    var merchantNote by remember { mutableStateOf("") }
    var selectedAccId by remember { mutableStateOf(state.accounts.firstOrNull()?.id ?: "") }
    var destAccId by remember { mutableStateOf(state.accounts.drop(1).firstOrNull()?.id ?: state.accounts.firstOrNull()?.id ?: "") }
    var selectedCcId by remember { mutableStateOf(state.creditCards.firstOrNull()?.id ?: "") }
    var selectedCategory by remember { mutableStateOf("Makanan") }
    var isToday by remember { mutableStateOf(true) }
    var statusMsg by remember { mutableStateOf<String?>(null) }
    var showAddCategory by remember { mutableStateOf(false) }

    val ctx = LocalContext.current
    val speechLauncher = rememberLauncherForActivityResult(ActivityResultContracts.StartActivityForResult()) { res ->
        if (res.resultCode == Activity.RESULT_OK) {
            val spoken = res.data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull() ?: ""
            val parsed = FraxParsers.parseSpokenTransaction(spoken)
            if (parsed != null && selectedAccId.isNotEmpty()) {
                vm.addTransaction(selectedAccId, parsed.first, parsed.second, parsed.third, selectedCategory, TransactionSource.VOICE, "Suara: $spoken")
                onDismiss()
            } else {
                statusMsg = "Terdengar \"$spoken\", ucapkan contoh: 'kopi 35 ribu'."
            }
        }
    }

    val ocrLauncher = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        uri?.let {
            try {
                val image = InputImage.fromFilePath(ctx, it)
                TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS).process(image)
                    .addOnSuccessListener { result ->
                        val parsed = FraxParsers.parseMutasi(result.text)
                        if (parsed != null) { vm.ingestParsedMutasi(parsed, result.text, TransactionSource.OCR); onDismiss() }
                        else statusMsg = "Nota terbaca, nominal Rp/IDR belum ditemukan."
                    }
                    .addOnFailureListener { statusMsg = "Gagal memproses foto nota." }
            } catch (_: Exception) { statusMsg = "Gagal membuka foto." }
        }
    }

    val selectedAccount = state.accounts.find { it.id == selectedAccId } ?: state.accounts.firstOrNull()
    val destAccount = state.accounts.find { it.id == destAccId && it.id != selectedAccount?.id }
        ?: state.accounts.firstOrNull { it.id != selectedAccount?.id }
    val selectedCC = state.creditCards.find { it.id == selectedCcId } ?: state.creditCards.firstOrNull()
    val kindLabels = listOf("Pengeluaran", "Pemasukan", "Transfer", "Bayar CC")
    val accentForKind = when (txKind) { 0 -> FraxColors.Coral; 1 -> FraxColors.Emerald; else -> FraxColors.GoldLight }

    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars)) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp, vertical = 14.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("Tambah Transaksi", fontSize = 22.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    FraxGlassCircleButton(Icons.Default.Close, 38.dp, onClick = onDismiss)
                }

                Column(
                    modifier = Modifier.weight(1f).verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    // 4 Type Pills
                    Row(
                        modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        kindLabels.forEachIndexed { idx, label ->
                            val active = txKind == idx
                            val bg = when {
                                !active -> FraxColors.Surface
                                idx == 0 -> FraxColors.Coral
                                idx == 1 -> FraxColors.Emerald
                                else -> FraxColors.GoldLight
                            }
                            Text(
                                label,
                                fontSize = 13.sp,
                                fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                                color = if (active && idx == 0) Color.White else if (active) FraxColors.Obsidian else FraxColors.InkSecondary,
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(bg)
                                    .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                    .clickable { txKind = idx }
                                    .padding(horizontal = 16.dp, vertical = 10.dp)
                            )
                        }
                    }

                    // 1-Tap Voice AI & ML Kit OCR Capture Strip
                    Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        Row(
                            modifier = Modifier
                                .weight(1f)
                                .clip(CircleShape)
                                .background(FraxColors.Surface)
                                .border(0.75.dp, FraxColors.HairlineStrong, CircleShape)
                                .clickable {
                                    val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                                        putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                                        putExtra(RecognizerIntent.EXTRA_LANGUAGE, "id-ID")
                                        putExtra(RecognizerIntent.EXTRA_PROMPT, "Ucapkan transaksi (cth: kopi 35 ribu)")
                                    }
                                    speechLauncher.launch(intent)
                                }
                                .padding(vertical = 11.dp),
                            horizontalArrangement = Arrangement.Center,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(Icons.Default.Mic, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(16.dp))
                            Spacer(Modifier.width(6.dp))
                            Text("Asisten Suara", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                        }
                        Row(
                            modifier = Modifier
                                .weight(1f)
                                .clip(CircleShape)
                                .background(FraxColors.Surface)
                                .border(0.75.dp, FraxColors.HairlineStrong, CircleShape)
                                .clickable { ocrLauncher.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }
                                .padding(vertical = 11.dp),
                            horizontalArrangement = Arrangement.Center,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(Icons.Default.CameraAlt, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(16.dp))
                            Spacer(Modifier.width(6.dp))
                            Text("Scan Nota OCR", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                        }
                    }

                    // Giant "Jumlah Rp 0" Matte OLED Input Card
                    Column(
                        modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp).fraxGlassCard(cornerRadius = 20.dp).padding(18.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Text("Jumlah", fontSize = 13.sp, fontWeight = FontWeight.Medium, color = accentForKind)
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            Text("Rp", fontSize = 24.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkSecondary)
                            OutlinedTextField(
                                value = amountStr,
                                onValueChange = { amountStr = it.filter { c -> c.isDigit() } },
                                placeholder = { Text("0", fontSize = 32.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkSecondary.copy(alpha = 0.45f)) },
                                textStyle = TextStyle(fontFamily = OutfitFont, fontSize = 32.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary),
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                singleLine = true,
                                colors = OutlinedTextFieldDefaults.colors(focusedBorderColor = Color.Transparent, unfocusedBorderColor = Color.Transparent)
                            )
                        }
                    }

                    // Optional Merchant / Note Input
                    OutlinedTextField(
                        value = merchantNote,
                        onValueChange = { merchantNote = it },
                        placeholder = { Text("Catatan atau nama merchant (opsional)", color = FraxColors.InkSecondary, fontSize = 14.sp) },
                        singleLine = true,
                        shape = RoundedCornerShape(16.dp),
                        modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = FraxColors.InkPrimary,
                            unfocusedTextColor = FraxColors.InkPrimary,
                            focusedContainerColor = FraxColors.Surface,
                            unfocusedContainerColor = FraxColors.Surface,
                            focusedBorderColor = FraxColors.GoldLight,
                            unfocusedBorderColor = FraxColors.Hairline
                        )
                    )

                    if (txKind == 0 || txKind == 1) {
                        FraxGlassSegmentedControl(listOf("Dompet", "Kartu Kredit"), sourceSegment, { sourceSegment = it }, Modifier.padding(horizontal = 18.dp))
                    }

                    // Source Wallet Picker (100% Vector Icons — ZERO Emojis!)
                    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text(
                            when (txKind) { 2 -> "Dari Dompet"; 3 -> "Bayar Dari Dompet"; else -> "Dompet" },
                            fontSize = 13.sp,
                            color = FraxColors.InkSecondary,
                            modifier = Modifier.padding(horizontal = 18.dp)
                        )
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            state.accounts.forEach { acc ->
                                val active = selectedAccount?.id == acc.id
                                Row(
                                    modifier = Modifier
                                        .clip(CircleShape)
                                        .background(if (active) FraxColors.GoldLight else FraxColors.Surface)
                                        .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                        .clickable { selectedAccId = acc.id }
                                        .padding(horizontal = 14.dp, vertical = 10.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                                ) {
                                    Icon(
                                        iconForAccountType(acc.type),
                                        contentDescription = null,
                                        tint = if (active) FraxColors.Obsidian else FraxColors.GoldLight,
                                        modifier = Modifier.size(15.dp)
                                    )
                                    Text(
                                        acc.institution,
                                        fontSize = 13.sp,
                                        fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                                        color = if (active) FraxColors.Obsidian else FraxColors.InkPrimary
                                    )
                                }
                            }
                        }
                        selectedAccount?.let { acc ->
                            Row(
                                modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp).fraxGlassCard(cornerRadius = 18.dp).padding(14.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(12.dp)
                            ) {
                                Box(
                                    modifier = Modifier.size(40.dp).clip(RoundedCornerShape(12.dp)).background(FraxColors.SurfaceElevated),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Icon(iconForAccountType(acc.type), contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(18.dp))
                                }
                                Column(modifier = Modifier.weight(1f)) {
                                    Text(acc.institution, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                    Text(formatCompactIDR(acc.balance, state.hideBalances), fontSize = 12.sp, color = FraxColors.InkSecondary)
                                }
                                Icon(Icons.Default.ChevronRight, contentDescription = null, tint = FraxColors.InkSecondary)
                            }
                        }
                    }

                    // Real Transfer Destination Picker (txKind == 2)
                    if (txKind == 2) {
                        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            Text("Ke Dompet Tujuan", fontSize = 13.sp, color = FraxColors.InkSecondary, modifier = Modifier.padding(horizontal = 18.dp))
                            Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                state.accounts.filter { it.id != selectedAccount?.id }.forEach { acc ->
                                    val active = destAccount?.id == acc.id
                                    Row(
                                        modifier = Modifier
                                            .clip(CircleShape)
                                            .background(if (active) FraxColors.GoldLight else FraxColors.Surface)
                                            .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                            .clickable { destAccId = acc.id }
                                            .padding(horizontal = 14.dp, vertical = 10.dp),
                                        verticalAlignment = Alignment.CenterVertically,
                                        horizontalArrangement = Arrangement.spacedBy(6.dp)
                                    ) {
                                        Icon(iconForAccountType(acc.type), contentDescription = null, tint = if (active) FraxColors.Obsidian else FraxColors.GoldLight, modifier = Modifier.size(15.dp))
                                        Text(acc.institution, fontSize = 13.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium, color = if (active) FraxColors.Obsidian else FraxColors.InkPrimary)
                                    }
                                }
                            }
                        }
                    }

                    // Real Credit Card Picker (txKind == 3)
                    if (txKind == 3 && state.creditCards.isNotEmpty()) {
                        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            Text("Pilih Kartu Kredit", fontSize = 13.sp, color = FraxColors.InkSecondary, modifier = Modifier.padding(horizontal = 18.dp))
                            Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                state.creditCards.forEach { cc ->
                                    val active = selectedCC?.id == cc.id
                                    Row(
                                        modifier = Modifier
                                            .clip(CircleShape)
                                            .background(if (active) FraxColors.GoldLight else FraxColors.Surface)
                                            .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                            .clickable { selectedCcId = cc.id }
                                            .padding(horizontal = 14.dp, vertical = 10.dp),
                                        verticalAlignment = Alignment.CenterVertically,
                                        horizontalArrangement = Arrangement.spacedBy(6.dp)
                                    ) {
                                        Icon(Icons.Default.CreditCard, contentDescription = null, tint = if (active) FraxColors.Obsidian else FraxColors.GoldLight, modifier = Modifier.size(15.dp))
                                        Text("${cc.cardTitle} ••${cc.last4}", fontSize = 13.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium, color = if (active) FraxColors.Obsidian else FraxColors.InkPrimary)
                                    }
                                }
                            }
                        }
                    }

                    // Kategori Chips (100% Vector Icons — ZERO Emojis!)
                    if (txKind == 0 || txKind == 1) {
                        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                Text("Kategori", fontSize = 13.sp, color = FraxColors.InkSecondary)
                                Text(
                                    "+ Tambah Kategori",
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = FraxColors.GoldLight,
                                    modifier = Modifier.clickable { showAddCategory = true }
                                )
                            }
                            Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                state.categories.forEach { cat ->
                                    val active = selectedCategory == cat.name
                                    Row(
                                        modifier = Modifier
                                            .clip(CircleShape)
                                            .background(if (active) FraxColors.GoldLight else FraxColors.Surface)
                                            .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                            .clickable { selectedCategory = cat.name }
                                            .padding(horizontal = 14.dp, vertical = 10.dp),
                                        verticalAlignment = Alignment.CenterVertically,
                                        horizontalArrangement = Arrangement.spacedBy(6.dp)
                                    ) {
                                        Icon(
                                            iconForCategory(cat.name),
                                            contentDescription = null,
                                            tint = if (active) FraxColors.Obsidian else FraxColors.GoldLight,
                                            modifier = Modifier.size(15.dp)
                                        )
                                        Text(
                                            cat.name,
                                            fontSize = 13.sp,
                                            fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                                            color = if (active) FraxColors.Obsidian else FraxColors.InkPrimary
                                        )
                                    }
                                }
                            }
                        }
                    }

                    // Tanggal Hari Ini | Kemarin (Real timestamp offset!)
                    Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                        Text(
                            "Hari Ini",
                            fontSize = 13.sp,
                            fontWeight = if (isToday) FontWeight.Bold else FontWeight.Medium,
                            color = if (isToday) FraxColors.Obsidian else FraxColors.InkSecondary,
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(if (isToday) FraxColors.GoldLight else FraxColors.Surface)
                                .border(0.75.dp, if (isToday) Color.Transparent else FraxColors.Hairline, CircleShape)
                                .clickable { isToday = true }
                                .padding(horizontal = 16.dp, vertical = 9.dp)
                        )
                        Text(
                            "Kemarin",
                            fontSize = 13.sp,
                            fontWeight = if (!isToday) FontWeight.Bold else FontWeight.Medium,
                            color = if (!isToday) FraxColors.Obsidian else FraxColors.InkSecondary,
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(if (!isToday) FraxColors.GoldLight else FraxColors.Surface)
                                .border(0.75.dp, if (!isToday) Color.Transparent else FraxColors.Hairline, CircleShape)
                                .clickable { isToday = false }
                                .padding(horizontal = 16.dp, vertical = 9.dp)
                        )
                    }

                    if (statusMsg != null) Text(statusMsg!!, fontSize = 12.sp, color = FraxColors.Coral, modifier = Modifier.padding(horizontal = 18.dp))
                    Spacer(Modifier.height(12.dp))
                }

                Box(modifier = Modifier.fillMaxWidth().background(FraxColors.Surface).padding(horizontal = 18.dp, vertical = 12.dp)) {
                    Button(
                        onClick = {
                            val amt = amountStr.toDoubleOrNull() ?: 0.0
                            val accId = selectedAccount?.id ?: ""
                            val txTimestamp = System.currentTimeMillis() - (if (isToday) 0L else 86_400_000L)
                            if (amt > 0 && accId.isNotEmpty()) {
                                when (txKind) {
                                    2 -> {
                                        val targetId = destAccount?.id
                                        if (targetId != null && targetId != accId) {
                                            vm.transferFunds(accId, targetId, amt, txTimestamp)
                                            onDismiss()
                                        } else {
                                            statusMsg = "Tambahkan minimal 2 dompet untuk melakukan transfer."
                                        }
                                    }
                                    3 -> {
                                        val ccId = selectedCC?.id
                                        if (ccId != null) {
                                            vm.payCreditCard(ccId, accId, amt)
                                            onDismiss()
                                        } else {
                                            statusMsg = "Belum ada kartu kredit yang terdaftar."
                                        }
                                    }
                                    else -> {
                                        vm.addTransaction(
                                            accountId = accId,
                                            merchant = merchantNote.ifBlank { selectedCategory },
                                            amount = amt,
                                            type = if (txKind == 1) TransactionType.INCOME else TransactionType.EXPENSE,
                                            category = selectedCategory,
                                            source = TransactionSource.MANUAL,
                                            timestampMillis = txTimestamp
                                        )
                                        onDismiss()
                                    }
                                }
                            } else {
                                statusMsg = "Masukkan nominal transaksi lebih dari Rp0."
                            }
                        },
                        modifier = Modifier.fillMaxWidth().height(52.dp),
                        shape = CircleShape,
                        colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                    ) { Text("Simpan Transaksi", fontSize = 15.sp, fontWeight = FontWeight.Bold) }
                }
            }
        }
    }

    if (showAddCategory) {
        var newCatName by remember { mutableStateOf("") }
        AlertDialog(
            onDismissRequest = { showAddCategory = false },
            containerColor = FraxColors.Surface,
            title = { Text("Kategori Baru", color = FraxColors.InkPrimary) },
            text = {
                OutlinedTextField(
                    value = newCatName,
                    onValueChange = { newCatName = it },
                    label = { Text("Nama Kategori (cth: Kopi, Hobi)") },
                    singleLine = true
                )
            },
            confirmButton = {
                Button(
                    onClick = {
                        val clean = newCatName.trim()
                        if (clean.isNotEmpty()) {
                            vm.addCategory(clean, if (txKind == 1) TransactionType.INCOME else TransactionType.EXPENSE)
                            selectedCategory = clean
                        }
                        showAddCategory = false
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                ) { Text("Tambah") }
            },
            dismissButton = { TextButton(onClick = { showAddCategory = false }) { Text("Batal") } }
        )
    }
}

@Composable
fun ConnectionsDialog(state: FraxUiState, vm: FraxViewModel, onDismiss: () -> Unit) {
    val ctx = LocalContext.current
    val clipboard = LocalClipboardManager.current
    var endpoint by remember { mutableStateOf(vm.vault.getApiEndpoint()) }
    var token by remember { mutableStateOf("") }
    var hmac by remember { mutableStateOf("") }
    var passphrase by remember { mutableStateOf("") }
    var exported by remember { mutableStateOf("") }

    AlertDialog(
        onDismissRequest = onDismiss,
        containerColor = FraxColors.Surface,
        title = { Text("Koneksi Real-Time, API & Vault", color = FraxColors.InkPrimary) },
        text = {
            Column(modifier = Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                    Text("Auto-Detect Notifikasi", fontSize = 13.sp, fontWeight = FontWeight.Medium, color = FraxColors.InkPrimary)
                    FraxLiquidToggle(checked = state.autoDetectEnabled, onCheckedChange = { vm.setAutoDetect(it) })
                }

                OutlinedButton(onClick = { ctx.startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)) }, modifier = Modifier.fillMaxWidth()) {
                    Text("Aktifkan Akses Notif BCA/GoPay/ShopeePay", fontSize = 12.sp, color = FraxColors.GoldLight)
                }

                OutlinedTextField(value = endpoint, onValueChange = { endpoint = it }, label = { Text("HTTPS API Endpoint") })
                OutlinedTextField(value = token, onValueChange = { token = it }, label = { Text("Bearer Token") }, visualTransformation = PasswordVisualTransformation())
                OutlinedTextField(value = hmac, onValueChange = { hmac = it }, label = { Text("HMAC-SHA256 Secret") }, visualTransformation = PasswordVisualTransformation())
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Button(onClick = { vm.vault.saveApiConfig(endpoint, token, hmac); token = ""; hmac = "" }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan API", fontSize = 12.sp) }
                    Button(onClick = { vm.syncApiNow() }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.SurfaceElevated, contentColor = FraxColors.InkPrimary)) { Text("Sync", fontSize = 12.sp) }
                }
                state.syncStatus?.let { Text(it, fontSize = 11.sp, color = FraxColors.GoldLight) }

                HorizontalDivider(color = FraxColors.Hairline)
                OutlinedTextField(value = passphrase, onValueChange = { passphrase = it }, label = { Text("Passphrase Pindah HP") }, visualTransformation = PasswordVisualTransformation())
                Button(onClick = {
                    if (passphrase.isNotEmpty()) {
                        exported = vm.exportVaultToken(passphrase) ?: ""
                        if (exported.isNotEmpty()) clipboard.setText(AnnotatedString(exported))
                    }
                }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Salin Token Vault (FRAX1)") }
                if (exported.isNotEmpty()) Text("Token disalin ke clipboard!", fontSize = 11.sp, color = FraxColors.Emerald)
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Selesai", color = FraxColors.GoldLight) } }
    )
}
