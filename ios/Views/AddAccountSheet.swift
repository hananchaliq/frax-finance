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
    @State private var showPickerList: Bool = true

    private var brandsForCategory: [BankBrandPreset] {
        let byType = ALL_ACCOUNT_PRESETS.filter { $0.type == selectedCategory }
        if searchText.isEmpty { return byType }
        return byType.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.pearl.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        CardTemplateView(
                            institution: selectedBrand.name,
                            label: customLabel.isEmpty ? "Rekening Utama" : customLabel,
                            last4: last4.isEmpty ? "0000" : last4,
                            type: selectedBrand.type,
                            finish: selectedFinish,
                            balance: Double(balanceText.filter(\.isNumber)) ?? 0,
                            startHex: selectedBrand.startHex,
                            endHex: selectedBrand.endHex,
                            customImageData: nil,
                            masked: false
                        )
                        .padding(.horizontal)

                        // 4-Tab Category Pill
                        HStack(spacing: 4) {
                            ForEach(AccountType.allCases, id: \.self) { cat in
                                let isActive = selectedCategory == cat
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
                                        selectedCategory = cat
                                        if let first = ALL_ACCOUNT_PRESETS.first(where: { $0.type == cat }) { selectedBrand = first }
                                        showPickerList = (cat != .cash)
                                    }
                                } label: {
                                    Text(cat.rawValue)
                                        .font(.caption.weight(.semibold))
                                        .lineLimit(2)
                                        .multilineTextAlignment(.center)
                                        .foregroundStyle(isActive ? FraxTheme.obsidian : .secondary)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(isActive ? FraxTheme.goldLight : Color.clear, in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(5)
                        .background(Color.white, in: Capsule())
                        .padding(.horizontal)

                        if showPickerList && selectedCategory != .cash {
                            VStack(spacing: 10) {
                                HStack {
                                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                                    TextField("Cari \(selectedCategory.rawValue)...", text: $searchText)
                                }
                                .padding(12)
                                .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                ForEach(brandsForCategory) { brand in
                                    let isSelected = brand.id == selectedBrand.id
                                    Button {
                                        UISelectionFeedbackGenerator().selectionChanged()
                                        selectedBrand = brand
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { showPickerList = false }
                                    } label: {
                                        HStack(spacing: 12) {
                                            Text(brand.shortCode)
                                                .font(.system(size: 10, weight: .black))
                                                .foregroundStyle(.white)
                                                .frame(width: 36, height: 36)
                                                .background(Color(hex: brand.badgeHex), in: Circle())
                                            Text(brand.name).font(.subheadline.weight(.semibold)).foregroundStyle(FraxTheme.obsidian)
                                            Spacer()
                                            if isSelected {
                                                Image(systemName: "checkmark").font(.caption.weight(.bold)).foregroundStyle(FraxTheme.gold)
                                            }
                                        }
                                        .padding(12)
                                        .background(isSelected ? FraxTheme.pearl : Color.clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(16)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .padding(.horizontal)
                        } else {
                            VStack(spacing: 12) {
                                Picker("Material", selection: $selectedFinish) {
                                    ForEach(CardFinish.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                                }
                                .pickerStyle(.menu)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                                TextField("Label Kartu (cth: Rekening Utama)", text: $customLabel)
                                    .padding(14).background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                                if selectedCategory != .cash {
                                    TextField("4 Digit Terakhir (opsional)", text: $last4)
                                        .keyboardType(.numberPad)
                                        .padding(14).background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }

                                TextField("Saldo Awal (Rp)", text: $balanceText)
                                    .keyboardType(.numberPad)
                                    .padding(14).background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                                Button {
                                    let cleanLast4 = String(last4.filter(\.isNumber).prefix(4))
                                    let balance = Double(balanceText.filter(\.isNumber)) ?? 0
                                    store.addAccount(
                                        name: customLabel.isEmpty ? "Rekening Utama" : customLabel,
                                        institution: selectedBrand.name,
                                        type: selectedBrand.type,
                                        finish: selectedFinish,
                                        last4: cleanLast4.isEmpty ? "0000" : cleanLast4,
                                        balance: balance,
                                        startHex: selectedBrand.startHex,
                                        endHex: selectedBrand.endHex
                                    )
                                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                                    dismiss()
                                } label: {
                                    Text("Simpan & Hubungkan Kartu")
                                        .font(.headline.weight(.semibold))
                                        .foregroundStyle(FraxTheme.obsidian)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 15)
                                        .background(FraxTheme.goldLight, in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Tambah Akun Baru")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
            }
        }
    }
}
