import PhotosUI
import SwiftUI

// MARK: - 1. Exact Savvr 3x4 "Lainnya" Liquid Glass Bottom Drawer (savvr_06.png)
struct LainnyaBottomDrawer: View {
    var onSelectRoute: (FraxModalRoute) -> Void
    var onSelectWallet: () -> Void

    private struct GridAction: Identifiable {
        let id = UUID()
        let title: String
        let icon: String
        let action: () -> Void
    }

    var body: some View {
        let items: [GridAction] = [
            GridAction(title: "Aset", icon: "chart.line.uptrend.xyaxis", action: onSelectWallet),
            GridAction(title: "AI Chat", icon: "sparkles", action: { onSelectRoute(.aiChat) }),
            GridAction(title: "Goals", icon: "target", action: { onSelectRoute(.laporan) }),
            GridAction(title: "Budget", icon: "chart.pie.fill", action: { onSelectRoute(.laporan) }),
            GridAction(title: "Hutang", icon: "creditcard.trianglebadge.exclamationmark", action: onSelectWallet),
            GridAction(title: "Cicilan", icon: "calendar.badge.clock", action: { onSelectRoute(.kalender) }),
            GridAction(title: "Kalender", icon: "calendar", action: { onSelectRoute(.kalender) }),
            GridAction(title: "Langganan", icon: "arrow.triangle.2.circlepath.circle.fill", action: { onSelectRoute(.subscriptions) }),
            GridAction(title: "Laporan", icon: "chart.bar.fill", action: { onSelectRoute(.laporan) }),
            GridAction(title: "Dukungan", icon: "questionmark.bubble.fill", action: { onSelectRoute(.connections) }),
            GridAction(title: "Pengaturan", icon: "gearshape.fill", action: { onSelectRoute(.settings) })
        ]

        let cols = Array(repeating: GridItem(.flexible(), spacing: 14), count: 3)

        VStack(spacing: 22) {
            Capsule()
                .fill(Color.white.opacity(0.28))
                .frame(width: 42, height: 5)
                .padding(.top, 12)

            LazyVGrid(columns: cols, spacing: 22) {
                ForEach(items) { item in
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        item.action()
                    } label: {
                        VStack(spacing: 10) {
                            Image(systemName: item.icon)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundStyle(FraxTheme.goldLight)
                                .frame(width: 60, height: 60)
                                .background(Color(hex: "1C1F26").opacity(0.95), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(
                                            LinearGradient(colors: [Color.white.opacity(0.18), FraxTheme.goldLight.opacity(0.22)], startPoint: .topLeading, endPoint: .bottomTrailing),
                                            lineWidth: 0.9
                                        )
                                )
                                .shadow(color: .black.opacity(0.35), radius: 8, y: 4)

                            Text(item.title)
                                .font(FraxFont.medium(12))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 34)
        }
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 30, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 30, style: .continuous)
                    .fill(Color(hex: "111317").opacity(0.94))
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .overlay(
            UnevenRoundedRectangle(topLeadingRadius: 30, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 30, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 0.9)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - 2. Exact Savvr "Laporan" Health Score & Insights Sheet (savvr_03.png)
struct LaporanSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss
    var embedded: Bool = false

    @State private var netWorthRange: String = "3M"

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    if !embedded {
                        HStack {
                            Spacer()
                            Button("Tutup") { dismiss() }
                                .font(FraxFont.semiBold(16))
                                .foregroundStyle(FraxTheme.goldLight)
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 12)
                    }

                    Text("Laporan")
                        .font(FraxFont.bold(28))
                        .foregroundStyle(FraxTheme.inkPrimary)
                        .padding(.horizontal, 18)

                    // 2-Column Pemasukan & Pengeluaran Summary Cards
                    HStack(spacing: 12) {
                        summaryMiniCard(icon: "arrow.down.left", color: FraxTheme.emerald, title: "Pemasukan", amount: store.totalIncome)
                        summaryMiniCard(icon: "arrow.up.right", color: FraxTheme.coral, title: "Pengeluaran", amount: store.totalExpense)
                    }
                    .padding(.horizontal, 18)

                    // Exact Savvr "Skor Kesehatan Keuangan" Circular Gauge + 5 Metric Bars
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Skor Kesehatan Keuangan")
                                    .font(FraxFont.medium(13))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                Text(store.financialHealthLabel)
                                    .font(FraxFont.bold(19))
                                    .foregroundStyle(FraxTheme.goldLight)
                            }
                            Spacer()
                            Circle()
                                .fill(Color.white.opacity(0.08))
                                .frame(width: 28, height: 28)
                                .overlay(
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(FraxTheme.emerald)
                                )
                        }

                        HStack(spacing: 18) {
                            // Animated Circular Arc Ring Gauge
                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.1), lineWidth: 11)
                                Circle()
                                    .trim(from: 0, to: CGFloat(store.financialHealthScore) / 100.0)
                                    .stroke(
                                        LinearGradient(colors: [FraxTheme.goldLight, FraxTheme.amber, FraxTheme.emerald], startPoint: .topLeading, endPoint: .bottomTrailing),
                                        style: StrokeStyle(lineWidth: 11, lineCap: .round)
                                    )
                                    .rotationEffect(.degrees(-90))
                                    .shadow(color: FraxTheme.goldLight.opacity(0.35), radius: 6)

                                VStack(spacing: 0) {
                                    Text("\(store.financialHealthScore)")
                                        .font(FraxFont.extraBold(28))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Text("/ 100")
                                        .font(FraxFont.medium(11))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                }
                            }
                            .frame(width: 108, height: 108)

                            // 5 Savvr Breakdown Bars
                            VStack(spacing: 10) {
                                scoreBarRow(label: "Tabungan", progress: Double(store.savingsRatePercent) / 100.0, valueText: "\(store.savingsRatePercent)%", tint: FraxTheme.emerald)
                                scoreBarRow(label: "Goals", progress: 0.92, valueText: "92%", tint: FraxTheme.emerald)
                                scoreBarRow(label: "Budget", progress: 0.78, valueText: "50/30/20", tint: FraxTheme.goldLight)
                                scoreBarRow(label: "Hutang", progress: 0.95, valueText: "Rendah", tint: FraxTheme.emerald)
                                scoreBarRow(label: "Darurat", progress: min(1.0, Double(store.runwayDays) / 365.0), valueText: "\(max(1, store.runwayDays / 30))+ mo", tint: FraxTheme.emerald)
                            }
                        }
                    }
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 22)
                    .padding(.horizontal, 18)

                    // Exact Savvr "Peringatan" Card
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Peringatan")
                                .font(FraxFont.bold(17))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Spacer()
                            Text("\(max(1, store.subscriptions.count))")
                                .font(FraxFont.bold(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .frame(width: 24, height: 24)
                                .background(Color.white.opacity(0.08), in: Circle())
                        }

                        if let nextSub = store.subscriptions.sorted(by: { $0.billingDay < $1.billingDay }).first {
                            HStack(spacing: 12) {
                                SubscriptionBrandIconView(name: nextSub.name, provider: nextSub.provider, fallbackSymbol: nextSub.sfSymbol, accentHex: nextSub.accentHex, size: 42)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Tagihan Akan Datang")
                                        .font(FraxFont.bold(14))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Text("\(nextSub.name): jatuh tempo tgl \(nextSub.billingDay) • \(formatIDR(nextSub.amount))")
                                        .font(FraxFont.regular(12))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                }
                                Spacer()
                            }
                        }
                    }
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 22)
                    .padding(.horizontal, 18)

                    // Exact Savvr "Insight" Card with TINGGI / RENDAH Badges
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Insight")
                            .font(FraxFont.bold(17))
                            .foregroundStyle(FraxTheme.inkPrimary)

                        insightRow(
                            icon: "chart.line.downtrend.xyaxis",
                            iconBg: Color(hex: "1E293B"),
                            iconColor: Color(hex: "60A5FA"),
                            title: "Pengeluaran Terkendali",
                            badge: "TINGGI",
                            badgeColor: FraxTheme.coral,
                            subtitle: "Arus kas bulan ini surplus \(formatCompactIDR(max(0, store.totalIncome - store.totalExpense)))."
                        )

                        Divider().background(Color.white.opacity(0.08))

                        insightRow(
                            icon: "sparkles",
                            iconBg: FraxTheme.gold.opacity(0.18),
                            iconColor: FraxTheme.goldLight,
                            title: "Pengeluaran Konsisten",
                            badge: "RENDAH",
                            badgeColor: FraxTheme.inkSecondary,
                            subtitle: "Kamu mengelola uang dengan disiplin, teruskan!"
                        )
                    }
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 22)
                    .padding(.horizontal, 18)

                    // Exact Savvr "Net Worth" Bottom Card with Range Dropdown
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Net Worth")
                                .font(FraxFont.bold(17))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Spacer()
                            Menu {
                                ForEach(["1M", "3M", "6M", "1Y"], id: \.self) { r in
                                    Button(r) { netWorthRange = r }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(netWorthRange).font(FraxFont.bold(12))
                                    Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold))
                                }
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.white.opacity(0.08), in: Capsule())
                            }
                        }

                        Text(formatIDR(store.totalBalance, masked: store.hideBalances))
                            .font(FraxFont.extraBold(28))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.inkPrimary)
                    }
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 22)
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 40)
            }
        }
    }

    private func summaryMiniCard(icon: String, color: Color, title: String, amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 12, weight: .bold)).foregroundStyle(color)
                Text(title).font(FraxFont.medium(12)).foregroundStyle(FraxTheme.inkSecondary)
            }
            Text(formatIDR(amount, masked: store.hideBalances))
                .font(FraxFont.bold(17))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .fraxGlassCard(cornerRadius: 18)
    }

    private func scoreBarRow(label: String, progress: Double, valueText: String, tint: Color) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(FraxFont.medium(11))
                .foregroundStyle(FraxTheme.inkPrimary)
                .frame(width: 58, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.09))
                    Capsule()
                        .fill(tint)
                        .frame(width: max(6, geo.size.width * min(1, max(0.05, progress))))
                }
            }
            .frame(height: 5)

            Text(valueText)
                .font(FraxFont.medium(10))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkSecondary)
                .frame(width: 48, alignment: .trailing)
        }
    }

    private func insightRow(icon: String, iconBg: Color, iconColor: Color, title: String, badge: String, badgeColor: Color, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(iconColor)
                .frame(width: 42, height: 42)
                .background(iconBg, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(title)
                        .font(FraxFont.bold(14))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    Text(badge)
                        .font(FraxFont.extraBold(9))
                        .foregroundStyle(badgeColor)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(badgeColor.opacity(0.16), in: Capsule())
                }
                Text(subtitle)
                    .font(FraxFont.regular(12))
                    .foregroundStyle(FraxTheme.inkSecondary)
            }
        }
    }
}

// MARK: - 3. Exact Savvr "Frax AI" Full-Screen Chat Sheet (savvr_09.png)
struct FraxAIChatSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var inputText = ""
    @State private var scanItem: PhotosPickerItem?

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 12) {
                    HStack {
                        Spacer()
                        Button("Tutup") { dismiss() }
                            .font(FraxFont.semiBold(16))
                            .foregroundStyle(FraxTheme.goldLight)
                    }

                    HStack(spacing: 12) {
                        Circle()
                            .fill(LinearGradient(colors: [FraxTheme.goldGlow, FraxTheme.goldLight], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 42, height: 42)
                            .overlay(Image(systemName: "sparkles").font(.system(size: 19, weight: .bold)).foregroundStyle(FraxTheme.obsidian))
                            .shadow(color: FraxTheme.goldLight.opacity(0.4), radius: 8)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Frax AI")
                                .font(FraxFont.bold(17))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            HStack(spacing: 5) {
                                Circle().fill(FraxTheme.emerald).frame(width: 7, height: 7)
                                Text("Online")
                                    .font(FraxFont.medium(12))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }
                        }

                        Spacer()

                        FraxGlassCircleButton(icon: "square.and.pencil", size: 38) {
                            store.resetChat()
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 14)
                .background(Color(hex: "121419").opacity(0.95))

                Divider().background(Color.white.opacity(0.08))

                // Chat Thread
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(store.chatMessages) { msg in
                            HStack {
                                if msg.isUser { Spacer(minLength: 44) }
                                Text(msg.text)
                                    .font(msg.isUser ? FraxFont.bold(14) : FraxFont.regular(14))
                                    .foregroundStyle(msg.isUser ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background {
                                        if msg.isUser {
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .fill(LinearGradient(colors: [FraxTheme.goldGlow, FraxTheme.goldLight], startPoint: .topLeading, endPoint: .bottomTrailing))
                                        } else {
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .fill(Color(hex: "1B1E24"))
                                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.1), lineWidth: 0.8))
                                        }
                                    }
                                if !msg.isUser { Spacer(minLength: 44) }
                            }
                        }

                        // Quick Suggestion Chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(["Analisa aset saya", "Aman jajan berapa?", "Cek tagihan terdekat"], id: \.self) { prompt in
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        store.sendChatMessage(prompt)
                                    } label: {
                                        Text(prompt)
                                            .font(FraxFont.medium(12))
                                            .foregroundStyle(FraxTheme.goldLight)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(FraxTheme.gold.opacity(0.14), in: Capsule())
                                            .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.32), lineWidth: 0.8))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.top, 6)
                    }
                    .padding(18)
                }

                // Bottom Input Dock (Exact savvr_09.png: Scan Receipt + Glass Input + Up Arrow)
                HStack(spacing: 10) {
                    PhotosPicker(selection: $scanItem, matching: .images) {
                        Image(systemName: "doc.viewfinder")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .frame(width: 44, height: 44)
                            .background(Color(hex: "1C1F26"), in: Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.12), lineWidth: 0.8))
                    }
                    .onChange(of: scanItem) { _, newItem in
                        Task {
                            guard let data = try? await newItem?.loadTransferable(type: Data.self),
                                  let text = await ReceiptOCRService.extractText(from: data) else { return }
                            if let parsed = EmailMutasiParser.parse(text) {
                                store.ingestParsedMutasi(parsed, rawText: text, source: .ocr)
                                store.sendChatMessage("Scan nota: \(parsed.merchant) \(formatIDR(parsed.amount))")
                            }
                        }
                    }

                    TextField("", text: $inputText, prompt: Text("Tanya soal keuanganmu...").foregroundStyle(FraxTheme.inkSecondary))
                        .font(FraxFont.medium(14))
                        .foregroundStyle(FraxTheme.inkPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color(hex: "1C1F26"), in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.12), lineWidth: 0.8))

                    Button {
                        guard !inputText.isEmpty else { return }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        store.sendChatMessage(inputText)
                        inputText = ""
                    } label: {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(inputText.isEmpty ? FraxTheme.inkSecondary : FraxTheme.obsidian)
                            .frame(width: 44, height: 44)
                            .background(inputText.isEmpty ? Color(hex: "1C1F26") : FraxTheme.goldLight, in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "121419").opacity(0.96))
            }
        }
    }
}

// MARK: - 4. Exact Savvr "Pengaturan" Sheet with Liquid Glass Toggles (savvr_07.png)
struct SettingsSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss
    var onOpenConnections: () -> Void

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        Spacer()
                        Button("Tutup") { dismiss() }
                            .font(FraxFont.semiBold(16))
                            .foregroundStyle(FraxTheme.goldLight)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)

                    Text("Pengaturan")
                        .font(FraxFont.bold(28))
                        .foregroundStyle(FraxTheme.inkPrimary)
                        .padding(.horizontal, 18)

                    // User Profile Liquid Glass Card
                    HStack(spacing: 14) {
                        Image("frax_brand_icon")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 54, height: 54)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(FraxTheme.goldLight.opacity(0.75), lineWidth: 1.5))

                        VStack(alignment: .leading, spacing: 3) {
                            Text(store.currentUser?.displayName ?? "Frax Member")
                                .font(FraxFont.bold(17))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("Frax Vault Pro • Aktif")
                                .font(FraxFont.medium(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(FraxTheme.inkSecondary)
                    }
                    .padding(16)
                    .fraxGlassCard(cornerRadius: 22)
                    .padding(.horizontal, 18)

                    // Security / Vault Sync Alert Card (Exact Savvr coral-tinted banner!)
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(FraxTheme.coral)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Backup Brankas Lintas HP")
                                .font(FraxFont.bold(13))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("Koneksi API & token FRAX1 terenkripsi AES-256.")
                                .font(FraxFont.regular(11))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                        Spacer()
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                onOpenConnections()
                            }
                        } label: {
                            Text("Kelola")
                                .font(FraxFont.bold(12))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(FraxTheme.coral, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(16)
                    .background(FraxTheme.coral.opacity(0.14), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(FraxTheme.coral.opacity(0.35), lineWidth: 0.9))
                    .padding(.horizontal, 18)

                    // Akun Section
                    settingsSectionHeader("Akun")
                    VStack(spacing: 0) {
                        settingsRow(icon: "person.circle", title: "Profil Saya", trailing: nil)
                        rowDivider
                        settingsRow(icon: "envelope", title: "Email", trailing: store.currentUser?.email ?? "member@frax.app")
                        rowDivider
                        settingsRow(icon: "globe", title: "Bahasa", trailing: "Indonesia")
                        rowDivider
                        settingsRow(icon: "dollarsign.circle", title: "Mata Uang", trailing: "IDR")
                    }
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Keamanan Section with iOS Liquid Glass Toggles!
                    settingsSectionHeader("Keamanan")
                    VStack(spacing: 0) {
                        HStack {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .frame(width: 26)
                            Text("Aktifkan PIN")
                                .font(FraxFont.medium(15))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Spacer()
                            FraxLiquidToggle(isOn: Binding(
                                get: { store.pinEnabled },
                                set: { store.setPinEnabled($0) }
                            ))
                        }
                        .padding(16)

                        rowDivider

                        HStack {
                            Image(systemName: "faceid")
                                .font(.system(size: 16))
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .frame(width: 26)
                            Text("Gunakan Face ID / Touch ID")
                                .font(FraxFont.medium(15))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Spacer()
                            FraxLiquidToggle(isOn: Binding(
                                get: { store.faceIDEnabled },
                                set: { store.setFaceIDEnabled($0) }
                            ))
                        }
                        .padding(16)

                        rowDivider

                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { onOpenConnections() }
                        } label: {
                            settingsRow(icon: "shield.lefthalf.filled", title: "Privasi, Auto-Detect & Data", trailing: nil)
                        }
                        .buttonStyle(.plain)
                    }
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Logout CTA
                    Button {
                        store.logout()
                        dismiss()
                    } label: {
                        Text("Keluar dari Brankas")
                            .font(FraxFont.bold(14))
                            .foregroundStyle(FraxTheme.coral)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .fraxGlassCard(cornerRadius: 18)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 40)
            }
        }
    }

    private func settingsSectionHeader(_ title: String) -> some View {
        Text(title)
            .font(FraxFont.medium(13))
            .foregroundStyle(FraxTheme.inkSecondary)
            .padding(.horizontal, 22)
    }

    private func settingsRow(icon: String, title: String, trailing: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(FraxTheme.inkSecondary)
                .frame(width: 26)
            Text(title)
                .font(FraxFont.medium(15))
                .foregroundStyle(FraxTheme.inkPrimary)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(FraxFont.regular(13))
                    .foregroundStyle(FraxTheme.inkSecondary)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(FraxTheme.inkSecondary.opacity(0.6))
        }
        .padding(16)
    }

    private var rowDivider: some View {
        Divider().background(Color.white.opacity(0.08)).padding(.leading, 54)
    }
}
