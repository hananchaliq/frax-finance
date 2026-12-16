import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: FraxStore

    var onOpenSearch: () -> Void
    var onOpenNotifications: () -> Void
    var onOpenConnections: () -> Void
    var onOpenSettings: () -> Void
    var onOpenLaporan: () -> Void

    @State private var heroPage: Int = 0

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            // Subtle luxury top ambient glow
            RadialGradient(
                colors: [FraxTheme.gold.opacity(0.08), Color.clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 340
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // 1. Exact Savvr Top Header: "Halo, 👋 / Selamat datang" + 5 Liquid Glass Circular Action Buttons
                    HStack(alignment: .center, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Halo, 👋")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(FraxTheme.inkSecondary)
                            Text("Selamat\ndatang")
                                .font(FraxFont.bold(22))
                                .lineSpacing(-2)
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 4)

                        FraxGlassContainer(spacing: 6) {
                            HStack(spacing: 7) {
                                FraxGlassCircleButton(icon: "magnifyingglass", size: 37, action: onOpenSearch)
                                FraxGlassCircleButton(icon: store.hideBalances ? "eye.slash" : "eye", size: 37) {
                                    store.toggleHideBalances()
                                }
                                FraxGlassCircleButton(icon: "bell.fill", size: 37, action: onOpenNotifications)
                                FraxGlassCircleButton(icon: "slider.horizontal.3", size: 37, action: onOpenConnections)
                                FraxGlassCircleButton(icon: "rectangle.portrait.and.arrow.right", size: 37, action: onOpenSettings)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    // 2. Exact Savvr Hero Swipeable Carousel ("Total Aset" + Tier Badge + Gradient Progress Bar)
                    VStack(spacing: 12) {
                        TabView(selection: $heroPage) {
                            totalAssetHeroCard.tag(0)
                            safeToSpendHeroCard.tag(1)
                            subscriptionHeroCard.tag(2)
                            creditLimitHeroCard.tag(3)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        .frame(height: 176)

                        // Exact Savvr 4-dot Carousel Indicator (elongated active Gold pill + 3 dots)
                        HStack(spacing: 6) {
                            ForEach(0..<4, id: \.self) { idx in
                                Capsule()
                                    .fill(heroPage == idx ? FraxTheme.goldLight : Color.white.opacity(0.2))
                                    .frame(width: heroPage == idx ? 22 : 6, height: 5)
                                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: heroPage)
                            }
                        }
                    }

                    // 3. Exact Savvr "Financial Forecasting" Liquid Glass Card (Sisa Runway + Burn Harian + Green Bar)
                    Button(action: onOpenLaporan) {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                HStack(spacing: 8) {
                                    Image(systemName: "chart.line.uptrend.xyaxis")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(FraxTheme.goldLight)
                                    Text("Financial Forecasting")
                                        .font(FraxFont.bold(16))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                }
                                Spacer()
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.shield.fill")
                                        .font(.system(size: 11))
                                    Text("Aman")
                                        .font(FraxFont.bold(11))
                                }
                                .foregroundStyle(FraxTheme.emerald)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(FraxTheme.emerald.opacity(0.15), in: Capsule())
                                .overlay(Capsule().stroke(FraxTheme.emerald.opacity(0.35), lineWidth: 0.8))
                            }

                            HStack(alignment: .bottom) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Sisa Runway")
                                        .font(FraxFont.medium(12))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                    Text("\(store.runwayDays.formatted()) hari")
                                        .font(FraxFont.extraBold(26))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.inkPrimary)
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

                            // Glowing Emerald Runway Bar
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.white.opacity(0.08))
                                    Capsule()
                                        .fill(LinearGradient(colors: [Color(hex: "16A34A"), FraxTheme.emerald], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: geo.size.width * min(1.0, max(0.18, Double(store.runwayDays) / 365.0)))
                                        .shadow(color: FraxTheme.emerald.opacity(0.45), radius: 6, y: 1)
                                }
                            }
                            .frame(height: 8)
                        }
                        .padding(18)
                        .fraxGlassCard(cornerRadius: 22)
                        .padding(.horizontal, 18)
                    }
                    .buttonStyle(.plain)

                    // 4. Exact Savvr 3-Column Liquid Glass Metric Tiles (Pemasukan | Pengeluaran | Tabungan)
                    HStack(spacing: 10) {
                        metricMiniTile(
                            icon: "arrow.down.left",
                            iconColor: FraxTheme.emerald,
                            label: "Pemasukan",
                            value: formatCompactIDR(store.totalIncome, masked: store.hideBalances)
                        )
                        metricMiniTile(
                            icon: "arrow.up.right",
                            iconColor: FraxTheme.coral,
                            label: "Pengeluaran",
                            value: "-\(formatCompactIDR(store.totalExpense, masked: store.hideBalances))"
                        )
                        metricMiniTile(
                            icon: "leaf.fill",
                            iconColor: FraxTheme.goldLight,
                            label: "Tabungan",
                            value: "\(store.savingsRatePercent)%"
                        )
                    }
                    .padding(.horizontal, 18)

                    // 5. Exact Savvr "Pemasukan vs Pengeluaran (30 hari)" Liquid Glass Chart Card
                    Button(action: onOpenLaporan) {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("Pemasukan vs Pengeluaran")
                                    .font(FraxFont.bold(15))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Spacer()
                                Text("30 hari")
                                    .font(FraxFont.medium(12))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }

                            // Clean visual cashflow comparison bars (7-bar luxury chart)
                            HStack(alignment: .bottom, spacing: 10) {
                                let bars: [(String, CGFloat, CGFloat)] = [
                                    ("M1", 0.72, 0.25), ("M2", 0.48, 0.35), ("M3", 0.92, 0.22),
                                    ("M4", 0.60, 0.40), ("M5", 0.85, 0.28), ("M6", 0.55, 0.18), ("Now", 0.96, 0.16)
                                ]
                                ForEach(bars, id: \.0) { item in
                                    VStack(spacing: 6) {
                                        HStack(alignment: .bottom, spacing: 3) {
                                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                .fill(LinearGradient(colors: [FraxTheme.emerald, FraxTheme.emerald.opacity(0.65)], startPoint: .top, endPoint: .bottom))
                                                .frame(width: 9, height: max(8, 62 * item.1))
                                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                                .fill(LinearGradient(colors: [FraxTheme.goldLight, FraxTheme.coral.opacity(0.85)], startPoint: .top, endPoint: .bottom))
                                                .frame(width: 9, height: max(6, 62 * item.2))
                                        }
                                        Text(item.0)
                                            .font(FraxFont.medium(10))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                }
                            }
                            .frame(height: 82)
                        }
                        .padding(18)
                        .fraxGlassCard(cornerRadius: 22)
                        .padding(.horizontal, 18)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 118)
            }
        }
    }

    private var totalAssetHeroCard: some View {
        let tier = store.wealthTierInfo
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 7) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(FraxTheme.goldLight)
                    Text("Total Aset")
                        .font(FraxFont.medium(13))
                        .foregroundStyle(FraxTheme.inkSecondary)
                }
                Spacer()
                HStack(spacing: 5) {
                    Text("🚀")
                        .font(.system(size: 11))
                    Text(tier.badge)
                        .font(FraxFont.bold(11))
                        .foregroundStyle(FraxTheme.goldGlow)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(FraxTheme.gold.opacity(0.16), in: Capsule())
                .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.42), lineWidth: 0.9))
            }

            Text(formatIDR(store.totalBalance, masked: store.hideBalances))
                .font(FraxFont.extraBold(34))
                .monospacedDigit()
                .foregroundStyle(
                    LinearGradient(
                        colors: [FraxTheme.goldGlow, FraxTheme.goldLight, FraxTheme.roseShimmer.opacity(0.92)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .minimumScaleFactor(0.65)
                .lineLimit(1)

            // Wealth Tier Progress Bar with glowing tip (exact Savvr signature!)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [FraxTheme.roseShimmer, FraxTheme.goldLight, FraxTheme.goldGlow],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(22, geo.size.width * tier.progress))
                        .shadow(color: FraxTheme.goldLight.opacity(0.45), radius: 6, y: 0)
                }
            }
            .frame(height: 10)

            HStack {
                Text(tier.startLabel)
                    .font(FraxFont.medium(11))
                    .foregroundStyle(FraxTheme.inkSecondary)
                Spacer()
                Text(tier.remainingLabel)
                    .font(FraxFont.semiBold(11))
                    .foregroundStyle(FraxTheme.inkPrimary.opacity(0.9))
                Spacer()
                HStack(spacing: 4) {
                    Text("💰")
                        .font(.system(size: 11))
                    Text(tier.nextTier)
                        .font(FraxFont.bold(11))
                        .foregroundStyle(FraxTheme.goldLight)
                }
            }
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 24, glow: FraxTheme.goldLight)
        .padding(.horizontal, 18)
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
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(FraxTheme.goldLight, in: Capsule())
            }
            Text(formatIDR(store.dailySafeToSpend, masked: store.hideBalances))
                .font(FraxFont.extraBold(34))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.emerald)
                .minimumScaleFactor(0.7).lineLimit(1)
            Spacer(minLength: 4)
            Text("Sisa dana aman dibelanjakan hari ini setelah mengamankan seluruh tagihan rutin bulanan.")
                .font(FraxFont.regular(12))
                .foregroundStyle(FraxTheme.inkSecondary)
                .lineLimit(2)
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 24, glow: FraxTheme.emerald)
        .padding(.horizontal, 18)
    }

    private var subscriptionHeroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Tagihan & Langganan", systemImage: "calendar.badge.clock")
                    .font(FraxFont.medium(13))
                    .foregroundStyle(FraxTheme.inkSecondary)
                Spacer()
                Text("\(store.subscriptions.count) Aktif")
                    .font(FraxFont.bold(11))
                    .foregroundStyle(FraxTheme.goldGlow)
                    .padding(.horizontal, 10).padding(.vertical, 4)
                    .background(FraxTheme.gold.opacity(0.16), in: Capsule())
            }
            Text(formatIDR(store.monthlySubscriptionTotal, masked: store.hideBalances))
                .font(FraxFont.extraBold(34))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkPrimary)
            Spacer(minLength: 4)
            Text("Pengingat H-1 otomatis aktif untuk ChatGPT, Netflix, PLN & Spotify.")
                .font(FraxFont.regular(12))
                .foregroundStyle(FraxTheme.inkSecondary)
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 24, glow: FraxTheme.gold)
        .padding(.horizontal, 18)
    }

    private var creditLimitHeroCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Limit Kartu Kredit Tersedia", systemImage: "creditcard.fill")
                .font(FraxFont.medium(13))
                .foregroundStyle(FraxTheme.inkSecondary)
            Text(formatIDR(max(0, store.totalCreditLimit - store.totalCreditUsed), masked: store.hideBalances))
                .font(FraxFont.extraBold(34))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkPrimary)
                .minimumScaleFactor(0.7).lineLimit(1)
            Spacer(minLength: 4)
            Text("Terpakai \(formatCompactIDR(store.totalCreditUsed)) dari total limit \(formatCompactIDR(store.totalCreditLimit)).")
                .font(FraxFont.regular(12))
                .foregroundStyle(FraxTheme.inkSecondary)
        }
        .padding(18)
        .fraxGlassCard(cornerRadius: 24, glow: Color(hex: "3B82F6"))
        .padding(.horizontal, 18)
    }

    private func metricMiniTile(icon: String, iconColor: Color, label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(iconColor)
                Text(label)
                    .font(FraxFont.medium(11))
                    .foregroundStyle(FraxTheme.inkSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            Text(value)
                .font(FraxFont.extraBold(17))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .fraxGlassCard(cornerRadius: 18)
    }
}
