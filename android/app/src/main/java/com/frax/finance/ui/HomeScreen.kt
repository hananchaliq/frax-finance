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
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.frax.finance.model.*
import com.frax.finance.theme.FraxColors
import com.frax.finance.theme.OutfitFont
import com.frax.finance.viewmodel.FraxUiState
import com.frax.finance.viewmodel.FraxViewModel
import java.text.NumberFormat
import java.util.Locale

@Composable
fun HomeScreen(
    state: FraxUiState,
    vm: FraxViewModel,
    onOpenSearch: () -> Unit,
    onOpenNotifications: () -> Unit,
    onOpenConnections: () -> Unit,
    onOpenSettings: () -> Unit,
    onOpenLaporan: () -> Unit
) {
    var heroPage by remember { mutableIntStateOf(0) }
    val tier = state.wealthTierInfo

    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(FraxColors.Canvas)
    ) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(top = 10.dp, bottom = 124.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // 1. Exact Savvr Top Header: "Halo, 👋 / Selamat datang" + 5 Liquid Glass Circular Action Buttons
            Row(
                modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column {
                    Text("Halo, 👋", fontSize = 13.sp, fontWeight = FontWeight.Medium, color = FraxColors.InkSecondary)
                    Text(
                        "Selamat\ndatang",
                        fontSize = 21.sp,
                        lineHeight = 23.sp,
                        fontWeight = FontWeight.Bold,
                        color = FraxColors.InkPrimary
                    )
                }

                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    FraxGlassCircleButton(Icons.Default.Search, 36.dp, onClick = onOpenSearch)
                    FraxGlassCircleButton(if (state.hideBalances) Icons.Default.VisibilityOff else Icons.Default.Visibility, 36.dp) {
                        vm.toggleHideBalances()
                    }
                    FraxGlassCircleButton(Icons.Default.Notifications, 36.dp, onClick = onOpenNotifications)
                    FraxGlassCircleButton(Icons.Default.Tune, 36.dp, onClick = onOpenConnections)
                    FraxGlassCircleButton(Icons.Default.ExitToApp, 36.dp, onClick = onOpenSettings)
                }
            }

            // 2. Exact Savvr Hero Liquid Glass "Total Aset" Card + Wealth Tier Bar + 4-Dot Pager
            Column(
                modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .fraxGlassCard(cornerRadius = 24.dp, glowColor = FraxColors.GoldLight)
                        .clickable { heroPage = (heroPage + 1) % 4 }
                        .padding(18.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            Icon(Icons.Default.EmojiEvents, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(16.dp))
                            Text(
                                when (heroPage) {
                                    1 -> "Safe-to-Spend Harian"
                                    2 -> "Tagihan Bulanan"
                                    3 -> "Limit Kartu Kredit"
                                    else -> "Total Aset"
                                },
                                fontSize = 13.sp,
                                fontWeight = FontWeight.Medium,
                                color = FraxColors.InkSecondary
                            )
                        }

                        Row(
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(FraxColors.Gold.copy(alpha = 0.16f))
                                .border(0.9.dp, FraxColors.GoldLight.copy(alpha = 0.42f), CircleShape)
                                .padding(horizontal = 10.dp, vertical = 4.dp),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(4.dp)
                        ) {
                            Text("🚀", fontSize = 10.sp)
                            Text(tier.badge, fontSize = 11.sp, fontWeight = FontWeight.Bold, color = FraxColors.GoldGlow)
                        }
                    }

                    val heroAmount = when (heroPage) {
                        1 -> formatIDR(state.dailySafeToSpend, state.hideBalances)
                        2 -> formatIDR(state.monthlySubTotal, state.hideBalances)
                        3 -> formatIDR((state.totalCreditLimit - state.totalCreditUsed).coerceAtLeast(0.0), state.hideBalances)
                        else -> formatIDR(state.totalBalance, state.hideBalances)
                    }

                    Text(
                        text = heroAmount,
                        style = TextStyle(
                            fontFamily = OutfitFont,
                            fontWeight = FontWeight.ExtraBold,
                            fontSize = 33.sp,
                            fontFeatureSettings = "tnum",
                            brush = Brush.horizontalGradient(listOf(FraxColors.GoldGlow, FraxColors.GoldLight, FraxColors.RoseShimmer))
                        ),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )

                    // Wealth Tier Gradient Progress Bar
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(10.dp)
                            .clip(CircleShape)
                            .background(Color.White.copy(alpha = 0.08f))
                    ) {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth(tier.progress)
                                .fillMaxHeight()
                                .clip(CircleShape)
                                .background(Brush.horizontalGradient(listOf(FraxColors.RoseShimmer, FraxColors.GoldLight, FraxColors.GoldGlow)))
                        )
                    }

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(tier.startLabel, fontSize = 11.sp, color = FraxColors.InkSecondary)
                        Text(tier.remainingLabel, fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = FraxColors.InkPrimary.copy(alpha = 0.9f))
                        Text("💰 ${tier.nextTier}", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = FraxColors.GoldLight)
                    }
                }

                // Exact Savvr 4-dot Carousel Indicator
                Row(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
                    repeat(4) { idx ->
                        Box(
                            modifier = Modifier
                                .width(if (heroPage == idx) 22.dp else 6.dp)
                                .height(5.dp)
                                .clip(CircleShape)
                                .background(if (heroPage == idx) FraxColors.GoldLight else Color.White.copy(alpha = 0.2f))
                                .clickable { heroPage = idx }
                        )
                    }
                }
            }

            // 3. Exact Savvr "Financial Forecasting" Card (Sisa Runway + Burn Harian + Green Bar)
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 18.dp)
                    .fraxGlassCard(cornerRadius = 22.dp)
                    .clickable { onOpenLaporan() }
                    .padding(18.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        Icon(Icons.Default.ShowChart, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(18.dp))
                        Text("Financial Forecasting", fontSize = 16.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    }
                    Row(
                        modifier = Modifier
                            .clip(CircleShape)
                            .background(FraxColors.Emerald.copy(alpha = 0.15f))
                            .border(0.8.dp, FraxColors.Emerald.copy(alpha = 0.35f), CircleShape)
                            .padding(horizontal = 10.dp, vertical = 4.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Icon(Icons.Default.VerifiedUser, contentDescription = null, tint = FraxColors.Emerald, modifier = Modifier.size(12.dp))
                        Text("Aman", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = FraxColors.Emerald)
                    }
                }

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.Bottom
                ) {
                    Column {
                        Text("Sisa Runway", fontSize = 12.sp, color = FraxColors.InkSecondary)
                        Text(
                            "${NumberFormat.getIntegerInstance(Locale("id", "ID")).format(state.runwayDays)} hari",
                            fontSize = 25.sp,
                            fontWeight = FontWeight.ExtraBold,
                            color = FraxColors.InkPrimary
                        )
                    }
                    Column(horizontalAlignment = Alignment.End) {
                        Text("Burn Harian", fontSize = 12.sp, color = FraxColors.InkSecondary)
                        Text(
                            formatCompactIDR(state.dailyBurnRate, state.hideBalances),
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            color = FraxColors.InkPrimary
                        )
                    }
                }

                Box(modifier = Modifier.fillMaxWidth().height(8.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.08f))) {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth((state.runwayDays / 365f).coerceIn(0.18f, 1f))
                            .fillMaxHeight()
                            .clip(CircleShape)
                            .background(Brush.horizontalGradient(listOf(Color(0xFF16A34A), FraxColors.Emerald)))
                    )
                }
            }

            // 4. Exact Savvr 3-Column Liquid Glass Metric Tiles (Pemasukan | Pengeluaran | Tabungan)
            Row(
                modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp),
                horizontalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                HomeMetricTile(Icons.Default.SouthWest, FraxColors.Emerald, "Pemasukan", formatCompactIDR(state.totalIncome, state.hideBalances), Modifier.weight(1f))
                HomeMetricTile(Icons.Default.NorthEast, FraxColors.Coral, "Pengeluaran", "-${formatCompactIDR(state.totalExpense, state.hideBalances)}", Modifier.weight(1f))
                HomeMetricTile(Icons.Default.Eco, FraxColors.GoldLight, "Tabungan", "${state.savingsRatePercent}%", Modifier.weight(1f))
            }

            // 5. Exact Savvr "Pemasukan vs Pengeluaran (30 hari)" Dual-Bar Liquid Glass Card
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 18.dp)
                    .fraxGlassCard(cornerRadius = 22.dp)
                    .clickable { onOpenLaporan() }
                    .padding(18.dp),
                verticalArrangement = Arrangement.spacedBy(14.dp)
            ) {
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                    Text("Pemasukan vs Pengeluaran", fontSize = 15.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                    Text("30 hari", fontSize = 12.sp, color = FraxColors.InkSecondary)
                }

                val bars = listOf(
                    Triple("M1", 0.72f, 0.25f), Triple("M2", 0.48f, 0.35f), Triple("M3", 0.92f, 0.22f),
                    Triple("M4", 0.60f, 0.40f), Triple("M5", 0.85f, 0.28f), Triple("M6", 0.55f, 0.18f), Triple("Now", 0.96f, 0.16f)
                )
                Row(
                    modifier = Modifier.fillMaxWidth().height(84.dp),
                    horizontalArrangement = Arrangement.SpaceEvenly,
                    verticalAlignment = Alignment.Bottom
                ) {
                    bars.forEach { (label, inc, exp) ->
                        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Row(verticalAlignment = Alignment.Bottom, horizontalArrangement = Arrangement.spacedBy(3.dp)) {
                                Box(
                                    modifier = Modifier
                                        .width(9.dp)
                                        .height((60.dp * inc).coerceAtLeast(8.dp))
                                        .clip(RoundedCornerShape(4.dp))
                                        .background(Brush.verticalGradient(listOf(FraxColors.Emerald, FraxColors.Emerald.copy(alpha = 0.6f))))
                                )
                                Box(
                                    modifier = Modifier
                                        .width(9.dp)
                                        .height((60.dp * exp).coerceAtLeast(6.dp))
                                        .clip(RoundedCornerShape(4.dp))
                                        .background(Brush.verticalGradient(listOf(FraxColors.GoldLight, FraxColors.Coral.copy(alpha = 0.85f))))
                                )
                            }
                            Text(label, fontSize = 10.sp, color = FraxColors.InkSecondary)
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun HomeMetricTile(
    icon: ImageVector,
    tint: Color,
    label: String,
    value: String,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .fraxGlassCard(cornerRadius = 18.dp)
            .padding(horizontal = 11.dp, vertical = 14.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(4.dp)) {
            Icon(icon, contentDescription = null, tint = tint, modifier = Modifier.size(13.dp))
            Text(label, fontSize = 10.sp, color = FraxColors.InkSecondary, maxLines = 1, overflow = TextOverflow.Ellipsis)
        }
        Text(value, fontSize = 16.sp, fontWeight = FontWeight.ExtraBold, color = FraxColors.InkPrimary, maxLines = 1, overflow = TextOverflow.Ellipsis)
    }
}
