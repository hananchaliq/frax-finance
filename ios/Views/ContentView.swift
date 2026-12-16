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
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var store: FraxStore
    @State private var selectedTab: Int = 0 // 0=Beranda, 1=Dompet, 2=Transaksi
    @State private var showLainnyaSheet: Bool = false
    @State private var activeModal: FraxModalRoute?
    @State private var walletInitialSubTab: Int = 0
    @Namespace private var dockNS

    var body: some View {
        Group {
            if store.currentUser == nil {
                AuthView()
            } else if store.faceIDEnabled && !store.isBiometricUnlocked {
                ZStack {
                    FraxTheme.canvas.ignoresSafeArea()
                    VStack(spacing: 20) {
                        Image(systemName: "faceid")
                            .font(.system(size: 52, weight: .light))
                            .foregroundStyle(FraxTheme.goldLight)
                        Text("Brankas Frax Terkunci")
                            .font(FraxFont.bold(22))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Button {
                            Task { store.isBiometricUnlocked = await BiometricAuth.authenticate() }
                        } label: {
                            Text("Buka dengan Face ID")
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
                        Color.black.opacity(0.62)
                            .ignoresSafeArea()
                            .transition(.opacity)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                                    showLainnyaSheet = false
                                }
                            }

                        LainnyaBottomDrawer(
                            onSelectRoute: { route in
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                    showLainnyaSheet = false
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                                    activeModal = route
                                }
                            }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(20)
                    }

                    // True Native iOS 26 Liquid Glass Floating Dock (only chrome uses glassEffect!)
                    if !showLainnyaSheet {
                        savvrLiquidBottomDock
                            .padding(.horizontal, 16)
                            .padding(.bottom, 8)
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
                        }
                    }
                    .preferredColorScheme(.dark)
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
                    else if args.contains("-UITestQuickEntry") { activeModal = .quickEntry(.manual) }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var savvrLiquidBottomDock: some View {
        FraxGlassContainer(spacing: 12) {
            HStack(spacing: 0) {
                dockTabButton(index: 0, title: "Beranda", icon: "house.fill")
                dockTabButton(index: 1, title: "Dompet", icon: "creditcard.fill")

                Spacer().frame(width: 72)

                dockTabButton(index: 2, title: "Transaksi", icon: "arrow.left.arrow.right")
                lainnyaButton
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 9)
            .fraxNativeGlassCapsule(tint: Color(hex: "14161C").opacity(0.72), interactive: true)
            .shadow(color: .black.opacity(0.42), radius: 16, x: 0, y: 8)
        }
        .padding(.top, 14)
        .overlay(alignment: .top) {
            // Crisp tactile 24K Gold Liquid Glass Center '+' FAB (ZERO AI-slop blur halo!)
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                activeModal = .quickEntry(.manual)
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 23, weight: .bold))
                    .foregroundStyle(FraxTheme.obsidian)
                    .frame(width: 56, height: 56)
                    .fraxNativeGlassCircle(tint: FraxTheme.goldLight.opacity(0.95), interactive: true)
                    .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(FraxTactileButtonStyle())
            .accessibilityLabel("Tambah Transaksi")
            .zIndex(99)
        }
    }

    private func dockTabButton(index: Int, title: String, icon: String) -> some View {
        let isActive = selectedTab == index
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: isActive ? .semibold : .regular))
                    .fraxPowJump(trigger: isActive, height: 4)
                Text(title)
                    .font(isActive ? FraxFont.bold(10) : FraxFont.medium(10))
                    .lineLimit(1)
            }
            .foregroundStyle(isActive ? FraxTheme.goldLight : Color.white.opacity(0.56))
            .frame(maxWidth: .infinity)
            .frame(minHeight: 44)
            .background {
                if isActive {
                    Capsule()
                        .fill(FraxTheme.goldLight.opacity(0.12))
                        .matchedGeometryEffect(id: "DOCK_PILL", in: dockNS)
                }
            }
        }
        .buttonStyle(FraxTactileButtonStyle())
    }

    private var lainnyaButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                showLainnyaSheet = true
            }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 18, weight: .medium))
                Text("Lainnya")
                    .font(FraxFont.medium(10))
                    .lineLimit(1)
            }
            .foregroundStyle(showLainnyaSheet ? FraxTheme.goldLight : Color.white.opacity(0.56))
            .frame(maxWidth: .infinity)
            .frame(minHeight: 44)
        }
        .buttonStyle(FraxTactileButtonStyle())
    }
}
