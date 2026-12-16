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
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Fingerprint
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.viewmodel.compose.viewModel
import com.frax.finance.theme.FraxColors
import com.frax.finance.theme.FraxDarkColorScheme
import com.frax.finance.theme.FraxTypography
import com.frax.finance.ui.*
import com.frax.finance.viewmodel.FraxViewModel
import dev.chrisbanes.haze.HazeState
import dev.chrisbanes.haze.hazeSource

class MainActivity : FragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(AndroidColor.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.dark(AndroidColor.TRANSPARENT)
        )
        setContent {
            val vm: FraxViewModel = viewModel()
            val ciShowcase = intent?.getBooleanExtra("ci_showcase", false) ?: false
            val ciTab = intent?.getIntExtra("ci_tab", 0) ?: 0
            val ciSubTab = intent?.getIntExtra("ci_sub_tab", 0) ?: 0
            val ciAddCard = intent?.getBooleanExtra("ci_add_card", false) ?: false
            val ciModal = intent?.getStringExtra("ci_modal")

            // Synchronously seed CI showcase BEFORE first frame so zero dialogs/tabs race with AuthScreen!
            remember(ciShowcase) {
                if (ciShowcase) vm.enableCiShowcase()
                true
            }

            val state by vm.state.collectAsState()
            var selectedTab by remember { mutableIntStateOf(ciTab) }
            var showLainnya by remember { mutableStateOf(ciModal == "lainnya") }
            var activeModal by remember { mutableStateOf(ciModal?.takeIf { it != "lainnya" }) }

            MaterialTheme(colorScheme = FraxDarkColorScheme, typography = FraxTypography) {
                Surface(
                    modifier = Modifier.fillMaxSize().background(FraxColors.Canvas).windowInsetsPadding(WindowInsets.systemBars),
                    color = FraxColors.Canvas
                ) {
                    if (state.user == null) {
                        AuthScreen(vm = vm)
                    } else if (state.faceIdEnabled && !state.isBiometricUnlocked) {
                        Column(
                            modifier = Modifier.fillMaxSize().background(FraxColors.Canvas),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.Center
                        ) {
                            Icon(Icons.Default.Fingerprint, contentDescription = null, tint = FraxColors.GoldLight, modifier = Modifier.size(64.dp))
                            Spacer(Modifier.height(14.dp))
                            Text("Brankas Frax Terkunci", fontSize = 20.sp, fontWeight = FontWeight.Bold, color = FraxColors.InkPrimary)
                            Spacer(Modifier.height(14.dp))
                            Button(
                                onClick = { vm.unlockBiometric() },
                                shape = CircleShape,
                                colors = ButtonDefaults.buttonColors(containerColor = FraxColors.GoldLight, contentColor = FraxColors.Obsidian)
                            ) {
                                Text("Buka Brankas", fontWeight = FontWeight.Bold)
                            }
                        }
                    } else {
                        val hazeState = remember { HazeState() }
                        Box(modifier = Modifier.fillMaxSize().background(FraxColors.Canvas)) {
                            Box(modifier = Modifier.fillMaxSize().hazeSource(state = hazeState)) {
                                when (selectedTab) {
                                    0 -> HomeScreen(
                                        state = state,
                                        vm = vm,
                                        onOpenSearch = { selectedTab = 2 },
                                        onOpenNotifications = { activeModal = "kalender" },
                                        onOpenSettings = { activeModal = "settings" },
                                        onOpenLaporan = { activeModal = "laporan" },
                                        onOpenAssets = { activeModal = "assets" }
                                    )
                                    1 -> WalletScreen(
                                        state = state,
                                        vm = vm,
                                        initialSubTab = ciSubTab,
                                        initialOpenAddCard = ciAddCard,
                                        onNavigateCalendar = { activeModal = "kalender" }
                                    )
                                    else -> TransactionsScreen(
                                        state = state,
                                        vm = vm,
                                        onOpenAddTx = { activeModal = "quick_entry" }
                                    )
                                }
                            }

                            // Dim backdrop + 3x4 "Lainnya" Drawer (Real GPU Haze Frosted Blur!)
                            AnimatedVisibility(visible = showLainnya, enter = fadeIn(), exit = fadeOut()) {
                                Box(modifier = Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.55f)).clickable { showLainnya = false })
                            }
                            AnimatedVisibility(
                                visible = showLainnya,
                                enter = slideInVertically { it } + fadeIn(),
                                exit = slideOutVertically { it } + fadeOut(),
                                modifier = Modifier.align(Alignment.BottomCenter)
                            ) {
                                LainnyaBottomDrawer(
                                    hazeState = hazeState,
                                    onOpenModal = { modal ->
                                        showLainnya = false
                                        activeModal = modal
                                    }
                                )
                            }

                            // Floating Liquid Glass Bottom Dock with Real GPU Haze Backdrop Blur + Center '+' Circle
                            if (!showLainnya) {
                                FraxSavvrBottomDock(
                                    selectedTab = selectedTab,
                                    lainnyaOpen = showLainnya,
                                    onSelectTab = { selectedTab = it },
                                    onOpenLainnya = { showLainnya = true },
                                    onOpenAddTx = { activeModal = "quick_entry" },
                                    hazeState = hazeState,
                                    modifier = Modifier.align(Alignment.BottomCenter).padding(horizontal = 16.dp, vertical = 10.dp)
                                )
                            }
                        }

                        when (activeModal) {
                            "quick_entry" -> QuickEntryDialog(0, state, vm, ciPrefill = ciShowcase) { activeModal = null }
                            "assets" -> PortfolioAssetsModal(state, vm) { activeModal = null }
                            "goals" -> GoalsModal(state, vm) { activeModal = null }
                            "budget" -> BudgetModal(state, vm) { activeModal = null }
                            "debts" -> DebtsModal(state, vm) { activeModal = null }
                            "installments" -> InstallmentsModal(state, vm) { activeModal = null }
                            "subs" -> SubscriptionsManagerModal(state, vm, onOpenCalendar = { activeModal = "kalender" }) { activeModal = null }
                            "laporan" -> LaporanModalScreen(state) { activeModal = null }
                            "kalender" -> CalendarModalScreen(state, vm) { activeModal = null }
                            "ai" -> FraxAIChatModalScreen(state, vm) { activeModal = null }
                            "settings" -> SettingsModalScreen(state, vm, onOpenConnections = { activeModal = "connections" }) { activeModal = null }
                            "connections" -> ConnectionsDialog(state, vm) { activeModal = null }
                        }
                    }
                }
            }
        }
    }
}
