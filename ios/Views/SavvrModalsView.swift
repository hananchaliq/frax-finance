import PhotosUI
import SwiftUI

// MARK: - 1. Savvr 3x4 "Lainnya" Drawer — ALL 11 Items Wire to REAL Dedicated Modules!
struct LainnyaBottomDrawer: View {
    var onSelectRoute: (FraxModalRoute) -> Void

    private struct GridAction: Identifiable {
        let id = UUID()
        let title: String
        let icon: String
        let route: FraxModalRoute
    }

    var body: some View {
        let items: [GridAction] = [
            GridAction(title: "Aset", icon: "chart.line.uptrend.xyaxis", route: .assets),
            GridAction(title: "AI Chat", icon: "sparkles", route: .aiChat),
            GridAction(title: "Goals", icon: "target", route: .goals),
            GridAction(title: "Budget", icon: "chart.pie.fill", route: .budget),
            GridAction(title: "Hutang", icon: "creditcard.trianglebadge.exclamationmark", route: .debts),
            GridAction(title: "Cicilan", icon: "calendar.badge.clock", route: .installments),
            GridAction(title: "Kalender", icon: "calendar", route: .kalender),
            GridAction(title: "Langganan", icon: "arrow.triangle.2.circlepath.circle.fill", route: .subscriptions),
            GridAction(title: "Laporan", icon: "chart.bar.fill", route: .laporan),
            GridAction(title: "Koneksi", icon: "antenna.radiowaves.left.and.right", route: .connections),
            GridAction(title: "Pengaturan", icon: "gearshape.fill", route: .settings)
        ]

        let cols = Array(repeating: GridItem(.flexible(), spacing: 14), count: 3)

        VStack(spacing: 22) {
            Capsule()
                .fill(Color.white.opacity(0.24))
                .frame(width: 40, height: 4)
                .padding(.top, 12)

            FraxGlassContainer(spacing: 14) {
                LazyVGrid(columns: cols, spacing: 20) {
                    ForEach(items) { item in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            onSelectRoute(item.route)
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: item.icon)
                                    .font(.system(size: 22, weight: .semibold))
                                    .foregroundStyle(FraxTheme.goldLight)
                                    .frame(width: 58, height: 58)
                                    .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .stroke(FraxTheme.hairline, lineWidth: 0.75)
                                    )

                                Text(item.title)
                                    .font(FraxFont.medium(12))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .lineLimit(1)
                            }
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous)
                    .fill(FraxTheme.surface.opacity(0.92))
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .overlay(
            UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous)
                .stroke(FraxTheme.hairlineStrong, lineWidth: 0.75)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}

// MARK: - 2. Laporan Kesehatan Keuangan (100% Live Computed from All Store Modules!)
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
                                .font(FraxFont.semiBold(15))
                                .foregroundStyle(FraxTheme.goldLight)
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 12)
                    }

                    Text("Laporan")
                        .font(FraxFont.bold(28))
                        .foregroundStyle(FraxTheme.inkPrimary)
                        .padding(.horizontal, 18)

                    // Unified 2-Column Cashflow Summary (1 crisp hairline container)
                    HStack(spacing: 0) {
                        reportSplitCol(icon: "arrow.down.left", color: FraxTheme.emerald, title: "Pemasukan", amount: store.totalIncome)
                        Rectangle().fill(FraxTheme.hairline).frame(width: 0.75, height: 42)
                        reportSplitCol(icon: "arrow.up.right", color: FraxTheme.coral, title: "Pengeluaran", amount: store.totalExpense)
                    }
                    .padding(.vertical, 16)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Skor Kesehatan Keuangan (Real Computed Ring + 5 Live Bars)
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
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 22))
                                .foregroundStyle(FraxTheme.emerald)
                        }

                        HStack(spacing: 18) {
                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.09), lineWidth: 10)
                                Circle()
                                    .trim(from: 0, to: CGFloat(store.financialHealthScore) / 100.0)
                                    .stroke(
                                        store.financialHealthScore >= 80 ? FraxTheme.emerald : FraxTheme.goldLight,
                                        style: StrokeStyle(lineWidth: 10, lineCap: .round)
                                    )
                                    .rotationEffect(.degrees(-90))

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
                            .frame(width: 104, height: 104)

                            VStack(spacing: 10) {
                                scoreBarRow(label: "Tabungan", progress: Double(store.savingsRatePercent) / 100.0, valueText: "\(store.savingsRatePercent)%", tint: FraxTheme.emerald)
                                scoreBarRow(label: "Goals", progress: store.averageGoalProgress, valueText: "\(Int(store.averageGoalProgress * 100))%", tint: FraxTheme.goldLight)
                                scoreBarRow(label: "Budget", progress: store.averageBudgetHealth, valueText: "\(Int(store.averageBudgetHealth * 100))%", tint: FraxTheme.emerald)
                                let debtRatio = store.netWorth > 0 ? (store.totalCreditUsed + store.totalPayableDebt) / store.netWorth : 0
                                scoreBarRow(label: "Hutang", progress: max(0.08, 1.0 - debtRatio), valueText: debtRatio < 0.2 ? "Sehat" : "\(Int(debtRatio * 100))%", tint: debtRatio < 0.2 ? FraxTheme.emerald : FraxTheme.amber)
                                scoreBarRow(label: "Darurat", progress: min(1.0, Double(store.runwayDays) / 365.0), valueText: "\(max(1, store.runwayDays / 30))+ bln", tint: FraxTheme.emerald)
                            }
                        }
                    }
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Peringatan Tagihan
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Peringatan")
                                .font(FraxFont.semiBold(16))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Spacer()
                            Text("\(store.subscriptions.count)")
                                .font(FraxFont.bold(12))
                                .monospacedDigit()
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .frame(width: 24, height: 24)
                                .background(FraxTheme.surfaceElevated, in: Circle())
                        }

                        if let nextSub = store.subscriptions.sorted(by: { $0.billingDay < $1.billingDay }).first {
                            HStack(spacing: 12) {
                                SubscriptionBrandIconView(name: nextSub.name, provider: nextSub.provider, fallbackSymbol: nextSub.sfSymbol, accentHex: nextSub.accentHex, size: 42)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Tagihan Akan Datang")
                                        .font(FraxFont.semiBold(14))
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
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Insight (Real Metrics)
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Insight")
                            .font(FraxFont.semiBold(16))
                            .foregroundStyle(FraxTheme.inkPrimary)

                        insightRow(
                            icon: "chart.line.uptrend.xyaxis",
                            iconColor: FraxTheme.emerald,
                            title: "Portofolio Investasi",
                            badge: String(format: "+%.1f%%", store.totalAssetsROI),
                            badgeColor: FraxTheme.emerald,
                            subtitle: "Total aset investasi \(formatCompactIDR(store.totalAssetsValue)) dari modal \(formatCompactIDR(store.totalAssetsInvested))."
                        )

                        Divider().background(FraxTheme.hairline)

                        insightRow(
                            icon: "shield.lefthalf.filled",
                            iconColor: FraxTheme.goldLight,
                            title: "Surplus Arus Kas",
                            badge: "STABIL",
                            badgeColor: FraxTheme.goldLight,
                            subtitle: "Arus kas bersih \(formatCompactIDR(max(0, store.totalIncome - store.totalExpense))) dengan rasio tabungan \(store.savingsRatePercent)%."
                        )
                    }
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Net Worth
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Net Worth")
                                .font(FraxFont.semiBold(16))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Spacer()
                            Menu {
                                ForEach(["1M", "3M", "6M", "1Y"], id: \.self) { r in Button(r) { netWorthRange = r } }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(netWorthRange).font(FraxFont.bold(12))
                                    Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold))
                                }
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(FraxTheme.surfaceElevated, in: Capsule())
                            }
                        }

                        Text(formatIDR(store.netWorth, masked: store.hideBalances))
                            .font(FraxFont.extraBold(28))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.inkPrimary)
                    }
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 40)
            }
        }
    }

    private func reportSplitCol(icon: String, color: Color, title: String, amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 11, weight: .bold)).foregroundStyle(color)
                Text(title).font(FraxFont.medium(12)).foregroundStyle(FraxTheme.inkSecondary)
            }
            Text(formatIDR(amount, masked: store.hideBalances))
                .font(FraxFont.bold(17)).monospacedDigit().foregroundStyle(FraxTheme.inkPrimary)
                .lineLimit(1).minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
    }

    private func scoreBarRow(label: String, progress: Double, valueText: String, tint: Color) -> some View {
        HStack(spacing: 8) {
            Text(label).font(FraxFont.medium(11)).foregroundStyle(FraxTheme.inkPrimary).frame(width: 58, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule().fill(tint).frame(width: max(6, geo.size.width * min(1, max(0.05, progress))))
                }
            }
            .frame(height: 5)
            Text(valueText).font(FraxFont.medium(10)).monospacedDigit().foregroundStyle(FraxTheme.inkSecondary).frame(width: 48, alignment: .trailing)
        }
    }

    private func insightRow(icon: String, iconColor: Color, title: String, badge: String, badgeColor: Color, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(iconColor)
                .frame(width: 40, height: 40)
                .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(title).font(FraxFont.semiBold(14)).foregroundStyle(FraxTheme.inkPrimary)
                    Text(badge)
                        .font(FraxFont.bold(10))
                        .foregroundStyle(badgeColor)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(badgeColor.opacity(0.14), in: Capsule())
                }
                Text(subtitle).font(FraxFont.regular(12)).foregroundStyle(FraxTheme.inkSecondary)
            }
        }
    }
}

// MARK: - 3. Frax AI Chat Sheet (Zero Emojis, Real Vault Context!)
struct FraxAIChatSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var inputText = ""
    @State private var scanItem: PhotosPickerItem?

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(spacing: 12) {
                    HStack {
                        Spacer()
                        Button("Tutup") { dismiss() }
                            .font(FraxFont.semiBold(15))
                            .foregroundStyle(FraxTheme.goldLight)
                    }

                    HStack(spacing: 12) {
                        Circle()
                            .fill(FraxTheme.goldLight)
                            .frame(width: 40, height: 40)
                            .overlay(Image(systemName: "sparkles").font(.system(size: 18, weight: .bold)).foregroundStyle(FraxTheme.obsidian))

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Frax AI").font(FraxFont.bold(17)).foregroundStyle(FraxTheme.inkPrimary)
                            HStack(spacing: 5) {
                                Circle().fill(FraxTheme.emerald).frame(width: 7, height: 7)
                                Text("Online • Konteks Brankas Aktif").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.inkSecondary)
                            }
                        }

                        Spacer()
                        FraxGlassCircleButton(icon: "square.and.pencil", size: 38, accessibilityLabelText: "Chat Baru") {
                            store.resetChat()
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 14)
                .background(FraxTheme.surface)

                Divider().background(FraxTheme.hairline)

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
                                    .background(
                                        msg.isUser ? FraxTheme.goldLight : FraxTheme.surface,
                                        in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                            .stroke(msg.isUser ? Color.clear : FraxTheme.hairline, lineWidth: 0.75)
                                    )
                                if !msg.isUser { Spacer(minLength: 44) }
                            }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(["Analisa aset saya", "Aman jajan berapa?", "Cek cicilan & hutang", "Progres goals"], id: \.self) { prompt in
                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        store.sendChatMessage(prompt)
                                    } label: {
                                        Text(prompt)
                                            .font(FraxFont.medium(12))
                                            .foregroundStyle(FraxTheme.goldLight)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(FraxTheme.surface, in: Capsule())
                                            .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.32), lineWidth: 0.75))
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                        }
                        .padding(.top, 6)
                    }
                    .padding(18)
                }

                HStack(spacing: 10) {
                    PhotosPicker(selection: $scanItem, matching: .images) {
                        Image(systemName: "doc.viewfinder")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .frame(width: 44, height: 44)
                            .background(FraxTheme.surfaceElevated, in: Circle())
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
                        .background(FraxTheme.surfaceElevated, in: Capsule())
                        .overlay(Capsule().stroke(FraxTheme.hairline, lineWidth: 0.75))

                    Button {
                        guard !inputText.isEmpty else { return }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        store.sendChatMessage(inputText)
                        inputText = ""
                    } label: {
                        Image(systemName: "arrow.up")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(inputText.isEmpty ? FraxTheme.inkSecondary : FraxTheme.obsidian)
                            .frame(width: 44, height: 44)
                            .background(inputText.isEmpty ? FraxTheme.surfaceElevated : FraxTheme.goldLight, in: Circle())
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(FraxTheme.surface)
            }
        }
    }
}

// MARK: - 4. Pengaturan Sheet (Matte OLED + Tactile Liquid Glass Toggles)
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
                            .font(FraxFont.semiBold(15))
                            .foregroundStyle(FraxTheme.goldLight)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)

                    Text("Pengaturan")
                        .font(FraxFont.bold(28))
                        .foregroundStyle(FraxTheme.inkPrimary)
                        .padding(.horizontal, 18)

                    HStack(spacing: 14) {
                        Image("frax_brand_icon")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 52, height: 52)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.14), lineWidth: 0.75))

                        VStack(alignment: .leading, spacing: 3) {
                            Text(store.currentUser?.displayName ?? "Frax Member")
                                .font(FraxFont.bold(17))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("Frax Private Vault • Terenkripsi AES-256")
                                .font(FraxFont.medium(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                        Spacer()
                    }
                    .padding(16)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    HStack(spacing: 12) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(FraxTheme.goldLight)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Backup Brankas Lintas HP")
                                .font(FraxFont.semiBold(14))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("Sinkronisasi API & token FRAX1 iOS ↔ Android.")
                                .font(FraxFont.regular(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                        Spacer()
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { onOpenConnections() }
                        } label: {
                            Text("Kelola")
                                .font(FraxFont.bold(12))
                                .foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }
                    .padding(16)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    settingsSectionHeader("Akun")
                    VStack(spacing: 0) {
                        settingsRow(icon: "person", title: "Nama Profil", trailing: store.currentUser?.displayName ?? "Frax Member")
                        rowDivider
                        settingsRow(icon: "envelope", title: "Email", trailing: store.currentUser?.email ?? "member@frax.app")
                        rowDivider
                        settingsRow(icon: "globe", title: "Bahasa", trailing: "Indonesia")
                        rowDivider
                        settingsRow(icon: "banknote", title: "Mata Uang", trailing: "IDR")
                    }
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    settingsSectionHeader("Keamanan & Privasi")
                    VStack(spacing: 0) {
                        toggleRow(icon: "lock", title: "Aktifkan PIN", isOn: Binding(get: { store.pinEnabled }, set: { store.setPinEnabled($0) }))
                        rowDivider
                        toggleRow(icon: "faceid", title: "Gunakan Face ID / Touch ID", isOn: Binding(get: { store.faceIDEnabled }, set: { store.setFaceIDEnabled($0) }))
                        rowDivider
                        toggleRow(icon: "eye.slash", title: "Sembunyikan Saldo", isOn: Binding(get: { store.hideBalances }, set: { _ in store.toggleHideBalances() }))
                        rowDivider
                        Button {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { onOpenConnections() }
                        } label: {
                            settingsRow(icon: "shield.lefthalf.filled", title: "Koneksi Bank & Token FRAX1", trailing: nil)
                        }
                        .buttonStyle(.plain)
                    }
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    Button {
                        store.logout()
                        dismiss()
                    } label: {
                        Text("Keluar dari Brankas")
                            .font(FraxFont.bold(14))
                            .foregroundStyle(FraxTheme.coral)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .fraxGlassCard(cornerRadius: 18)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 40)
            }
        }
    }

    private func settingsSectionHeader(_ title: String) -> some View {
        Text(title).font(FraxFont.medium(12)).foregroundStyle(FraxTheme.inkSecondary).padding(.horizontal, 22)
    }

    private func toggleRow(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 16)).foregroundStyle(FraxTheme.inkSecondary).frame(width: 24)
            Text(title).font(FraxFont.medium(15)).foregroundStyle(FraxTheme.inkPrimary)
            Spacer()
            FraxLiquidToggle(isOn: isOn)
        }
        .padding(16)
    }

    private func settingsRow(icon: String, title: String, trailing: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 16)).foregroundStyle(FraxTheme.inkSecondary).frame(width: 24)
            Text(title).font(FraxFont.medium(15)).foregroundStyle(FraxTheme.inkPrimary)
            Spacer()
            if let trailing {
                Text(trailing).font(FraxFont.regular(13)).foregroundStyle(FraxTheme.inkSecondary).lineLimit(1)
            }
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(FraxTheme.mutedInk)
        }
        .padding(16)
    }

    private var rowDivider: some View {
        Divider().background(FraxTheme.hairline).padding(.leading, 52)
    }
}
