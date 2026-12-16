import SwiftUI

struct LaunchEntryWrapper: Identifiable {
    let id = UUID()
    let mode: QuickEntryMode
}

struct ContentView: View {
    @EnvironmentObject var store: FraxStore
    @State private var selectedTab: Int = 0
    @State private var showSpeedDial: Bool = false
    @State private var activeQuickEntry: LaunchEntryWrapper?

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
                ZStack(alignment: .bottomTrailing) {
                    // DARK OBSIDIAN Native iOS Liquid Glass TabView:
                    // TabView inherits .dark -> iOS 26 renders native floating Liquid Glass pill in DARK OBSIDIAN SMOKE!
                    // Each tab view explicitly uses .light -> keeps 60% Pearl White canvas crisp!
                    TabView(selection: $selectedTab) {
                        HomeView(
                            onNavigateToWallet: { selectedTab = 1 },
                            onNavigateToAnalytics: { selectedTab = 3 },
                            onOpenQuickEntry: { activeQuickEntry = LaunchEntryWrapper(mode: .manual) }
                        )
                        .environment(\.colorScheme, .light)
                        .tabItem { Label("Beranda", systemImage: "house.fill") }
                        .tag(0)

                        WalletView(onNavigateToCalendar: { selectedTab = 2 })
                            .environment(\.colorScheme, .light)
                            .tabItem { Label("Kartu", systemImage: "wallet.bifold.fill") }
                            .tag(1)

                        CalendarView()
                            .environment(\.colorScheme, .light)
                            .tabItem { Label("Tagihan", systemImage: "doc.text.fill") }
                            .tag(2)

                        AnalyticsView()
                            .environment(\.colorScheme, .light)
                            .tabItem { Label("Analitik", systemImage: "chart.bar.fill") }
                            .tag(3)
                    }
                    .environment(\.colorScheme, .dark)
                    .tint(FraxTheme.goldLight)

                    // Floating Speed-Dial Menu above Native Dark Liquid Glass TabBar
                    VStack(alignment: .trailing, spacing: 10) {
                        if showSpeedDial {
                            speedDialItem(title: "Asisten Suara", icon: "mic.fill", mode: .voice)
                            speedDialItem(title: "Foto Nota", icon: "camera.fill", mode: .scan)
                            speedDialItem(title: "Input Manual", icon: "square.and.pencil", mode: .manual)
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                                showSpeedDial.toggle()
                            }
                        } label: {
                            Image(systemName: showSpeedDial ? "xmark" : "plus")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(showSpeedDial ? .white : FraxTheme.obsidian)
                                .frame(width: 54, height: 54)
                                .background(
                                    showSpeedDial ? AnyShapeStyle(FraxTheme.obsidian) : AnyShapeStyle(LinearGradient(colors: [FraxTheme.goldLight, FraxTheme.gold], startPoint: .top, endPoint: .bottom)),
                                    in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                                )
                                .shadow(color: FraxTheme.obsidian.opacity(0.28), radius: 10, x: 0, y: 5)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.trailing, 18)
                    .padding(.bottom, 74)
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
