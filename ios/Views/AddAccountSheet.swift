import SwiftUI

/// Overhauled Tambah Kartu Sheet:
/// Live Textured Card Preview -> 4-Tab Category -> Visual Mini-Card Artwork Carousel + 'Lihat Semua' Picker
/// -> 7 Luxury Card Finishes -> Immediately Visible Form Inputs -> Fixed Gold Bottom CTA.
struct AddAccountSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategory: AccountType = .bank
    @State private var selectedBrand: BankBrandPreset = ALL_ACCOUNT_PRESETS[0]
    @State private var selectedFinish: CardFinish = .brand
    @State private var customLabel: String = "Rekening Utama"
    @State private var last4: String = ""
    @State private var balanceText: String = ""
    @State private var showFullCatalog = false
    @State private var catalogSearch = ""

    private var brandsForCategory: [BankBrandPreset] {
        ALL_ACCOUNT_PRESETS.filter { $0.type == selectedCategory }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.pearl.ignoresSafeArea()

                VStack(spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            // 1. Live Realistic Textured Card Preview
                            CardTemplateView(
                                institution: selectedBrand.name,
                                label: customLabel.isEmpty ? "Rekening Utama" : customLabel,
                                last4: last4.isEmpty ? "0000" : last4,
                                type: selectedBrand.type,
                                finish: selectedFinish,
                                balance: Double(balanceText.filter(\.isNumber)) ?? 0,
                                assetName: selectedBrand.assetName,
                                networkBadge: selectedBrand.networkBadge,
                                hasEmvChip: selectedBrand.hasEmvChip,
                                customImageData: nil,
                                masked: false
                            )

                            // 2. Clean 4-Tab Category Strip (Zero Truncation!)
                            HStack(spacing: 4) {
                                ForEach(AccountType.allCases, id: \.self) { cat in
                                    let isActive = selectedCategory == cat
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                                            selectedCategory = cat
                                            if let first = ALL_ACCOUNT_PRESETS.first(where: { $0.type == cat }) {
                                                selectedBrand = first
                                            }
                                        }
                                    } label: {
                                        Text(cat.rawValue)
                                            .font(FraxFont.bold(12))
                                            .foregroundStyle(isActive ? FraxTheme.obsidian : FraxTheme.mutedInk)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(isActive ? FraxTheme.goldLight : Color.clear, in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(4)
                            .background(Color.white, in: Capsule())

                            // 3. Visual Mini-Card Artwork Carousel + 'Lihat Semua (32)' Button
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Desain Kartu \(selectedCategory.rawValue)")
                                        .font(FraxFont.bold(13))
                                        .foregroundStyle(FraxTheme.obsidian)
                                    Spacer()
                                    Button {
                                        showFullCatalog = true
                                    } label: {
                                        Text("Lihat Semua (\(ALL_ACCOUNT_PRESETS.count)) ›")
                                            .font(FraxFont.semiBold(12))
                                            .foregroundStyle(FraxTheme.gold)
                                    }
                                    .buttonStyle(.plain)
                                }

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(brandsForCategory) { brand in
                                            let isSelected = brand.id == selectedBrand.id
                                            Button {
                                                UISelectionFeedbackGenerator().selectionChanged()
                                                withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                                                    selectedBrand = brand
                                                }
                                            } label: {
                                                VStack(alignment: .leading, spacing: 5) {
                                                    ZStack(alignment: .bottomLeading) {
                                                        Image(brand.assetName)
                                                            .resizable()
                                                            .scaledToFill()
                                                            .frame(width: 112, height: 68)
                                                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                                        Text(brand.shortCode)
                                                            .font(FraxFont.extraBold(9))
                                                            .foregroundStyle(.white)
                                                            .padding(.horizontal, 6)
                                                            .padding(.vertical, 2)
                                                            .background(.black.opacity(0.45), in: Capsule())
                                                            .padding(6)
                                                    }
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .stroke(isSelected ? FraxTheme.gold : Color.clear, lineWidth: 2.2)
                                                    )
                                                    Text(brand.name)
                                                        .font(FraxFont.semiBold(11))
                                                        .foregroundStyle(isSelected ? FraxTheme.obsidian : FraxTheme.mutedInk)
                                                        .lineLimit(1)
                                                        .frame(width: 112, alignment: .leading)
                                                }
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }

                            // 4. 7 Luxury Card Finish Options
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Styling & Material (\(CardFinish.allCases.count) Pilihan)")
                                    .font(FraxFont.bold(13))
                                    .foregroundStyle(FraxTheme.obsidian)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(CardFinish.allCases, id: \.self) { fin in
                                            let active = selectedFinish == fin
                                            Button {
                                                UISelectionFeedbackGenerator().selectionChanged()
                                                selectedFinish = fin
                                            } label: {
                                                Text(fin.rawValue)
                                                    .font(FraxFont.semiBold(12))
                                                    .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.obsidian)
                                                    .padding(.horizontal, 13)
                                                    .padding(.vertical, 8)
                                                    .background(active ? FraxTheme.obsidian : Color.white, in: Capsule())
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }

                            // 5. Immediately Visible Form Fields (High Contrast!)
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Informasi Kartu & Saldo")
                                    .font(FraxFont.bold(13))
                                    .foregroundStyle(FraxTheme.obsidian)

                                HStack(spacing: 10) {
                                    TextField("", text: $customLabel, prompt: Text("Label Kartu").foregroundStyle(FraxTheme.mutedInk))
                                        .font(FraxFont.medium(14))
                                        .foregroundStyle(FraxTheme.obsidian)
                                        .padding(13)
                                        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                                    if selectedCategory != .cash {
                                        TextField("", text: $last4, prompt: Text("4 Digit").foregroundStyle(FraxTheme.mutedInk))
                                            .font(FraxFont.semiBold(14))
                                            .monospacedDigit()
                                            .keyboardType(.numberPad)
                                            .foregroundStyle(FraxTheme.obsidian)
                                            .frame(width: 96)
                                            .padding(13)
                                            .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    }
                                }

                                TextField("", text: $balanceText, prompt: Text("Saldo Awal (Rp)").foregroundStyle(FraxTheme.mutedInk))
                                    .font(FraxFont.bold(16))
                                    .monospacedDigit()
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(14)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }
                        .padding(18)
                    }

                    // 6. Fixed Gold CTA Bar
                    VStack {
                        Button {
                            let cleanLast4 = String(last4.filter(\.isNumber).prefix(4))
                            let balance = Double(balanceText.filter(\.isNumber)) ?? 0
                            store.addAccount(
                                name: customLabel.isEmpty ? "Rekening Utama" : customLabel,
                                preset: selectedBrand,
                                finish: selectedFinish,
                                last4: cleanLast4.isEmpty ? "0000" : cleanLast4,
                                balance: balance
                            )
                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                            dismiss()
                        } label: {
                            Text("Simpan & Hubungkan Kartu")
                                .font(FraxFont.bold(15))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(FraxTheme.pearl)
                }
            }
            .navigationTitle("Tambah Kartu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                        .font(FraxFont.semiBold(14))
                        .foregroundStyle(FraxTheme.obsidian)
                }
            }
            .sheet(isPresented: $showFullCatalog) {
                NavigationStack {
                    List {
                        ForEach(ALL_ACCOUNT_PRESETS.filter { catalogSearch.isEmpty || $0.name.localizedCaseInsensitiveContains(catalogSearch) }) { item in
                            Button {
                                selectedCategory = item.type
                                selectedBrand = item
                                showFullCatalog = false
                            } label: {
                                HStack(spacing: 12) {
                                    Image(item.assetName)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 56, height: 36)
                                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.name).font(FraxFont.bold(14)).foregroundStyle(FraxTheme.obsidian)
                                        Text("\(item.type.rawValue) • \(item.networkBadge)").font(FraxFont.medium(11)).foregroundStyle(FraxTheme.mutedInk)
                                    }
                                    Spacer()
                                    if item.id == selectedBrand.id {
                                        Image(systemName: "checkmark.circle.fill").foregroundStyle(FraxTheme.gold)
                                    }
                                }
                            }
                        }
                    }
                    .searchable(text: $catalogSearch, prompt: "Cari 32 bank / e-wallet / e-money")
                    .navigationTitle("Semua Template (32)")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Tutup") { showFullCatalog = false } } }
                }
            }
        }
    }
}
