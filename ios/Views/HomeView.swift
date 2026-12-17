import SwiftUI

/// Frax v14.0 Beranda — Two-Tone Split Architecture (30% Deep Obsidian Top Stage + 60% Pure White Rounded Bottom Sheet)
/// - Inspired by Video 1's iconic split-stage hierarchy, 100% tailored to Frax's Pearl/Obsidian/24K Gold identity!
/// - Live 60/120fps Market Ticker Marquee + Split-Tone Balance + Interactive Weather Greeting + Telegram Animated Sticker!
struct HomeView: View {
    @EnvironmentObject var store: FraxStore
    @ObservedObject private var weather = WeatherGreetingService.shared

    var onOpenSearch: () -> Void
    var onOpenNotifications: () -> Void
    var onOpenSettings: () -> Void
    var onOpenLaporan: () -> Void
    var onOpenAssets: () -> Void
    var onOpenQuickEntry: () -> Void = {}

    @State private var insightPage: Int = 0
    @State private var selectedTx: FinanceTransaction?
    @State private var txFilterKind: Int = 0 // 0=Semua, 1=Keluar, 2=Masuk

    private var userInitial: String {
        let name = (store.currentUser?.displayName ?? "F").trimmingCharacters(in: .whitespacesAndNewlines)
        return String((name.first ?? "F")).uppercased()
    }

    private var filteredRecentTx: [FinanceTransaction] {
        store.transactions.filter { tx in
            switch txFilterKind {
            case 1: return tx.type == .expense
            case 2: return tx.type == .income
            default: return true
            }
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "0E1015").ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // MARK: - TOP 30% DEEP OBSIDIAN STAGE
                    VStack(alignment: .leading, spacing: 14) {
                        // 1. Top Header Bar (Gold Initial Avatar + Interactive Live Weather Sticker Pill + Utility Icons)
                        HStack(spacing: 10) {
                            Button(action: onOpenSettings) {
                                Text(userInitial)
                                    .font(FraxFont.bold(15))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .frame(width: 34, height: 34)
                                    .background(FraxTheme.goldLight, in: Circle())
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Spacer(minLength: 6)

                            // Interactive Weather & Time Pill with Telegram-Style Looping Animated Sticker!
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.snappy(duration: 0.26)) {
                                    weather.cycleInteractiveGreeting()
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    FraxAnimatedWeatherSticker(mood: weather.mood, size: 24) {
                                        withAnimation(.snappy(duration: 0.26)) {
                                            weather.cycleInteractiveGreeting()
                                        }
                                    }
                                    Text(weather.temperatureC != nil ? "\(weather.cityName ?? weather.mood.label) · \(weather.temperatureC!)°" : weather.mood.label)
                                        .font(FraxFont.medium(11.5))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.darkInkPrimary)
                                        .lineLimit(1)
                                }
                                .padding(.leading, 6)
                                .padding(.trailing, 11)
                                .padding(.vertical, 5)
                                .background(Color.white.opacity(0.08), in: Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 0.7))
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                store.toggleHideBalances()
                            } label: {
                                Image(systemName: store.hideBalances ? "eye.slash" : "eye")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(Color.white.opacity(0.82))
                                    .frame(width: 34, height: 34)
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Button(action: onOpenNotifications) {
                                Image(systemName: "bell")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundStyle(Color.white.opacity(0.82))
                                    .frame(width: 34, height: 34)
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 6)

                        // 2. Silky 60/120fps Live Financial Ticker Marquee
                        FraxMarketTickerBar()

                        // 3. Signature Split-Tone Hero Balance ("Rp56.755" crisp white + ".000" muted!)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Saldo tercatat")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(Color.white.opacity(0.54))

                            FraxSplitBalanceText(
                                amount: store.totalBalance,
                                masked: store.hideBalances,
                                size: 39
                            )
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)

                            Text("\(weather.timeOfDayLabel) — \(weather.interactiveLine)")
                                .font(FraxFont.regular(12))
                                .foregroundStyle(Color.white.opacity(0.46))
                                .lineLimit(2)
                                .id("home_greet_\(weather.mood.rawValue)_\(weather.messageIndex)")
                                .transition(.opacity)
                                .onTapGesture {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.snappy(duration: 0.24)) { weather.cycleInteractiveGreeting() }
                                }
                        }
                        .padding(.horizontal, 18)

                        // 4. Two Signature Pill CTAs (+ Catat in 24K Gold + Transfer in Obsidian Glass)
                        HStack(spacing: 10) {
                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                onOpenQuickEntry()
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "plus")
                                        .font(.system(size: 13.5, weight: .bold))
                                    Text("Catat")
                                        .font(FraxFont.bold(14.5))
                                }
                                .foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 22)
                                .padding(.vertical, 12.5)
                                .background(FraxTheme.goldLight, in: Capsule())
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                onOpenQuickEntry()
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "arrow.left.arrow.right")
                                        .font(.system(size: 13, weight: .semibold))
                                    Text("Transfer")
                                        .font(FraxFont.semiBold(14.5))
                                }
                                .foregroundStyle(FraxTheme.darkInkPrimary)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12.5)
                                .background(Color.white.opacity(0.09), in: Capsule())
                                .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 0.75))
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Spacer()
                        }
                        .padding(.horizontal, 18)

                        // 5. Peek-able Horizontal Dark Insight Carousel (Exact Video 1 Card Rhythm!)
                        VStack(spacing: 10) {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    Button(action: onOpenLaporan) {
                                        darkInsightCard(
                                            title: "Arus bersih bulan ini",
                                            value: formatIDR(store.totalIncome - store.totalExpense, masked: store.hideBalances),
                                            sub: "Masuk \(formatCompactIDR(store.totalIncome, masked: store.hideBalances)) · Keluar \(formatCompactIDR(store.totalExpense, masked: store.hideBalances))",
                                            footer: "Rasio tabungan \(store.savingsRatePercent)% · Ketahanan \(store.runwayDays) hari",
                                            accent: FraxTheme.emeraldBright
                                        )
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())

                                    Button(action: onOpenAssets) {
                                        darkInsightCard(
                                            title: "Kekayaan bersih",
                                            value: formatIDR(store.netWorth, masked: store.hideBalances),
                                            sub: "Kas \(formatCompactIDR(store.totalBalance, masked: store.hideBalances)) · Aset \(formatCompactIDR(store.totalAssetsValue, masked: store.hideBalances))",
                                            footer: String(format: "Portofolio %@%.1f%% (%d instrumen)", store.totalAssetsROI >= 0 ? "+" : "", store.totalAssetsROI, store.assets.count),
                                            accent: FraxTheme.goldLight
                                        )
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())

                                    Button(action: onOpenLaporan) {
                                        darkInsightCard(
                                            title: "Batas aman harian",
                                            value: formatIDR(store.dailySafeToSpend, masked: store.hideBalances),
                                            sub: "Burn harian \(formatCompactIDR(store.dailyBurnRate, masked: store.hideBalances))",
                                            footer: "Tagihan rutin \(formatCompactIDR(store.monthlySubscriptionTotal))/bln",
                                            accent: FraxTheme.goldLight
                                        )
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                                .padding(.horizontal, 18)
                            }

                            // Crisp minimalist carousel indicator dots
                            HStack(spacing: 5) {
                                Capsule().fill(FraxTheme.goldLight).frame(width: 16, height: 4)
                                Circle().fill(Color.white.opacity(0.24)).frame(width: 4, height: 4)
                                Circle().fill(Color.white.opacity(0.24)).frame(width: 4, height: 4)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .padding(.bottom, 14)
                    }

                    // MARK: - BOTTOM 60% PURE WHITE ROUNDED SHEET ("Transaksi")
                    VStack(alignment: .leading, spacing: 14) {
                        // Subtle sheet grabber pill
                        Capsule()
                            .fill(Color.black.opacity(0.12))
                            .frame(width: 36, height: 4)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)

                        // Header Row
                        HStack(spacing: 10) {
                            Menu {
                                Button("Semua") { txFilterKind = 0 }
                                Button("Pengeluaran") { txFilterKind = 1 }
                                Button("Pemasukan") { txFilterKind = 2 }
                            } label: {
                                Image(systemName: "line.3.horizontal.decrease")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .frame(width: 36, height: 36)
                                    .background(FraxTheme.canvas, in: Circle())
                            }

                            Spacer()

                            Text("Transaksi")
                                .font(FraxFont.bold(16))
                                .foregroundStyle(FraxTheme.inkPrimary)

                            Spacer()

                            Button(action: onOpenSearch) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .frame(width: 36, height: 36)
                                    .background(FraxTheme.canvas, in: Circle())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 18)

                        // Interactive Live Weather & Time Card with Full-Size Telegram Animated Sticker!
                        Button {
                            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                            withAnimation(.snappy(duration: 0.28)) {
                                weather.cycleInteractiveGreeting()
                            }
                        } label: {
                            HStack(spacing: 12) {
                                FraxAnimatedWeatherSticker(mood: weather.mood, size: 42) {
                                    withAnimation(.snappy(duration: 0.28)) {
                                        weather.cycleInteractiveGreeting()
                                    }
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(weather.weatherBadgeText)
                                        .font(FraxFont.semiBold(11))
                                        .foregroundStyle(FraxTheme.goldDeep)
                                    Text(weather.interactiveLine)
                                        .font(FraxFont.medium(12.5))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                        .multilineTextAlignment(.leading)
                                        .lineLimit(2)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                        .padding(.horizontal, 18)

                        // Real Transaction List (LazyVStack for 120fps scrolling!)
                        if filteredRecentTx.isEmpty {
                            VStack(spacing: 8) {
                                Text("Belum ada transaksi")
                                    .font(FraxFont.semiBold(14.5))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Text("Ketuk + untuk mencatat pengeluaran atau pemasukan pertamamu.")
                                    .font(FraxFont.regular(12.5))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 36)
                            .padding(.horizontal, 28)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(Array(filteredRecentTx.prefix(12).enumerated()), id: \.element.id) { idx, tx in
                                    Button {
                                        selectedTx = tx
                                    } label: {
                                        transactionRow(tx)
                                    }
                                    .buttonStyle(.plain)

                                    if idx < min(12, filteredRecentTx.count) - 1 {
                                        Divider().background(FraxTheme.hairline).padding(.leading, 68)
                                    }
                                }
                            }
                            .padding(.horizontal, 6)
                        }
                    }
                    .padding(.bottom, 118)
                    .frame(maxWidth: .infinity, minHeight: 360, alignment: .top)
                    .background(
                        Color.white
                            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous))
                    )
                }
            }
        }
        .onAppear {
            weather.refreshIfNeeded(force: false)
        }
        .sheet(item: $selectedTx) { tx in
            TransactionDetailSheet(transaction: tx)
                .preferredColorScheme(.light)
        }
    }

    private func darkInsightCard(title: String, value: String, sub: String, footer: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(FraxFont.medium(12.5))
                    .foregroundStyle(Color.white.opacity(0.62))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.36))
            }

            Text(value)
                .font(FraxFont.bold(22))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.darkInkPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(sub)
                .font(FraxFont.regular(11.5))
                .monospacedDigit()
                .foregroundStyle(Color.white.opacity(0.56))
                .lineLimit(1)

            Divider().background(Color.white.opacity(0.08)).padding(.vertical, 1)

            Text(footer)
                .font(FraxFont.medium(11))
                .foregroundStyle(accent)
                .lineLimit(1)
        }
        .padding(16)
        .frame(width: 266, alignment: .leading)
        .background(Color(hex: "161922"), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 0.75))
    }

    private func transactionRow(_ tx: FinanceTransaction) -> some View {
        let isIncome = tx.type == .income
        let accName = store.accounts.first(where: { $0.id == tx.accountId })?.institution ?? "Dompet"
        return HStack(spacing: 12) {
            Image(systemName: symbolForCategory(tx.category))
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isIncome ? FraxTheme.emerald : FraxTheme.inkPrimary)
                .frame(width: 40, height: 40)
                .background(FraxTheme.canvas, in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(tx.merchant)
                    .font(FraxFont.semiBold(14))
                    .foregroundStyle(FraxTheme.inkPrimary)
                    .lineLimit(1)
                Text("\(tx.category) · \(accName)")
                    .font(FraxFont.regular(11.5))
                    .foregroundStyle(FraxTheme.inkSecondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Text("\(isIncome ? "+" : "-")\(formatIDR(tx.amount, masked: store.hideBalances))")
                .font(FraxFont.bold(14))
                .monospacedDigit()
                .foregroundStyle(isIncome ? FraxTheme.emerald : FraxTheme.inkPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .contentShape(Rectangle())
    }
}
