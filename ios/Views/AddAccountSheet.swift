import SwiftUI

/// Dark OLED Liquid Glass edition of Frax's acclaimed Tambah Kartu (36 real textured artworks + 7 finishes)
struct AddAccountSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategory: AccountType = .bank
    @State private var selectedPreset: BankBrandPreset = ALL_ACCOUNT_PRESETS[0]
    @State private var selectedFinish: CardFinish = .brand
    @State private var labelName: String = "Rekening Utama"
    @State private var last4: String = ""
    @State private var balanceText: String = ""
    @State private var showAllCatalog: Bool = false

    private var filteredPresets: [BankBrandPreset] {
        ALL_ACCOUNT_PRESETS.filter { $0.type == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.canvas.ignoresSafeArea()

                VStack(spacing: 0) {
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            // 1. Live Textured Card Preview
                            CardTemplateView(
                                institution: selectedPreset.name,
                                label: labelName.isEmpty ? "Rekening Utama" : labelName,
                                last4: last4.isEmpty ? "0000" : last4,
                                type: selectedPreset.type,
                                finish: selectedFinish,
                                balance: Double(balanceText.filter(\.isNumber)) ?? 0,
                                assetName: selectedPreset.assetName,
                                networkBadge: selectedPreset.networkBadge,
                                hasEmvChip: selectedPreset.hasEmvChip,
                                customImageData: nil,
                                masked: false
                            )
                            .padding(.horizontal, 18)
                            .padding(.top, 6)

                            // 2. 4-Tab Liquid Glass Category Switcher
                            HStack(spacing: 6) {
                                ForEach(AccountType.allCases, id: \.self) { cat in
                                    let active = selectedCategory == cat
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                            selectedCategory = cat
                                            if let first = ALL_ACCOUNT_PRESETS.first(where: { $0.type == cat }) {
                                                selectedPreset = first
                                            }
                                        }
                                    } label: {
                                        Text(cat.rawValue)
                                            .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                            .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkSecondary)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(active ? FraxTheme.goldLight : Color.clear, in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(4)
                            .fraxGlassCard(cornerRadius: 22)
                            .padding(.horizontal, 18)

                            // 3. Visual Mini-Card Artwork Carousel + Lihat Semua (32)
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text("Desain Kartu \(selectedCategory.rawValue)")
                                        .font(FraxFont.bold(15))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Spacer()
                                    Button {
                                        showAllCatalog = true
                                    } label: {
                                        Text("Lihat Semua (\(ALL_ACCOUNT_PRESETS.count)) ›")
                                            .font(FraxFont.semiBold(13))
                                            .foregroundStyle(FraxTheme.goldLight)
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 18)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(filteredPresets) { preset in
                                            let isSelected = selectedPreset.id == preset.id
                                            Button {
                                                UISelectionFeedbackGenerator().selectionChanged()
                                                withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                                                    selectedPreset = preset
                                                    selectedFinish = .brand
                                                }
                                            } label: {
                                                VStack(alignment: .leading, spacing: 6) {
                                                    ZStack(alignment: .bottomLeading) {
                                                        Image(preset.assetName)
                                                            .resizable()
                                                            .scaledToFill()
                                                            .frame(width: 120, height: 74)
                                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                                        Text(preset.shortCode)
                                                            .font(FraxFont.extraBold(10))
                                                            .foregroundStyle(.white)
                                                            .padding(.horizontal, 6)
                                                            .padding(.vertical, 3)
                                                            .background(.black.opacity(0.55), in: Capsule())
                                                            .padding(6)
                                                    }
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .stroke(isSelected ? FraxTheme.goldLight : Color.white.opacity(0.14), lineWidth: isSelected ? 2.2 : 0.8)
                                                    )

                                                    Text(preset.name)
                                                        .font(isSelected ? FraxFont.bold(12) : FraxFont.medium(12))
                                                        .foregroundStyle(isSelected ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                                        .lineLimit(1)
                                                }
                                                .frame(width: 120)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }
                            }

                            // 4. Styling & Material (7 Pilihan)
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Styling & Material (7 Pilihan)")
                                    .font(FraxFont.bold(15))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .padding(.horizontal, 18)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(CardFinish.allCases, id: \.self) { fin in
                                            let active = selectedFinish == fin
                                            Button {
                                                UISelectionFeedbackGenerator().selectionChanged()
                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selectedFinish = fin }
                                            } label: {
                                                Text(fin.rawValue)
                                                    .font(active ? FraxFont.bold(12) : FraxFont.medium(12))
                                                    .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                                                    .padding(.horizontal, 14)
                                                    .padding(.vertical, 9)
                                                    .background(active ? FraxTheme.goldLight : Color(hex: "1B1E24"), in: Capsule())
                                                    .overlay(Capsule().stroke(Color.white.opacity(active ? 0.3 : 0.12), lineWidth: 0.8))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.horizontal, 18)
                                }
                            }

                            // 5. Form Inputs
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Informasi Kartu & Saldo")
                                    .font(FraxFont.bold(15))
                                    .foregroundStyle(FraxTheme.inkPrimary)

                                HStack(spacing: 10) {
                                    TextField("", text: $labelName, prompt: Text("Label (cth: Utama)").foregroundStyle(FraxTheme.inkSecondary))
                                        .font(FraxFont.medium(14))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                        .padding(14)
                                        .fraxGlassCard(cornerRadius: 14)

                                    TextField("", text: $last4, prompt: Text("4 Digit").foregroundStyle(FraxTheme.inkSecondary))
                                        .font(FraxFont.medium(14))
                                        .monospacedDigit()
                                        .keyboardType(.numberPad)
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                        .frame(width: 96)
                                        .padding(14)
                                        .fraxGlassCard(cornerRadius: 14)
                                }

                                TextField("", text: $balanceText, prompt: Text("Saldo Awal (Rp)").foregroundStyle(FraxTheme.inkSecondary))
                                    .font(FraxFont.bold(16))
                                    .monospacedDigit()
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .padding(14)
                                    .fraxGlassCard(cornerRadius: 14)
                            }
                            .padding(.horizontal, 18)
                        }
                        .padding(.bottom, 24)
                    }

                    // Fixed Gold Save CTA
                    Button {
                        let bal = Double(balanceText.filter(\.isNumber)) ?? 0
                        let digits = String(last4.filter(\.isNumber).prefix(4))
                        store.addAccount(
                            name: labelName.isEmpty ? "Rekening Utama" : labelName,
                            preset: selectedPreset,
                            finish: selectedFinish,
                            last4: digits.isEmpty ? "0000" : digits,
                            balance: bal
                        )
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        dismiss()
                    } label: {
                        Text("Simpan & Hubungkan Kartu")
                            .font(FraxFont.bold(16))
                            .foregroundStyle(FraxTheme.obsidian)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(LinearGradient(colors: [FraxTheme.goldGlow, FraxTheme.goldLight], startPoint: .leading, endPoint: .trailing), in: Capsule())
                            .shadow(color: FraxTheme.goldLight.opacity(0.35), radius: 10, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(Color(hex: "0E1014").opacity(0.95))
                }
            }
            .navigationTitle("Tambah Kartu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                        .font(FraxFont.medium(15))
                        .foregroundStyle(FraxTheme.goldLight)
                }
            }
            .sheet(isPresented: $showAllCatalog) {
                FullCardCatalogSheet(selectedPreset: $selectedPreset, selectedCategory: $selectedCategory)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct FullCardCatalogSheet: View {
    @Binding var selectedPreset: BankBrandPreset
    @Binding var selectedCategory: AccountType
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var results: [BankBrandPreset] {
        query.isEmpty ? ALL_ACCOUNT_PRESETS : ALL_ACCOUNT_PRESETS.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 14) {
                    ForEach(results) { preset in
                        Button {
                            selectedPreset = preset
                            selectedCategory = preset.type
                            dismiss()
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Image(preset.assetName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 92)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(selectedPreset.id == preset.id ? FraxTheme.goldLight : Color.white.opacity(0.14), lineWidth: selectedPreset.id == preset.id ? 2 : 0.8)
                                    )
                                Text(preset.name)
                                    .font(FraxFont.bold(13))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                    .lineLimit(1)
                                Text("\(preset.type.rawValue) • \(preset.networkBadge)")
                                    .font(FraxFont.regular(11))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(FraxTheme.canvas.ignoresSafeArea())
            .searchable(text: $query, prompt: "Cari BCA, Mandiri, ShopeePay, Flazz...")
            .navigationTitle("Katalog Kartu (\(ALL_ACCOUNT_PRESETS.count))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Tutup") { dismiss() }.foregroundStyle(FraxTheme.goldLight)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
