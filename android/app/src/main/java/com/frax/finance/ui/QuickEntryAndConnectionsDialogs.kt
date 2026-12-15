package com.frax.finance.ui

import android.app.Activity
import android.content.Intent
import android.provider.Settings
import android.speech.RecognizerIntent
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Mic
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
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.model.*
import com.frax.finance.services.FraxParsers
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions

@Composable
fun QuickEntryDialog(
    initialMode: Int,
    state: FraxUiState,
    vm: FraxViewModel,
    onDismiss: () -> Unit
) {
    var mode by remember { mutableIntStateOf(initialMode) } // 0=Manual, 1=Suara, 2=Foto Nota, 3=Mutasi
    var txType by remember { mutableStateOf(TransactionType.EXPENSE) }
    var merchant by remember { mutableStateOf("") }
    var category by remember { mutableStateOf("Makan & Minum") }
    var amountDisplay by remember { mutableStateOf("0") }
    var selectedAccId by remember { mutableStateOf(state.accounts.firstOrNull()?.id ?: "") }
    var pasteText by remember { mutableStateOf("") }
    var statusMsg by remember { mutableStateOf<String?>(null) }

    val ctx = LocalContext.current
    val speechLauncher = rememberLauncherForActivityResult(ActivityResultContracts.StartActivityForResult()) { res ->
        if (res.resultCode == Activity.RESULT_OK) {
            val spoken = res.data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull() ?: ""
            val parsed = FraxParsers.parseSpokenTransaction(spoken)
            if (parsed != null && selectedAccId.isNotEmpty()) {
                vm.addTransaction(selectedAccId, parsed.first, parsed.second, parsed.third, if (parsed.third == TransactionType.INCOME) "Gaji Pokok" else "Makan & Minum", TransactionSource.VOICE, "Suara: $spoken")
                onDismiss()
            } else {
                statusMsg = "Terdengar \"$spoken\", ucapkan nominal contoh: 'kopi 35 ribu'."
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
                        if (parsed != null) {
                            vm.ingestParsedMutasi(parsed, result.text, TransactionSource.OCR)
                            onDismiss()
                        } else {
                            statusMsg = "Nota terbaca, tapi nominal Rp/IDR belum ditemukan."
                        }
                    }
                    .addOnFailureListener { statusMsg = "Gagal memproses foto nota." }
            } catch (_: Exception) { statusMsg = "Gagal membuka foto." }
        }
    }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Catat Frax") },
        text = {
            Column(modifier = Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    listOf("Manual", "Suara", "Nota", "Mutasi").forEachIndexed { idx, label ->
                        val active = mode == idx
                        Text(
                            text = label,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = if (active) FraxColors.Obsidian else FraxColors.Muted,
                            modifier = Modifier.weight(1f).clip(CircleShape).background(if (active) FraxColors.GoldLight else FraxColors.Pearl).clickable { mode = idx }.padding(vertical = 6.dp),
                            textAlign = androidx.compose.ui.text.style.TextAlign.Center
                        )
                    }
                }

                when (mode) {
                    0 -> {
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            FilterChip(selected = txType == TransactionType.EXPENSE, onClick = { txType = TransactionType.EXPENSE }, label = { Text("Pengeluaran") })
                            FilterChip(selected = txType == TransactionType.INCOME, onClick = { txType = TransactionType.INCOME }, label = { Text("Pemasukan") })
                        }
                        Text(formatIDR(amountDisplay.toDoubleOrNull() ?: 0.0), fontSize = 26.sp, fontWeight = FontWeight.Bold, color = if (txType == TransactionType.INCOME) FraxColors.Emerald else FraxColors.Coral)
                        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            listOf(10_000, 20_000, 50_000, 100_000).forEach { inc ->
                                Text("+${inc / 1000}rb", fontSize = 11.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.clip(CircleShape).background(FraxColors.Pearl).clickable {
                                    amountDisplay = ((amountDisplay.toLongOrNull() ?: 0L) + inc).toString()
                                }.padding(horizontal = 8.dp, vertical = 5.dp))
                            }
                        }
                        OutlinedTextField(value = merchant, onValueChange = { merchant = it }, label = { Text("Judul / Merchant") })
                        OutlinedTextField(value = amountDisplay, onValueChange = { amountDisplay = it.filter { c -> c.isDigit() } }, label = { Text("Nominal (Rp)") })
                        Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            state.accounts.forEach { acc ->
                                FilterChip(selected = selectedAccId == acc.id, onClick = { selectedAccId = acc.id }, label = { Text(acc.institution, fontSize = 11.sp) })
                            }
                        }
                    }
                    1 -> {
                        Column(modifier = Modifier.fillMaxWidth().padding(vertical = 12.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            Button(
                                onClick = {
                                    val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                                        putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                                        putExtra(RecognizerIntent.EXTRA_LANGUAGE, "id-ID")
                                        putExtra(RecognizerIntent.EXTRA_PROMPT, "Ucapkan transaksi (cth: kopi 35 ribu)")
                                    }
                                    speechLauncher.launch(intent)
                                },
                                shape = CircleShape,
                                colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                            ) {
                                Icon(Icons.Default.Mic, contentDescription = null)
                                Spacer(Modifier.width(6.dp))
                                Text("Mulai Asisten Suara")
                            }
                        }
                    }
                    2 -> {
                        Column(modifier = Modifier.fillMaxWidth().padding(vertical = 12.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(10.dp)) {
                            Button(
                                onClick = { ocrLauncher.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) },
                                shape = CircleShape,
                                colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                            ) {
                                Icon(Icons.Default.CameraAlt, contentDescription = null)
                                Spacer(Modifier.width(6.dp))
                                Text("Pilih Foto Nota / Bukti")
                            }
                        }
                    }
                    else -> {
                        OutlinedTextField(value = pasteText, onValueChange = { pasteText = it }, label = { Text("Tempel SMS/Email/Notif Bank") }, maxLines = 4)
                    }
                }
                if (statusMsg != null) Text(statusMsg!!, fontSize = 11.sp, color = FraxColors.Coral)
            }
        },
        confirmButton = {
            if (mode == 0 || mode == 3) {
                Button(onClick = {
                    if (mode == 0) {
                        val amt = amountDisplay.toDoubleOrNull() ?: 0.0
                        if (amt > 0 && selectedAccId.isNotEmpty()) {
                            vm.addTransaction(selectedAccId, merchant.ifBlank { category }, amt, txType, category, TransactionSource.MANUAL)
                            onDismiss()
                        }
                    } else {
                        val parsed = FraxParsers.parseMutasi(pasteText)
                        if (parsed != null) { vm.ingestParsedMutasi(parsed, pasteText, TransactionSource.AUTO_DETECT); onDismiss() }
                        else statusMsg = "Nominal Rp/IDR tidak ditemukan."
                    }
                }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Tutup") } }
    )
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
        title = { Text("Koneksi, Liquid Controls & Vault") },
        text = {
            Column(modifier = Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                state.user?.let { u ->
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Column {
                            Text(u.displayName, fontWeight = FontWeight.Bold)
                            Text(u.email, fontSize = 11.sp, color = FraxColors.Muted)
                        }
                        TextButton(onClick = { vm.logout(); onDismiss() }) { Text("Keluar", color = FraxColors.Coral) }
                    }
                }

                // Liquid Glass On/Off Switches matching iOS!
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                    Text("Auto-Detect Notifikasi", fontSize = 13.sp, fontWeight = FontWeight.Medium)
                    FraxLiquidToggle(checked = state.autoDetectEnabled, onCheckedChange = { vm.setAutoDetect(it) })
                }

                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                    Text("Kunci Biometrik", fontSize = 13.sp, fontWeight = FontWeight.Medium)
                    FraxLiquidToggle(checked = state.faceIdEnabled, onCheckedChange = { vm.setFaceIdEnabled(it) })
                }

                OutlinedButton(onClick = {
                    ctx.startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                }, modifier = Modifier.fillMaxWidth()) {
                    Text("Aktifkan Akses Notif BCA/GoPay/ShopeePay", fontSize = 12.sp)
                }

                OutlinedTextField(value = endpoint, onValueChange = { endpoint = it }, label = { Text("HTTPS API Endpoint") })
                OutlinedTextField(value = token, onValueChange = { token = it }, label = { Text("Bearer Token") }, visualTransformation = PasswordVisualTransformation())
                OutlinedTextField(value = hmac, onValueChange = { hmac = it }, label = { Text("HMAC-SHA256 Secret") }, visualTransformation = PasswordVisualTransformation())
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Button(onClick = { vm.vault.saveApiConfig(endpoint, token, hmac); token = ""; hmac = "" }) { Text("Simpan API", fontSize = 12.sp) }
                    Button(onClick = { vm.syncApiNow() }) { Text("Sync", fontSize = 12.sp) }
                }
                state.syncStatus?.let { Text(it, fontSize = 11.sp, color = FraxColors.Gold) }

                HorizontalDivider()
                OutlinedTextField(value = passphrase, onValueChange = { passphrase = it }, label = { Text("Passphrase Pindah HP") }, visualTransformation = PasswordVisualTransformation())
                Button(onClick = {
                    if (passphrase.isNotEmpty()) {
                        exported = vm.exportVaultToken(passphrase) ?: ""
                        if (exported.isNotEmpty()) clipboard.setText(AnnotatedString(exported))
                    }
                }) { Text("Salin Token Vault (FRAX1)") }
                if (exported.isNotEmpty()) Text("Token disalin ke clipboard!", fontSize = 11.sp, color = FraxColors.Emerald)
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Selesai") } }
    )
}
