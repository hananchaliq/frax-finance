import SwiftUI

struct TransactionDetailSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    let transaction: FinanceTransaction
    @State private var isEditing = false
    @State private var editTitle = ""
    @State private var editAmountText = ""

    private var account: WalletAccount? {
        store.accounts.first(where: { $0.id == transaction.accountId })
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Text(transaction.title).font(.subheadline.weight(.medium)).foregroundStyle(.secondary).padding(.top, 8)
                Text("\(transaction.type == .income ? "+" : "-") \(formatIDR(transaction.amount))")
                    .font(FraxFont.extraBold(34))
                    .monospacedDigit()
                    .foregroundStyle(transaction.type == .income ? FraxTheme.emerald : FraxTheme.coral)

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(account?.institution.prefix(3).uppercased() ?? "AKN")
                            .font(.caption2.weight(.black))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(Color(hex: account?.startHex ?? "121316"), in: Circle())
                        Text(account?.institution ?? "Akun").font(.subheadline.weight(.semibold))
                        Text("Sumber Dana").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .fraxGlassCard(cornerRadius: 18)

                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: "tag.fill")
                            .font(.subheadline)
                            .foregroundStyle(FraxTheme.obsidian)
                            .frame(width: 32, height: 32)
                            .background(FraxTheme.goldLight, in: Circle())
                        Text(transaction.category).font(.subheadline.weight(.semibold))
                        Text("Kategori").font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .fraxGlassCard(cornerRadius: 18)
                }
                .padding(.horizontal)

                HStack(spacing: 12) {
                    Image(systemName: "calendar").foregroundStyle(FraxTheme.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(transaction.timestamp.formatted(date: .long, time: .shortened)).font(.subheadline.weight(.semibold))
                        Text("Sumber: \(transaction.source.rawValue)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(14)
                .fraxGlassCard(cornerRadius: 18)
                .padding(.horizontal)

                if isEditing {
                    VStack(spacing: 10) {
                        TextField("Judul", text: $editTitle).textFieldStyle(.roundedBorder)
                        TextField("Nominal (Rp)", text: Binding(
                            get: { editAmountText },
                            set: { editAmountText = formatLiveRupiahInput($0) }
                        )).keyboardType(.numberPad).textFieldStyle(.roundedBorder)
                        Button("Simpan Perubahan") {
                            let parsed = parseRupiahDigits(editAmountText)
                            let val = parsed > 0 ? parsed : transaction.amount
                            store.updateTransaction(id: transaction.id, newTitle: editTitle, newCategory: transaction.category, newAmount: val)
                            dismiss()
                        }
                        .buttonStyle(.borderedProminent).tint(FraxTheme.gold)
                    }.padding(.horizontal)
                }

                Spacer()

                HStack(spacing: 12) {
                    Button {
                        editTitle = transaction.title
                        editAmountText = formatLiveRupiahInput(String(Int(transaction.amount)))
                        withAnimation { isEditing.toggle() }
                    } label: {
                        Label("Edit", systemImage: "pencil")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(FraxTheme.pearl, in: Capsule())
                    }.buttonStyle(.plain)

                    Button {
                        UINotificationFeedbackGenerator().notificationOccurred(.warning)
                        store.deleteTransaction(id: transaction.id)
                        dismiss()
                    } label: {
                        Label("Hapus", systemImage: "trash")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(FraxTheme.coral, in: Capsule())
                    }.buttonStyle(.plain)
                }
                .padding(.horizontal).padding(.bottom, 16)
            }
            .navigationTitle("Detail Transaksi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Tutup") { dismiss() }
                }
            }
        }.presentationDetents([.medium, .large])
    }
}
