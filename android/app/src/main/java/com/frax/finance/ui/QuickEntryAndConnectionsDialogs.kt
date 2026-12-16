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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import com.frax.finance.model.*
import com.frax.finance.services.FraxParsers
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions

/// Frax v7 Finnit-Inspired Kinetic "Tambah Transaksi":
/// - Built-in Calculator Keypad (+ − × ÷) + Rolling Numeric Odometer
/// - Kinetic "Geser untuk simpan" Draggable Pill with Rubber-Band Spring & Haptic Lock
/// - Real Pengeluaran / Pemasukan / Transfer (Dari -> Ke) / Bayar CC + Voice AI + ML Kit OCR
@Composable
fun QuickEntryDialog(
    initialMode: Int,
    state: FraxUiState,
    vm: FraxViewModel,
    ciPrefill: Boolean = false,
    onDismiss: () -> Unit
) {
    var txKind by remember { mutableIntStateOf(initialMode.coerceIn(0, 3)) } // 0=Pengeluaran, 1=Pemasukan, 2=Transfer, 3=Bayar CC
    var rawExpression by remember { mutableStateOf(if (ciPrefill) "125000" else "") }
    var merchantNote by remember { mutableStateOf("") }
    var selectedAccId by remember { mutableStateOf(state.accounts.firstOrNull()?.id ?: "") }
    var destAccId by remember { mutableStateOf(state.accounts.drop(1).firstOrNull()?.id ?: state.accounts.firstOrNull()?.id ?: "") }
    var selectedCcId by remember { mutableStateOf(state.creditCards.firstOrNull()?.id ?: "") }
    var selectedCategory by remember { mutableStateOf("Makanan") }
    var isToday by remember { mutableStateOf(true) }
    var statusMsg by remember { mutableStateOf<String?>(null) }

    val evaluatedAmount = remember(rawExpression) { evaluateKeypadExpression(rawExpression) }
    val hasOperator = rawExpression.any { it in listOf('+', '−', '×', '÷') }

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
                // Compact Top Header
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp, vertical = 12.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("Tambah Transaksi", fontSize = 20.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text(
                            if (isToday) "Hari Ini" else "Kemarin",
                            fontSize = 12.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = FraxColors.GoldLight,
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(FraxColors.Surface)
                                .border(0.75.dp, FraxColors.Hairline, CircleShape)
                                .clickable { isToday = !isToday }
                                .padding(horizontal = 12.dp, vertical = 6.dp)
                        )
                        FraxGlassCircleButton(Icons.Default.Close, 36.dp, onClick = onDismiss)
                    }
                }

                Column(
                    modifier = Modifier.weight(1f).verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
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
                                fontSize = 12.sp,
                                fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                                color = if (active && idx == 0) Color.White else if (active) FraxColors.Obsidian else FraxColors.InkSecondary,
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(bg)
                                    .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                    .clickable { txKind = idx }
                                    .padding(horizontal = 15.dp, vertical = 8.dp)
                            )
                        }
                    }

                    // 1-Tap Voice AI & ML Kit OCR Strip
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
                                .padding(vertical = 9.dp),
                            horizontalArrangement = Arrangement.Center,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(Icons.Default.Mic, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(15.dp))
                            Spacer(Modifier.width(5.dp))
                            Text("Asisten Suara", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                        }
                        Row(
                            modifier = Modifier
                                .weight(1f)
                                .clip(CircleShape)
                                .background(FraxColors.Surface)
                                .border(0.75.dp, FraxColors.HairlineStrong, CircleShape)
                                .clickable { ocrLauncher.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }
                                .padding(vertical = 9.dp),
                            horizontalArrangement = Arrangement.Center,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(Icons.Default.CameraAlt, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(15.dp))
                            Spacer(Modifier.width(5.dp))
                            Text("Scan Nota OCR", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                        }
                    }

                    // Source Wallet Chips
                    Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        state.accounts.forEach { acc ->
                            val active = selectedAccount?.id == acc.id
                            Row(
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(if (active) FraxColors.GoldLight else FraxColors.Surface)
                                    .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                    .clickable { selectedAccId = acc.id }
                                    .padding(horizontal = 12.dp, vertical = 8.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(5.dp)
                            ) {
                                Icon(iconForAccountType(acc.type), contentDescription = null, tint = if (active) FraxColors.Obsidian else FraxColors.GoldLight, modifier = Modifier.size(13.dp))
                                Text(acc.institution, fontSize = 12.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium, color = if (active) FraxColors.Obsidian else FraxColors.InkPrimary)
                            }
                        }
                    }

                    // Destination / CC / Category Row
                    if (txKind == 2) {
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text("Ke:", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkSecondary)
                            state.accounts.filter { it.id != selectedAccount?.id }.forEach { acc ->
                                val active = destAccount?.id == acc.id
                                Text(
                                    acc.institution,
                                    fontSize = 12.sp,
                                    fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                                    color = if (active) FraxColors.Obsidian else FraxColors.InkPrimary,
                                    modifier = Modifier.clip(CircleShape).background(if (active) FraxColors.GoldLight else FraxColors.Surface).clickable { destAccId = acc.id }.padding(horizontal = 12.dp, vertical = 7.dp)
                                )
                            }
                        }
                    } else if (txKind == 3 && state.creditCards.isNotEmpty()) {
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            state.creditCards.forEach { cc ->
                                val active = selectedCC?.id == cc.id
                                Text(
                                    "${cc.cardTitle} ••${cc.last4}",
                                    fontSize = 12.sp,
                                    fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                                    color = if (active) FraxColors.Obsidian else FraxColors.InkPrimary,
                                    modifier = Modifier.clip(CircleShape).background(if (active) FraxColors.GoldLight else FraxColors.Surface).clickable { selectedCcId = cc.id }.padding(horizontal = 12.dp, vertical = 7.dp)
                                )
                            }
                        }
                    } else {
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp), horizontalArrangement = Arrangement.spacedBy(7.dp)) {
                            state.categories.forEach { cat ->
                                val active = selectedCategory == cat.name
                                Row(
                                    modifier = Modifier
                                        .clip(CircleShape)
                                        .background(if (active) FraxColors.GoldLight else FraxColors.Surface)
                                        .border(0.75.dp, if (active) Color.Transparent else FraxColors.Hairline, CircleShape)
                                        .clickable { selectedCategory = cat.name }
                                        .padding(horizontal = 12.dp, vertical = 7.dp),
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.spacedBy(5.dp)
                                ) {
                                    Icon(iconForCategory(cat.name), contentDescription = null, tint = if (active) FraxColors.Obsidian else FraxColors.InkSecondary, modifier = Modifier.size(13.dp))
                                    Text(cat.name, fontSize = 12.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium, color = if (active) FraxColors.Obsidian else FraxColors.InkSecondary)
                                }
                            }
                        }
                    }

                    // Optional compact note
                    OutlinedTextField(
                        value = merchantNote,
                        onValueChange = { merchantNote = it },
                        placeholder = { Text("Catatan / nama merchant...", color = FraxColors.Muted, fontSize = 13.sp, textAlign = TextAlign.Center, modifier = Modifier.fillMaxWidth()) },
                        singleLine = true,
                        shape = RoundedCornerShape(14.dp),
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

                    // Finnit-Style Centered Hero Rolling Numeric Odometer
                    Column(
                        modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Text(
                            "IDR",
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = accentForKind,
                            modifier = Modifier.clip(CircleShape).background(accentForKind.copy(alpha = 0.14f)).padding(horizontal = 10.dp, vertical = 3.dp)
                        )
                        FraxRollingNumberText(
                            text = formatIDR(evaluatedAmount),
                            fontSize = 36.sp,
                            fontWeight = FontWeight.ExtraBold,
                            color = FraxColors.InkPrimary
                        )
                        if (hasOperator) {
                            Text(rawExpression, fontSize = 12.sp, color = FraxColors.InkSecondary)
                        }
                    }

                    if (statusMsg != null) Text(statusMsg!!, fontSize = 12.sp, color = FraxColors.Coral, modifier = Modifier.padding(horizontal = 18.dp))
                }

                // Built-in Calculator Keypad + Kinetic "Geser untuk simpan" Draggable Pill
                Column(
                    modifier = Modifier.fillMaxWidth().background(FraxColors.Canvas).padding(horizontal = 18.dp, vertical = 12.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    FraxCalculatorKeypad(rawExpression = rawExpression, onExpressionChange = { rawExpression = it })

                    FraxSlideToSaveButton(
                        title = "Geser untuk simpan",
                        accentColor = accentForKind,
                        enabled = evaluatedAmount > 0,
                        onConfirm = {
                            val accId = selectedAccount?.id ?: ""
                            val txTimestamp = System.currentTimeMillis() - (if (isToday) 0L else 86_400_000L)
                            if (evaluatedAmount > 0 && accId.isNotEmpty()) {
                                when (txKind) {
                                    2 -> destAccount?.id?.takeIf { it != accId }?.let { vm.transferFunds(accId, it, evaluatedAmount, txTimestamp) }
                                    3 -> selectedCC?.id?.let { vm.payCreditCard(it, accId, evaluatedAmount) }
                                    else -> vm.addTransaction(accId, merchantNote.ifBlank { selectedCategory }, evaluatedAmount, if (txKind == 1) TransactionType.INCOME else TransactionType.EXPENSE, selectedCategory, TransactionSource.MANUAL, timestampMillis = txTimestamp)
                                }
                                onDismiss()
                            } else {
                                statusMsg = "Masukkan nominal transaksi lebih dari Rp0."
                            }
                        }
                    )
                }
            }
        }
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
