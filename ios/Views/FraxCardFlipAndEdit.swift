import PhotosUI
import SwiftUI

// MARK: - 1. Authentic Real ATM / Bank Card Back with 3D Laser-Engraved (Debossed) Analytics!
/// EXACT SAME FIXED HEIGHT (`FRAX_CARD_HEIGHT = 212pt`) AS THE CARD FRONT — ZERO RESIZE JUMP!
/// Uses THAT bank card's own real visual artwork as its back laminate + magnetic stripe + signature strip + CVV
/// + lightweight 3D debossed/recessed engraved analytics plate carved into the card back!
struct CardBackAnalyticsView: View {
    let account: WalletAccount
    let metrics: AccountCardMetrics
    let masked: Bool
    var cardHeight: CGFloat = FRAX_CARD_HEIGHT
    var sheenOffset: CGFloat = 0

    private var resolvedAsset: String {
        account.finish.overrideAssetName ?? account.assetName
    }

    var body: some View {
        let maxVal = max(1, metrics.dailyBuckets.map { max($0.income, $0.expense) }.max() ?? 1)

        VStack(alignment: .leading, spacing: 0) {
            // 1. Authentic ATM Back Top Micro-Print
            HStack {
                Text("ISSUED BY \(account.institution.uppercased()) • ELECTRONIC USE ONLY")
                    .font(FraxFont.semiBold(7.5))
                    .tracking(0.6)
                    .foregroundStyle(Color.white.opacity(0.68))
                    .lineLimit(1)
                Spacer()
                Text("24H CALL")
                    .font(FraxFont.bold(7.5))
                    .foregroundStyle(Color.white.opacity(0.58))
            }
            .padding(.horizontal, 14)
            .padding(.top, 7)
            .padding(.bottom, 4)

            // 2. Real Edge-to-Edge Satin Black ATM Magnetic Stripe (HiCo Magstripe)
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "07080B"), Color(hex: "1B1E26"), Color(hex: "060709")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 28)
                .overlay(Rectangle().fill(Color.white.opacity(0.10)).frame(height: 0.6), alignment: .top)
                .overlay(Rectangle().fill(Color.black.opacity(0.6)).frame(height: 0.8), alignment: .bottom)

            // 3. Authentic Authorized Signature Strip + Embossed CVV Box
            HStack(spacing: 8) {
                HStack {
                    Text("AUTHORIZED SIGNATURE  •  \(account.name)")
                        .font(.system(size: 8.5, weight: .semibold, design: .serif))
                        .italic()
                        .foregroundStyle(Color(hex: "2B2D36").opacity(0.75))
                        .lineLimit(1)
                    Spacer()
                }
                .padding(.horizontal, 8)
                .frame(height: 22)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "E9E6DE"), Color(hex: "F6F4EE"), Color(hex: "DDD9CF")],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                )

                // CVV Security Box
                HStack(spacing: 3) {
                    Text("CVV")
                        .font(FraxFont.bold(7))
                        .foregroundStyle(Color(hex: "525866"))
                    Text(String(account.last4.suffix(3)))
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .italic()
                        .foregroundStyle(Color(hex: "111318"))
                }
                .padding(.horizontal, 8)
                .frame(height: 22)
                .background(Color.white.opacity(0.92), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)

            // 4. LASER-ENGRAVED / DEBOSSED 3D ANALYTICS PLATE (Carved INTO the Card Back!)
            HStack(spacing: 10) {
                // Engraved Left Financial Summary Column
                VStack(alignment: .leading, spacing: 4) {
                    debossedMetricRow(label: "MASUK", value: formatCompactIDR(metrics.totalIncome, masked: masked), color: FraxTheme.emeraldBright)
                    debossedMetricRow(label: "KELUAR", value: formatCompactIDR(metrics.totalExpense, masked: masked), color: FraxTheme.coralBright)
                    Rectangle().fill(Color.white.opacity(0.10)).frame(height: 0.6)
                    debossedMetricRow(
                        label: "NETTO",
                        value: "\(metrics.netFlow >= 0 ? "+" : "")\(formatCompactIDR(metrics.netFlow, masked: masked))",
                        color: metrics.netFlow >= 0 ? FraxTheme.goldLight : FraxTheme.coralBright
                    )
                }
                .frame(width: 96, alignment: .leading)

                Rectangle().fill(Color.white.opacity(0.10)).frame(width: 0.7)

                // Engraved 7-Day Dual-Bar Pemasukan vs Pengeluaran Micro-Chart
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text("ARUS KAS 7 HARI")
                            .font(FraxFont.extraBold(7.5))
                            .tracking(0.8)
                            .foregroundStyle(FraxTheme.goldLight.opacity(0.92))
                        Spacer()
                        HStack(spacing: 6) {
                            Circle().fill(FraxTheme.emeraldBright).frame(width: 5, height: 5)
                            Circle().fill(FraxTheme.coralBright).frame(width: 5, height: 5)
                        }
                    }

                    HStack(alignment: .bottom, spacing: 4) {
                        ForEach(metrics.dailyBuckets) { b in
                            let incH = b.income > 0 ? max(6, CGFloat(b.income / maxVal) * 42) : 2.5
                            let expH = b.expense > 0 ? max(6, CGFloat(b.expense / maxVal) * 42) : 2.5
                            VStack(spacing: 2.5) {
                                HStack(alignment: .bottom, spacing: 2) {
                                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                                        .fill(b.income > 0 ? FraxTheme.emeraldBright : Color.white.opacity(0.14))
                                        .frame(width: 6.5, height: incH)
                                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                                        .fill(b.expense > 0 ? FraxTheme.coralBright : Color.white.opacity(0.14))
                                        .frame(width: 6.5, height: expH)
                                }
                                .frame(height: 44, alignment: .bottom)

                                Text(String(b.label.prefix(2)))
                                    .font(FraxFont.medium(7.5))
                                    .foregroundStyle(Color.white.opacity(0.65))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .frame(height: 88)
            .background {
                // Realistic 3D Debossed / Laser-Engraved Inner-Shadow Well (Zero lag!)
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.black.opacity(0.46))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.black.opacity(0.85), Color.black.opacity(0.25), Color.white.opacity(0.26)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.4
                            )
                    )
                    .overlay(
                        // Top-left inner drop shadow groove making the chart sit carved INSIDE the card!
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.black.opacity(0.6), lineWidth: 2.5)
                            .blur(radius: 1.8)
                            .offset(x: 1, y: 1.5)
                            .mask(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    )
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)

            Spacer(minLength: 4)

            // 5. Authentic Real ATM Back Network Seals & Hologram Stamp
            HStack(spacing: 6) {
                atmBackBadge("ATM BERSAMA")
                atmBackBadge("PRIMA")
                atmBackBadge(account.networkBadge.uppercased())
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 8.5, weight: .bold))
                    Text("Tap Depan")
                        .font(FraxFont.bold(8.5))
                }
                .foregroundStyle(FraxTheme.goldLight)
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight)
        .background {
            // Matching Bank Card Reverse Laminate (SAME card material as the front, deeper satin tone!)
            ZStack {
                if let data = account.customImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage).resizable().scaledToFill()
                } else {
                    FraxCardArtworkView(assetId: resolvedAsset)
                }
                LinearGradient(
                    colors: [Color(hex: "0C0E14").opacity(0.76), Color(hex: "11141C").opacity(0.68), Color(hex: "090B10").opacity(0.82)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 21, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.68), FraxTheme.goldLight.opacity(0.45), Color.white.opacity(0.14)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1.25
                )
        )
        .modifier(FraxCard3DThicknessModifier(thickness: 3.5, coreColor: FraxTheme.goldLight, sheenOffset: sheenOffset))
    }

    private func debossedMetricRow(label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 0.5) {
            Text(label)
                .font(FraxFont.bold(7))
                .tracking(0.6)
                .foregroundStyle(Color.white.opacity(0.55))
            Text(value)
                .font(FraxFont.bold(11.5))
                .monospacedDigit()
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .shadow(color: .black.opacity(0.75), radius: 1, y: 1)
        }
    }

    private func atmBackBadge(_ text: String) -> some View {
        Text(text)
            .font(FraxFont.extraBold(7))
            .tracking(0.5)
            .foregroundStyle(Color.white.opacity(0.82))
            .padding(.horizontal, 6)
            .padding(.vertical, 2.5)
            .background(Color.black.opacity(0.40), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Color.white.opacity(0.22), lineWidth: 0.5))
    }
}

// MARK: - 2. Zero-Ghost-Touch, 2-Phase Lift-Up -> Advance Forward 3D Floating Card Popup!
/// - Phase 1 (Lift Up out of wallet pocket) -> Phase 2 (Advance Forward to Center Screen with 3D Thickness!)
/// - Drag finger slightly on the floating card for real interactive 3D tilt + gliding specular light!
/// - Tap card 1x -> silky 180° Y-axis 3D flip (EXACT same 212pt size front & back!)
/// - Tap outside card -> cleanly reverses back into wallet with ZERO ghost touches!
struct FloatingCard3DOverlay: View {
    @EnvironmentObject var store: FraxStore
    let account: WalletAccount
    @Binding var isFlipped: Bool
    var onDismiss: () -> Void
    var onEdit: () -> Void
    var onCustomize: () -> Void

    @State private var phase: Int = 0 // 0=hidden, 1=lifted up, 2=advanced center
    @State private var dragTiltX: Double = 0
    @State private var dragTiltY: Double = 0
    @State private var sheenOffset: CGFloat = 0
    @State private var isDismissing: Bool = false

    private var flipAngle: Double { isFlipped ? 180 : 0 }

    var body: some View {
        let metrics = store.accountMetrics(for: account.id)

        ZStack {
            // Isolated Full-Screen Backdrop Dismiss Tap Target (strictly behind card — ZERO ghost touches!)
            Color.black.opacity(phase >= 1 ? 0.64 : 0)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissAnimated()
                }

            VStack(spacing: 18) {
                // Status Pill
                HStack(spacing: 6) {
                    Image(systemName: isFlipped ? "chart.bar.xaxis" : "creditcard.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(FraxTheme.goldLight)
                    Text(isFlipped ? "Belakang Kartu ATM • Grafik Terukir 3D" : "Kartu 3D Aktif • Ketuk Balik / Geser Miringkan")
                        .font(FraxFont.semiBold(11))
                        .foregroundStyle(FraxTheme.darkInkPrimary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(FraxTheme.darkCard.opacity(0.95), in: Capsule())
                .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.36), lineWidth: 0.85))
                .opacity(phase == 2 ? 1 : 0)
                .offset(y: phase == 2 ? 0 : -14)

                // TRUE 3D PHYSICAL CARD (EXACT SAME 212pt HEIGHT FRONT & BACK + REAL METALLIC EDGE + INTERACTIVE TILT!)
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
                        showFlipCue: true,
                        cardHeight: FRAX_CARD_HEIGHT,
                        sheenOffset: sheenOffset
                    )
                    .opacity(isFlipped ? 0 : 1)
                    .allowsHitTesting(!isFlipped)

                    CardBackAnalyticsView(
                        account: account,
                        metrics: metrics,
                        masked: store.hideBalances,
                        cardHeight: FRAX_CARD_HEIGHT,
                        sheenOffset: -sheenOffset
                    )
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                    .opacity(isFlipped ? 1 : 0)
                    .allowsHitTesting(isFlipped)
                }
                .frame(height: FRAX_CARD_HEIGHT + 6)
                .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                // Real 3D Y-axis flip + gentle physical finger tilt
                .rotation3DEffect(.degrees(flipAngle + dragTiltY), axis: (x: 0, y: 1, z: 0), perspective: 0.42)
                .rotation3DEffect(.degrees(dragTiltX), axis: (x: 1, y: 0, z: 0), perspective: 0.42)
                // 2-Phase Apple-Wallet Lift-Up -> Advance Forward Motion
                .scaleEffect(phase == 0 ? 0.88 : (phase == 1 ? 0.94 : 1.02))
                .offset(y: phase == 0 ? 110 : (phase == 1 ? -28 : 0))
                .padding(.horizontal, 18)
                .highPriorityGesture(
                    TapGesture().onEnded {
                        guard !isDismissing else { return }
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.spring(response: 0.54, dampingFraction: 0.78)) {
                            isFlipped.toggle()
                        }
                    }
                )
                .simultaneousGesture(
                    DragGesture(minimumDistance: 8)
                        .onChanged { v in
                            let tx = max(-14, min(14, -Double(v.translation.height) / 14.0))
                            let ty = max(-18, min(18, Double(v.translation.width) / 12.0))
                            withAnimation(.interactiveSpring(response: 0.16, dampingFraction: 0.8)) {
                                dragTiltX = tx
                                dragTiltY = ty
                                sheenOffset = CGFloat(ty * 6.5)
                            }
                        }
                        .onEnded { v in
                            // Fast horizontal swipe also flips the physical card!
                            if abs(v.translation.width) > 90 {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                withAnimation(.spring(response: 0.54, dampingFraction: 0.78)) {
                                    isFlipped.toggle()
                                }
                            }
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.72)) {
                                dragTiltX = 0
                                dragTiltY = 0
                                sheenOffset = 0
                            }
                        }
                )

                // Clean Non-Truncating Action Bar (isolated taps — never triggers backdrop!)
                HStack(spacing: 10) {
                    floatingActionPill(
                        icon: isFlipped ? "creditcard.fill" : "chart.bar.fill",
                        title: isFlipped ? "Depan" : "Grafik",
                        accent: true
                    ) {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.spring(response: 0.54, dampingFraction: 0.78)) {
                            isFlipped.toggle()
                        }
                    }

                    floatingActionPill(icon: "pencil.line", title: "Edit", accent: false) {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onEdit()
                    }

                    floatingActionPill(icon: "paintbrush.fill", title: "Gaya", accent: false) {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onCustomize()
                    }
                }
                .padding(.horizontal, 18)
                .opacity(phase == 2 ? 1 : 0)
                .offset(y: phase == 2 ? 0 : 22)

                Text("Ketuk area gelap di luar kartu untuk memasukkan kembali ke dompet")
                    .font(FraxFont.medium(11))
                    .foregroundStyle(Color.white.opacity(0.76))
                    .opacity(phase == 2 ? 1 : 0)
            }
            .allowsHitTesting(!isDismissing)
        }
        .onAppear {
            if ProcessInfo.processInfo.arguments.contains("-UITestWalletPopup") || ProcessInfo.processInfo.arguments.contains("-UITestWalletFlipped") {
                phase = 2
            } else {
                // Phase 1: Lift UP smoothly out of leather wallet pocket
                withAnimation(.spring(response: 0.24, dampingFraction: 0.82)) {
                    phase = 1
                }
                // Phase 2: Advance FORWARD into floating 3D showcase
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                        phase = 2
                    }
                }
            }
        }
    }

    private func dismissAnimated() {
        guard !isDismissing else { return }
        isDismissing = true
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.spring(response: 0.26, dampingFraction: 0.88)) {
            isFlipped = false
            phase = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            onDismiss()
        }
    }

    private func floatingActionPill(icon: String, title: String, accent: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                Text(title)
                    .font(FraxFont.bold(13))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(accent ? FraxTheme.obsidian : FraxTheme.darkInkPrimary)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(accent ? FraxTheme.goldLight : FraxTheme.darkCard.opacity(0.96), in: Capsule())
            .overlay(Capsule().stroke(accent ? Color.clear : FraxTheme.goldLight.opacity(0.36), lineWidth: 0.85))
            .shadow(color: Color.black.opacity(0.32), radius: 10, y: 5)
        }
        .buttonStyle(FraxTactileButtonStyle())
    }
}

// MARK: - 3. Dedicated Edit Card Sheet (Full Edit + Protected Delete ONLY in Edit Mode!)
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
                                Text("1. Edit Detail & Saldo Kartu")
                                    .font(FraxFont.bold(14))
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
                                Text("2. Institusi Bank / E-Wallet (\(ALL_ACCOUNT_PRESETS.count) Resmi)")
                                    .font(FraxFont.bold(14))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .padding(.horizontal, 18)

                                HStack(spacing: 8) {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                    TextField("", text: $institutionSearch, prompt: Text("Cari bank (BCA, Bank NTT, Jago, ShopeePay)...").foregroundStyle(FraxTheme.mutedInk))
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
                                    Text("3. Gaya & Corak Kartu (\(FraxCardDesignCatalog.allDesigns.count) Desain)")
                                        .font(FraxFont.bold(14))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Spacer()
                                    Button("Lihat Semua ›") { showAllDesigns = true }
                                        .font(FraxFont.bold(12))
                                        .foregroundStyle(FraxTheme.goldDeep)
                                }

                                HStack(spacing: 10) {
                                    PhotosPicker(selection: $customPhotoItem, matching: .images) {
                                        Label("Upload Foto Kartu", systemImage: "photo.badge.plus")
                                            .font(FraxFont.bold(12.5))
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
                                        Label("Pilih \(FraxCardDesignCatalog.allDesigns.count) Corak", systemImage: "paintpalette.fill")
                                            .font(FraxFont.bold(12.5))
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

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Zona Pengelolaan Kartu")
                                    .font(FraxFont.semiBold(12))
                                    .foregroundStyle(FraxTheme.inkSecondary)

                                Button {
                                    UINotificationFeedbackGenerator().notificationOccurred(.warning)
                                    showDeleteConfirm = true
                                } label: {
                                    HStack(spacing: 8) {
                                        Image(systemName: "trash.fill")
                                            .font(.system(size: 14, weight: .bold))
                                        Text("Hapus Kartu Ini dari Dompet")
                                            .font(FraxFont.bold(14))
                                    }
                                    .foregroundStyle(FraxTheme.coral)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(FraxTheme.coral.opacity(0.09), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.coral.opacity(0.32), lineWidth: 0.9))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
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
                        Text("Simpan Perubahan Kartu")
                            .font(FraxFont.bold(16))
                            .foregroundStyle(FraxTheme.goldLight)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(FraxTheme.darkCard, in: Capsule())
                            .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.4), lineWidth: 0.9))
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
                        .font(FraxFont.semiBold(15))
                        .foregroundStyle(FraxTheme.goldDeep)
                }
            }
            .sheet(isPresented: $showAllDesigns) {
                FullCardDesignGallerySheet(selectedDesignId: $selectedDesignId, customPhotoData: $customPhotoData)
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
