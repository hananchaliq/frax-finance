package com.frax.finance

import android.graphics.Color as AndroidColor
import android.os.Bundle
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.viewmodel.compose.viewModel
import com.frax.finance.theme.FraxColors
import com.frax.finance.ui.*
import com.frax.finance.viewmodel.FraxViewModel

class MainActivity : FragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.light(AndroidColor.TRANSPARENT, AndroidColor.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.light(AndroidColor.TRANSPARENT, AndroidColor.TRANSPARENT)
        )
        setContent {
            val vm: FraxViewModel = viewModel()
            val ciShowcase = intent?.getBooleanExtra("ci_showcase", false) ?: false
            val ciTab = intent?.getIntExtra("ci_tab", 0) ?: 0
            val ciAddCard = intent?.getBooleanExtra("ci_add_card", false) ?: false
            LaunchedEffect(ciShowcase) {
                if (ciShowcase) vm.enableCiShowcase()
            }
            val state by vm.state.collectAsState()
            var selectedTab by remember { mutableIntStateOf(ciTab) }
            var showSpeedDial by remember { mutableStateOf(false) }
            var quickEntryMode by remember { mutableStateOf<Int?>(null) }
            var showConnections by remember { mutableStateOf(false) }

            MaterialTheme(typography = com.frax.finance.theme.FraxTypography) {
                Surface(modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.systemBars), color = FraxColors.Pearl) {
                    if (state.user == null) {
                        AuthScreen(vm = vm)
                    } else if (state.faceIdEnabled && !state.isBiometricUnlocked) {
                        Column(modifier = Modifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.Center) {
                            Icon(Icons.Default.Fingerprint, contentDescription = null, tint = FraxColors.Gold, modifier = Modifier.size(64.dp))
                            Spacer(Modifier.height(14.dp))
                            Text("Brankas Frax Terkunci", fontSize = 20.sp, fontWeight = FontWeight.Bold, color = FraxColors.Obsidian)
                            Spacer(Modifier.height(14.dp))
                            Button(onClick = { vm.unlockBiometric() }, shape = CircleShape, colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)) {
                                Text("Buka Brankas", fontWeight = FontWeight.Bold)
                            }
                        }
                    } else {
                        Box(modifier = Modifier.fillMaxSize()) {
                            when (selectedTab) {
                                0 -> HomeScreen(
                                    state = state,
                                    vm = vm,
                                    onNavigateWallet = { selectedTab = 1 },
                                    onNavigateAnalytics = { selectedTab = 3 },
                                    onOpenQuickEntry = { quickEntryMode = 0 },
                                    onOpenConnections = { showConnections = true }
                                )
                                1 -> WalletScreen(state = state, vm = vm, onNavigateCalendar = { selectedTab = 2 }, initialOpenAddCard = ciAddCard)
                                2 -> CalendarScreen(state = state, vm = vm)
                                else -> AnalyticsScreen(state = state, vm = vm)
                            }

                            // Speed-Dial Menu above bottom-right
                            Column(
                                modifier = Modifier.align(Alignment.BottomEnd).padding(end = 16.dp, bottom = 84.dp),
                                horizontalAlignment = Alignment.End,
                                verticalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                AnimatedVisibility(visible = showSpeedDial, enter = fadeIn() + slideInVertically { it / 2 }, exit = fadeOut() + slideOutVertically { it / 2 }) {
                                    Column(horizontalAlignment = Alignment.End, verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                        SpeedDialPill("Asisten Suara", Icons.Default.Mic) { showSpeedDial = false; quickEntryMode = 1 }
                                        SpeedDialPill("Foto Nota", Icons.Default.CameraAlt) { showSpeedDial = false; quickEntryMode = 2 }
                                        SpeedDialPill("Input Manual", Icons.Default.Edit) { showSpeedDial = false; quickEntryMode = 0 }
                                    }
                                }
                            }

                            // Bottom Bar: iOS-identical Floating Liquid Glass NavBar + Squircle '+' FAB
                            Row(
                                modifier = Modifier.align(Alignment.BottomCenter).fillMaxWidth().padding(horizontal = 16.dp, vertical = 12.dp),
                                horizontalArrangement = Arrangement.spacedBy(10.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                FraxLiquidNavBar(
                                    selectedTab = selectedTab,
                                    items = listOf(
                                        "Beranda" to Icons.Default.Home,
                                        "Kartu" to Icons.Default.AccountBalanceWallet,
                                        "Tagihan" to Icons.Default.ReceiptLong,
                                        "Analitik" to Icons.Default.BarChart
                                    ),
                                    onSelect = { selectedTab = it },
                                    modifier = Modifier.weight(1f)
                                )

                                Box(
                                    modifier = Modifier
                                        .size(58.dp)
                                        .shadow(14.dp, RoundedCornerShape(20.dp))
                                        .clip(RoundedCornerShape(20.dp))
                                        .background(
                                            if (showSpeedDial) androidx.compose.ui.graphics.Brush.verticalGradient(listOf(FraxColors.Obsidian, FraxColors.Obsidian))
                                            else androidx.compose.ui.graphics.Brush.linearGradient(listOf(FraxColors.GoldLight, FraxColors.Gold))
                                        )
                                        .border(1.dp, if (showSpeedDial) FraxColors.Gold.copy(alpha = 0.55f) else Color.White.copy(alpha = 0.45f), RoundedCornerShape(20.dp))
                                        .clickable { showSpeedDial = !showSpeedDial },
                                    contentAlignment = Alignment.Center
                                ) {
                                    Icon(
                                        imageVector = if (showSpeedDial) Icons.Default.Close else Icons.Default.Add,
                                        contentDescription = "Catat",
                                        tint = if (showSpeedDial) Color.White else FraxColors.Obsidian
                                    )
                                }
                            }
                        }

                        quickEntryMode?.let { mode ->
                            QuickEntryDialog(initialMode = mode, state = state, vm = vm, onDismiss = { quickEntryMode = null })
                        }

                        if (showConnections) {
                            ConnectionsDialog(state = state, vm = vm, onDismiss = { showConnections = false })
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun SpeedDialPill(title: String, icon: androidx.compose.ui.graphics.vector.ImageVector, onClick: () -> Unit) {
    Row(
        modifier = Modifier
            .shadow(8.dp, CircleShape)
            .clip(CircleShape)
            .background(FraxColors.Obsidian)
            .border(1.dp, FraxColors.Gold.copy(alpha = 0.45f), CircleShape)
            .clickable { onClick() }
            .padding(start = 8.dp, end = 16.dp, top = 8.dp, bottom = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Box(modifier = Modifier.size(30.dp).clip(CircleShape).background(FraxColors.GoldLight), contentAlignment = Alignment.Center) {
            Icon(icon, contentDescription = null, tint = FraxColors.Obsidian, modifier = Modifier.size(16.dp))
        }
        Text(title, color = Color.White, fontWeight = FontWeight.SemiBold, fontSize = 13.sp)
    }
}
