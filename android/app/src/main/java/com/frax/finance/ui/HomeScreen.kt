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
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import java.text.NumberFormat
import java.util.Locale

/// Frax v6 Android Beranda — Zero AI Slop, 1:1 Twin of iOS v6:
/// - Clean Matte OLED cards with crisp 0.75dp hairlines (zero muddy glass fog, zero rainbow text, zero emojis!)
/// - Unified 3-column hairline cashflow strip & REAL transaction-driven cashflow chart (7H / 14H toggle + tap tooltip!)
@Composable
fun HomeScreen(
    state: FraxUiState,
    vm: FraxViewModel,
    onOpenSearch: () -> Unit,
    onOpenNotifications: () -> Unit,
    onOpenSettings: () -> Unit,
    onOpenLaporan: () -> Unit,
    onOpenAssets: () -> Unit
) {
    var heroPage by remember { mutableIntStateOf(0) }
    var chartDays by remember { mutableIntStateOf(7) }
    var selectedBucketId by remember { mutableStateOf<String?>(null) }
    val tier = state.wealthTierInfo

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Canvas)
            .verticalScroll(rememberScrollState())
            .padding(top = 10.dp, bottom = 124.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // 1. Clean Header + 4 Accessible Liquid Glass Controls (ZERO Emoji!)
        Row(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text("Selamat datang,", fontSize = 13.sp, color = FraxColors.InkSecondary)
                Text(
                    state.user?.displayName ?: "Frax Member",
                    fontSize = 21.sp,
                    fontWeight = FontWeight.Bold,
                    color = FraxColors.InkPrimary,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                FraxGlassCircleButton(Icons.Default.Search, 38.dp, onClick = onOpenSearch)
                FraxGlassCircleButton(if (state.hideBalances) Icons.Default.VisibilityOff else Icons.Default.Visibility, 38.dp) { vm.toggleHideBalances() }
                FraxGlassCircleButton(Icons.Default.Notifications, 38.dp, onClick = onOpenNotifications)
                FraxGlassCircleButton(Icons.Default.Settings, 38.dp, onClick = onOpenSettings)
            }
        }

        // 2. Primary Focal Point: Matte OLED Net Worth Hero Card (Pure Pearl White Tabular Display!)
        Column(
            modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .fraxGlassCard(cornerRadius = 22.dp)
                    .clickable {
                        if (heroPage == 1) onOpenAssets() else heroPage = (heroPage + 1) % 4
                    }
                    .padding(18.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                        Icon(
                            when (heroPage) {
                                1 -> Icons.Default.ShowChart
                                2 -> Icons.Default.VerifiedUser
                                3 -> Icons.Default.EventRepeat
                                else -> Icons.Default.WorkspacePremium
                            },
                            contentDescription = null,
                            tint = FraxColors.GoldLight,
                            modifier = Modifier.size(15.dp)
                        )
                        Text(
                            when (heroPage) {
                                1 -> "Portofolio Investasi"
                                2 -> "Safe-to-Spend Harian"
                                3 -> "Tagihan & Cicilan / Bln"
                                else -> "Total Kekayaan Bersih"
                            },
                            fontSize = 13.sp,
                            fontWeight = FontWeight.Medium,
                            color = FraxColors.InkSecondary
                        )
                    }

                    Text(
                        text = when (heroPage) {
                            1 -> String.format(Locale.US, "%s%.1f%%", if (state.totalAssetsROI >= 0) "+" else "", state.totalAssetsROI)
                            2 -> "50 / 30 / 20"
                            3 -> "${state.subscriptions.size + state.installments.size} Aktif"
                            else -> tier.badge
                        },
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Bold,
                        color = if (heroPage == 1) FraxColors.Emerald else FraxColors.GoldLight,
                        modifier = Modifier
                            .clip(CircleShape)
                            .background((if (heroPage == 1) FraxColors.Emerald else FraxColors.Gold).copy(alpha = 0.14f))
                            .border(0.75.dp, (if (heroPage == 1) FraxColors.Emerald else FraxColors.GoldLight).copy(alpha = 0.32f), CircleShape)
                            .padding(horizontal = 10.dp, vertical = 4.dp)
                    )
                }

                val heroAmount = when (heroPage) {
                    1 -> formatIDR(state.totalAssetsValue, state.hideBalances)
                    2 -> formatIDR(state.dailySafeToSpend, state.hideBalances)
                    3 -> formatIDR(state.monthlySubTotal + state.monthlyInstallmentTotal, state.hideBalances)
                    else -> formatIDR(state.netWorth, state.hideBalances)
                }

                Text(
                    text = heroAmount,
                    fontSize = 34.sp,
                    fontWeight = FontWeight.ExtraBold,
                    color = if (heroPage == 2) FraxColors.Emerald else FraxColors.InkPrimary,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )

                // Restrained single-tone Champagne Gold progress track
                Box(modifier = Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f))) {
                    Box(modifier = Modifier.fillMaxWidth(tier.progress).fillMaxHeight().clip(CircleShape).background(FraxColors.GoldLight))
                }

                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text(
                        "Kas ${formatCompactIDR(state.totalBalance, state.hideBalances)} • Aset ${formatCompactIDR(state.totalAssetsValue, state.hideBalances)}",
                        fontSize = 11.sp,
                        color = FraxColors.InkSecondary
                    )
                    Text(tier.nextTier, fontSize = 11.sp, fontWeight = FontWeight.Bold, color = FraxColors.GoldLight)
                }
            }

            Row(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
                repeat(4) { idx ->
                    Box(
                        modifier = Modifier
                            .width(if (heroPage == idx) 20.dp else 6.dp)
                            .height(5.dp)
                            .clip(CircleShape)
                            .background(if (heroPage == idx) FraxColors.GoldLight else Color.White.copy(alpha = 0.18f))
                            .clickable { heroPage = idx }
                    )
                }
            }
        }

        // 3. Secondary Focal Point: Financial Forecasting
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 18.dp)
                .fraxGlassCard(cornerRadius = 20.dp)
                .clickable { onOpenLaporan() }
                .padding(18.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Icon(Icons.Default.ShowChart, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(17.dp))
                    Text("Financial Forecasting", fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                }
                val safe = state.runwayDays >= 90
                val tint = if (safe) FraxColors.Emerald else FraxColors.Amber
                Row(
                    modifier = Modifier.clip(CircleShape).background(tint.copy(alpha = 0.13f)).padding(horizontal = 10.dp, vertical = 4.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Icon(Icons.Default.VerifiedUser, contentDescription = null, tint = tint, modifier = Modifier.size(12.dp))
                    Text(if (safe) "Aman" else "Waspada", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = tint)
                }
            }

            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.Bottom) {
                Column {
                    Text("Sisa Runway", fontSize = 12.sp, color = FraxColors.InkSecondary)
                    Text("${NumberFormat.getIntegerInstance(Locale("id", "ID")).format(state.runwayDays)} hari", fontSize = 25.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary)
                }
                Column(horizontalAlignment = Alignment.End) {
                    Text("Burn Harian", fontSize = 12.sp, color = FraxColors.InkSecondary)
                    Text(formatCompactIDR(state.dailyBurnRate, state.hideBalances), fontSize = 18.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                }
            }

            Box(modifier = Modifier.fillMaxWidth().height(6.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f))) {
                Box(modifier = Modifier.fillMaxWidth((state.runwayDays / 365f).coerceIn(0.12f, 1f)).fillMaxHeight().clip(CircleShape).background(if (state.runwayDays >= 90) FraxColors.Emerald else FraxColors.Amber))
            }
        }

        // 4. Unified 3-Column Cashflow Strip (1 single clean container with hairline vertical dividers — ui-unslop!)
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 18.dp)
                .fraxGlassCard(cornerRadius = 20.dp)
                .padding(vertical = 16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            CashflowMetricColumn(Icons.Default.SouthWest, FraxColors.Emerald, "Pemasukan", formatCompactIDR(state.totalIncome, state.hideBalances), Modifier.weight(1f))
            Box(modifier = Modifier.width(0.75.dp).height(40.dp).background(FraxColors.Hairline))
            CashflowMetricColumn(Icons.Default.NorthEast, FraxColors.Coral, "Pengeluaran", "-${formatCompactIDR(state.totalExpense, state.hideBalances)}", Modifier.weight(1f))
            Box(modifier = Modifier.width(0.75.dp).height(40.dp).background(FraxColors.Hairline))
            CashflowMetricColumn(Icons.Default.PieChart, FraxColors.GoldLight, "Tabungan", "${state.savingsRatePercent}%", Modifier.weight(1f))
        }

        // 5. Real Data-Driven Cashflow Chart (Computed directly from state.transactions!)
        val buckets = remember(state.transactions, chartDays) { state.cashflowBuckets(chartDays) }
        val maxVal = remember(buckets) { (buckets.flatMap { listOf(it.income, it.expense) }.maxOrNull() ?: 1.0).coerceAtLeast(1.0) }
        val netFlow = remember(buckets) { buckets.sumOf { it.income - it.expense } }
        val inspected = buckets.find { it.id == selectedBucketId }

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 18.dp)
                .fraxGlassCard(cornerRadius = 20.dp)
                .padding(18.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Column {
                    Text("Arus Kas", fontSize = 15.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary)
                    if (inspected != null) {
                        Text("${inspected.label}: +${formatCompactIDR(inspected.income)} / -${formatCompactIDR(inspected.expense)}", fontSize = 11.sp, fontWeight = FontWeight.Medium, color = FraxColors.GoldLight)
                    } else {
                        Text("Netto ${if (netFlow >= 0) "+" else ""}${formatCompactIDR(netFlow, state.hideBalances)}", fontSize = 12.sp, fontWeight = FontWeight.Medium, color = if (netFlow >= 0) FraxColors.Emerald else FraxColors.Coral)
                    }
                }
                Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                    listOf(7 to "7H", 14 to "14H").forEach { (d, lbl) ->
                        val active = chartDays == d
                        Text(
                            lbl,
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = if (active) FraxColors.Obsidian else FraxColors.InkSecondary,
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(if (active) FraxColors.GoldLight else FraxColors.SurfaceElevated)
                                .clickable { chartDays = d; selectedBucketId = null }
                                .padding(horizontal = 10.dp, vertical = 5.dp)
                        )
                    }
                }
            }

            Row(
                modifier = Modifier.fillMaxWidth().height(86.dp),
                horizontalArrangement = Arrangement.SpaceEvenly,
                verticalAlignment = Alignment.Bottom
            ) {
                buckets.forEachIndexed { idx, b ->
                    val incH = if (b.income > 0) (66.dp * (b.income / maxVal).toFloat()).coerceAtLeast(8.dp) else 3.dp
                    val expH = if (b.expense > 0) (66.dp * (b.expense / maxVal).toFloat()).coerceAtLeast(8.dp) else 3.dp
                    val isSel = selectedBucketId == b.id
                    Column(
                        modifier = Modifier.weight(1f).clickable { selectedBucketId = if (isSel) null else b.id },
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        Row(verticalAlignment = Alignment.Bottom, horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                            Box(modifier = Modifier.width(if (chartDays <= 7) 9.dp else 5.dp).height(incH).clip(RoundedCornerShape(3.dp)).background(if (b.income > 0) FraxColors.Emerald else Color.White.copy(alpha = 0.08f)))
                            Box(modifier = Modifier.width(if (chartDays <= 7) 9.dp else 5.dp).height(expH).clip(RoundedCornerShape(3.dp)).background(if (b.expense > 0) FraxColors.Coral else Color.White.copy(alpha = 0.08f)))
                        }
                        if (chartDays <= 7 || idx % 2 == 0) {
                            Text(b.label, fontSize = 9.sp, color = if (isSel) FraxColors.GoldLight else FraxColors.InkSecondary, maxLines = 1)
                        }
                    }
                }
            }

            Row(modifier = Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                    Box(modifier = Modifier.size(7.dp).clip(CircleShape).background(FraxColors.Emerald))
                    Text("Pemasukan", fontSize = 11.sp, color = FraxColors.InkSecondary)
                }
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                    Box(modifier = Modifier.size(7.dp).clip(CircleShape).background(FraxColors.Coral))
                    Text("Pengeluaran", fontSize = 11.sp, color = FraxColors.InkSecondary)
                }
                Spacer(Modifier.weight(1f))
                Text("Ketuk bar untuk detail", fontSize = 10.sp, color = FraxColors.Muted)
            }
        }
    }
}

@Composable
private fun CashflowMetricColumn(icon: ImageVector, tint: Color, label: String, value: String, modifier: Modifier) {
    Column(modifier = modifier.padding(horizontal = 13.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
            Icon(icon, contentDescription = null, tint = tint, modifier = Modifier.size(12.dp))
            Text(label, fontSize = 10.sp, color = FraxColors.InkSecondary, maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        Text(value, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}
