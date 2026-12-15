import SwiftUI

struct AddAccountSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategory: AccountType = .bank
    @State private var selectedBrand: BankBrandPreset = ALL_ACCOUNT_PRESETS[0]
    @State private var selectedFinish: CardFinish = .brand
    @State private var searchText: String = ""
    @State private var customLabel: String = "Rekening Utama"
    @State private var last4: String = ""
    @State private var balanceText: String = ""

    private var brandsForCategory: [BankBrandPreset] {
        let byType = ALL_ACCOUNT_PRESETS.filter { $0.type == selectedCategory }
        if searchText.isEmpty { return byType }
        return byType.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.pearl.ignoresSafeArea()

                VStack(spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 18) {
                            // 1. Live Realistic Card Preview
                            CardTemplateView(
                                institution: selectedBrand.name,
                                label: customLabel.isEmpty ? "Rekening Utama" : customLabel,
                                last4: last4.isEmpty ? "0000" : last4,
                                type: selectedBrand.type,
                                finish: selectedFinish,
                                balance: Double(balanceText.filter(\.isNumber)) ?? 0,
                                startHex: selectedBrand.startHex,
                                endHex: selectedBrand.endHex,
                                networkBadge: selectedBrand.networkBadge,
                                pattern: selectedBrand.pattern,
                                hasEmvChip: selectedBrand.hasEmvChip,
                                customImageData: nil,
                                masked: false
                            )

                            // 2. 4-Tab Category Strip
                            HStack(spacing: 4) {
                                ForEach(AccountType.allCases, id: \.self) { cat in
                                    let isActive = selectedCategory == cat
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                                            selectedCategory = cat
                                            if let first = ALL_ACCOUNT_PRESETS.first(where: { $0.type == cat }) { selectedBrand = first }
                                        }
                                    } label: {
                                        Text(cat.rawValue)
                                            .font(.caption.weight(.bold))
                                            .lineLimit(1)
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

                            // 3. Card Finish Pills (Original, Obsidian, 24K Gold, Pearl)
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Material Kartu")
                                    .font(.caption.weight(.bold))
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
                                                    .font(.caption.weight(.semibold))
                                                    .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.obsidian)
                                                    .padding(.horizontal, 14)
                                                    .padding(.vertical, 8)
                                                    .background(active ? FraxTheme.obsidian : Color.white, in: Capsule())
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                }
                            }

                            // 4. Searchable Template Grid (32 Templates!)
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Pilih Template (\(brandsForCategory.count))")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(FraxTheme.obsidian)

                                HStack(spacing: 8) {
                                    Image(systemName: "magnifyingglass").foregroundStyle(FraxTheme.mutedInk)
                                    TextField("Cari bank / e-wallet / e-money...", text: $searchText)
                                        .foregroundStyle(FraxTheme.obsidian)
                                }
                                .padding(12)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                                    ForEach(brandsForCategory) { brand in
                                        let isSelected = brand.id == selectedBrand.id
                                        Button {
                                            UISelectionFeedbackGenerator().selectionChanged()
                                            selectedBrand = brand
                                        } label: {
                                            HStack(spacing: 8) {
                                                Text(brand.shortCode)
                                                    .font(.system(size: 9, weight: .black, design: .rounded))
                                                    .foregroundStyle(.white)
                                                    .frame(width: 30, height: 30)
                                                    .background(Color(hex: brand.badgeHex), in: Circle())
                                                Text(brand.name)
                                                    .font(.caption.weight(.bold))
                                                    .foregroundStyle(isSelected ? FraxTheme.goldLight : FraxTheme.obsidian)
                                                    .lineLimit(1)
                                                Spacer()
                                            }
                                            .padding(10)
                                            .background(isSelected ? FraxTheme.obsidian : Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .stroke(isSelected ? FraxTheme.gold : Color.black.opacity(0.06), lineWidth: 1)
                                            )
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }

                            // 5. Well-Spaced Account Inputs (High Contrast Ink)
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Detail Saldo & Nomor")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(FraxTheme.obsidian)

                                TextField("Label Kartu (cth: Tabungan Utama)", text: $customLabel)
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(14)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                                if selectedCategory != .cash {
                                    TextField("4 Digit Terakhir (opsional)", text: $last4)
                                        .keyboardType(.numberPad)
                                        .foregroundStyle(FraxTheme.obsidian)
                                        .padding(14)
                                        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }

                                TextField("Saldo Awal (Rp)", text: $balanceText)
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(14)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                        }
                        .padding(18)
                    }

                    // 6. Fixed Bottom CTA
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
                                .font(.headline.weight(.bold))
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
                    Button("Batal") { dismiss() }.foregroundStyle(FraxTheme.obsidian)
                }
            }
        }
    }
}
