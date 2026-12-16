import SwiftUI

struct ConfirmTransactionSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State var merchant: String
    @State var amount: Double
    @State var type: TransactionType
    @State var category: String
    @State var accountId: UUID
    let source: TransactionSource
    let noteText: String

    @State private var dragOffset: CGFloat = 0
    @State private var isEditing = false
    @State private var amountText = ""

    private var account: WalletAccount? {
        store.accounts.first(where: { $0.id == accountId }) ?? store.accounts.first
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text(merchant).font(.subheadline.weight(.medium)).foregroundStyle(.secondary).padding(.top, 8)
                Text("\(type == .income ? "+" : "-") \(formatIDR(amount))")
                    .font(FraxFont.extraBold(34))
                    .monospacedDigit()
                    .foregroundStyle(type == .income ? FraxTheme.emerald : FraxTheme.coral)

                Picker("Tipe", selection: $type) {
                    Text("Pengeluaran").tag(TransactionType.expense)
                    Text("Pemasukan").tag(TransactionType.income)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                HStack(spacing: 12) {
                    Menu {
                        ForEach(store.accounts) { acc in Button(acc.institution) { accountId = acc.id } }
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(account?.institution.prefix(3).uppercased() ?? "AKN")
                                .font(.caption2.weight(.black)).foregroundStyle(.white)
                                .frame(width: 32, height: 32)
                                .background(Color(hex: account?.startHex ?? "121316"), in: Circle())
                            Text(account?.institution ?? "Pilih Akun").font(.subheadline.weight(.semibold))
                            Text("Sumber Dana").font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                        .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }.buttonStyle(.plain)

                    Menu {
                        ForEach(["Makan & Minum", "Transportasi", "Belanja", "Listrik & Air", "Langganan AI", "Gaji Pokok"], id: \.self) { c in Button(c) { category = c } }
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: "tag.fill").font(.subheadline).foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 32, height: 32).background(FraxTheme.goldLight, in: Circle())
                            Text(category).font(.subheadline.weight(.semibold)).lineLimit(1)
                            Text("Kategori").font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                        .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }.buttonStyle(.plain)
                }.padding(.horizontal)

                HStack(spacing: 12) {
                    Image(systemName: "doc.text").foregroundStyle(FraxTheme.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(noteText).font(.subheadline.weight(.semibold)).lineLimit(2)
                        Text("Catatan • \(source.rawValue)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(14)
                .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .padding(.horizontal)

                if isEditing {
                    HStack(spacing: 8) {
                        TextField("Judul", text: $merchant).textFieldStyle(.roundedBorder)
                        TextField("Nominal (Rp)", text: Binding(
                            get: { amountText },
                            set: { newVal in
                                amountText = formatLiveRupiahInput(newVal)
                                let num = parseRupiahDigits(amountText)
                                if num > 0 { amount = num }
                            }
                        )).keyboardType(.numberPad).textFieldStyle(.roundedBorder)
                    }.padding(.horizontal)
                }

                Spacer()

                // Swipe-to-Save Pill ('>> Simpan')
                GeometryReader { geo in
                    let maxTravel = max(120, geo.size.width - 120)
                    HStack {
                        ZStack(alignment: .leading) {
                            Capsule().fill(FraxTheme.obsidian).frame(height: 56)
                            Text("Geser untuk Simpan").font(.subheadline.weight(.semibold)).foregroundStyle(.white.opacity(0.75)).frame(maxWidth: .infinity)
                            HStack {
                                Image(systemName: "chevron.right.2")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .frame(width: 48, height: 48)
                                    .background(FraxTheme.goldLight, in: Circle())
                                    .offset(x: 4 + dragOffset)
                                    .gesture(
                                        DragGesture()
                                            .onChanged { v in dragOffset = min(max(0, v.translation.width), maxTravel) }
                                            .onEnded { _ in
                                                if dragOffset > maxTravel * 0.6 { saveAndClose() }
                                                else { withAnimation(.spring()) { dragOffset = 0 } }
                                            }
                                    )
                                    .onTapGesture { saveAndClose() }
                                Spacer()
                            }
                        }
                        Button {
                            amountText = formatLiveRupiahInput(String(Int(amount)))
                            withAnimation { isEditing.toggle() }
                        } label: {
                            Image(systemName: "pencil").font(.headline).frame(width: 52, height: 52).background(FraxTheme.pearl, in: Circle())
                        }.buttonStyle(.plain)
                    }
                }
                .frame(height: 58).padding(.horizontal).padding(.bottom, 12)
            }
            .navigationTitle("Konfirmasi Transaksi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Tutup") { dismiss() } }
            }
        }
    }

    private func saveAndClose() {
        store.addTransaction(accountId: accountId, merchant: merchant, amount: amount, type: type, category: category, source: source, note: noteText)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}
