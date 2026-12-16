package com.frax.finance.ui

import android.util.Base64
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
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
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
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
    initialSubTab: Int = 0,
    initialOpenAddCard: Boolean = false,
    onNavigateCalendar: () -> Unit
) {
    var subTab by remember { mutableIntStateOf(initialSubTab) } // 0=Dompet, 1=Kartu Kredit, 2=Kategori
    var expandedId by remember { mutableStateOf<String?>(null) }
    var showAddAccount by remember { mutableStateOf(initialOpenAddCard) }
    var customizingAccount by remember { mutableStateOf<WalletAccount?>(null) }
    var showAddCreditCard by remember { mutableStateOf(false) }
    var showAddCategory by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Canvas)
            .verticalScroll(rememberScrollState())
            .padding(top = 10.dp, bottom = 124.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // Exact Savvr Top 3-Segment Liquid Glass Switch: Dompet | Kartu Kredit | Kategori
        FraxGlassSegmentedControl(
            items = listOf("Dompet", "Kartu Kredit", "Kategori"),
            selectedIndex = subTab,
            onSelect = { subTab = it },
            modifier = Modifier.padding(horizontal = 18.dp)
        )

        when (subTab) {
            0 -> {
                // Header
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("Dompet", fontSize = 26.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    FraxGlassCircleButton(Icons.Default.Add, 40.dp, isAccent = true) { showAddAccount = true }
                }

                // Exact Savvr "Total Saldo" Liquid Glass Card
                Column(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp).fraxGlassCard(cornerRadius = 22.dp).padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Text("Total Saldo", fontSize = 13.sp, color = FraxColors.InkSecondary)
                    Text(formatIDR(state.totalBalance, state.hideBalances), fontSize = 30.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                }

                // Stacked 3D EMV Gold-Chip Textured Cards
                if (state.accounts.isNotEmpty()) {
                    Box(modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp)) {
                        var cumulativeOffset = 0.dp
                        state.accounts.forEachIndexed { idx, acc ->
                            val isExp = expandedId == acc.id
                            val targetY = cumulativeOffset
                            val animY by animateDpAsState(targetValue = targetY, animationSpec = spring(dampingRatio = 0.78f), label = "stackY")
                            CardTemplateCard(
                                institution = acc.institution,
                                label = acc.name,
                                last4 = acc.last4,
                                type = acc.type,
                                finish = acc.finish,
                                balance = acc.balance,
                                assetName = acc.assetName,
                                networkBadge = acc.networkBadge,
                                hasEmvChip = acc.hasEmvChip,
                                customImageBase64 = acc.customImageBase64,
                                masked = state.hideBalances,
                                onCustomize = { customizingAccount = acc },
                                onClick = { expandedId = if (isExp) null else acc.id },
                                modifier = Modifier
                                    .offset(y = animY)
                                    .zIndex(if (isExp) 50f else idx.toFloat())
                            )
                            cumulativeOffset += if (isExp) 196.dp else 66.dp
                        }
                        Spacer(Modifier.height(cumulativeOffset + 132.dp))
                    }
                }

                // Langganan Aktif Strip with CDN Icons
                if (state.subscriptions.isNotEmpty()) {
                    Row(
                        modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text("Langganan Aktif", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        Text(
                            "${formatIDR(state.monthlySubTotal, state.hideBalances)}/bln ›",
                            fontSize = 12.sp,
                            fontWeight = FontWeight.SemiBold,
                            color = FraxColors.GoldLight,
                            modifier = Modifier.clickable { onNavigateCalendar() }
                        )
                    }
                    Row(
                        modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp),
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        state.subscriptions.forEach { sub ->
                            Row(
                                modifier = Modifier
                                    .fraxGlassCard(cornerRadius = 16.dp)
                                    .clickable { onNavigateCalendar() }
                                    .padding(horizontal = 12.dp, vertical = 10.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(10.dp)
                            ) {
                                SubscriptionBrandIcon(name = sub.name, provider = sub.provider, accentHex = sub.accentHex, size = 36.dp)
                                Column {
                                    Text(sub.name, fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                    Text("${formatIDR(sub.amount, state.hideBalances)} • Tgl ${sub.billingDay}", fontSize = 11.sp, color = FraxColors.InkSecondary)
                                }
                            }
                        }
                    }
                }
            }

            1 -> {
                // Exact Savvr "Kartu Kredit" Tab (savvr_04.png)
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("Kartu Kredit", fontSize = 26.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    FraxGlassCircleButton(Icons.Default.Add, 40.dp, isAccent = true) { showAddCreditCard = true }
                }

                Column(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp).fraxGlassCard(cornerRadius = 22.dp).padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    Column {
                        Text("Total Terpakai", fontSize = 13.sp, color = FraxColors.InkSecondary)
                        Text(formatIDR(state.totalCreditUsed, state.hideBalances), fontSize = 28.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                    }
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        Column {
                            Text("Tersedia", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            Text(formatCompactIDR((state.totalCreditLimit - state.totalCreditUsed).coerceAtLeast(0.0), state.hideBalances), fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.Emerald)
                        }
                        Column(horizontalAlignment = Alignment.End) {
                            Text("Limit Total", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            Text(formatCompactIDR(state.totalCreditLimit, state.hideBalances), fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        }
                    }
                }

                state.creditCards.forEach { card ->
                    val ratio = if (card.creditLimit > 0) (card.usedAmount / card.creditLimit).toFloat().coerceIn(0.05f, 1f) else 0.05f
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 18.dp)
                            .shadow(16.dp, RoundedCornerShape(24.dp), spotColor = Color(0xFF2563EB))
                            .clip(RoundedCornerShape(24.dp))
                            .border(1.1.dp, FraxColors.GoldLight.copy(alpha = 0.55f), RoundedCornerShape(24.dp))
                    ) {
                        Image(
                            painter = painterResource(id = cardDrawableForAsset(card.assetName)),
                            contentDescription = card.cardTitle,
                            contentScale = ContentScale.Crop,
                            modifier = Modifier.matchParentSize()
                        )
                        Column(modifier = Modifier.padding(20.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.Top) {
                                Column {
                                    Text(card.bankLabel, fontSize = 11.sp, fontWeight = FontWeight.SemiBold, letterSpacing = 1.1.sp, color = Color.White.copy(alpha = 0.78f))
                                    Text(card.cardTitle, fontSize = 19.sp, fontWeight = FontWeight.Bold, color = Color.White)
                                }
                                EmvGoldChip()
                            }
                            Text("••••  ••••  ••••  ${card.last4}", fontSize = 17.sp, fontWeight = FontWeight.Bold, letterSpacing = 1.4.sp, color = Color.White.copy(alpha = 0.92f))
                            Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                    Text("Terpakai", fontSize = 12.sp, color = Color.White.copy(alpha = 0.8f))
                                    Text("${formatCompactIDR(card.usedAmount, state.hideBalances)} / ${formatCompactIDR(card.creditLimit, state.hideBalances)}", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = Color.White)
                                }
                                Box(modifier = Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.24f))) {
                                    Box(modifier = Modifier.fillMaxWidth(ratio).fillMaxHeight().clip(CircleShape).background(FraxColors.GoldLight))
                                }
                            }
                            Row(
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(Color.White.copy(alpha = 0.18f))
                                    .border(0.8.dp, Color.White.copy(alpha = 0.28f), CircleShape)
                                    .padding(horizontal = 12.dp, vertical = 6.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(6.dp)
                            ) {
                                Icon(Icons.Default.CalendarToday, contentDescription = null, tint = Color.White, modifier = Modifier.size(12.dp))
                                Text("Jatuh tempo ${card.dueInDays} hari lagi", fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = Color.White)
                            }
                        }
                    }
                }
            }

            else -> {
                // Exact Savvr "Kategori" Tab (savvr_10.png)
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("Kategori", fontSize = 26.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    FraxGlassCircleButton(Icons.Default.Add, 40.dp, isAccent = true) { showAddCategory = true }
                }
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text("Pengeluaran", fontSize = 13.sp, color = FraxColors.InkSecondary)
                    Text("+ Tambah", fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.GoldLight, modifier = Modifier.clickable { showAddCategory = true })
                }
                Column(modifier = Modifier.padding(horizontal = 18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    state.categories.forEach { cat ->
                        Row(
                            modifier = Modifier.fillMaxWidth().fraxGlassCard(cornerRadius = 20.dp).padding(14.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(14.dp)
                        ) {
                            Box(
                                modifier = Modifier.size(44.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.07f)).border(0.7.dp, Color.White.copy(alpha = 0.1f), CircleShape),
                                contentAlignment = Alignment.Center
                            ) { Text(cat.emoji, fontSize = 20.sp) }
                            Column(modifier = Modifier.weight(1f)) {
                                Text(cat.name, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                                Text(if (cat.kind == TransactionType.INCOME) "Pemasukan" else "Pengeluaran", fontSize = 12.sp, color = FraxColors.InkSecondary)
                            }
                            Icon(Icons.Default.MoreHoriz, contentDescription = null, tint = FraxColors.InkSecondary)
                        }
                    }
                }
            }
        }
    }

    if (showAddAccount) {
        AddAccountFullScreenSheet(vm = vm, onDismiss = { showAddAccount = false })
    }

    if (showAddCreditCard) {
        var bank by remember { mutableStateOf("BCA PLATINUM") }
        var title by remember { mutableStateOf("BCA Platinum") }
        var last4 by remember { mutableStateOf("8842") }
        var limit by remember { mutableStateOf("30000000") }
        AlertDialog(
            onDismissRequest = { showAddCreditCard = false },
            containerColor = FraxColors.GlassSurface,
            title = { Text("Tambah Kartu Kredit", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = bank, onValueChange = { bank = it }, label = { Text("Bank") })
                    OutlinedTextField(value = title, onValueChange = { title = it }, label = { Text("Nama Kartu") })
                    OutlinedTextField(value = last4, onValueChange = { last4 = it.filter { c -> c.isDigit() }.take(4) }, label = { Text("4 Digit") })
                    OutlinedTextField(value = limit, onValueChange = { limit = it.filter { c -> c.isDigit() } }, label = { Text("Limit Total (Rp)") }, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number))
                }
            },
            confirmButton = {
                Button(onClick = {
                    vm.addCreditCard(bank, title, last4, limit.toDoubleOrNull() ?: 10_000_000.0, 0.0, 16)
                    showAddCreditCard = false
                }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAddCreditCard = false }) { Text("Batal") } }
        )
    }

    if (showAddCategory) {
        var name by remember { mutableStateOf("") }
        var emoji by remember { mutableStateOf("🏷️") }
        AlertDialog(
            onDismissRequest = { showAddCategory = false },
            containerColor = FraxColors.GlassSurface,
            title = { Text("Tambah Kategori", color = FraxColors.InkPrimary) },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(value = name, onValueChange = { name = it }, label = { Text("Nama Kategori") })
                    OutlinedTextField(value = emoji, onValueChange = { emoji = it }, label = { Text("Emoji") })
                }
            },
            confirmButton = {
                Button(onClick = { vm.addCategory(name, emoji); showAddCategory = false }, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) { Text("Simpan") }
            },
            dismissButton = { TextButton(onClick = { showAddCategory = false }) { Text("Batal") } }
        )
    }

    customizingAccount?.let { acc ->
        val ctx = LocalContext.current
        val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
            uri?.let {
                try {
                    val bytes = ctx.contentResolver.openInputStream(it)?.readBytes()
                    if (bytes != null) {
                        vm.updateCardStyle(acc.id, null, Base64.encodeToString(bytes, Base64.NO_WRAP))
                        customizingAccount = null
                    }
                } catch (_: Exception) {}
            }
        }
        AlertDialog(
            onDismissRequest = { customizingAccount = null },
            containerColor = FraxColors.GlassSurface,
            title = { Text("Styling ${acc.institution}", fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary) },
            text = {
                Column(modifier = Modifier.verticalScroll(rememberScrollState()), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                    CardFinish.entries.forEach { fin ->
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(RoundedCornerShape(12.dp))
                                .background(FraxColors.GlassElevated)
                                .clickable { vm.updateCardStyle(acc.id, fin, null); customizingAccount = null }
                                .padding(8.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            Image(
                                painter = painterResource(id = cardDrawableForAsset(fin.overrideAsset ?: acc.assetName)),
                                contentDescription = fin.label,
                                contentScale = ContentScale.Crop,
                                modifier = Modifier.width(50.dp).height(32.dp).clip(RoundedCornerShape(6.dp))
                            )
                            Text(fin.label, fontSize = 13.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                        }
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
}

@Composable
private fun AddAccountFullScreenSheet(vm: FraxViewModel, onDismiss: () -> Unit) {
    var selectedCategory by remember { mutableStateOf(AccountType.BANK) }
    var selectedPreset by remember { mutableStateOf(ALL_ACCOUNT_PRESETS[0]) }
    var selectedFinish by remember { mutableStateOf(CardFinish.BRAND) }
    var labelName by remember { mutableStateOf("Rekening Utama") }
    var last4 by remember { mutableStateOf("") }
    var balanceStr by remember { mutableStateOf("") }
    var showFullCatalog by remember { mutableStateOf(false) }

    val filtered = remember(selectedCategory) { ALL_ACCOUNT_PRESETS.filter { it.type == selectedCategory } }

    Dialog(onDismissRequest = onDismiss, properties = DialogProperties(usePlatformDefaultWidth = false)) {
        Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
            Column(modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars)) {
                Row(
                    modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp, vertical = 12.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("Batal", fontSize = 15.sp, fontWeight = FontWeight.Medium, color = FraxColors.GoldLight, modifier = Modifier.clickable { onDismiss() })
                    Text("Tambah Kartu", fontSize = 18.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    Spacer(Modifier.width(40.dp))
                }

                Column(
                    modifier = Modifier.weight(1f).verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(18.dp)
                ) {
                    CardTemplateCard(
                        institution = selectedPreset.name,
                        label = labelName.ifBlank { "Rekening Utama" },
                        last4 = last4.ifBlank { "0000" },
                        type = selectedPreset.type,
                        finish = selectedFinish,
                        balance = balanceStr.filter { it.isDigit() }.toDoubleOrNull() ?: 0.0,
                        assetName = selectedPreset.assetName,
                        networkBadge = selectedPreset.networkBadge,
                        hasEmvChip = selectedPreset.hasEmvChip,
                        modifier = Modifier.padding(horizontal = 18.dp)
                    )

                    Row(
                        modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp).fraxGlassCard(cornerRadius = 22.dp).padding(4.dp),
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        AccountType.entries.forEach { cat ->
                            val active = selectedCategory == cat
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .clip(CircleShape)
                                    .background(if (active) FraxColors.GoldLight else Color.Transparent)
                                    .clickable {
                                        selectedCategory = cat
                                        ALL_ACCOUNT_PRESETS.firstOrNull { it.type == cat }?.let { selectedPreset = it }
                                    }
                                    .padding(vertical = 10.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(cat.label, fontSize = 12.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium, color = if (active) FraxColors.Obsidian else FraxColors.InkSecondary)
                            }
                        }
                    }

                    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Row(
                            modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text("Desain Kartu ${selectedCategory.label}", fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            Text("Lihat Semua (${ALL_ACCOUNT_PRESETS.size}) ›", fontSize = 13.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.GoldLight, modifier = Modifier.clickable { showFullCatalog = true })
                        }

                        Row(
                            modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp),
                            horizontalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            filtered.forEach { preset ->
                                val active = selectedPreset.name == preset.name
                                Column(
                                    modifier = Modifier.width(120.dp).clickable { selectedPreset = preset; selectedFinish = CardFinish.BRAND },
                                    verticalArrangement = Arrangement.spacedBy(5.dp)
                                ) {
                                    Box(
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .height(74.dp)
                                            .clip(RoundedCornerShape(12.dp))
                                            .border(if (active) 2.2.dp else 0.8.dp, if (active) FraxColors.GoldLight else Color.White.copy(alpha = 0.14f), RoundedCornerShape(12.dp))
                                    ) {
                                        Image(
                                            painter = painterResource(id = cardDrawableForAsset(preset.assetName)),
                                            contentDescription = preset.name,
                                            contentScale = ContentScale.Crop,
                                            modifier = Modifier.fillMaxSize()
                                        )
                                        Text(
                                            preset.shortCode,
                                            fontSize = 10.sp,
                                            fontWeight = FontWeight.ExtraBold,
                                            color = Color.White,
                                            modifier = Modifier.align(Alignment.BottomStart).padding(6.dp).clip(CircleShape).background(Color.Black.copy(alpha = 0.55f)).padding(horizontal = 6.dp, vertical = 2.dp)
                                        )
                                    }
                                    Text(preset.name, fontSize = 12.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium, color = if (active) FraxColors.GoldLight else FraxColors.InkSecondary, maxLines = 1, overflow = TextOverflow.Ellipsis)
                                }
                            }
                        }
                    }

                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("Styling & Material (7 Pilihan)", fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, modifier = Modifier.padding(horizontal = 18.dp))
                        Row(
                            modifier = Modifier.horizontalScroll(rememberScrollState()).padding(horizontal = 18.dp),
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            CardFinish.entries.forEach { fin ->
                                val active = selectedFinish == fin
                                Text(
                                    fin.label,
                                    fontSize = 12.sp,
                                    fontWeight = if (active) FontWeight.Bold else FontWeight.Medium,
                                    color = if (active) FraxColors.Obsidian else FraxColors.InkPrimary,
                                    modifier = Modifier
                                        .clip(CircleShape)
                                        .background(if (active) FraxColors.GoldLight else FraxColors.GlassElevated)
                                        .border(0.8.dp, Color.White.copy(alpha = if (active) 0.3f else 0.12f), CircleShape)
                                        .clickable { selectedFinish = fin }
                                        .padding(horizontal = 14.dp, vertical = 9.dp)
                                )
                            }
                        }
                    }

                    val fieldColors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = FraxColors.InkPrimary,
                        unfocusedTextColor = FraxColors.InkPrimary,
                        focusedContainerColor = FraxColors.GlassSurface,
                        unfocusedContainerColor = FraxColors.GlassSurface,
                        focusedBorderColor = FraxColors.GoldLight,
                        unfocusedBorderColor = Color.White.copy(alpha = 0.14f)
                    )

                    Column(modifier = Modifier.padding(horizontal = 18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text("Informasi Kartu & Saldo", fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            OutlinedTextField(value = labelName, onValueChange = { labelName = it }, placeholder = { Text("Label Kartu", color = FraxColors.InkSecondary) }, singleLine = true, shape = RoundedCornerShape(14.dp), colors = fieldColors, modifier = Modifier.weight(1f))
                            OutlinedTextField(value = last4, onValueChange = { last4 = it.filter { c -> c.isDigit() }.take(4) }, placeholder = { Text("4 Digit", color = FraxColors.InkSecondary) }, singleLine = true, shape = RoundedCornerShape(14.dp), colors = fieldColors, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number), modifier = Modifier.width(100.dp))
                        }
                        OutlinedTextField(value = balanceStr, onValueChange = { balanceStr = it.filter { c -> c.isDigit() } }, placeholder = { Text("Saldo Awal (Rp)", color = FraxColors.InkSecondary) }, singleLine = true, shape = RoundedCornerShape(14.dp), colors = fieldColors, keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number), modifier = Modifier.fillMaxWidth())
                    }
                    Spacer(Modifier.height(12.dp))
                }

                Box(modifier = Modifier.fillMaxWidth().background(Color(0xFF0E1014)).padding(horizontal = 18.dp, vertical = 12.dp)) {
                    Button(
                        onClick = {
                            vm.addAccount(labelName.ifBlank { "Rekening Utama" }, selectedPreset, selectedFinish, last4.ifBlank { "0000" }, balanceStr.toDoubleOrNull() ?: 0.0)
                            onDismiss()
                        },
                        modifier = Modifier.fillMaxWidth().height(52.dp),
                        shape = CircleShape,
                        colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                    ) {
                        Text("Simpan & Hubungkan Kartu", fontSize = 15.sp, fontWeight = FontWeight.Bold, fontFamily = OutfitFont)
                    }
                }
            }
        }
    }

    if (showFullCatalog) {
        Dialog(onDismissRequest = { showFullCatalog = false }, properties = DialogProperties(usePlatformDefaultWidth = false)) {
            Surface(modifier = Modifier.fillMaxSize(), color = FraxColors.Canvas) {
                Column(modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars)) {
                    Row(modifier = Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("Katalog Kartu (${ALL_ACCOUNT_PRESETS.size})", fontSize = 18.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                        TextButton(onClick = { showFullCatalog = false }) { Text("Tutup", color = FraxColors.GoldLight) }
                    }
                    LazyVerticalGrid(columns = GridCells.Fixed(2), contentPadding = PaddingValues(16.dp), horizontalArrangement = Arrangement.spacedBy(12.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
                        items(ALL_ACCOUNT_PRESETS) { preset ->
                            Column(modifier = Modifier.clickable { selectedPreset = preset; selectedCategory = preset.type; showFullCatalog = false }, verticalArrangement = Arrangement.spacedBy(6.dp)) {
                                Image(painter = painterResource(id = cardDrawableForAsset(preset.assetName)), contentDescription = preset.name, contentScale = ContentScale.Crop, modifier = Modifier.fillMaxWidth().height(92.dp).clip(RoundedCornerShape(14.dp)))
                                Text(preset.name, fontSize = 13.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, maxLines = 1)
                                Text("${preset.type.label} • ${preset.networkBadge}", fontSize = 11.sp, color = FraxColors.InkSecondary)
                            }
                        }
                    }
                }
            }
        }
    }
}
