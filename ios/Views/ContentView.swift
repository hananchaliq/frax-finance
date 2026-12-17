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

    var isDarkSheet: Bool {
        if case .quickEntry = self { return true }
        return false
    }
}

struct ContentView: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab: Int = 0 // 0=Beranda, 1=Dompet, 2=Transaksi
    @State private var showLainnyaSheet: Bool = false
    @State private var isCardPopupOpen: Bool = false
    @State private var activeModal: FraxModalRoute?
    @State private var walletInitialSubTab: Int = 0
    @State private var showLaunchSplash: Bool = !(ProcessInfo.processInfo.arguments.contains("-UITestShowcase") || ProcessInfo.processInfo.arguments.contains("-UITestAuth")) || ProcessInfo.processInfo.arguments.contains("-UITestSplash")
    @State private var ciForceOnboarding: Bool = ProcessInfo.processInfo.arguments.contains("-UITestOnboarding")
    @State private var ciForceSkeleton: Bool = ProcessInfo.processInfo.arguments.contains("-UITestSkeleton")
    @State private var ciForceLockScreen: Bool = ProcessInfo.processInfo.arguments.contains("-UITestLockScreen")

    private var shouldShowLockGate: Bool {
        if ciForceLockScreen { return true }
        let hasActiveLock = store.faceIDEnabled || (store.pinEnabled && FraxPinVault.hasPin)
        return hasActiveLock && !store.isBiometricUnlocked
    }

    private var isUnlockedActiveSession: Bool {
        store.currentUser != nil && !ciForceOnboarding && !store.needsOnboarding && !shouldShowLockGate && !showLaunchSplash
    }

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
                } else if shouldShowLockGate {
                    FraxSecurityLockView()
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
                                    onOpenAssets: { activeModal = .assets },
                                    onOpenQuickEntry: { activeModal = .quickEntry(.manual) }
                                )
                            case 1:
                                WalletView(
                                    initialSubTab: walletInitialSubTab,
                                    isCardPopupOpen: $isCardPopupOpen,
                                    onOpenCalendar: { activeModal = .kalender },
                                    onOpenLaporan: { activeModal = .laporan },
                                    onOpenSettings: { activeModal = .settings }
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
                        .preferredColorScheme(route.isDarkSheet ? .dark : .light)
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
                        else if args.contains("-UITestConnections") { activeModal = .connections }
                        else if args.contains("-UITestGuide") { activeModal = .guide }
                        else if args.contains("-UITestQuickEntry") { activeModal = .quickEntry(.manual) }
                    }
                }
            }

            if isUnlockedActiveSession, let pending = store.pendingClipboardMutasi, store.lastCapturedToast == nil {
                VStack {
                    HStack(spacing: 10) {
                        Image(systemName: "bolt.badge.checkmark.fill")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(FraxTheme.obsidian)
                            .frame(width: 30, height: 30)
                            .background(FraxTheme.goldLight, in: Circle())

                        VStack(alignment: .leading, spacing: 1) {
                            Text(
                                pending.parsed.counterpartyInstitution != nil
                                    ? "\(pending.parsed.institution) ↔ \(pending.parsed.counterpartyInstitution ?? "")"
                                    : "\(pending.parsed.institution) · \(pending.parsed.type == .income ? "Masuk" : "Keluar")"
                            )
                            .font(FraxFont.bold(11.5))
                            .foregroundStyle(FraxTheme.goldLight)
                            .lineLimit(1)

                            Text("\(formatIDR(pending.parsed.amount)) · \(pending.parsed.merchant)")
                                .font(FraxFont.mono(11.5))
                                .foregroundStyle(FraxTheme.darkInkPrimary)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 4)

                        Button {
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                            let item = pending
                            withAnimation(.snappy(duration: 0.22)) {
                                store.pendingClipboardMutasi = nil
                            }
                            _ = store.ingestParsedMutasi(item.parsed, rawText: item.rawText, source: .autoDetect, immediateSave: true)
                        } label: {
                            Text("Catat")
                                .font(FraxFont.bold(11.5))
                                .foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }
                        .buttonStyle(FraxTactileButtonStyle())

                        Button {
                            withAnimation(.snappy(duration: 0.20)) {
                                store.pendingClipboardMutasi = nil
                            }
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(FraxTheme.darkInkSecondary)
                                .frame(width: 24, height: 24)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(FraxTheme.darkCard.opacity(0.97), in: Capsule())
                    .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.45), lineWidth: 1))
                    .shadow(color: .black.opacity(0.28), radius: 14, y: 7)
                    .padding(.top, 8)
                    Spacer()
                }
                .padding(.horizontal, 14)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(92)
            }

            if isUnlockedActiveSession, let toast = store.lastCapturedToast {
                VStack {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(FraxTheme.emeraldBright)
                        Text(toast)
                            .font(FraxFont.medium(12.5))
                            .foregroundStyle(FraxTheme.darkInkPrimary)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(FraxTheme.darkCard.opacity(0.96), in: Capsule())
                    .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.35), lineWidth: 0.75))
                    .shadow(color: .black.opacity(0.22), radius: 12, y: 6)
                    .padding(.top, 8)
                    Spacer()
                }
                .padding(.horizontal, 18)
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(95)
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
        .preferredColorScheme(
            (shouldShowLockGate || (!showLaunchSplash && store.currentUser != nil && !ciForceOnboarding && !store.needsOnboarding && (selectedTab == 0 || selectedTab == 1)))
                ? .dark : .light
        )
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                store.lockIfProtected()
            } else if newPhase == .active {
                // Immediately pull background AppIntent / Shortcuts writes made during Silent/DND/Locked Screen!
                store.refreshFromDiskIfNewer()
                if isUnlockedActiveSession {
                    store.inspectClipboardForPendingMutasi()
                }
            }
        }
    }
}
