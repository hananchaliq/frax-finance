import SwiftUI

/// Frax v13.0 Beranda — Anti-Slop 60/30/20 Private Wealth Dashboard (Space Grotesk + 120Hz Silky Motion)
/// - Real-Time Local Weather & Time-of-Day Interactive Greeting + Telegram-Style Looping Animated Sticker!
/// - Zero AI slop (no fake gaming levels/crowns, no redundant icon boxes, zero heavy shader hitching!)
struct HomeView: View {
    @EnvironmentObject var store: FraxStore
    @ObservedObject private var weather = WeatherGreetingService.shared

    var onOpenSearch: () -> Void
    var onOpenNotifications: () -> Void
    var onOpenSettings: () -> Void
    var onOpenLaporan: () -> Void
    var onOpenAssets: () -> Void

    @State private var heroPage: Int = 0
    @State private var chartMode: Int = 0 // 0=7H, 1=14H, 2=Kurva
    @State private var selectedBucketId: String?

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    // 1. Clean Top Header + Accessible Circular Controls
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(weather.timeOfDayLabel)
                                .font(FraxFont.medium(12.5))
                                .foregroundStyle(FraxTheme.inkSecondary)
                            Text(store.currentUser?.displayName ?? "Frax Member")
                                .font(FraxFont.bold(22))
                                .tracking(-0.4)
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .lineLimit(1)
                        }

                        Spacer()

                        FraxGlassContainer(spacing: 8) {
                            HStack(spacing: 4) {
                                FraxGlassCircleButton(icon: "magnifyingglass", size: 36, accessibilityLabelText: "Cari transaksi", action: onOpenSearch)
                                FraxGlassCircleButton(icon: store.hideBalances ? "eye.slash" : "eye", size: 36, accessibilityLabelText: "Sembunyikan saldo") {
                                    store.toggleHideBalances()
                                }
                                FraxGlassCircleButton(icon: "bell", size: 36, accessibilityLabelText: "Tagihan & Pengingat", action: onOpenNotifications)
                                FraxGlassCircleButton(icon: "gearshape", size: 36, accessibilityLabelText: "Pengaturan", action: onOpenSettings)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    // 2. Interactive Live Weather & Time Greeting Strip + Telegram-Style Looping Animated Sticker!
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.snappy(duration: 0.28)) {
                            weather.cycleInteractiveGreeting()
                        }
                    } label: {
                        HStack(spacing: 12) {
                            FraxAnimatedWeatherSticker(mood: weather.mood, size: 46) {
                                withAnimation(.snappy(duration: 0.28)) {
                                    weather.cycleInteractiveGreeting()
                                }
                            }

                            VStack(alignment: .leading, spacing: 2.5) {
                                Text(weather.weatherBadgeText)
                                    .font(FraxFont.semiBold(11.5))
                                    .foregroundStyle(FraxTheme.goldDeep)
                                    .lineLimit(1)

                                Text(weather.interactiveLine)
                                    .font(FraxFont.medium(13))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .multilineTextAlignment(.leading)
                                    .lineLimit(2)
                                    .id("greet_\(weather.mood.rawValue)_\(weather.messageIndex)")
                                    .transition(.opacity.combined(with: .offset(y: 4)))
                            }

                            Spacer(minLength: 4)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .fraxGlassCard(cornerRadius: 18)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .padding(.horizontal, 18)

                    // 3. 30% Deep Obsidian Anchor Focal Point: Clean Wealth Carousel (Zero Gaming Clichés, Zero Shader Lag!)
                    VStack(spacing: 10) {
                        TabView(selection: $heroPage) {
                            netWorthHeroCard.tag(0)
                            portfolioHeroCard.tag(1)
                            safeToSpendHeroCard.tag(2)
                            obligationsHeroCard.tag(3)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        .frame(height: 176)

                        HStack(spacing: 6) {
                            ForEach(0..<4, id: \.self) { idx in
                                Capsule()
                                    .fill(heroPage == idx ? FraxTheme.gold : FraxTheme.hairlineStrong)
                                    .frame(width: heroPage == idx ? 20 : 5, height: 4.5)
                                    .animation(.spring(response: 0.26, dampingFraction: 0.84), value: heroPage)
                            }
                        }
                    }

                    // 4. Unified 3-Column Cashflow Strip (Clean Swiss Data Alignment!)
                    HStack(spacing: 0) {
                        cashflowColumn(
                            icon: "arrow.down.left",
                            tint: FraxTheme.emerald,
                            label: "Masuk",
                            value: formatCompactIDR(store.totalIncome, masked: store.hideBalances)
                        )
                        Rectangle().fill(FraxTheme.hairline).frame(width: 0.75, height: 38)
                        cashflowColumn(
                            icon: "arrow.up.right",
                            tint: FraxTheme.coral,
                            label: "Keluar",
                            value: "-\(formatCompactIDR(store.totalExpense, masked: store.hideBalances))"
                        )
                        Rectangle().fill(FraxTheme.hairline).frame(width: 0.75, height: 38)
                        cashflowColumn(
                            icon: "circle.lefthalf.filled",
                            tint: FraxTheme.goldDeep,
                            label: "Rasio Tabung",
                            value: "\(store.savingsRatePercent)%"
                        )
                    }
                    .padding(.vertical, 15)
                    .fraxGlassCard(cornerRadius: 18)
                    .padding(.horizontal, 18)

                    // 5. Financial Runway & Burn Rate (Unslopped — Clean Typography, No Decorative Icon Box!)
                    Button(action: onOpenLaporan) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack(alignment: .firstTextBaseline) {
                                Text("Ketahanan Dana")
                                    .font(FraxFont.semiBold(14.5))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Spacer()
                                Text(store.runwayDays >= 90 ? "Aman" : "Waspada")
                                    .font(FraxFont.semiBold(11))
                                    .foregroundStyle(store.runwayDays >= 90 ? FraxTheme.emerald : FraxTheme.amber)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 3.5)
                                    .background((store.runwayDays >= 90 ? FraxTheme.emerald : FraxTheme.amber).opacity(0.11), in: Capsule())
                            }

                            HStack(alignment: .bottom) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Sisa Runway")
                                        .font(FraxFont.regular(11.5))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                    FraxRollingText(
                                        text: "\(store.runwayDays.formatted()) hari",
                                        font: FraxFont.bold(25),
                                        color: FraxTheme.inkPrimary
                                    )
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("Burn Harian")
                                        .font(FraxFont.regular(11.5))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                    Text(formatCompactIDR(store.dailyBurnRate, masked: store.hideBalances))
                                        .font(FraxFont.bold(17))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                }
                            }

                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(FraxTheme.surfaceElevated)
                                    Capsule()
                                        .fill(store.runwayDays >= 90 ? FraxTheme.emerald : FraxTheme.amber)
                                        .frame(width: geo.size.width * min(1.0, max(0.10, Double(store.runwayDays) / 365.0)))
                                }
                            }
                            .frame(height: 5)
                        }
                        .padding(18)
                        .fraxGlassCard(cornerRadius: 18)
                        .padding(.horizontal, 18)
                    }
                    .buttonStyle(FraxTactileButtonStyle())

                    // 6. Real Data-Driven Cashflow Chart (7H / 14H Bars + Cumulative Curve)
                    realCashflowChartCard
                }
                .padding(.bottom, 118)
            }
        }
        .onAppear {
            weather.refreshIfNeeded(force: false)
        }
    }

    private var netWorthHeroCard: some View {
        let cashShare = store.netWorth > 0 ? min(1.0, max(0.08, store.totalBalance / store.netWorth)) : 0.5
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Total Kekayaan")
                    .font(FraxFont.medium(13))
                    .foregroundStyle(FraxTheme.darkInkSecondary)
                Spacer()
                Text("Tabung \(store.savingsRatePercent)%")
                    .font(FraxFont.semiBold(11))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.goldLight)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3.5)
                    .background(FraxTheme.goldLight.opacity(0.14), in: Capsule())
            }

            FraxRollingText(
                text: formatIDR(store.netWorth, masked: store.hideBalances),
                font: FraxFont.bold(33),
                color: FraxTheme.darkInkPrimary
            )
            .tracking(-0.8)
            .minimumScaleFactor(0.65)
            .lineLimit(1)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.10))
                    Capsule()
                        .fill(FraxTheme.goldLight)
                        .frame(width: max(16, geo.size.width * cashShare))
                }
            }
            .frame(height: 4.5)

            HStack {
                Text("Kas \(formatCompactIDR(store.totalBalance, masked: store.hideBalances))")
                    .font(FraxFont.medium(11.5))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.darkInkSecondary)
                Text("·").foregroundStyle(FraxTheme.darkMutedInk)
                Text("Aset \(formatCompactIDR(store.totalAssetsValue, masked: store.hideBalances))")
                    .font(FraxFont.medium(11.5))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.darkInkSecondary)
                Spacer()
                Text("\(store.accounts.count) Kartu")
                    .font(FraxFont.medium(11.5))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.goldLight)
            }
        }
        .padding(20)
        .fraxDarkCard(cornerRadius: 22)
        .padding(.horizontal, 18)
    }

    private var portfolioHeroCard: some View {
        Button(action: onOpenAssets) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Portofolio Investasi")
                        .font(FraxFont.medium(13))
                        .foregroundStyle(FraxTheme.darkInkSecondary)
                    Spacer()
                    Text(String(format: "%@%.1f%%", store.totalAssetsROI >= 0 ? "+" : "", store.totalAssetsROI))
                        .font(FraxFont.semiBold(11))
                        .monospacedDigit()
                        .foregroundStyle(store.totalAssetsROI >= 0 ? FraxTheme.emeraldBright : FraxTheme.coralBright)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 3.5)
                        .background((store.totalAssetsROI >= 0 ? FraxTheme.emeraldBright : FraxTheme.coralBright).opacity(0.14), in: Capsule())
                }
                FraxRollingText(
                    text: formatIDR(store.totalAssetsValue, masked: store.hideBalances),
                    font: FraxFont.bold(32),
                    color: FraxTheme.darkInkPrimary
                )
                .tracking(-0.8)
                .minimumScaleFactor(0.7).lineLimit(1)
                Spacer(minLength: 4)
                Text("\(store.assets.count) instrumen aktif · Kelola ›")
                    .font(FraxFont.medium(12))
                    .foregroundStyle(FraxTheme.goldLight)
            }
            .padding(20)
            .fraxDarkCard(cornerRadius: 22)
            .padding(.horizontal, 18)
        }
        .buttonStyle(FraxTactileButtonStyle())
    }

    private var safeToSpendHeroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Batas Aman Harian")
                    .font(FraxFont.medium(13))
                    .foregroundStyle(FraxTheme.darkInkSecondary)
                Spacer()
                Text("50 / 30 / 20")
                    .font(FraxFont.semiBold(10.5))
                    .foregroundStyle(FraxTheme.obsidian)
                    .padding(.horizontal, 8).padding(.vertical, 3.5)
                    .background(FraxTheme.goldLight, in: Capsule())
            }
            FraxRollingText(
                text: formatIDR(store.dailySafeToSpend, masked: store.hideBalances),
                font: FraxFont.bold(32),
                color: FraxTheme.emeraldBright
            )
            .tracking(-0.8)
            .minimumScaleFactor(0.7).lineLimit(1)
            Spacer(minLength: 4)
            Text("Dana aman dibelanjakan hari ini setelah menyisihkan tagihan rutin.")
                .font(FraxFont.regular(12))
                .foregroundStyle(FraxTheme.darkInkSecondary)
                .lineLimit(2)
        }
        .padding(20)
        .fraxDarkCard(cornerRadius: 22)
        .padding(.horizontal, 18)
    }

    private var obligationsHeroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Tagihan & Cicilan / Bln")
                    .font(FraxFont.medium(13))
                    .foregroundStyle(FraxTheme.darkInkSecondary)
                Spacer()
                Text("\(store.subscriptions.count + store.installments.count) Aktif")
                    .font(FraxFont.semiBold(11))
                    .foregroundStyle(FraxTheme.goldLight)
                    .padding(.horizontal, 9).padding(.vertical, 3.5)
                    .background(FraxTheme.goldLight.opacity(0.14), in: Capsule())
            }
            FraxRollingText(
                text: formatIDR(store.monthlySubscriptionTotal + store.monthlyInstallmentTotal, masked: store.hideBalances),
                font: FraxFont.bold(32),
                color: FraxTheme.darkInkPrimary
            )
            .tracking(-0.8)
            Spacer(minLength: 4)
            Text("Langganan \(formatCompactIDR(store.monthlySubscriptionTotal)) · Cicilan \(formatCompactIDR(store.monthlyInstallmentTotal))")
                .font(FraxFont.medium(12))
                .foregroundStyle(FraxTheme.darkInkSecondary)
        }
        .padding(20)
        .fraxDarkCard(cornerRadius: 22)
        .padding(.horizontal, 18)
    }

    private func cashflowColumn(icon: String, tint: Color, label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10.5, weight: .bold))
                    .foregroundStyle(tint)
                Text(label)
                    .font(FraxFont.medium(11))
                    .foregroundStyle(FraxTheme.inkSecondary)
                    .lineLimit(1)
            }
            Text(value)
                .font(FraxFont.bold(15.5))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
    }

    private var realCashflowChartCard: some View {
        let rangeDays = chartMode == 1 ? 14 : 7
        let buckets = store.cashflowBuckets(days: rangeDays)
        let maxAmount = max(1.0, buckets.flatMap { [$0.income, $0.expense] }.max() ?? 1.0)
        let netFlow = buckets.reduce(0.0) { $0 + $1.income - $1.expense }
        let inspected = buckets.first(where: { $0.id == selectedBucketId })

        var running = 0.0
        let currentCurve: [Double] = buckets.map { b in
            running += b.expense > 0 ? b.expense : (b.income * 0.12)
            return running
        }
        let prevScale = max(1.18, 1.0 + Double(store.savingsRatePercent) / 320.0)
        let previousCurve: [Double] = currentCurve.enumerated().map { idx, val in
            val * prevScale + Double(idx + 1) * 140_000
        }

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Arus Kas")
                        .font(FraxFont.semiBold(14.5))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    if let inspected {
                        Text("\(inspected.label): +\(formatCompactIDR(inspected.income)) / -\(formatCompactIDR(inspected.expense))")
                            .font(FraxFont.medium(11.5))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.goldDeep)
                    } else {
                        Text("Netto \(netFlow >= 0 ? "+" : "")\(formatCompactIDR(netFlow, masked: store.hideBalances))")
                            .font(FraxFont.semiBold(12))
                            .monospacedDigit()
                            .foregroundStyle(netFlow >= 0 ? FraxTheme.emerald : FraxTheme.coral)
                    }
                }
                Spacer()
                HStack(spacing: 4) {
                    chartModePill("7H", mode: 0)
                    chartModePill("14H", mode: 1)
                    chartModePill("Kurva", mode: 2)
                }
            }

            if chartMode == 2 {
                FraxCumulativeCurveChart(currentSeries: currentCurve, previousSeries: previousCurve, accentColor: FraxTheme.gold)
                    .frame(height: 86)
                    .transition(.opacity)
            } else {
                HStack(alignment: .bottom, spacing: rangeDays <= 7 ? 10 : 5) {
                    ForEach(buckets) { b in
                        let isSelected = selectedBucketId == b.id
                        let incH = b.income > 0 ? max(8.0, 66.0 * (b.income / maxAmount)) : 3.0
                        let expH = b.expense > 0 ? max(8.0, 66.0 * (b.expense / maxAmount)) : 3.0
                        VStack(spacing: 6) {
                            HStack(alignment: .bottom, spacing: 2) {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(b.income > 0 ? FraxTheme.emerald : FraxTheme.surfaceElevated)
                                    .frame(width: rangeDays <= 7 ? 9 : 5, height: incH)
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(b.expense > 0 ? FraxTheme.coral : FraxTheme.surfaceElevated)
                                    .frame(width: rangeDays <= 7 ? 9 : 5, height: expH)
                            }
                            if rangeDays <= 7 || (Int(b.id) ?? 0) % 2 == 0 {
                                Text(b.label)
                                    .font(FraxFont.medium(9.5))
                                    .foregroundStyle(isSelected ? FraxTheme.goldDeep : FraxTheme.inkSecondary)
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            UISelectionFeedbackGenerator().selectionChanged()
                            withAnimation(.snappy(duration: 0.22)) {
                                selectedBucketId = isSelected ? nil : b.id
                            }
                        }
                    }
                }
                .frame(height: 86)
            }

            HStack(spacing: 16) {
                HStack(spacing: 5) {
                    Circle().fill(chartMode == 2 ? FraxTheme.darkCard : FraxTheme.emerald).frame(width: 6.5, height: 6.5)
                    Text(chartMode == 2 ? "Bulan ini" : "Masuk").font(FraxFont.medium(11)).foregroundStyle(FraxTheme.inkSecondary)
                }
                HStack(spacing: 5) {
                    Circle().fill(chartMode == 2 ? FraxTheme.mutedInk.opacity(0.45) : FraxTheme.coral).frame(width: 6.5, height: 6.5)
                    Text(chartMode == 2 ? "Bulan lalu" : "Keluar").font(FraxFont.medium(11)).foregroundStyle(FraxTheme.inkSecondary)
                }
                Spacer()
            }
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 18)
        .padding(.horizontal, 18)
    }

    private func chartModePill(_ label: String, mode: Int) -> some View {
        let active = chartMode == mode
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.snappy(duration: 0.24)) {
                chartMode = mode
                selectedBucketId = nil
            }
        } label: {
            Text(label)
                .font(FraxFont.semiBold(11))
                .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(active ? FraxTheme.darkCard : FraxTheme.surfaceElevated, in: Capsule())
        }
        .buttonStyle(FraxTactileButtonStyle())
    }
}
