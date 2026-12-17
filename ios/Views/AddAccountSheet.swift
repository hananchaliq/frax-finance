import PhotosUI
import SwiftUI

/// Frax v14.0 Tambah Dompet — Video 1 Clean 2-Step Onboarding + Video 2 200+ Searchable Card Design Gallery!
/// - Step 1 (1/2 Dompet apa?): Instant search across 59+ Indonesian banks (incl. Bank NTT) + 3-col Popular Grid with green auto-detect dots!
/// - Step 2 (2/2 Dompet bank): Live card preview, quick swatches, photo upload / 207-design gallery, live Rp saldo awal, & Hitung di total saldo Liquid Toggle!
struct AddAccountSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var step: Int = 1 // 1 = Pilih Bank/Dompet, 2 = Detail & Desain Kartu
    @State private var searchQuery: String = ""
    @State private var showAllInstitutions: Bool = false
    @State private var filterAccountType: AccountType? = nil

    @State private var selectedPreset: BankBrandPreset = ALL_ACCOUNT_PRESETS[0]
    @State private var selectedDesignId: String = ALL_ACCOUNT_PRESETS[0].assetName
    @State private var customPhotoItem: PhotosPickerItem?
    @State private var customPhotoData: Data?
    @State private var labelName: String = ""
    @State private var last4: String = ""
    @State private var balanceText: String = ""
    @State private var includeInTotal: Bool = true
    @State private var showDesignGallery: Bool = false
    @State private var showGuide: Bool = false

    private let popularTileSpecs: [(title: String, presetMatch: String, shortCode: String, tintHex: String, autoDetect: Bool)] = [
        ("Tunai", "Tunai Heritage", "RP", "16A34A", false),
        ("BCA", "BCA Tahapan", "BCA", "0052A3", true),
        ("Mandiri", "Mandiri Livin' Gold", "MDR", "003D79", true),
        ("BRI", "BRI BritAma", "BRI", "00529C", true),
        ("BNI", "BNI Taplus", "BNI", "F15A22", true),
        ("BSI", "BSI Hasanah", "BSI", "00A39D", true),
        ("Jago", "Bank Jago", "JGO", "D97706", true),
        ("GoPay", "gopay Plus", "gp", "00AA13", true),
        ("OVO", "OVO Premier", "OVO", "4C3494", true),
        ("DANA", "DANA Premium", "DANA", "118EEA", true),
        ("ShopeePay", "Shopee Pay", "SPay", "EE4D2D", true)
    ]

    private let grid3Cols = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var filteredAllPresets: [BankBrandPreset] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        var base = ALL_ACCOUNT_PRESETS
        if let fType = filterAccountType {
            base = base.filter { $0.type == fType }
        }
        guard !q.isEmpty else { return base }
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(q)
                || $0.shortCode.localizedCaseInsensitiveContains(q)
                || $0.type.rawValue.localizedCaseInsensitiveContains(q)
        }
    }

    private var quickDesignSwatches: [FraxCardDesignItem] {
        let matched = FraxCardDesignCatalog.matchingDesigns(for: selectedPreset.name)
        let studio = Array(FraxCardDesignCatalog.designs(in: .fraxStudio).prefix(8))
        var combined: [FraxCardDesignItem] = []
        for item in matched + studio {
            if !combined.contains(where: { $0.id == item.id }) {
                combined.append(item)
            }
        }
        return Array(combined.prefix(12))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                if step == 1 {
                    stepOnePickerView
                        .transition(.asymmetric(insertion: .move(edge: .leading).combined(with: .opacity), removal: .move(edge: .leading).combined(with: .opacity)))
                } else {
                    stepTwoConfigView
                        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .move(edge: .trailing).combined(with: .opacity)))
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if step == 2 {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.spring(response: 0.30, dampingFraction: 0.86)) { step = 1 }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(FraxTheme.inkPrimary)
                        }
                    } else {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundStyle(FraxTheme.inkPrimary)
                        }
                    }
                }

                ToolbarItem(placement: .principal) {
                    HStack(spacing: 6) {
                        Text(step == 1 ? "Tambah dompet" : "Dompet \(selectedPreset.type.rawValue.lowercased())")
                            .font(FraxFont.bold(16))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Text("\(step)/2")
                            .font(FraxFont.semiBold(11))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.goldDeep)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2.5)
                            .background(FraxTheme.goldLight.opacity(0.28), in: Capsule())
                    }
                }

                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showGuide = true
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(FraxTheme.goldDeep)
                    }
                    .accessibilityLabel("Panduan Auto-Catat")
                }
            }
            .sheet(isPresented: $showDesignGallery) {
                FullCardDesignGallerySheet(
                    selectedDesignId: $selectedDesignId,
                    customPhotoData: $customPhotoData,
                    preferredBankQuery: selectedPreset.name
                )
            }
            .sheet(isPresented: $showGuide) {
                FraxGuideSheet()
            }
            .onAppear {
                let args = ProcessInfo.processInfo.arguments
                if args.contains("-UITestDesignGallery") {
                    selectedPreset = ALL_ACCOUNT_PRESETS[0]
                    selectedDesignId = selectedPreset.assetName
                    showDesignGallery = true
                }
            }
        }
        .preferredColorScheme(.light)
    }

    // MARK: - Step 1 (1/2 — Dompet apa? Exact Video 1 00:52 Grid!)
    private var stepOnePickerView: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Dompet apa?")
                        .font(FraxFont.bold(24))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    Text("Pilih bank atau e-wallet untuk melacak saldo & mutasi otomatis.")
                        .font(FraxFont.regular(13))
                        .foregroundStyle(FraxTheme.inkSecondary)
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)

                // Instant Search across all 59+ Banks (BCA, Mandiri, BRI, BNI, Bank NTT, SeaBank, blu, GoPay, etc.)
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(FraxTheme.inkSecondary)
                    TextField("", text: $searchQuery, prompt: Text("Cari bank, BPD (NTT/BJB), atau e-wallet...").foregroundStyle(FraxTheme.mutedInk))
                        .font(FraxFont.medium(14))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    if !searchQuery.isEmpty {
                        Button {
                            searchQuery = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(FraxTheme.mutedInk)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                .padding(.horizontal, 18)

                if searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !showAllInstitutions && filterAccountType == nil {
                    // POPULER 3-COLUMN GRID (Video 1 00:53 Exact Rhythm!)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Populer")
                            .font(FraxFont.semiBold(13.5))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .padding(.horizontal, 18)

                        LazyVGrid(columns: grid3Cols, spacing: 10) {
                            ForEach(popularTileSpecs, id: \.title) { spec in
                                Button {
                                    if let preset = ALL_ACCOUNT_PRESETS.first(where: { $0.name == spec.presetMatch }) {
                                        pickPreset(preset, defaultLabel: spec.title == "Tunai" ? "Dompet Tunai" : "Rekening Utama")
                                    }
                                } label: {
                                    VStack(spacing: 8) {
                                        ZStack(alignment: .topTrailing) {
                                            Text(spec.shortCode)
                                                .font(FraxFont.bold(spec.shortCode.count > 3 ? 10 : 11.5))
                                                .foregroundStyle(.white)
                                                .frame(width: 40, height: 40)
                                                .background(Color(hex: spec.tintHex), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                            if spec.autoDetect {
                                                Circle()
                                                    .fill(FraxTheme.emerald)
                                                    .frame(width: 8, height: 8)
                                                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                                    .offset(x: 3, y: -3)
                                            }
                                        }

                                        Text(spec.title)
                                            .font(FraxFont.semiBold(12.5))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(FraxTheme.hairline, lineWidth: 0.75))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }

                            // 12th Tile: "Lainnya" -> expands ALL 59+ Indonesian Banks (Bank NTT, BJB, SeaBank, blu, CIMB, Jenius, OCBC, etc.)
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.snappy(duration: 0.24)) { showAllInstitutions = true }
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: "ellipsis")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                        .frame(width: 40, height: 40)
                                        .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                    Text("Lainnya (\(ALL_ACCOUNT_PRESETS.count))")
                                        .font(FraxFont.semiBold(12))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(FraxTheme.hairline, lineWidth: 0.75))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 18)

                        // Green dot auto-detect legend (Video 1 00:53!)
                        HStack(spacing: 7) {
                            Circle()
                                .fill(FraxTheme.emerald)
                                .frame(width: 7, height: 7)
                            Text("Transaksinya bisa dicatat otomatis dari notifikasi")
                                .font(FraxFont.regular(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 2)
                    }

                    // JENIS LAIN (e-Money & Panduan)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Jenis lain")
                            .font(FraxFont.semiBold(13.5))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .padding(.horizontal, 18)

                        HStack(spacing: 10) {
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                withAnimation(.snappy(duration: 0.24)) {
                                    filterAccountType = .emoney
                                    showAllInstitutions = true
                                }
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "wave.3.right.circle.fill")
                                        .font(.system(size: 18))
                                        .foregroundStyle(FraxTheme.goldDeep)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text("e-Money & Flazz")
                                            .font(FraxFont.semiBold(13))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text("NFC & Tol")
                                            .font(FraxFont.regular(11))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(13)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.hairline, lineWidth: 0.75))
                            }
                            .buttonStyle(FraxTactileButtonStyle())

                            Button {
                                showGuide = true
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 18))
                                        .foregroundStyle(FraxTheme.emerald)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text("Auto-Catat")
                                            .font(FraxFont.semiBold(13))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text("Setup Notif")
                                            .font(FraxFont.regular(11))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(13)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.hairline, lineWidth: 0.75))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 18)
                    }
                } else {
                    // FULL SEARCHABLE 59+ BANK & E-WALLET DIRECTORY
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(filterAccountType != nil ? filterAccountType!.rawValue : "Semua Bank & E-Wallet (\(filteredAllPresets.count))")
                                .font(FraxFont.semiBold(13.5))
                                .foregroundStyle(FraxTheme.inkSecondary)
                            Spacer()
                            Button("Kembali ke Populer") {
                                withAnimation(.snappy(duration: 0.22)) {
                                    searchQuery = ""
                                    showAllInstitutions = false
                                    filterAccountType = nil
                                }
                            }
                            .font(FraxFont.semiBold(12))
                            .foregroundStyle(FraxTheme.goldDeep)
                        }
                        .padding(.horizontal, 18)

                        LazyVStack(spacing: 8) {
                            ForEach(filteredAllPresets) { preset in
                                Button {
                                    pickPreset(preset, defaultLabel: preset.type == .cash ? "Dompet Tunai" : "Rekening Utama")
                                } label: {
                                    HStack(spacing: 12) {
                                        Text(preset.shortCode)
                                            .font(FraxFont.bold(preset.shortCode.count > 3 ? 9.5 : 11))
                                            .foregroundStyle(.white)
                                            .frame(width: 40, height: 40)
                                            .background(
                                                LinearGradient(colors: [Color(hex: preset.startHex), Color(hex: preset.endHex)], startPoint: .topLeading, endPoint: .bottomTrailing),
                                                in: RoundedRectangle(cornerRadius: 11, style: .continuous)
                                            )

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(preset.name)
                                                .font(FraxFont.semiBold(14))
                                                .foregroundStyle(FraxTheme.inkPrimary)
                                            Text("\(preset.type.rawValue) · \(preset.networkBadge)")
                                                .font(FraxFont.regular(11.5))
                                                .foregroundStyle(FraxTheme.inkSecondary)
                                        }

                                        Spacer()

                                        if preset.type == .bank || preset.type == .ewallet {
                                            Circle().fill(FraxTheme.emerald).frame(width: 7, height: 7)
                                        }

                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(FraxTheme.mutedInk)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.hairline, lineWidth: 0.75))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                }
            }
            .padding(.bottom, 30)
        }
    }

    // MARK: - Step 2 (2/2 — Live Card Preview + Swatches + 207-Design Gallery + Live Rp + Include-in-Total!)
    private var stepTwoConfigView: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Live Interactive Card Preview
                    CardTemplateView(
                        institution: selectedPreset.name,
                        label: labelName.isEmpty ? "Rekening Utama" : labelName,
                        last4: last4.isEmpty ? "0000" : last4,
                        type: selectedPreset.type,
                        finish: .brand,
                        balance: parseRupiahDigits(balanceText),
                        assetName: selectedDesignId,
                        networkBadge: selectedPreset.networkBadge,
                        hasEmvChip: selectedPreset.hasEmvChip,
                        customImageData: customPhotoData,
                        masked: false
                    )
                    .fraxPowShine(trigger: selectedDesignId)
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    // Quick Visual Design Swatches + Upload Foto / 207-Design Gallery (Video 1 01:02!)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Desain kartu")
                                .font(FraxFont.semiBold(14))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Spacer()
                            Button {
                                showDesignGallery = true
                            } label: {
                                Text("Galeri (\(FraxCardDesignCatalog.allDesigns.count)) ›")
                                    .font(FraxFont.semiBold(12.5))
                                    .foregroundStyle(FraxTheme.goldDeep)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 18)

                        // Quick Circular Swatches
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(quickDesignSwatches) { design in
                                    let active = customPhotoData == nil && selectedDesignId == design.id
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        withAnimation(.snappy(duration: 0.22)) {
                                            customPhotoData = nil
                                            selectedDesignId = design.id
                                        }
                                    } label: {
                                        Circle()
                                            .fill(LinearGradient(colors: [Color(hex: design.startHex), Color(hex: design.endHex)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                            .frame(width: 34, height: 34)
                                            .overlay(
                                                Circle().stroke(active ? FraxTheme.gold : Color.black.opacity(0.10), lineWidth: active ? 2.6 : 0.8)
                                            )
                                            .padding(2)
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                            }
                            .padding(.horizontal, 18)
                        }

                        HStack(spacing: 10) {
                            PhotosPicker(selection: $customPhotoItem, matching: .images) {
                                Label("Upload foto", systemImage: "photo.badge.plus")
                                    .font(FraxFont.semiBold(13))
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
                                showDesignGallery = true
                            } label: {
                                Label("Pilih desain", systemImage: "square.grid.2x2")
                                    .font(FraxFont.semiBold(13))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 18)
                    }

                    // Form Detail Kartu & Live Rp Saldo Awal
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Detail & saldo awal")
                            .font(FraxFont.semiBold(14))
                            .foregroundStyle(FraxTheme.inkPrimary)

                        HStack(spacing: 10) {
                            TextField("", text: $labelName, prompt: Text("Nama dompet (cth: Gaji)").foregroundStyle(FraxTheme.mutedInk))
                                .font(FraxFont.medium(14))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .padding(13)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))

                            TextField("", text: $last4, prompt: Text("4 Digit").foregroundStyle(FraxTheme.mutedInk))
                                .font(FraxFont.medium(14))
                                .monospacedDigit()
                                .keyboardType(.numberPad)
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .frame(width: 96)
                                .padding(13)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                        }

                        FraxRupiahTextField(placeholder: "Rp 0 — Saldo awal", text: $balanceText)

                        // Hitung di Total Saldo Toggle (Exact Video 1 01:05!)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Hitung di total saldo")
                                    .font(FraxFont.semiBold(14))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Text("Sertakan saldo dompet ini di total Beranda")
                                    .font(FraxFont.regular(11.5))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }
                            Spacer()
                            FraxLiquidToggle(isOn: $includeInTotal)
                        }
                        .padding(14)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.hairline, lineWidth: 0.75))
                    }
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 26)
            }

            // Sticky 24K Champagne Gold Primary Save CTA
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                let bal = parseRupiahDigits(balanceText)
                store.addAccount(
                    name: labelName.isEmpty ? "Rekening Utama" : labelName,
                    preset: selectedPreset,
                    finish: .brand,
                    last4: last4.isEmpty ? "0000" : String(last4.suffix(4)),
                    balance: bal,
                    designAssetId: selectedDesignId,
                    customImageData: customPhotoData,
                    includeInTotal: includeInTotal
                )
                dismiss()
            } label: {
                Text("Simpan dompet")
                    .font(FraxFont.bold(16))
                    .foregroundStyle(FraxTheme.obsidian)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(FraxTheme.goldLight, in: Capsule())
                    .shadow(color: FraxTheme.gold.opacity(0.24), radius: 10, y: 4)
            }
            .buttonStyle(FraxTactileButtonStyle())
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(FraxTheme.canvas)
        }
    }

    private func pickPreset(_ preset: BankBrandPreset, defaultLabel: String) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        selectedPreset = preset
        selectedDesignId = preset.assetName
        customPhotoData = nil
        if labelName.isEmpty { labelName = defaultLabel }
        withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
            step = 2
        }
    }
}

// MARK: - Video 2 Exact Searchable 2-Column "Desain kartu" Gallery (207 Designs, 120fps NSCache!)
struct FullCardDesignGallerySheet: View {
    @Binding var selectedDesignId: String
    @Binding var customPhotoData: Data?
    var preferredBankQuery: String = ""
    @Environment(\.dismiss) private var dismiss

    @State private var searchQuery: String = ""
    @State private var selectedCat: CardStyleCategory = .all

    private let cols = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var matchingBankCards: [FraxCardDesignItem] {
        FraxCardDesignCatalog.matchingDesigns(for: preferredBankQuery)
    }

    private var filteredDesigns: [FraxCardDesignItem] {
        let base = FraxCardDesignCatalog.designs(in: selectedCat)
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return base }
        return base.filter {
            $0.name.localizedCaseInsensitiveContains(q)
                || $0.badgeCode.localizedCaseInsensitiveContains(q)
                || $0.category.rawValue.localizedCaseInsensitiveContains(q)
        }
    }

    private var studioDesigns: [FraxCardDesignItem] {
        FraxCardDesignCatalog.designs(in: .fraxStudio)
    }

    private var idrBankDesigns: [FraxCardDesignItem] {
        FraxCardDesignCatalog.designs(in: .bankWallet)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                VStack(spacing: 12) {
                    // Search Bar ("Cari bank atau desain...")
                    HStack(spacing: 9) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(FraxTheme.inkSecondary)
                        TextField("", text: $searchQuery, prompt: Text("Cari bank, dither, batik, atau warna...").foregroundStyle(FraxTheme.mutedInk))
                            .font(FraxFont.medium(13.5))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        if !searchQuery.isEmpty {
                            Button { searchQuery = "" } label: {
                                Image(systemName: "xmark.circle.fill").foregroundStyle(FraxTheme.mutedInk)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                    .padding(.horizontal, 18)
                    .padding(.top, 6)

                    // Category Filter Pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 7) {
                            ForEach(CardStyleCategory.allCases) { cat in
                                let active = selectedCat == cat
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    withAnimation(.snappy(duration: 0.22)) { selectedCat = cat }
                                } label: {
                                    Text(cat == .all ? "Semua (\(FraxCardDesignCatalog.allDesigns.count))" : cat.rawValue)
                                        .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                        .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 7.5)
                                        .background(active ? FraxTheme.darkCard : Color.white, in: Capsule())
                                        .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    // 2-Column 120fps Cached Card Gallery
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 22) {
                            if searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && selectedCat == .all {
                                // Section A: Cocok dengan <Bank> (Exact Video 2 00:02!)
                                if !matchingBankCards.isEmpty {
                                    gallerySection(title: "Cocok dengan \(preferredBankQuery)", items: Array(matchingBankCards.prefix(8)))
                                }

                                // Section B: Desain Frax Studio Artworks (Dither, Halftone, Grainy, Waves, Bauhaus, Dunes, Horizon Sun, Terrazzo!)
                                gallerySection(title: "Desain Frax", items: studioDesigns)

                                // Section C: Semua Desain IDR (109 Official Indonesian Bank & E-Wallet Editions!)
                                gallerySection(title: "Semua desain IDR (\(idrBankDesigns.count))", items: idrBankDesigns)
                            } else {
                                if filteredDesigns.isEmpty {
                                    VStack(spacing: 8) {
                                        Text("Desain tidak ditemukan")
                                            .font(FraxFont.semiBold(15))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text("Coba kata kunci seperti BCA, Mandiri, Dither, Batik, atau Tenun.")
                                            .font(FraxFont.regular(12.5))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 48)
                                } else {
                                    LazyVGrid(columns: cols, spacing: 14) {
                                        ForEach(filteredDesigns) { design in
                                            designTile(design)
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }
                            }
                        }
                        .padding(.bottom, 34)
                    }
                }
            }
            .navigationTitle("Desain kartu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13.5, weight: .bold))
                            .foregroundStyle(FraxTheme.inkPrimary)
                    }
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private func gallerySection(title: String, items: [FraxCardDesignItem]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(FraxFont.bold(15))
                .foregroundStyle(FraxTheme.inkPrimary)
                .padding(.horizontal, 18)

            LazyVGrid(columns: cols, spacing: 14) {
                ForEach(items) { design in
                    designTile(design)
                }
            }
            .padding(.horizontal, 18)
        }
    }

    private func designTile(_ design: FraxCardDesignItem) -> some View {
        let active = customPhotoData == nil && selectedDesignId == design.id
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            customPhotoData = nil
            selectedDesignId = design.id
            dismiss()
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                ZStack(alignment: .topTrailing) {
                    FraxCardArtworkView(assetId: design.id, useBitmapCache: true)
                        .frame(height: 102)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                    if active {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(FraxTheme.goldLight)
                            .background(Circle().fill(FraxTheme.obsidian).padding(2))
                            .padding(7)
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(active ? FraxTheme.gold : FraxTheme.hairline, lineWidth: active ? 2.4 : 0.75)
                )

                Text(design.name)
                    .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                    .foregroundStyle(active ? FraxTheme.goldDeep : FraxTheme.inkPrimary)
                    .lineLimit(1)
            }
        }
        .buttonStyle(FraxTactileButtonStyle())
    }
}
