import SwiftUI

enum FraxModalRoute: Identifiable {
    case quickEntry(QuickEntryMode)
    case laporan
    case kalender
    case aiChat
    case settings
    case connections
    case subscriptions

    var id: String {
        switch self {
        case .quickEntry(let m): return "qe_\(m.rawValue)"
        case .laporan: return "laporan"
        case .kalender: return "kalender"
        case .aiChat: return "ai"
        case .settings: return "settings"
        case .connections: return "conn"
        case .subscriptions: return "subs"
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var store: FraxStore
    @State private var selectedTab: Int = 0 // 0=Beranda, 1=Dompet, 2=Transaksi
    @State private var showLainnyaSheet: Bool = false
    @State private var activeModal: FraxModalRoute?
    @State private var walletInitialSubTab: Int = 0

    var body: some View {
        Group {
            if store.currentUser == nil {
                AuthView()
            } else if store.faceIDEnabled && !store.isBiometricUnlocked {
                ZStack {
                    FraxTheme.canvas.ignoresSafeArea()
                    VStack(spacing: 20) {
                        Image(systemName: "faceid")
                            .font(.system(size: 56))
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
                        .buttonStyle(.plain)
                    }
                }
                .task { store.isBiometricUnlocked = await BiometricAuth.authenticate() }
            } else {
                ZStack(alignment: .bottom) {
                    FraxTheme.canvas.ignoresSafeArea()

                    // Active Main Tab Content
                    Group {
                        switch selectedTab {
                        case 0:
                            HomeView(
                                onOpenSearch: { selectedTab = 2 },
                                onOpenNotifications: { activeModal = .kalender },
                                onOpenConnections: { activeModal = .connections },
                                onOpenSettings: { activeModal = .settings },
                                onOpenLaporan: { activeModal = .laporan }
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

                    // Dim backdrop when Savvr Lainnya 3x4 Bottom Sheet is open
                    if showLainnyaSheet {
                        Color.black.opacity(0.55)
                            .ignoresSafeArea()
                            .transition(.opacity)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                                    showLainnyaSheet = false
                                }
                            }

                        LainnyaBottomDrawer(
                            onSelectRoute: { route in
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                                    showLainnyaSheet = false
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                                    activeModal = route
                                }
                            },
                            onSelectWallet: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                                    showLainnyaSheet = false
                                    selectedTab = 1
                                }
                            }
                        )
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(20)
                    }

                    // Exact Savvr Floating Liquid Glass Dock with CENTER Protruding Glowing '+' Circle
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
                        case .quickEntry(let mode):
                            QuickEntrySheet(mode: mode)
                        case .laporan:
                            LaporanSheet()
                        case .kalender:
                            CalendarView(isModal: true)
                        case .aiChat:
                            FraxAIChatSheet()
                        case .settings:
                            SettingsSheet(onOpenConnections: {
                                activeModal = .connections
                            })
                        case .connections:
                            ConnectionsView()
                        case .subscriptions:
                            CalendarView(isModal: true)
                        }
                    }
                    .preferredColorScheme(.dark)
                }
                .onAppear {
                    let args = ProcessInfo.processInfo.arguments
                    if args.contains("-UITestCreditSubTab") {
                        walletInitialSubTab = 1
                        selectedTab = 1
                    } else if args.contains("-UITestCategorySubTab") {
                        walletInitialSubTab = 2
                        selectedTab = 1
                    } else if args.contains("-UITestWalletTab") {
                        selectedTab = 1
                    } else if args.contains("-UITestTransactionsTab") {
                        selectedTab = 2
                    }
                    if args.contains("-UITestLainnya") {
                        showLainnyaSheet = true
                    } else if args.contains("-UITestLaporanSheet") {
                        activeModal = .laporan
                    } else if args.contains("-UITestCalendarTab") || args.contains("-UITestCalendarSheet") {
                        activeModal = .kalender
                    } else if args.contains("-UITestAIChat") {
                        activeModal = .aiChat
                    } else if args.contains("-UITestSettings") {
                        activeModal = .settings
                    } else if args.contains("-UITestQuickEntry") {
                        activeModal = .quickEntry(.manual)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var savvrLiquidBottomDock: some View {
        FraxGlassContainer(spacing: 12) {
            ZStack(alignment: .top) {
                // Translucent Floating Liquid Glass Bar (4 tabs split around center '+')
                HStack(spacing: 0) {
                    dockTabButton(index: 0, title: "Beranda", icon: "house.fill")
                    dockTabButton(index: 1, title: "Dompet", icon: "creditcard.fill")

                    // Space reserved for protruding center glowing '+' button
                    Spacer().frame(width: 72)

                    dockTabButton(index: 2, title: "Transaksi", icon: "arrow.left.arrow.right")
                    lainnyaButton
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                .fraxNativeGlassCapsule(tint: Color(hex: "16181E").opacity(0.84), interactive: true)
                .shadow(color: .black.opacity(0.45), radius: 18, x: 0, y: 10)
                .padding(.top, 14)

                // CENTER Protruding Glowing 24K Liquid Gold '+' Circle (Exact Savvr silhouette!)
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    activeModal = .quickEntry(.manual)
                } label: {
                    ZStack {
                        // Subtle warm ambient bloom
                        Circle()
                            .fill(FraxTheme.goldLight.opacity(0.32))
                            .frame(width: 68, height: 68)
                            .blur(radius: 10)

                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [FraxTheme.goldGlow, FraxTheme.goldLight, FraxTheme.gold],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 58, height: 58)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.55), lineWidth: 1.1)
                            )
                            .shadow(color: FraxTheme.goldLight.opacity(0.45), radius: 12, x: 0, y: 4)

                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(FraxTheme.obsidian)
                    }
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func dockTabButton(index: Int, title: String, icon: String) -> some View {
        let isActive = selectedTab == index
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                selectedTab = index
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: isActive ? .bold : .medium))
                Text(title)
                    .font(isActive ? FraxFont.bold(10) : FraxFont.medium(10))
                    .lineLimit(1)
            }
            .foregroundStyle(isActive ? FraxTheme.goldLight : Color.white.opacity(0.58))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
    }

    private var lainnyaButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                showLainnyaSheet = true
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 19, weight: .medium))
                Text("Lainnya")
                    .font(FraxFont.medium(10))
                    .lineLimit(1)
            }
            .foregroundStyle(showLainnyaSheet ? FraxTheme.goldLight : Color.white.opacity(0.58))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
    }
}
