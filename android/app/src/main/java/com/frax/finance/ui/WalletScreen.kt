package com.frax.finance.ui

import android.util.Base64
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.core.Spring
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.Image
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
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.ui.zIndex
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.theme.OutfitFont
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel

@Composable
fun WalletScreen(
    state: FraxUiState,
    vm: FraxViewModel,
    onNavigateCalendar: () -> Unit,
    initialOpenAddCard: Boolean = false
) {
    var selectedCardId by remember { mutableStateOf<String?>(null) }
    var showAddSheet by remember { mutableStateOf(initialOpenAddCard) }
    var customizingAccount by remember { mutableStateOf<WalletAccount?>(null) }
    var showTransfer by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Pearl)
            .verticalScroll(rememberScrollState())
            .padding(top = 14.dp, bottom = 116.dp),
        verticalArrangement = Arrangement.spacedBy(20.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text("Total Saldo Kartu", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.Muted)
                Text(formatIDR(state.totalBalance, state.hideBalances), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, fontFamily = OutfitFont, color = FraxColors.Obsidian)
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

        // Langganan Carousel with Live CDN Brand Icons
        Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text("Langganan", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                Text("${formatIDR(state.monthlySubTotal, state.hideBalances)}/bln ›", fontSize = 12.sp, color = FraxColors.Muted, modifier = Modifier.clickable { onNavigateCalendar() })
            }

            if (state.subscriptions.isEmpty()) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp).clip(RoundedCornerShape(16.dp)).background(FraxColors.PureWhite).clickable { onNavigateCalendar() }.padding(14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    Icon(Icons.Default.CalendarMonth, contentDescription = null, tint = FraxColors.Gold)
                    Text("Tambah langganan AI, Listrik PLN, Air PDAM, atau WiFi", fontSize = 12.sp, color = FraxColors.Muted)
                }
            } else {
                Row(modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    state.subscriptions.forEach { sub ->
                        Column(modifier = Modifier.width(152.dp).height(102.dp).clip(RoundedCornerShape(18.dp)).background(Color(sub.accentHex)).padding(14.dp), verticalArrangement = Arrangement.SpaceBetween) {
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                SubscriptionBrandIcon(name = sub.name, provider = sub.provider, accentHex = sub.accentHex, size = 24.dp)
                                Text(sub.name, fontWeight = FontWeight.Bold, fontSize = 13.sp, color = Color.White, maxLines = 1, overflow = TextOverflow.Ellipsis)
                            }
                            Column {
                                Text(formatIDR(sub.amount, state.hideBalances), fontWeight = FontWeight.Bold, fontSize = 14.sp, color = Color.White)
                                Text("Tgl ${sub.billingDay}", fontSize = 11.sp, color = Color.White.copy(alpha = 0.82f))
                            }
                        }
                    }
                }
            }
        }

        // Stacked Textured EMV Cards
        Column(modifier = Modifier.padding(horizontal = 16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Text("Kartu Terkoneksi", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)

            if (state.accounts.isEmpty()) {
                Column(modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(22.dp)).background(FraxColors.PureWhite).padding(22.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Icon(Icons.Default.Wallet, contentDescription = null, tint = FraxColors.Gold, modifier = Modifier.size(44.dp))
                    Text("Belum Ada Kartu", fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                    Text("Tersedia 32 template kartu bertekstur dengan chip emas EMV & 7 material mewah, plus foto kartu asli.", fontSize = 12.sp, color = FraxColors.Muted, textAlign = TextAlign.Center)
                    Button(onClick = { showAddSheet = true }, shape = CircleShape, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) {
                        Text("Tambah Kartu Pertama", fontWeight = FontWeight.Bold)
                    }
                }
            } else {
                val stackHeight = if (selectedCardId != null) (220 + state.accounts.size * 56 + 60).dp else (196 + (state.accounts.size - 1).coerceAtLeast(0) * 56).dp
                Box(modifier = Modifier.fillMaxWidth().height(stackHeight)) {
                    state.accounts.forEachIndexed { index, account ->
                        val isSelected = selectedCardId == account.id
                        val hasSelection = selectedCardId != null
                        val targetOffset = when { isSelected -> 0.dp; hasSelection -> (144 + index * 56).dp; else -> (index * 56).dp }
                        val offsetY by animateDpAsState(targetValue = targetOffset, animationSpec = spring(dampingRatio = 0.82f, stiffness = Spring.StiffnessMediumLow), label = "cardY")
                        CardTemplateCard(
                            institution = account.institution,
                            label = account.name,
                            last4 = account.last4,
                            type = account.type,
                            finish = account.finish,
                            balance = account.balance,
                            assetName = account.assetName,
                            networkBadge = account.networkBadge,
                            hasEmvChip = account.hasEmvChip,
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
        AddAccountFullScreenSheet(onDismiss = { showAddSheet = false }, vm = vm)
    }

    customizingAccount?.let { acc ->
        val ctx = LocalContext.current
        val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
            uri?.let {
                val bytes = ctx.contentResolver.openInputStream(it)?.readBytes()
                if (bytes != null) { vm.updateCardStyle(acc.id, null, Base64.encodeToString(bytes, Base64.NO_WRAP)); customizingAccount = null }
            }
        }
        AlertDialog(
            onDismissRequest = { customizingAccount = null },
            title = { Text("Styling ${acc.institution}") },
            text = {
                Column(modifier = Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    CardFinish.entries.forEach { f ->
                        Row(
                            modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(FraxColors.Pearl).clickable {
                                vm.updateCardStyle(acc.id, f, null); customizingAccount = null
                            }.padding(10.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            Image(painter = painterResource(id = cardDrawableForAsset(f.overrideAsset ?: acc.assetName)), contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.size(48.dp, 30.dp).clip(RoundedCornerShape(6.dp)))
                            Text(f.label, fontWeight = FontWeight.SemiBold, fontSize = 13.sp, color = FraxColors.Obsidian)
                        }
                    }
                    Button(onClick = { picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }, modifier = Modifier.fillMaxWidth(), colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) {
                        Text("Upload Foto Kartu Asli", fontWeight = FontWeight.Bold)
                    }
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
            text = { OutlinedTextField(value = amountStr, onValueChange = { amountStr = it }, label = { Text("Nominal (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number)) },
            confirmButton = {
                Button(onClick = {
                    val amt = amountStr.filter { it.isDigit() }.toDoubleOrNull() ?: 0.0
                    vm.transferFunds(state.accounts[0].id, state.accounts[1].id, amt); showTransfer = false
                }) { Text("Transfer") }
            },
            dismissButton = { TextButton(onClick = { showTransfer = false }) { Text("Batal") } }
        )
    }
}

/// Clean Full-Screen Tambah Kartu Sheet (1:1 Parity with iOS):
/// Visual Card Artwork Carousel + 'Lihat Semua (32)' + 7 Luxury Finishes + Immediately Visible Inputs + Fixed CTA.
@Composable
fun AddAccountFullScreenSheet(onDismiss: () -> Unit, vm: FraxViewModel) {
    var category by remember { mutableStateOf(AccountType.BANK) }
    var brand by remember { mutableStateOf(ALL_ACCOUNT_PRESETS.first()) }
    var finish by remember { mutableStateOf(CardFinish.BRAND) }
    var label by remember { mutableStateOf("Rekening Utama") }
    var last4 by remember { mutableStateOf("") }
    var balance by remember { mutableStateOf("") }
    var showCatalog by remember { mutableStateOf(false) }
    var search by remember { mutableStateOf("") }

    val brands = remember(category) { ALL_ACCOUNT_PRESETS.filter { it.type == category } }

    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Column(modifier = Modifier.fillMaxSize().background(FraxColors.Pearl)) {
            Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 14.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text("Batal", fontSize = 14.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.Obsidian, modifier = Modifier.clickable { onDismiss() })
                Text("Tambah Kartu", fontSize = 17.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                Spacer(Modifier.width(42.dp))
            }

            Column(
                modifier = Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
                verticalArrangement = Arrangement.spacedBy(15.dp)
            ) {
                CardTemplateCard(
                    institution = brand.name,
                    label = label.ifBlank { "Rekening Utama" },
                    last4 = last4.ifBlank { "0000" },
                    type = brand.type,
                    finish = finish,
                    balance = balance.filter { it.isDigit() }.toDoubleOrNull() ?: 0.0,
                    assetName = brand.assetName,
                    networkBadge = brand.networkBadge,
                    hasEmvChip = brand.hasEmvChip
                )

                // 4-Tab Category Strip
                Row(modifier = Modifier.fillMaxWidth().clip(CircleShape).background(FraxColors.PureWhite).padding(4.dp), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    AccountType.entries.forEach { cat ->
                        val active = category == cat
                        Text(
                            text = cat.label,
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Bold,
                            color = if (active) FraxColors.Obsidian else FraxColors.Muted,
                            textAlign = TextAlign.Center,
                            maxLines = 1,
                            modifier = Modifier.weight(1f).clip(CircleShape).background(if (active) FraxColors.GoldLight else Color.Transparent).clickable {
                                category = cat
                                ALL_ACCOUNT_PRESETS.firstOrNull { it.type == cat }?.let { brand = it }
                            }.padding(vertical = 9.dp)
                        )
                    }
                }

                // Visual Mini-Card Artwork Carousel + 'Lihat Semua (32)'
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Desain Kartu ${category.label}", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                        Text("Lihat Semua (${ALL_ACCOUNT_PRESETS.size}) ›", fontSize = 12.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.Gold, modifier = Modifier.clickable { showCatalog = true })
                    }
                    Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        brands.forEach { preset ->
                            val selected = preset == brand
                            Column(modifier = Modifier.width(112.dp).clickable { brand = preset }, verticalArrangement = Arrangement.spacedBy(4.dp)) {
                                Box(
                                    modifier = Modifier
                                        .size(112.dp, 68.dp)
                                        .clip(RoundedCornerShape(12.dp))
                                        .border(if (selected) 2.2.dp else 0.dp, if (selected) FraxColors.Gold else Color.Transparent, RoundedCornerShape(12.dp))
                                ) {
                                    Image(painter = painterResource(id = cardDrawableForAsset(preset.assetName)), contentDescription = preset.name, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxSize())
                                    Text(preset.shortCode, fontSize = 9.sp, fontWeight = FontWeight.ExtraBold, color = Color.White, modifier = Modifier.align(Alignment.BottomStart).padding(6.dp).clip(CircleShape).background(Color.Black.copy(alpha = 0.48f)).padding(horizontal = 6.dp, vertical = 2.dp))
                                }
                                Text(preset.name, fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = if (selected) FraxColors.Obsidian else FraxColors.Muted, maxLines = 1, overflow = TextOverflow.Ellipsis)
                            }
                        }
                    }
                }

                // 7 Luxury Material Finishes
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    Text("Styling & Material (${CardFinish.entries.size} Pilihan)", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                    Row(modifier = Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        CardFinish.entries.forEach { f ->
                            val active = finish == f
                            Text(
                                text = f.label,
                                fontSize = 12.sp,
                                fontWeight = FontWeight.SemiBold,
                                color = if (active) FraxColors.GoldLight else FraxColors.Obsidian,
                                modifier = Modifier.clip(CircleShape).background(if (active) FraxColors.Obsidian else FraxColors.PureWhite).clickable { finish = f }.padding(horizontal = 13.dp, vertical = 8.dp)
                            )
                        }
                    }
                }

                // Immediately Visible Inputs
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    Text("Informasi Kartu & Saldo", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        OutlinedTextField(value = label, onValueChange = { label = it }, label = { Text("Label Kartu") }, singleLine = true, modifier = Modifier.weight(1f), colors = OutlinedTextFieldDefaults.colors(focusedTextColor = FraxColors.Obsidian, unfocusedTextColor = FraxColors.Obsidian, focusedContainerColor = FraxColors.PureWhite, unfocusedContainerColor = FraxColors.PureWhite))
                        if (category != AccountType.CASH) {
                            OutlinedTextField(value = last4, onValueChange = { last4 = it.take(4) }, label = { Text("4 Digit") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number), singleLine = true, modifier = Modifier.width(100.dp), colors = OutlinedTextFieldDefaults.colors(focusedTextColor = FraxColors.Obsidian, unfocusedTextColor = FraxColors.Obsidian, focusedContainerColor = FraxColors.PureWhite, unfocusedContainerColor = FraxColors.PureWhite))
                        }
                    }
                    OutlinedTextField(value = balance, onValueChange = { balance = it }, label = { Text("Saldo Awal (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number), singleLine = true, modifier = Modifier.fillMaxWidth(), colors = OutlinedTextFieldDefaults.colors(focusedTextColor = FraxColors.Obsidian, unfocusedTextColor = FraxColors.Obsidian, focusedContainerColor = FraxColors.PureWhite, unfocusedContainerColor = FraxColors.PureWhite))
                }
                Spacer(Modifier.height(10.dp))
            }

            Box(modifier = Modifier.fillMaxWidth().background(FraxColors.Pearl).padding(horizontal = 18.dp, vertical = 12.dp)) {
                Button(
                    onClick = {
                        vm.addAccount(label.ifBlank { "Rekening Utama" }, brand, finish, last4.ifBlank { "0000" }, balance.filter { it.isDigit() }.toDoubleOrNull() ?: 0.0)
                        onDismiss()
                    },
                    modifier = Modifier.fillMaxWidth().height(54.dp),
                    shape = CircleShape,
                    colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                ) {
                    Text("Simpan & Hubungkan Kartu", fontWeight = FontWeight.Bold, fontSize = 15.sp)
                }
            }
        }
    }

    if (showCatalog) {
        AlertDialog(
            onDismissRequest = { showCatalog = false },
            title = { Text("Semua Template (${ALL_ACCOUNT_PRESETS.size})") },
            text = {
                Column(modifier = Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = search, onValueChange = { search = it }, placeholder = { Text("Cari 32 bank / e-wallet...") }, singleLine = true, modifier = Modifier.fillMaxWidth())
                    ALL_ACCOUNT_PRESETS.filter { search.isBlank() || it.name.contains(search, true) }.forEach { item ->
                        Row(
                            modifier = Modifier.fillMaxWidth().clip(RoundedCornerShape(12.dp)).background(FraxColors.Pearl).clickable {
                                category = item.type; brand = item; showCatalog = false
                            }.padding(10.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            Image(painter = painterResource(id = cardDrawableForAsset(item.assetName)), contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.size(52.dp, 34.dp).clip(RoundedCornerShape(6.dp)))
                            Column(modifier = Modifier.weight(1f)) {
                                Text(item.name, fontWeight = FontWeight.Bold, fontSize = 13.sp, color = FraxColors.Obsidian)
                                Text("${item.type.label} • ${item.networkBadge}", fontSize = 11.sp, color = FraxColors.Muted)
                            }
                        }
                    }
                }
            },
            confirmButton = { TextButton(onClick = { showCatalog = false }) { Text("Tutup") } }
        )
    }
}
