import SwiftUI

struct LaunchEntryWrapper: Identifiable {
    let id = UUID()
    let mode: QuickEntryMode
}

private struct FraxNavItem: Identifiable {
    let id: Int
    let title: String
    let icon: String
}

struct ContentView: View {
    @EnvironmentObject var store: FraxStore
    @State private var selectedTab: Int = 0
    @State private var showSpeedDial: Bool = false
    @State private var activeQuickEntry: LaunchEntryWrapper?
    @Namespace private var navNamespace

    private let navItems: [FraxNavItem] = [
        FraxNavItem(id: 0, title: "Beranda", icon: "house.fill"),
        FraxNavItem(id: 1, title: "Kartu", icon: "wallet.bifold.fill"),
        FraxNavItem(id: 2, title: "Tagihan", icon: "doc.text.fill"),
        FraxNavItem(id: 3, title: "Analitik", icon: "chart.bar.fill")
    ]

    var body: some View {
        Group {
            if store.currentUser == nil {
                AuthView()
                    .environment(\.colorScheme, .light)
            } else if store.faceIDEnabled && !store.isBiometricUnlocked {
                ZStack {
                    FraxTheme.pearl.ignoresSafeArea()
                    VStack(spacing: 20) {
                        Image(systemName: "faceid").font(.system(size: 56)).foregroundStyle(FraxTheme.gold)
                        Text("Brankas Frax Terkunci").font(FraxFont.bold(22)).foregroundStyle(FraxTheme.obsidian)
                        Button {
                            Task { store.isBiometricUnlocked = await BiometricAuth.authenticate() }
                        } label: {
                            Text("Buka dengan Face ID")
                                .font(FraxFont.bold(15)).foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 26).padding(.vertical, 14)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }.buttonStyle(.plain)
                    }
                }
                .environment(\.colorScheme, .light)
                .task { store.isBiometricUnlocked = await BiometricAuth.authenticate() }
            } else {
                ZStack(alignment: .bottom) {
                    // Active Tab Content (60% Pearl White canvas)
                    Group {
                        switch selectedTab {
                        case 0:
                            HomeView(
                                onNavigateToWallet: { selectTab(1) },
                                onNavigateToAnalytics: { selectTab(3) },
                                onOpenQuickEntry: { activeQuickEntry = LaunchEntryWrapper(mode: .manual) }
                            )
                        case 1:
                            WalletView(onNavigateToCalendar: { selectTab(2) })
                        case 2:
                            CalendarView()
                        default:
                            AnalyticsView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .environment(\.colorScheme, .light)

                    // Dim backdrop when Speed-Dial is open
                    if showSpeedDial {
                        Color.black.opacity(0.22)
                            .ignoresSafeArea()
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    showSpeedDial = false
                                }
                            }
                    }

                    // Bottom Dock: Dark Obsidian Liquid Glass NavBar + Integrated Gold Squircle FAB (1:1 Android parity!)
                    VStack(alignment: .trailing, spacing: 10) {
                        if showSpeedDial {
                            speedDialItem(title: "Asisten Suara", icon: "mic.fill", mode: .voice)
                            speedDialItem(title: "Foto Nota", icon: "camera.fill", mode: .scan)
                            speedDialItem(title: "Input Manual", icon: "square.and.pencil", mode: .manual)
                        }

                        HStack(spacing: 10) {
                            darkLiquidNavBar

                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                                    showSpeedDial.toggle()
                                }
                            } label: {
                                Image(systemName: showSpeedDial ? "xmark" : "plus")
                                    .font(.title2.weight(.bold))
                                    .foregroundStyle(showSpeedDial ? .white : FraxTheme.obsidian)
                                    .frame(width: 58, height: 58)
                                    .background(
                                        showSpeedDial
                                            ? AnyShapeStyle(FraxTheme.obsidian)
                                            : AnyShapeStyle(LinearGradient(colors: [FraxTheme.goldLight, FraxTheme.gold], startPoint: .topLeading, endPoint: .bottomTrailing)),
                                        in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .stroke(showSpeedDial ? FraxTheme.gold.opacity(0.55) : Color.white.opacity(0.45), lineWidth: 1)
                                    )
                                    .shadow(color: FraxTheme.obsidian.opacity(0.32), radius: 14, x: 0, y: 6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
                }
                .sheet(item: $activeQuickEntry) { item in
                    QuickEntrySheet(mode: item.mode)
                        .environment(\.colorScheme, .light)
                }
                .onAppear {
                    if ProcessInfo.processInfo.arguments.contains("-UITestWalletTab") {
                        selectedTab = 1
                    } else if ProcessInfo.processInfo.arguments.contains("-UITestCalendarTab") {
                        selectedTab = 2
                    } else if ProcessInfo.processInfo.arguments.contains("-UITestAnalyticsTab") {
                        selectedTab = 3
                    }
                }
            }
        }
    }

    private func selectTab(_ idx: Int) {
        UISelectionFeedbackGenerator().selectionChanged()
        withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
            selectedTab = idx
            showSpeedDial = false
        }
    }

    /// Signature Dark Obsidian Liquid Glass Floating Capsule NavBar
    private var darkLiquidNavBar: some View {
        HStack(spacing: 4) {
            ForEach(navItems) { item in
                let isActive = selectedTab == item.id
                Button {
                    selectTab(item.id)
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.icon)
                            .font(.system(size: 17, weight: isActive ? .bold : .semibold))
                        Text(item.title)
                            .font(isActive ? FraxFont.bold(10) : FraxFont.medium(10))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isActive ? FraxTheme.obsidian : Color.white.opacity(0.76))
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background {
                        if isActive {
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [FraxTheme.goldLight, FraxTheme.gold],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .matchedGeometryEffect(id: "FRAX_ACTIVE_TAB", in: navNamespace)
                                .shadow(color: FraxTheme.gold.opacity(0.35), radius: 6, y: 2)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(6)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "1C1E24").opacity(0.92),
                                FraxTheme.obsidian.opacity(0.96)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [FraxTheme.goldLight.opacity(0.48), FraxTheme.gold.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: FraxTheme.obsidian.opacity(0.36), radius: 18, x: 0, y: 8)
    }

    private func speedDialItem(title: String, icon: String, mode: QuickEntryMode) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) { showSpeedDial = false }
            activeQuickEntry = LaunchEntryWrapper(mode: mode)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(FraxTheme.obsidian)
                    .frame(width: 32, height: 32)
                    .background(FraxTheme.goldLight, in: Circle())
                Text(title)
                    .font(FraxFont.semiBold(14))
                    .foregroundStyle(.white)
            }
            .padding(.leading, 8).padding(.trailing, 16).padding(.vertical, 8)
            .background(FraxTheme.obsidian, in: Capsule())
            .overlay(Capsule().stroke(FraxTheme.gold.opacity(0.45), lineWidth: 1))
            .shadow(color: FraxTheme.obsidian.opacity(0.25), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}
