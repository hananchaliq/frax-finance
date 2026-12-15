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
            } else if store.faceIDEnabled && !store.isBiometricUnlocked {
                ZStack {
                    FraxTheme.pearl.ignoresSafeArea()
                    VStack(spacing: 20) {
                        Image(systemName: "faceid").font(.system(size: 56)).foregroundStyle(FraxTheme.gold)
                        Text("Brankas Frax Terkunci").font(.title2.weight(.bold)).foregroundStyle(FraxTheme.obsidian)
                        Button {
                            Task { store.isBiometricUnlocked = await BiometricAuth.authenticate() }
                        } label: {
                            Text("Buka dengan Face ID")
                                .font(.headline).foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 26).padding(.vertical, 14)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }.buttonStyle(.plain)
                    }
                }
                .task { store.isBiometricUnlocked = await BiometricAuth.authenticate() }
            } else {
                ZStack(alignment: .bottomTrailing) {
                    // Default Native iOS TabView (Forced Dark Obsidian Liquid Glass Bar)
                    TabView(selection: $selectedTab) {
                        HomeView(
                            onNavigateToWallet: { selectedTab = 1 },
                            onNavigateToAnalytics: { selectedTab = 3 },
                            onOpenQuickEntry: { activeQuickEntry = LaunchEntryWrapper(mode: .manual) }
                        )
                        .tabItem { Label("Beranda", systemImage: "house.fill") }
                        .toolbarBackground(FraxTheme.obsidian.opacity(0.92), for: .tabBar)
                        .toolbarBackground(.visible, for: .tabBar)
                        .toolbarColorScheme(.dark, for: .tabBar)
                        .tag(0)

                        WalletView(onNavigateToCalendar: { selectedTab = 2 })
                            .tabItem { Label("Kartu", systemImage: "wallet.bifold.fill") }
                            .toolbarBackground(FraxTheme.obsidian.opacity(0.92), for: .tabBar)
                            .toolbarBackground(.visible, for: .tabBar)
                            .toolbarColorScheme(.dark, for: .tabBar)
                            .tag(1)

                        CalendarView()
                            .tabItem { Label("Tagihan", systemImage: "doc.text.fill") }
                            .toolbarBackground(FraxTheme.obsidian.opacity(0.92), for: .tabBar)
                            .toolbarBackground(.visible, for: .tabBar)
                            .toolbarColorScheme(.dark, for: .tabBar)
                            .tag(2)

                        AnalyticsView()
                            .tabItem { Label("Analitik", systemImage: "chart.bar.fill") }
                            .toolbarBackground(FraxTheme.obsidian.opacity(0.92), for: .tabBar)
                            .toolbarBackground(.visible, for: .tabBar)
                            .toolbarColorScheme(.dark, for: .tabBar)
                            .tag(3)
                    }
                    .tint(FraxTheme.goldLight)

                    // Floating Speed-Dial Menu above Native iOS TabBar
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
                                .shadow(color: FraxTheme.obsidian.opacity(0.26), radius: 10, x: 0, y: 5)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.trailing, 18)
                    .padding(.bottom, 64)
                }
                .sheet(item: $activeQuickEntry) { item in
                    QuickEntrySheet(mode: item.mode)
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
                    .font(.subheadline.weight(.semibold))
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
