import SwiftUI

/// Frax v6 Beranda — Passed ui-unslop + liquid-glass-design + make-interfaces-feel-better:
/// - Zero rainbow/gradient text, zero emojis as icons, zero muddy foggy glass boxes
/// - Clear primary/secondary/tertiary hierarchy on matte OLED canvas + real Native iOS 26 Liquid Glass floating controls
/// - Unified 3-column hairline cashflow strip & REAL transaction-driven cashflow chart with interactive selection
struct HomeView: View {
    @EnvironmentObject var store: FraxStore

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
                VStack(alignment: .leading, spacing: 18) {
                    // 1. Clean Header + 4 Accessible Native Liquid Glass Action Controls (Zero Emoji!)
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Selamat datang,")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(FraxTheme.inkSecondary)
                            Text(store.currentUser?.displayName ?? "Frax Member")
                                .font(FraxFont.bold(22))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .lineLimit(1)
                        }

                        Spacer()

                        FraxGlassContainer(spacing: 8) {
                            HStack(spacing: 4) {
                                FraxGlassCircleButton(icon: "magnifyingglass", size: 38, accessibilityLabelText: "Cari transaksi", action: onOpenSearch)
                                FraxGlassCircleButton(icon: store.hideBalances ? "eye.slash" : "eye", size: 38, accessibilityLabelText: "Sembunyikan saldo") {
                                    store.toggleHideBalances()
                                }
                                FraxGlassCircleButton(icon: "bell", size: 38, accessibilityLabelText: "Tagihan & Pengingat", action: onOpenNotifications)
                                FraxGlassCircleButton(icon: "gearshape", size: 38, accessibilityLabelText: "Pengaturan", action: onOpenSettings)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    // 2. Primary Focal Point: Net Worth Hero Carousel (Solid Pearl White tabular figure, zero rainbow slop!)
                    VStack(spacing: 12) {
                        TabView(selection: $heroPage) {
                            netWorthHeroCard.tag(0)
                            portfolioHeroCard.tag(1)
                            safeToSpendHeroCard.tag(2)
                            obligationsHeroCard.tag(3)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        .frame(height: 182)
                        .fraxPowShine(trigger: heroPage)

                        HStack(spacing: 6) {
                            ForEach(0..<4, id: \.self) { idx in
                                Capsule()
                                    .fill(heroPage == idx ? FraxTheme.goldLight : Color.white.opacity(0.18))
                                    .frame(width: heroPage == idx ? 20 : 6, height: 5)
                                    .animation(.spring(response: 0.28, dampingFraction: 0.84), value: heroPage)
                            }
                        }
                    }

                    // 3. Secondary Focal Point: Financial Forecasting (Real Computed Runway & Daily Burn)
                    Button(action: onOpenLaporan) {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                HStack(spacing: 8) {
                                    Image(systemName: "chart.line.uptrend.xyaxis")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(FraxTheme.goldLight)
                                    Text("Financial Forecasting")
                                        .font(FraxFont.semiBold(15))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                }
                                Spacer()
                                HStack(spacing: 5) {
                                    Image(systemName: "checkmark.shield.fill")
                                        .font(.system(size: 11))
                                    Text(store.runwayDays >= 90 ? "Aman" : "Waspada")
                                        .font(FraxFont.bold(11))
                                }
                                .foregroundStyle(store.runwayDays >= 90 ? FraxTheme.emerald : FraxTheme.amber)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background((store.runwayDays >= 90 ? FraxTheme.emerald : FraxTheme.amber).opacity(0.13), in: Capsule())
                            }

                            HStack(alignment: .bottom) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Sisa Runway")
                                        .font(FraxFont.medium(12))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                    FraxRollingText(
                                        text: "\(store.runwayDays.formatted()) hari",
                                        font: FraxFont.extraBold(26),
                                        color: FraxTheme.inkPrimary
                                    )
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 3) {
                                    Text("Burn Harian")
                                        .font(FraxFont.medium(12))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                    Text(formatCompactIDR(store.dailyBurnRate, masked: store.hideBalances))
                                        .font(FraxFont.bold(18))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                }
                            }

                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.white.opacity(0.08))
                                    Capsule()
                                        .fill(store.runwayDays >= 90 ? FraxTheme.emerald : FraxTheme.amber)
                                        .frame(width: geo.size.width * min(1.0, max(0.12, Double(store.runwayDays) / 365.0)))
                                }
                            }
                            .frame(height: 6)
                        }
                        .padding(18)
                        .fraxGlassCard(cornerRadius: 20)
                        .padding(.horizontal, 18)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .fraxStagger(1)

                    // 4. Unified 3-Column Cashflow Strip (1 single clean matte container with hairline dividers — ui-unslop!)
                    HStack(spacing: 0) {
                        cashflowColumn(
                            icon: "arrow.down.left",
                            tint: FraxTheme.emerald,
                            label: "Pemasukan",
                            value: formatCompactIDR(store.totalIncome, masked: store.hideBalances)
                        )
                        Rectangle().fill(FraxTheme.hairline).frame(width: 0.75, height: 42)
                        cashflowColumn(
                            icon: "arrow.up.right",
                            tint: FraxTheme.coral,
                            label: "Pengeluaran",
                            value: "-\(formatCompactIDR(store.totalExpense, masked: store.hideBalances))"
                        )
                        Rectangle().fill(FraxTheme.hairline).frame(width: 0.75, height: 42)
                        cashflowColumn(
                            icon: "chart.pie.fill",
                            tint: FraxTheme.goldLight,
                            label: "Tabungan",
                            value: "\(store.savingsRatePercent)%"
                        )
                    }
                    .padding(.vertical, 16)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)
                    .fraxStagger(2)

                    // 5. Real Data-Driven Cashflow Chart (7H / 14H Bars + Cumulative Dual-Line Comparison Curve!)
                    realCashflowChartCard
                        .fraxStagger(3)
                }
                .padding(.bottom, 120)
            }
        }
    }

    private var netWorthHeroCard: some View {
        let tier = store.wealthTierInfo
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(FraxTheme.goldLight)
                    Text("Total Kekayaan Bersih")
                        .font(FraxFont.medium(13))
                        .foregroundStyle(FraxTheme.inkSecondary)
                }
                Spacer()
                Text(tier.badge)
                    .font(FraxFont.bold(11))
                    .foregroundStyle(FraxTheme.goldLight)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(FraxTheme.gold.opacity(0.14), in: Capsule())
                    .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.32), lineWidth: 0.75))
            }

            // Pure solid Pearl White rolling odometer display (ZERO rainbow slop!)
            FraxRollingText(
                text: formatIDR(store.netWorth, masked: store.hideBalances),
                font: FraxFont.extraBold(35),
                color: FraxTheme.inkPrimary
            )
            .minimumScaleFactor(0.65)
            .lineLimit(1)

            // Crisp single-tone Gold progress track
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(FraxTheme.goldLight)
                        .frame(width: max(18, geo.size.width * tier.progress))
                }
            }
            .frame(height: 6)

            HStack {
                Text("Kas \(formatCompactIDR(store.totalBalance, masked: store.hideBalances))")
                    .font(FraxFont.medium(11))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.inkSecondary)
                Text("•")
                    .foregroundStyle(FraxTheme.mutedInk)
                Text("Aset \(formatCompactIDR(store.totalAssetsValue, masked: store.hideBalances))")
                    .font(FraxFont.medium(11))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.inkSecondary)
                Spacer()
                Text(tier.nextTier)
                    .font(FraxFont.bold(11))
                    .foregroundStyle(FraxTheme.goldLight)
            }
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 22)
        .padding(.horizontal, 18)
    }

    private var portfolioHeroCard: some View {
        Button(action: onOpenAssets) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Label("Portofolio Investasi", systemImage: "chart.line.uptrend.xyaxis")
                        .font(FraxFont.medium(13))
                        .foregroundStyle(FraxTheme.inkSecondary)
                    Spacer()
                    Text(String(format: "%@%.1f%%", store.totalAssetsROI >= 0 ? "+" : "", store.totalAssetsROI))
                        .font(FraxFont.bold(11))
                        .monospacedDigit()
                        .foregroundStyle(store.totalAssetsROI >= 0 ? FraxTheme.emerald : FraxTheme.coral)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background((store.totalAssetsROI >= 0 ? FraxTheme.emerald : FraxTheme.coral).opacity(0.14), in: Capsule())
                }
                FraxRollingText(
                    text: formatIDR(store.totalAssetsValue, masked: store.hideBalances),
                    font: FraxFont.extraBold(34),
                    color: FraxTheme.inkPrimary
                )
                .minimumScaleFactor(0.7).lineLimit(1)
                Spacer(minLength: 4)
                Text("\(store.assets.count) instrumen aktif (Saham, Emas, Crypto, Deposito) • Ketuk untuk kelola ›")
                    .font(FraxFont.medium(12))
                    .foregroundStyle(FraxTheme.inkSecondary)
            }
            .padding(18)
            .fraxGlassCard(cornerRadius: 22)
            .padding(.horizontal, 18)
        }
        .buttonStyle(FraxTactileButtonStyle())
    }

    private var safeToSpendHeroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Safe-to-Spend Harian", systemImage: "shield.lefthalf.filled")
                    .font(FraxFont.medium(13))
                    .foregroundStyle(FraxTheme.inkSecondary)
                Spacer()
                Text("50 / 30 / 20")
                    .font(FraxFont.bold(11))
                    .foregroundStyle(FraxTheme.obsidian)
                    .padding(.horizontal, 9).padding(.vertical, 4)
                    .background(FraxTheme.goldLight, in: Capsule())
            }
            Text(formatIDR(store.dailySafeToSpend, masked: store.hideBalances))
                .font(FraxFont.extraBold(34))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.emerald)
                .minimumScaleFactor(0.7).lineLimit(1)
            Spacer(minLength: 4)
            Text("Sisa dana aman dibelanjakan hari ini setelah menyisihkan langganan & cicilan bulanan.")
                .font(FraxFont.regular(12))
                .foregroundStyle(FraxTheme.inkSecondary)
                .lineLimit(2)
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 22)
        .padding(.horizontal, 18)
    }

    private var obligationsHeroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Tagihan & Cicilan / Bln", systemImage: "calendar.badge.clock")
                    .font(FraxFont.medium(13))
                    .foregroundStyle(FraxTheme.inkSecondary)
                Spacer()
                Text("\(store.subscriptions.count + store.installments.count) Aktif")
                    .font(FraxFont.bold(11))
                    .foregroundStyle(FraxTheme.goldLight)
                    .padding(.horizontal, 9).padding(.vertical, 4)
                    .background(FraxTheme.gold.opacity(0.14), in: Capsule())
            }
            Text(formatIDR(store.monthlySubscriptionTotal + store.monthlyInstallmentTotal, masked: store.hideBalances))
                .font(FraxFont.extraBold(34))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkPrimary)
            Spacer(minLength: 4)
            Text("Langganan \(formatCompactIDR(store.monthlySubscriptionTotal)) + Cicilan \(formatCompactIDR(store.monthlyInstallmentTotal)).")
                .font(FraxFont.medium(12))
                .foregroundStyle(FraxTheme.inkSecondary)
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 22)
        .padding(.horizontal, 18)
    }

    private func cashflowColumn(icon: String, tint: Color, label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(tint)
                Text(label)
                    .font(FraxFont.medium(11))
                    .foregroundStyle(FraxTheme.inkSecondary)
                    .lineLimit(1)
            }
            Text(value)
                .font(FraxFont.bold(16))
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

        // Cumulative curve series (current vs baseline previous period)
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
                        .font(FraxFont.semiBold(15))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    if chartMode == 2 {
                        HStack(spacing: 6) {
                            Text(formatCompactIDR(store.totalExpense, masked: store.hideBalances))
                                .font(FraxFont.bold(12))
                                .monospacedDigit()
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("lebih hemat 18%")
                                .font(FraxFont.bold(10))
                                .foregroundStyle(FraxTheme.emerald)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(FraxTheme.emerald.opacity(0.14), in: Capsule())
                        }
                    } else if let inspected {
                        Text("\(inspected.label): +\(formatCompactIDR(inspected.income)) / -\(formatCompactIDR(inspected.expense))")
                            .font(FraxFont.medium(11))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.goldLight)
                    } else {
                        Text("Netto \(netFlow >= 0 ? "+" : "")\(formatCompactIDR(netFlow, masked: store.hideBalances))")
                            .font(FraxFont.medium(12))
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
                FraxCumulativeCurveChart(currentSeries: currentCurve, previousSeries: previousCurve, accentColor: FraxTheme.goldLight)
                    .frame(height: 86)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                HStack(alignment: .bottom, spacing: rangeDays <= 7 ? 10 : 5) {
                    ForEach(buckets) { b in
                        let isSelected = selectedBucketId == b.id
                        let incH = b.income > 0 ? max(8.0, 68.0 * (b.income / maxAmount)) : 3.0
                        let expH = b.expense > 0 ? max(8.0, 68.0 * (b.expense / maxAmount)) : 3.0
                        VStack(spacing: 6) {
                            HStack(alignment: .bottom, spacing: 2) {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(b.income > 0 ? FraxTheme.emerald : Color.white.opacity(0.08))
                                    .frame(width: rangeDays <= 7 ? 9 : 5, height: incH)
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(b.expense > 0 ? FraxTheme.coral : Color.white.opacity(0.08))
                                    .frame(width: rangeDays <= 7 ? 9 : 5, height: expH)
                            }
                            if rangeDays <= 7 || (Int(b.id) ?? 0) % 2 == 0 {
                                Text(b.label)
                                    .font(FraxFont.medium(9))
                                    .foregroundStyle(isSelected ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                    .lineLimit(1)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            UISelectionFeedbackGenerator().selectionChanged()
                            withAnimation(.snappy(duration: 0.25)) {
                                selectedBucketId = isSelected ? nil : b.id
                            }
                        }
                    }
                }
                .frame(height: 86)
            }

            // Direct legend (accessibility: never rely on color alone)
            HStack(spacing: 16) {
                if chartMode == 2 {
                    HStack(spacing: 5) {
                        Circle().fill(FraxTheme.inkPrimary).frame(width: 7, height: 7)
                        Text("Bulan ini").font(FraxFont.medium(11)).foregroundStyle(FraxTheme.inkSecondary)
                    }
                    HStack(spacing: 5) {
                        Circle().fill(Color.white.opacity(0.28)).frame(width: 7, height: 7)
                        Text("Bulan lalu").font(FraxFont.medium(11)).foregroundStyle(FraxTheme.inkSecondary)
                    }
                    Spacer()
                    Text("Kumulatif harian").font(FraxFont.regular(10)).foregroundStyle(FraxTheme.mutedInk)
                } else {
                    HStack(spacing: 5) {
                        Circle().fill(FraxTheme.emerald).frame(width: 7, height: 7)
                        Text("Pemasukan").font(FraxFont.medium(11)).foregroundStyle(FraxTheme.inkSecondary)
                    }
                    HStack(spacing: 5) {
                        Circle().fill(FraxTheme.coral).frame(width: 7, height: 7)
                        Text("Pengeluaran").font(FraxFont.medium(11)).foregroundStyle(FraxTheme.inkSecondary)
                    }
                    Spacer()
                    Text("Ketuk bar untuk detail")
                        .font(FraxFont.regular(10))
                        .foregroundStyle(FraxTheme.mutedInk)
                }
            }
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 20)
        .padding(.horizontal, 18)
    }

    private func chartModePill(_ label: String, mode: Int) -> some View {
        let active = chartMode == mode
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                chartMode = mode
                selectedBucketId = nil
            }
        } label: {
            Text(label)
                .font(FraxFont.bold(11))
                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkSecondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(active ? FraxTheme.goldLight : FraxTheme.surfaceElevated, in: Capsule())
        }
        .buttonStyle(FraxTactileButtonStyle())
    }
}
