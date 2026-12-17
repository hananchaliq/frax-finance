import PhotosUI
import SwiftUI

// MARK: - 1. Interactive Finger-Scrubbable Card Back (Inspired by Video 1 00:11 -> 00:18!)
/// - EXACT SAME FIXED HEIGHT (`FRAX_CARD_HEIGHT = 208pt`) as the Card Front — ZERO resize jump on 180° flip!
/// - Drag finger horizontally across the trend line chart to scrub day-by-day balances & cashflows at 120fps!
/// - Tiny discreet Edit pencil button on corner directly enters Edit Mode.
struct CardBackAnalyticsView: View {
    let account: WalletAccount
    let metrics: AccountCardMetrics
    let masked: Bool
    var cardHeight: CGFloat = FRAX_CARD_HEIGHT
    var sheenOffset: CGFloat = 0
    var includeThickness: Bool = true
    var onEditCard: (() -> Void)? = nil

    @State private var scrubIndex: Int? = nil

    private var resolvedAsset: String {
        account.finish.overrideAssetName ?? account.assetName
    }

    private var dailySeries: [(label: String, balance: Double, income: Double, expense: Double)] {
        let buckets = metrics.dailyBuckets
        guard !buckets.isEmpty else { return [("Hari ini", account.balance, 0, 0)] }
        // Reconstruct rolling historical balance backward from current balance
        var balances = Array(repeating: account.balance, count: buckets.count)
        var running = account.balance
        for i in stride(from: buckets.count - 1, through: 1, by: -1) {
            let delta = buckets[i].income - buckets[i].expense
            running = max(0, running - delta)
            balances[i - 1] = running
        }
        return buckets.enumerated().map { idx, b in
            (b.label, balances[idx], b.income, b.expense)
        }
    }

    var body: some View {
        let series = dailySeries
        let activeIdx = scrubIndex ?? max(0, series.count - 1)
        let activePoint = series[min(activeIdx, series.count - 1)]
        let netDelta = metrics.totalIncome - metrics.totalExpense
        let baseBal = max(1, account.balance - netDelta)
        let pctChange = Int(round((netDelta / baseBal) * 100))

        VStack(alignment: .leading, spacing: 0) {
            // Top Row: Institution + Discreet Edit Pencil Icon
            HStack(alignment: .center) {
                HStack(spacing: 6) {
                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(FraxTheme.goldLight)
                    Text(account.institution)
                        .font(FraxFont.semiBold(11.5))
                        .foregroundStyle(Color.white.opacity(0.90))
                        .lineLimit(1)
                }
                Spacer()
                if let onEditCard {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onEditCard()
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.92))
                            .frame(width: 26, height: 26)
                            .background(.black.opacity(0.38), in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.24), lineWidth: 0.7))
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .accessibilityLabel("Edit Kartu")
                }
            }

            // Middle Header: Date Label + Live Scrubbed Balance + % Change Pill
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(scrubIndex == nil ? "Saldo hari ini" : activePoint.label)
                        .font(FraxFont.regular(11))
                        .foregroundStyle(Color.white.opacity(0.74))
                    Text(formatIDR(activePoint.balance, masked: masked))
                        .font(FraxFont.bold(21))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer(minLength: 8)
                if scrubIndex != nil {
                    let hasMove = activePoint.income > 0 || activePoint.expense > 0
                    Text(hasMove ? "+\(formatCompactIDR(activePoint.income)) · -\(formatCompactIDR(activePoint.expense))" : "Tidak ada transaksi")
                        .font(FraxFont.medium(10.5))
                        .monospacedDigit()
                        .foregroundStyle(Color.white.opacity(0.84))
                        .lineLimit(1)
                } else {
                    Text("\(netDelta >= 0 ? "▲" : "▼") \(formatCompactIDR(abs(netDelta), masked: masked)) · \(pctChange >= 0 ? "+" : "")\(pctChange)%")
                        .font(FraxFont.semiBold(10.5))
                        .monospacedDigit()
                        .foregroundStyle(netDelta >= 0 ? FraxTheme.goldLight : FraxTheme.coralBright)
                        .lineLimit(1)
                }
            }
            .padding(.top, 6)

            // Interactive 120fps Finger-Scrubbable Balance Line Chart (Exact Video 1 00:11 -> 00:18!)
            GeometryReader { geo in
                let w = max(1, geo.size.width)
                let h = max(1, geo.size.height)
                let vals = series.map(\.balance)
                let minV = vals.min() ?? 0
                let maxV = vals.max() ?? 1
                let span = max(1.0, maxV - minV)

                let pts: [CGPoint] = series.enumerated().map { idx, pt in
                    let x = series.count > 1 ? w * CGFloat(idx) / CGFloat(series.count - 1) : w * 0.5
                    let normY = span <= 1.0 ? 0.5 : (pt.balance - minV) / span
                    let y = (h - 10) - CGFloat(normY) * (h - 22)
                    return CGPoint(x: x, y: y)
                }

                let curPt = pts[min(activeIdx, pts.count - 1)]

                ZStack {
                    // Baseline reference balance caption
                    VStack {
                        HStack {
                            Text(formatIDR(series.first?.balance ?? account.balance, masked: masked))
                                .font(FraxFont.medium(9.5))
                                .monospacedDigit()
                                .foregroundStyle(Color.white.opacity(0.55))
                            Spacer()
                        }
                        Spacer()
                    }

                    // Soft area fill under balance line
                    Path { p in
                        guard let first = pts.first, let last = pts.last else { return }
                        p.move(to: CGPoint(x: first.x, y: h))
                        for pt in pts { p.addLine(to: pt) }
                        p.addLine(to: CGPoint(x: last.x, y: h))
                        p.closeSubpath()
                    }
                    .fill(LinearGradient(colors: [Color.white.opacity(0.18), Color.clear], startPoint: .top, endPoint: .bottom))

                    // Crisp white balance line
                    Path { p in
                        guard let first = pts.first else { return }
                        p.move(to: first)
                        for pt in pts.dropFirst() { p.addLine(to: pt) }
                    }
                    .stroke(Color.white.opacity(0.92), style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round))

                    // Vertical dashed crosshair while scrubbing!
                    if scrubIndex != nil {
                        Path { p in
                            p.move(to: CGPoint(x: curPt.x, y: 4))
                            p.addLine(to: CGPoint(x: curPt.x, y: h - 2))
                        }
                        .stroke(Color.white.opacity(0.55), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    }

                    // Glowing active dot
                    Circle()
                        .fill(FraxTheme.goldLight.opacity(0.35))
                        .frame(width: 14, height: 14)
                        .position(curPt)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 7, height: 7)
                        .position(curPt)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 2)
                        .onChanged { v in
                            let ratio = min(1.0, max(0.0, v.location.x / w))
                            let idx = Int(round(ratio * CGFloat(max(0, series.count - 1))))
                            if scrubIndex != idx {
                                scrubIndex = idx
                                UISelectionFeedbackGenerator().selectionChanged()
                            }
                        }
                        .onEnded { _ in
                            withAnimation(.easeOut(duration: 0.20)) {
                                scrubIndex = nil
                            }
                        }
                )
            }
            .frame(height: 62)
            .padding(.top, 10)

            Spacer(minLength: 4)

            // Bottom Footer: Date Span + Summary Cashflow
            HStack {
                Text(series.first?.label ?? "7H lalu")
                    .font(FraxFont.regular(9.5))
                    .foregroundStyle(Color.white.opacity(0.65))
                Spacer()
                Text("+\(formatCompactIDR(metrics.totalIncome, masked: masked)) · -\(formatCompactIDR(metrics.totalExpense, masked: masked))")
                    .font(FraxFont.semiBold(10))
                    .monospacedDigit()
                    .foregroundStyle(Color.white.opacity(0.88))
                Spacer()
                Text("Hari ini")
                    .font(FraxFont.regular(9.5))
                    .foregroundStyle(Color.white.opacity(0.65))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight)
        .background {
            ZStack {
                if let data = account.customImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage).resizable().scaledToFill()
                } else {
                    FraxCardArtworkView(assetId: resolvedAsset)
                }
                LinearGradient(
                    colors: [Color(hex: "0C0E14").opacity(0.68), Color(hex: "11141C").opacity(0.62), Color(hex: "0A0C12").opacity(0.76)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.20), lineWidth: 0.85)
        )
        .shadow(color: Color.black.opacity(0.28), radius: 14, x: 0, y: 7)
    }
}

// MARK: - 2. Kelola Dompet Sheet (Reorder Stack + Include/Exclude Total Balance — Video 1 01:09 -> 01:15!)
struct KelolaDompetSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                VStack(spacing: 0) {
                    List {
                        Section("Urutan tumpukan · tahan lalu geser") {
                            ForEach(store.accounts) { acc in
                                HStack(spacing: 12) {
                                    Circle()
                                        .fill(Color(hex: acc.startHex))
                                        .frame(width: 10, height: 10)
                                        .overlay(Circle().stroke(FraxTheme.gold.opacity(0.5), lineWidth: 0.7))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(acc.institution)
                                            .font(FraxFont.semiBold(14.5))
                                            .foregroundStyle(acc.isIncludedInTotal ? FraxTheme.inkPrimary : FraxTheme.mutedInk)
                                        Text(acc.isIncludedInTotal
                                             ? formatIDR(acc.balance, masked: store.hideBalances)
                                             : "\(formatIDR(acc.balance, masked: store.hideBalances)) · di luar total")
                                            .font(FraxFont.regular(12))
                                            .monospacedDigit()
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }

                                    Spacer()

                                    Button {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        withAnimation(.snappy(duration: 0.22)) {
                                            store.toggleIncludeInTotal(accountId: acc.id)
                                        }
                                    } label: {
                                        Image(systemName: acc.isIncludedInTotal ? "eye" : "eye.slash")
                                            .font(.system(size: 16, weight: .medium))
                                            .foregroundStyle(acc.isIncludedInTotal ? FraxTheme.inkPrimary : FraxTheme.mutedInk)
                                            .frame(width: 36, height: 36)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.vertical, 3)
                            }
                            .onMove { src, dst in
                                store.moveAccounts(from: src, to: dst)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .environment(\.editMode, .constant(.active))

                    Button {
                        dismiss()
                    } label: {
                        Text("Selesai")
                            .font(FraxFont.bold(15.5))
                            .foregroundStyle(FraxTheme.darkInkPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(FraxTheme.darkCard, in: Capsule())
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Kelola dompet")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(FraxTheme.inkPrimary)
                    }
                }
            }
        }
        .preferredColorScheme(.light)
        .presentationDetents([.medium, .large])
    }
}

// MARK: - 3. Pure Minimal Floating Card Pop-Up (Backward Compatible + Zero Clutter)
struct FloatingCard3DOverlay: View {
    @EnvironmentObject var store: FraxStore
    let accounts: [WalletAccount]
    @Binding var selectedAccountId: UUID?
    @Binding var isFlipped: Bool
    var onDismiss: () -> Void
    var onEdit: (WalletAccount) -> Void
    var onCustomize: (WalletAccount) -> Void

    @State private var phase: Int = 0
    @State private var dragX: CGFloat = 0
    @State private var isDismissing: Bool = false

    private var activeAccount: WalletAccount? {
        guard let id = selectedAccountId else { return accounts.first }
        return accounts.first(where: { $0.id == id }) ?? accounts.first
    }

    var body: some View {
        if let account = activeAccount {
            let metrics = store.accountMetrics(for: account.id)
            let flipAngle: Double = isFlipped ? 180 : 0
            let subtleTiltY: Double = max(-10, min(10, Double(dragX) / 14.0))

            ZStack {
                Color.black.opacity(phase >= 1 ? 0.34 : 0)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture { dismissAnimated() }

                ZStack {
                    CardTemplateView(
                        institution: account.institution,
                        label: account.name,
                        last4: account.last4,
                        type: account.type,
                        finish: account.finish,
                        balance: account.balance,
                        assetName: account.assetName,
                        networkBadge: account.networkBadge,
                        hasEmvChip: account.hasEmvChip,
                        customImageData: account.customImageData,
                        masked: store.hideBalances,
                        cardHeight: FRAX_CARD_HEIGHT,
                        sheenOffset: dragX * 0.5,
                        onEditCard: { onEdit(account) }
                    )
                    .opacity(isFlipped ? 0 : 1)
                    .allowsHitTesting(!isFlipped)

                    CardBackAnalyticsView(
                        account: account,
                        metrics: metrics,
                        masked: store.hideBalances,
                        cardHeight: FRAX_CARD_HEIGHT,
                        sheenOffset: -dragX * 0.5,
                        onEditCard: { onEdit(account) }
                    )
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                    .opacity(isFlipped ? 1 : 0)
                    .allowsHitTesting(isFlipped)
                }
                .frame(height: FRAX_CARD_HEIGHT)
                .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .rotation3DEffect(.degrees(flipAngle + subtleTiltY), axis: (x: 0, y: 1, z: 0), perspective: 0.48)
                .scaleEffect(phase == 0 ? 0.90 : 1.02)
                .padding(.horizontal, 20)
                .onTapGesture {
                    guard !isDismissing else { return }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.spring(response: 0.44, dampingFraction: 0.84)) {
                        isFlipped.toggle()
                    }
                }
                .allowsHitTesting(!isDismissing)
            }
            .onAppear {
                if ProcessInfo.processInfo.arguments.contains("-UITestWalletPopup") || ProcessInfo.processInfo.arguments.contains("-UITestWalletFlipped") {
                    phase = 2
                } else {
                    withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) { phase = 2 }
                }
            }
        }
    }

    private func dismissAnimated() {
        guard !isDismissing else { return }
        isDismissing = true
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.easeOut(duration: 0.18)) {
            isFlipped = false
            phase = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { onDismiss() }
    }
}

// MARK: - 4. Dedicated Edit Card Sheet (Full Edit + 160+ Designs + Protected Delete ONLY in Edit Mode!)
struct EditAccountSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    let account: WalletAccount
    var onDeleted: (() -> Void)? = nil

    @State private var institutionSearch: String = ""
    @State private var selectedInstitution: String = ""
    @State private var selectedType: AccountType = .bank
    @State private var labelName: String = ""
    @State private var last4: String = ""
    @State private var balanceText: String = ""
    @State private var selectedDesignId: String = ""
    @State private var startHex: String = "0B0D12"
    @State private var endHex: String = "262B36"
    @State private var networkBadge: String = "VISA"
    @State private var hasEmvChip: Bool = true
    @State private var customPhotoItem: PhotosPickerItem?
    @State private var customPhotoData: Data?
    @State private var showAllDesigns: Bool = false
    @State private var showDeleteConfirm: Bool = false

    private var matchingPresets: [BankBrandPreset] {
        let q = institutionSearch.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return Array(ALL_ACCOUNT_PRESETS.prefix(16)) }
        return ALL_ACCOUNT_PRESETS.filter {
            $0.name.localizedCaseInsensitiveContains(q) || $0.shortCode.localizedCaseInsensitiveContains(q) || $0.type.rawValue.localizedCaseInsensitiveContains(q)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            CardTemplateView(
                                institution: selectedInstitution.isEmpty ? account.institution : selectedInstitution,
                                label: labelName.isEmpty ? account.name : labelName,
                                last4: last4.isEmpty ? "0000" : last4,
                                type: selectedType,
                                finish: .brand,
                                balance: parseRupiahDigits(balanceText),
                                assetName: selectedDesignId.isEmpty ? account.assetName : selectedDesignId,
                                networkBadge: networkBadge,
                                hasEmvChip: hasEmvChip,
                                customImageData: customPhotoData,
                                masked: false
                            )
                            .padding(.horizontal, 18)
                            .padding(.top, 6)

                            VStack(alignment: .leading, spacing: 10) {
                                Text("Detail & Saldo")
                                    .font(FraxFont.semiBold(14))
                                    .foregroundStyle(FraxTheme.inkPrimary)

                                HStack(spacing: 10) {
                                    TextField("", text: $labelName, prompt: Text("Nama Rekening").foregroundStyle(FraxTheme.mutedInk))
                                        .font(FraxFont.medium(14))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                        .padding(13)
                                        .background(FraxTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))

                                    TextField("", text: $last4, prompt: Text("4 Digit").foregroundStyle(FraxTheme.mutedInk))
                                        .font(FraxFont.medium(14))
                                        .monospacedDigit()
                                        .keyboardType(.numberPad)
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                        .frame(width: 96)
                                        .padding(13)
                                        .background(FraxTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                                }

                                FraxRupiahTextField(placeholder: "Rp 0 — Saldo Saat Ini", text: $balanceText)
                            }
                            .padding(.horizontal, 18)

                            VStack(alignment: .leading, spacing: 10) {
                                Text("Bank / E-Wallet")
                                    .font(FraxFont.semiBold(14))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .padding(.horizontal, 18)

                                HStack(spacing: 8) {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                    TextField("", text: $institutionSearch, prompt: Text("Cari bank atau dompet...").foregroundStyle(FraxTheme.mutedInk))
                                        .font(FraxFont.medium(13.5))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                }
                                .padding(12)
                                .background(FraxTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                                .padding(.horizontal, 18)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(matchingPresets) { preset in
                                            let active = selectedInstitution == preset.name
                                            Button {
                                                UISelectionFeedbackGenerator().selectionChanged()
                                                selectedInstitution = preset.name
                                                selectedType = preset.type
                                                networkBadge = preset.networkBadge
                                                hasEmvChip = preset.hasEmvChip
                                                customPhotoData = nil
                                                selectedDesignId = preset.assetName
                                            } label: {
                                                Text(preset.name)
                                                    .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                                    .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                                    .padding(.horizontal, 13)
                                                    .padding(.vertical, 8)
                                                    .background(active ? FraxTheme.goldLight : FraxTheme.surface, in: Capsule())
                                                    .overlay(Capsule().stroke(active ? FraxTheme.gold : FraxTheme.hairline, lineWidth: 0.8))
                                            }
                                            .buttonStyle(FraxTactileButtonStyle())
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }
                            }

                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Desain Kartu")
                                        .font(FraxFont.semiBold(14))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Spacer()
                                    Button("Lihat Semua ›") { showAllDesigns = true }
                                        .font(FraxFont.semiBold(12))
                                        .foregroundStyle(FraxTheme.goldDeep)
                                }

                                HStack(spacing: 10) {
                                    PhotosPicker(selection: $customPhotoItem, matching: .images) {
                                        Label("Upload Foto", systemImage: "photo.badge.plus")
                                            .font(FraxFont.semiBold(12.5))
                                            .foregroundStyle(FraxTheme.goldLight)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(FraxTheme.darkCard, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    }
                                    .onChange(of: customPhotoItem) { _, item in
                                        Task {
                                            if let data = try? await item?.loadTransferable(type: Data.self) {
                                                customPhotoData = data
                                            }
                                        }
                                    }

                                    Button {
                                        showAllDesigns = true
                                    } label: {
                                        Label("Pilih Desain", systemImage: "square.grid.2x2")
                                            .font(FraxFont.semiBold(12.5))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 12)
                                            .background(FraxTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                            .padding(.horizontal, 18)

                            Button {
                                UINotificationFeedbackGenerator().notificationOccurred(.warning)
                                showDeleteConfirm = true
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "trash")
                                        .font(.system(size: 14, weight: .semibold))
                                    Text("Hapus Kartu Ini")
                                        .font(FraxFont.semiBold(14))
                                }
                                .foregroundStyle(FraxTheme.coral)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(FraxTheme.coral.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                            .padding(.horizontal, 18)
                        }
                        .padding(.bottom, 26)
                    }

                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        let design = FraxCardDesignCatalog.item(for: selectedDesignId)
                        store.updateAccount(
                            accountId: account.id,
                            name: labelName,
                            institution: selectedInstitution,
                            type: selectedType,
                            last4: last4,
                            balance: parseRupiahDigits(balanceText),
                            assetName: selectedDesignId,
                            startHex: design?.startHex ?? startHex,
                            endHex: design?.endHex ?? endHex,
                            networkBadge: networkBadge,
                            hasEmvChip: hasEmvChip,
                            customImageData: customPhotoData
                        )
                        dismiss()
                    } label: {
                        Text("Simpan Perubahan")
                            .font(FraxFont.bold(15.5))
                            .foregroundStyle(FraxTheme.obsidian)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15.5)
                            .background(FraxTheme.goldLight, in: Capsule())
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(FraxTheme.canvas)
                }
            }
            .navigationTitle("Edit Kartu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                        .font(FraxFont.medium(15))
                        .foregroundStyle(FraxTheme.goldDeep)
                }
            }
            .sheet(isPresented: $showAllDesigns) {
                FullCardDesignGallerySheet(selectedDesignId: $selectedDesignId, customPhotoData: $customPhotoData, preferredBankQuery: selectedInstitution)
            }
            .alert("Hapus Kartu \(account.institution)?", isPresented: $showDeleteConfirm) {
                Button("Hapus Permanen", role: .destructive) {
                    store.deleteAccount(id: account.id)
                    onDeleted?()
                    dismiss()
                }
                Button("Batal", role: .cancel) {}
            } message: {
                Text("Kartu ini akan dihapus dari dompetmu. Riwayat transaksi lama tetap aman tersimpan di arsip.")
            }
            .onAppear {
                selectedInstitution = account.institution
                selectedType = account.type
                labelName = account.name
                last4 = account.last4
                balanceText = formatLiveRupiahInput(String(Int(account.balance)))
                selectedDesignId = account.assetName
                startHex = account.startHex
                endHex = account.endHex
                networkBadge = account.networkBadge
                hasEmvChip = account.hasEmvChip
                customPhotoData = account.customImageData
            }
        }
        .preferredColorScheme(.light)
    }
}
