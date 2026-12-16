import SwiftUI

enum FraxModalRoute: Identifiable {
    case quickEntry(QuickEntryMode)
    case assets
    case goals
    case budget
    case debts
    case installments
    case laporan
    case kalender
    case subscriptions
    case aiChat
    case settings
    case connections
    case guide

    var id: String {
        switch self {
        case .quickEntry(let m): return "qe_\(m.rawValue)"
        case .assets: return "assets"
        case .goals: return "goals"
        case .budget: return "budget"
        case .debts: return "debts"
        case .installments: return "installments"
        case .laporan: return "laporan"
        case .kalender: return "kalender"
        case .subscriptions: return "subs"
        case .aiChat: return "ai"
        case .settings: return "settings"
        case .connections: return "conn"
        case .guide: return "guide"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var store: FraxStore
    @State private var selectedTab: Int = 0 // 0=Beranda, 1=Dompet, 2=Transaksi
    @State private var showLainnyaSheet: Bool = false
    @State private var isCardPopupOpen: Bool = false
    @State private var activeModal: FraxModalRoute?
    @State private var walletInitialSubTab: Int = 0
    @State private var showLaunchSplash: Bool = !(ProcessInfo.processInfo.arguments.contains("-UITestShowcase") || ProcessInfo.processInfo.arguments.contains("-UITestAuth")) || ProcessInfo.processInfo.arguments.contains("-UITestSplash")
    @State private var ciForceOnboarding: Bool = ProcessInfo.processInfo.arguments.contains("-UITestOnboarding")
    @State private var ciForceSkeleton: Bool = ProcessInfo.processInfo.arguments.contains("-UITestSkeleton")

    var body: some View {
        ZStack {
            Group {
                if store.currentUser == nil {
                    AuthView()
                } else if ciForceOnboarding || store.needsOnboarding {
                    FraxOnboardingQuizView {
                        ciForceOnboarding = false
                    }
                } else if ciForceSkeleton || store.isSyncingVault {
                    FraxDashboardSkeletonView()
                } else if store.faceIDEnabled && !store.isBiometricUnlocked {
                    ZStack {
                        FraxTheme.darkCard.ignoresSafeArea()
                        VStack(spacing: 20) {
                            Image("frax_brand_icon")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 72, height: 72)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            Text("Brankas Frax Terkunci")
                                .font(FraxFont.bold(22))
                                .foregroundStyle(FraxTheme.darkInkPrimary)
                            Button {
                                Task { store.isBiometricUnlocked = await BiometricAuth.authenticate() }
                            } label: {
                                Label("Buka dengan Face ID", systemImage: "faceid")
                                    .font(FraxFont.bold(15))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(.horizontal, 28)
                                    .padding(.vertical, 14)
                                    .background(FraxTheme.goldLight, in: Capsule())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                    }
                    .task { store.isBiometricUnlocked = await BiometricAuth.authenticate() }
                } else {
                    ZStack(alignment: .bottom) {
                        FraxTheme.canvas.ignoresSafeArea()

                        Group {
                            switch selectedTab {
                            case 0:
                                HomeView(
                                    onOpenSearch: { selectedTab = 2 },
                                    onOpenNotifications: { activeModal = .kalender },
                                    onOpenSettings: { activeModal = .settings },
                                    onOpenLaporan: { activeModal = .laporan },
                                    onOpenAssets: { activeModal = .assets }
                                )
                            case 1:
                                WalletView(
                                    initialSubTab: walletInitialSubTab,
                                    isCardPopupOpen: $isCardPopupOpen,
                                    onOpenCalendar: { activeModal = .kalender }
                                )
                            default:
                                TransactionsView(
                                    onOpenAddTx: { activeModal = .quickEntry(.manual) }
                                )
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                        if showLainnyaSheet {
                            Color.black.opacity(0.45)
                                .ignoresSafeArea()
                                .transition(.opacity)
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.30, dampingFraction: 0.86)) {
                                        showLainnyaSheet = false
                                    }
                                }

                            LainnyaBottomDrawer(
                                onSelectRoute: { route in
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                        showLainnyaSheet = false
                                    }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                                        activeModal = route
                                    }
                                }
                            )
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                            .zIndex(20)
                        }

                        // WhatsApp-iOS-Style Ultra-Responsive 120Hz Finger-Tracking Liquid Glass Dock + Detached Gold '+'
                        if !showLainnyaSheet && !isCardPopupOpen {
                            FraxFingerTrackingLiquidDock(
                                selectedTab: $selectedTab,
                                lainnyaOpen: showLainnyaSheet,
                                onOpenLainnya: {
                                    withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                                        showLainnyaSheet = true
                                    }
                                },
                                onOpenAddTx: { activeModal = .quickEntry(.manual) }
                            )
                            .padding(.horizontal, 16)
                            .padding(.bottom, 10)
                            .zIndex(10)
                        }
                    }
                    .sheet(item: $activeModal) { route in
                        Group {
                            switch route {
                            case .quickEntry(let mode): QuickEntrySheet(mode: mode)
                            case .assets: PortfolioAssetsSheet()
                            case .goals: GoalsSheet()
                            case .budget: BudgetSheet()
                            case .debts: DebtsSheet()
                            case .installments: InstallmentsSheet()
                            case .laporan: LaporanSheet()
                            case .kalender: CalendarView(isModal: true)
                            case .subscriptions: SubscriptionsManagerSheet()
                            case .aiChat: FraxAIChatSheet()
                            case .settings: SettingsSheet(onOpenConnections: { activeModal = .connections })
                            case .connections: ConnectionsView()
                            case .guide: FraxGuideSheet()
                            }
                        }
                        .preferredColorScheme(.light)
                    }
                    .onAppear {
                        let args = ProcessInfo.processInfo.arguments
                        if args.contains("-UITestCreditSubTab") {
                            walletInitialSubTab = 1; selectedTab = 1
                        } else if args.contains("-UITestCategorySubTab") {
                            walletInitialSubTab = 2; selectedTab = 1
                        } else if args.contains("-UITestWalletTab") {
                            selectedTab = 1
                        } else if args.contains("-UITestTransactionsTab") {
                            selectedTab = 2
                        }
                        if args.contains("-UITestLainnya") { activeModal = nil; showLainnyaSheet = true }
                        else if args.contains("-UITestAssetsSheet") { activeModal = .assets }
                        else if args.contains("-UITestBudgetSheet") { activeModal = .budget }
                        else if args.contains("-UITestGoalsSheet") { activeModal = .goals }
                        else if args.contains("-UITestLaporanSheet") { activeModal = .laporan }
                        else if args.contains("-UITestCalendarTab") || args.contains("-UITestCalendarSheet") { activeModal = .kalender }
                        else if args.contains("-UITestAIChat") { activeModal = .aiChat }
                        else if args.contains("-UITestSettings") { activeModal = .settings }
                        else if args.contains("-UITestGuide") { activeModal = .guide }
                        else if args.contains("-UITestQuickEntry") { activeModal = .quickEntry(.manual) }
                    }
                }
            }

            if showLaunchSplash {
                FraxLaunchSplashView {
                    withAnimation(.easeOut(duration: 0.22)) {
                        showLaunchSplash = false
                    }
                }
                .zIndex(100)
            }
        }
        .preferredColorScheme(showLaunchSplash ? .dark : .light)
    }
}
