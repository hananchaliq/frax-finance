import PhotosUI
import SwiftUI

// MARK: - 1. Back of 3D Physical Card: Detailed Income & Expense Analytics Graph!
struct CardBackAnalyticsView: View {
    let account: WalletAccount
    let metrics: AccountCardMetrics
    let masked: Bool

    var body: some View {
        let maxVal = max(1, metrics.dailyBuckets.map { max($0.income, $0.expense) }.max() ?? 1)

        VStack(alignment: .leading, spacing: 10) {
            // Subtle Physical Card Magnetic Stripe & Identity Bar
            HStack {
                HStack(spacing: 6) {
                    Circle().fill(FraxTheme.goldLight).frame(width: 7, height: 7)
                    Text("\(account.institution) • \(account.last4 == "0000" ? account.type.rawValue : "•••\(account.last4)")")
                        .font(FraxFont.bold(12))
                        .foregroundStyle(FraxTheme.darkInkPrimary)
                        .lineLimit(1)
                }
                Spacer()
                Text("GRAFIK KARTU 7H")
                    .font(FraxFont.extraBold(9))
                    .tracking(1.1)
                    .foregroundStyle(FraxTheme.goldLight)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(FraxTheme.goldLight.opacity(0.14), in: Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)

            // 3-Column Exact Card Financial Breakdown (Masuk | Keluar | Netto)
            HStack(spacing: 0) {
                metricCol(title: "Pemasukan", value: formatCompactIDR(metrics.totalIncome, masked: masked), color: FraxTheme.emeraldBright)
                Rectangle().fill(FraxTheme.darkHairline).frame(width: 0.75, height: 28)
                metricCol(title: "Pengeluaran", value: formatCompactIDR(metrics.totalExpense, masked: masked), color: FraxTheme.coralBright)
                Rectangle().fill(FraxTheme.darkHairline).frame(width: 0.75, height: 28)
                metricCol(
                    title: "Arus Bersih",
                    value: "\(metrics.netFlow >= 0 ? "+" : "")\(formatCompactIDR(metrics.netFlow, masked: masked))",
                    color: metrics.netFlow >= 0 ? FraxTheme.goldLight : FraxTheme.coralBright
                )
            }
            .padding(.vertical, 8)
            .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .padding(.horizontal, 14)

            // Detailed 7-Day Dual-Bar Cashflow Chart (Specifically for THIS Card!)
            VStack(spacing: 5) {
                HStack {
                    HStack(spacing: 10) {
                        HStack(spacing: 4) {
                            Circle().fill(FraxTheme.emeraldBright).frame(width: 6, height: 6)
                            Text("Masuk").font(FraxFont.medium(9.5)).foregroundStyle(FraxTheme.darkInkSecondary)
                        }
                        HStack(spacing: 4) {
                            Circle().fill(FraxTheme.coralBright).frame(width: 6, height: 6)
                            Text("Keluar").font(FraxFont.medium(9.5)).foregroundStyle(FraxTheme.darkInkSecondary)
                        }
                    }
                    Spacer()
                    Text("Saldo \(formatCompactIDR(account.balance, masked: masked))")
                        .font(FraxFont.bold(10))
                        .monospacedDigit()
                        .foregroundStyle(FraxTheme.goldLight)
                }

                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(metrics.dailyBuckets) { b in
                        let incH = b.income > 0 ? max(8, CGFloat(b.income / maxVal) * 58) : 3
                        let expH = b.expense > 0 ? max(8, CGFloat(b.expense / maxVal) * 58) : 3
                        VStack(spacing: 4) {
                            HStack(alignment: .bottom, spacing: 3) {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(b.income > 0 ? FraxTheme.emeraldBright : Color.white.opacity(0.10))
                                    .frame(width: 9, height: incH)
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(b.expense > 0 ? FraxTheme.coralBright : Color.white.opacity(0.10))
                                    .frame(width: 9, height: expH)
                            }
                            .frame(height: 60, alignment: .bottom)

                            Text(b.label)
                                .font(FraxFont.medium(9))
                                .foregroundStyle(FraxTheme.darkInkSecondary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .padding(.horizontal, 16)

            // Latest Card Transactions Mini Ledger
            VStack(spacing: 4) {
                if metrics.recentTransactions.isEmpty {
                    Text("Belum ada transaksi tercatat di kartu ini.")
                        .font(FraxFont.regular(11))
                        .foregroundStyle(FraxTheme.darkInkSecondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 6)
                } else {
                    ForEach(metrics.recentTransactions.prefix(2)) { tx in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(tx.type == .income ? FraxTheme.emeraldBright : FraxTheme.coralBright)
                                .frame(width: 5, height: 5)
                            Text(tx.title)
                                .font(FraxFont.medium(11))
                                .foregroundStyle(FraxTheme.darkInkPrimary)
                                .lineLimit(1)
                            Spacer()
                            Text("\(tx.type == .income ? "+" : "-")\(formatCompactIDR(tx.amount, masked: masked))")
                                .font(FraxFont.bold(11))
                                .monospacedDigit()
                                .foregroundStyle(tx.type == .income ? FraxTheme.emeraldBright : FraxTheme.coralBright)
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .background(Color.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            .padding(.horizontal, 14)

            HStack {
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 9, weight: .bold))
                    Text("Ketuk kartu untuk balik ke sisi depan")
                        .font(FraxFont.medium(10))
                }
                .foregroundStyle(FraxTheme.darkInkSecondary)
                Spacer()
            }
            .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "10131A"), Color(hex: "1B202C"), Color(hex: "0E1016")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                // Physical magnetic stripe band hint at top
                VStack {
                    Rectangle()
                        .fill(Color.black.opacity(0.55))
                        .frame(height: 36)
                        .padding(.top, 4)
                    Spacer()
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [FraxTheme.goldLight.opacity(0.65), Color.white.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.25
                )
        )
        .shadow(color: Color.black.opacity(0.45), radius: 22, x: 0, y: 12)
    }

    private func metricCol(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(FraxFont.medium(9.5))
                .foregroundStyle(FraxTheme.darkInkSecondary)
            Text(value)
                .font(FraxFont.bold(12.5))
                .monospacedDigit()
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 2. Floating 3D Card Popup Overlay (Tap Outside = Return to Stack, Tap Card = 180° Flip!)
struct FloatingCard3DOverlay: View {
    @EnvironmentObject var store: FraxStore
    let account: WalletAccount
    @Binding var isFlipped: Bool
    var onDismiss: () -> Void
    var onEdit: () -> Void
    var onCustomize: () -> Void

    @State private var appeared = false

    var body: some View {
        let metrics = store.accountMetrics(for: account.id)

        ZStack {
            // Tapping ANYWHERE outside the card immediately glides the card back to its original stack slot!
            Color.black.opacity(appeared ? 0.62 : 0)
                .background(.ultraThinMaterial.opacity(appeared ? 0.72 : 0))
                .ignoresSafeArea()
                .onTapGesture {
                    dismissAnimated()
                }

            VStack(spacing: 18) {
                // Status Pill above Floating Card
                HStack(spacing: 6) {
                    Image(systemName: isFlipped ? "chart.bar.xaxis" : "creditcard.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(FraxTheme.goldLight)
                    Text(isFlipped ? "Sisi Belakang • Grafik Pemasukan & Pengeluaran" : "Sisi Depan • Ketuk Kartu untuk Balik")
                        .font(FraxFont.semiBold(11.5))
                        .foregroundStyle(FraxTheme.darkInkPrimary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(FraxTheme.darkCard.opacity(0.92), in: Capsule())
                .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.32), lineWidth: 0.8))
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : -12)

                // Interactive 3D Flippable Card (180° Y-Axis Perspective Rotation!)
                ZStack {
                    // Front Face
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
                        showFlipCue: true
                    )
                    .opacity(isFlipped ? 0 : 1)
                    .allowsHitTesting(!isFlipped)

                    // Back Face (pre-rotated 180° so text & chart are never mirrored!)
                    CardBackAnalyticsView(
                        account: account,
                        metrics: metrics,
                        masked: store.hideBalances
                    )
                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                    .opacity(isFlipped ? 1 : 0)
                    .allowsHitTesting(isFlipped)
                }
                .rotation3DEffect(
                    .degrees(isFlipped ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.42
                )
                .scaleEffect(appeared ? 1.0 : 0.84)
                .offset(y: appeared ? 0 : 32)
                .padding(.horizontal, 18)
                .onTapGesture {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.spring(response: 0.56, dampingFraction: 0.78)) {
                        isFlipped.toggle()
                    }
                }

                // Sleek Obsidian Liquid Glass Action Bar right below the Floating Card (Zero text truncation!)
                HStack(spacing: 10) {
                    floatingActionPill(
                        icon: isFlipped ? "creditcard.fill" : "chart.bar.fill",
                        title: isFlipped ? "Depan" : "Grafik",
                        accent: true
                    ) {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.spring(response: 0.56, dampingFraction: 0.78)) {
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
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 18)

                // Dismiss Hint
                Text("Ketuk area luar kartu untuk kembali ke tumpukan dompet")
                    .font(FraxFont.medium(11.5))
                    .foregroundStyle(Color.white.opacity(0.75))
                    .opacity(appeared ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.80)) {
                appeared = true
            }
        }
    }

    private func dismissAnimated() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.spring(response: 0.30, dampingFraction: 0.88)) {
            appeared = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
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
            .background(accent ? FraxTheme.goldLight : FraxTheme.darkCard.opacity(0.95), in: Capsule())
            .overlay(Capsule().stroke(accent ? Color.clear : FraxTheme.goldLight.opacity(0.32), lineWidth: 0.85))
            .shadow(color: Color.black.opacity(0.28), radius: 10, y: 5)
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
                            // Live Updated Card Preview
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

                            // 1. Informasi & Saldo (Live Rupiah Formula!)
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

                            // 2. Ganti Bank / E-Wallet Resmi (dengan Pencarian Cepat!)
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

                            // 3. Ganti Gaya Visual Kartu (125 Desain Bebas Pilih + Foto Galeri)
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

                            // 4. Zona Hapus Kartu (HANYA Tersedia di Mode Edit!)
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

                    // Save Changes Primary CTA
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
