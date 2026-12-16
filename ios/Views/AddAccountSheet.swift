import PhotosUI
import SwiftUI

/// Frax v8 Tambah Kartu (60% Pearl / 30% Dark / 20% Gold):
/// - COMPLETELY DECOUPLED 98-Design Visual Styling Slot (32 Bank/Wallet + 6 Luxury Foil + 60 Diverse Procedural Patterns!)
///   Any Bank, E-Wallet, e-Money, or Cash account can wear ANY of the 98 designs OR upload a custom photo!
/// - Live Rupiah Formula Input ("Rp 1.250.000") on Saldo Awal!
struct AddAccountSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var searchQuery: String = ""
    @State private var selectedCategory: AccountType = .bank
    @State private var selectedPreset: BankBrandPreset = ALL_ACCOUNT_PRESETS[0]
    @State private var selectedDesignCategory: CardStyleCategory = .all
    @State private var selectedDesignId: String = ALL_ACCOUNT_PRESETS[0].assetName // Syncs live when switching banks; freely overridable with any of 125 designs!
    @State private var customPhotoItem: PhotosPickerItem?
    @State private var customPhotoData: Data?
    @State private var labelName: String = "Rekening Utama"
    @State private var last4: String = ""
    @State private var balanceText: String = ""
    @State private var showAll98Catalog: Bool = false
    @State private var showGuide: Bool = false

    private var presetsForAccountType: [BankBrandPreset] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            return ALL_ACCOUNT_PRESETS.filter {
                $0.name.localizedCaseInsensitiveContains(q)
                    || $0.shortCode.localizedCaseInsensitiveContains(q)
                    || $0.type.rawValue.localizedCaseInsensitiveContains(q)
            }
        }
        return ALL_ACCOUNT_PRESETS.filter { $0.type == selectedCategory }
    }

    private var filteredDesigns: [FraxCardDesignItem] {
        let base = FraxCardDesignCatalog.designs(in: selectedDesignCategory)
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return base }
        let matched = base.filter { $0.name.localizedCaseInsensitiveContains(q) || $0.badgeCode.localizedCaseInsensitiveContains(q) }
        return matched.isEmpty ? base : matched
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            // 1. Live Interactive Card Preview (renders any of 98 designs OR custom photo!)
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
                            .padding(.top, 6)

                            // Quick Instant Search Bar (Search 59+ Official Banks/Wallets OR 125 Card Designs!)
                            HStack(spacing: 10) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(FraxTheme.goldDeep)
                                TextField("", text: $searchQuery, prompt: Text("Cari \(ALL_ACCOUNT_PRESETS.count)+ bank (BCA, Bank NTT, Jago, ShopeePay)...").foregroundStyle(FraxTheme.mutedInk))
                                    .font(FraxFont.medium(13.5))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                if !searchQuery.isEmpty {
                                    Button {
                                        searchQuery = ""
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 12)
                            .background(FraxTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.hairlineStrong, lineWidth: 0.85))
                            .padding(.horizontal, 18)

                            // 2. Account Type & Institution Selector (Strictly Account Identity — NOT locking card visuals!)
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("1. Jenis & Bank Resmi (\(presetsForAccountType.count))")
                                        .font(FraxFont.bold(14))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Spacer()
                                    Button {
                                        showGuide = true
                                    } label: {
                                        HStack(spacing: 4) {
                                            Image(systemName: "book.fill").font(.system(size: 10, weight: .bold))
                                            Text("Panduan").font(FraxFont.bold(11.5))
                                        }
                                        .foregroundStyle(FraxTheme.goldDeep)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(FraxTheme.goldLight.opacity(0.24), in: Capsule())
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }
                                .padding(.horizontal, 18)

                                HStack(spacing: 4) {
                                    ForEach(AccountType.allCases, id: \.self) { cat in
                                        let active = selectedCategory == cat
                                        Button {
                                            UISelectionFeedbackGenerator().selectionChanged()
                                            withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                                selectedCategory = cat
                                                if let first = ALL_ACCOUNT_PRESETS.first(where: { $0.type == cat }) {
                                                    selectedPreset = first
                                                    customPhotoData = nil
                                                    selectedDesignId = first.assetName
                                                }
                                            }
                                        } label: {
                                            Text(cat.rawValue)
                                                .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                                .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 9)
                                                .background(active ? FraxTheme.darkCard : Color.clear, in: Capsule())
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    }
                                }
                                .padding(4)
                                .fraxGlassCard(cornerRadius: 20)
                                .padding(.horizontal, 18)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(presetsForAccountType) { preset in
                                            let active = selectedPreset.id == preset.id
                                            Button {
                                                UISelectionFeedbackGenerator().selectionChanged()
                                                withAnimation(.snappy(duration: 0.24)) {
                                                    selectedPreset = preset
                                                    customPhotoData = nil
                                                    selectedDesignId = preset.assetName
                                                }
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

                            // 3. DECOUPLED Pure Visual Styling Slot: 98 Curated Card Artworks (Any Type Can Wear Any Design!)
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("2. Slot Gaya & Corak Kartu (Bebas Pilih)")
                                            .font(FraxFont.bold(14))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text("\(FraxCardDesignCatalog.allDesigns.count) desain artistik, batik, metal, marmer & bank")
                                            .font(FraxFont.regular(11))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    Spacer()
                                    Button {
                                        showAll98Catalog = true
                                    } label: {
                                        Text("Semua (\(FraxCardDesignCatalog.allDesigns.count)) ›")
                                            .font(FraxFont.bold(12))
                                            .foregroundStyle(FraxTheme.goldDeep)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 18)

                                // Style Category Filter Pills
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 7) {
                                        ForEach(CardStyleCategory.allCases) { styleCat in
                                            let active = selectedDesignCategory == styleCat
                                            Button {
                                                UISelectionFeedbackGenerator().selectionChanged()
                                                withAnimation(.snappy(duration: 0.24)) { selectedDesignCategory = styleCat }
                                            } label: {
                                                Text(styleCat.rawValue)
                                                    .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                                    .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                                    .padding(.horizontal, 13)
                                                    .padding(.vertical, 7)
                                                    .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: Capsule())
                                                    .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                            }
                                            .buttonStyle(FraxTactileButtonStyle())
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }

                                // Visual 98-Artwork Carousel + Custom Photo Upload Tile
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        PhotosPicker(selection: $customPhotoItem, matching: .images) {
                                            VStack(spacing: 6) {
                                                ZStack {
                                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                        .fill(FraxTheme.darkCard)
                                                        .frame(width: 112, height: 70)
                                                    VStack(spacing: 4) {
                                                        Image(systemName: "photo.badge.plus")
                                                            .font(.system(size: 18, weight: .semibold))
                                                            .foregroundStyle(FraxTheme.goldLight)
                                                        Text("Foto Galeri")
                                                            .font(FraxFont.bold(10))
                                                            .foregroundStyle(FraxTheme.darkInkPrimary)
                                                    }
                                                }
                                                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(customPhotoData != nil ? FraxTheme.gold : FraxTheme.hairline, lineWidth: customPhotoData != nil ? 2 : 0.8))

                                                Text("Custom Foto")
                                                    .font(FraxFont.medium(11))
                                                    .foregroundStyle(FraxTheme.inkSecondary)
                                            }
                                            .frame(width: 112)
                                        }
                                        .onChange(of: customPhotoItem) { _, item in
                                            Task {
                                                if let data = try? await item?.loadTransferable(type: Data.self) {
                                                    customPhotoData = data
                                                }
                                            }
                                        }

                                        ForEach(filteredDesigns) { design in
                                            let isSelected = customPhotoData == nil && selectedDesignId == design.id
                                            Button {
                                                UISelectionFeedbackGenerator().selectionChanged()
                                                withAnimation(.spring(response: 0.30, dampingFraction: 0.82)) {
                                                    customPhotoData = nil
                                                    selectedDesignId = design.id
                                                }
                                            } label: {
                                                VStack(alignment: .leading, spacing: 5) {
                                                    ZStack(alignment: .bottomLeading) {
                                                        FraxCardArtworkView(assetId: design.id)
                                                            .frame(width: 116, height: 70)
                                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                                        Text(design.badgeCode)
                                                            .font(FraxFont.extraBold(9))
                                                            .foregroundStyle(.white)
                                                            .padding(.horizontal, 6)
                                                            .padding(.vertical, 2.5)
                                                            .background(.black.opacity(0.55), in: Capsule())
                                                            .padding(6)
                                                    }
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .stroke(isSelected ? FraxTheme.gold : FraxTheme.hairline, lineWidth: isSelected ? 2.4 : 0.8)
                                                    )

                                                    Text(design.name)
                                                        .font(isSelected ? FraxFont.bold(11) : FraxFont.medium(11))
                                                        .foregroundStyle(isSelected ? FraxTheme.goldDeep : FraxTheme.inkSecondary)
                                                        .lineLimit(1)
                                                }
                                                .frame(width: 116)
                                            }
                                            .buttonStyle(FraxTactileButtonStyle())
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }
                            }

                            // 4. Detail Kartu & Live Rupiah Formula Input ("Rp 1.250.000")
                            VStack(alignment: .leading, spacing: 10) {
                                Text("3. Informasi Kartu & Saldo Awal")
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

                                // Live Rupiah Formula Input!
                                FraxRupiahTextField(placeholder: "Rp 0 — Saldo Awal", text: $balanceText)
                            }
                            .padding(.horizontal, 18)
                        }
                        .padding(.bottom, 24)
                    }

                    // Crisp 30% Obsidian + 20% Gold Primary CTA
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
                            customImageData: customPhotoData
                        )
                        dismiss()
                    } label: {
                        Text("Simpan & Hubungkan Kartu")
                            .font(FraxFont.bold(16))
                            .foregroundStyle(FraxTheme.goldLight)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(FraxTheme.darkCard, in: Capsule())
                            .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.4), lineWidth: 0.9))
                            .shadow(color: FraxTheme.obsidian.opacity(0.18), radius: 12, x: 0, y: 6)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(FraxTheme.canvas)
                }
            }
            .navigationTitle("Tambah Kartu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                        .font(FraxFont.semiBold(15))
                        .foregroundStyle(FraxTheme.goldDeep)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showGuide = true
                    } label: {
                        Label("Panduan", systemImage: "questionmark.circle.fill")
                            .font(FraxFont.semiBold(14))
                            .foregroundStyle(FraxTheme.goldDeep)
                    }
                }
            }
            .sheet(isPresented: $showAll98Catalog) {
                FullCardDesignGallerySheet(selectedDesignId: $selectedDesignId, customPhotoData: $customPhotoData)
            }
            .sheet(isPresented: $showGuide) {
                FraxGuideSheet()
            }
            .onAppear {
                if ProcessInfo.processInfo.arguments.contains("-UITestAddCard") {
                    balanceText = "Rp 5.250.000"
                    selectedDesignId = "proc_kawung_gold"
                }
            }
        }
    }
}

/// Full 98-Design Visual Gallery Sheet (32 Official Bank/Wallet + 6 Foil + 60 Diverse Procedural Patterns!)
struct FullCardDesignGallerySheet: View {
    @Binding var selectedDesignId: String
    @Binding var customPhotoData: Data?
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCat: CardStyleCategory = .all
    private let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()
                VStack(spacing: 12) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(CardStyleCategory.allCases) { cat in
                                let active = selectedCat == cat
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    withAnimation(.snappy(duration: 0.22)) { selectedCat = cat }
                                } label: {
                                    Text("\(cat.rawValue) (\(FraxCardDesignCatalog.designs(in: cat).count))")
                                        .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                        .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                        .padding(.horizontal, 13)
                                        .padding(.vertical, 8)
                                        .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: Capsule())
                                        .overlay(Capsule().stroke(active ? Color.clear : FraxTheme.hairline, lineWidth: 0.75))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                    .padding(.top, 8)

                    ScrollView(showsIndicators: false) {
                        LazyVGrid(columns: cols, spacing: 14) {
                            ForEach(FraxCardDesignCatalog.designs(in: selectedCat)) { design in
                                let active = customPhotoData == nil && selectedDesignId == design.id
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    customPhotoData = nil
                                    selectedDesignId = design.id
                                    dismiss()
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        ZStack(alignment: .bottomLeading) {
                                            FraxCardArtworkView(assetId: design.id)
                                                .frame(height: 98)
                                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                            Text(design.badgeCode)
                                                .font(FraxFont.extraBold(10))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 7)
                                                .padding(.vertical, 3)
                                                .background(.black.opacity(0.55), in: Capsule())
                                                .padding(8)
                                        }
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(active ? FraxTheme.gold : FraxTheme.hairline, lineWidth: active ? 2.4 : 0.8)
                                        )
                                        Text(design.name)
                                            .font(FraxFont.bold(12))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                            .lineLimit(1)
                                    }
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Galeri \(FraxCardDesignCatalog.allDesigns.count) Desain Kartu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Tutup") { dismiss() }
                        .font(FraxFont.semiBold(15))
                        .foregroundStyle(FraxTheme.goldDeep)
                }
            }
        }
    }
}
