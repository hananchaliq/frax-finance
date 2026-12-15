import SwiftUI

struct WalletView: View {
    @EnvironmentObject var store: FraxStore
    var onNavigateToCalendar: () -> Void

    @State private var selectedCardId: UUID?
    @State private var customizingAccount: WalletAccount?
    @State private var showAddAccount = false
    @State private var showTransferSheet = false

    var body: some View {
        ZStack {
            FraxTheme.pearl.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header Saldo + 3 Action Squircle Buttons
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Total Saldo Kartu")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(formatIDR(store.totalBalance, masked: store.hideBalances))
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(FraxTheme.obsidian)
                        }
                        Spacer()
                        HStack(spacing: 8) {
                            Button {
                                UISelectionFeedbackGenerator().selectionChanged()
                                store.toggleHideBalances()
                            } label: {
                                Image(systemName: store.hideBalances ? "eye.slash" : "eye")
                                    .frame(width: 40, height: 40)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }.buttonStyle(.plain)

                            Button {
                                showTransferSheet = true
                            } label: {
                                Image(systemName: "arrow.left.arrow.right")
                                    .frame(width: 40, height: 40)
                                    .background(Color.white, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }.buttonStyle(.plain).disabled(store.accounts.count < 2)

                            Button {
                                showAddAccount = true
                            } label: {
                                Image(systemName: "plus")
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .frame(width: 40, height: 40)
                                    .background(FraxTheme.goldLight, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }.buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)

                    // Langganan Carousel
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Langganan").font(.headline.weight(.bold)).foregroundStyle(FraxTheme.obsidian)
                            Spacer()
                            Button { onNavigateToCalendar() } label: {
                                Text("\(formatIDR(store.monthlySubscriptionTotal, masked: store.hideBalances))/bln ›")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }.buttonStyle(.plain)
                        }.padding(.horizontal)

                        if store.subscriptions.isEmpty {
                            Button { onNavigateToCalendar() } label: {
                                HStack {
                                    Image(systemName: "calendar.badge.plus").foregroundStyle(FraxTheme.gold)
                                    Text("Tambah tagihan AI, Listrik PLN, Air PDAM, atau WiFi")
                                        .font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                }
                                .padding(14)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .padding(.horizontal)
                            }.buttonStyle(.plain)
                        } else {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(store.subscriptions) { sub in
                                        VStack(alignment: .leading) {
                                            Text(sub.name).font(.subheadline.weight(.bold)).foregroundStyle(.white).lineLimit(1)
                                            Spacer()
                                            Text(formatIDR(sub.amount, masked: store.hideBalances)).font(.subheadline.weight(.bold)).monospacedDigit().foregroundStyle(.white)
                                            Text("Tgl \(sub.billingDay)").font(.caption2).foregroundStyle(.white.opacity(0.8))
                                        }
                                        .padding(14)
                                        .frame(width: 142, height: 94, alignment: .leading)
                                        .background(Color(hex: sub.accentHex), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    }
                                }.padding(.horizontal)
                            }
                        }
                    }

                    // Stacked Cards
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Kartu Terkoneksi").font(.headline.weight(.bold)).foregroundStyle(FraxTheme.obsidian).padding(.horizontal)

                        if store.accounts.isEmpty {
                            VStack(spacing: 14) {
                                Image(systemName: "wallet.pass.fill").font(.system(size: 44)).foregroundStyle(FraxTheme.gold)
                                Text("Belum Ada Kartu").font(.headline).foregroundStyle(FraxTheme.obsidian)
                                Text("Pilih template resmi BCA, gopay, Tunai, BRI, mandiri, ShopeePay, e-money, atau styling Obsidian/24K Gold & foto asli.")
                                    .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                                Button { showAddAccount = true } label: {
                                    Text("Tambah Kartu Pertama")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(FraxTheme.obsidian)
                                        .padding(.horizontal, 22).padding(.vertical, 12)
                                        .background(FraxTheme.goldLight, in: Capsule())
                                }.buttonStyle(.plain)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(22)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                            .padding(.horizontal)
                        } else {
                            ZStack(alignment: .top) {
                                ForEach(Array(store.accounts.enumerated()), id: \.element.id) { index, account in
                                    let isSelected = selectedCardId == account.id
                                    let hasSelection = selectedCardId != nil

                                    CardTemplateView(
                                        institution: account.institution,
                                        label: account.name,
                                        last4: account.last4,
                                        type: account.type,
                                        finish: account.finish,
                                        balance: account.balance,
                                        startHex: account.startHex,
                                        endHex: account.endHex,
                                        customImageData: account.customImageData,
                                        masked: store.hideBalances,
                                        onCustomize: { customizingAccount = account }
                                    )
                                    .offset(y: cardOffset(index: index, isSelected: isSelected, hasSelection: hasSelection))
                                    .scaleEffect(isSelected ? 1.0 : (hasSelection ? 0.98 : 1.0))
                                    .zIndex(isSelected ? 100 : Double(index))
                                    .onTapGesture {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                                            selectedCardId = (selectedCardId == account.id) ? nil : account.id
                                        }
                                    }
                                }
                            }
                            .frame(height: stackHeight)
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.top, 10)
                .padding(.bottom, 100)
            }
        }
        .sheet(isPresented: $showAddAccount) { AddAccountSheet() }
        .sheet(item: $customizingAccount) { acc in CardCustomizerSheet(account: acc) }
        .sheet(isPresented: $showTransferSheet) { TransferSheet() }
    }

    private var stackHeight: CGFloat {
        let count = CGFloat(store.accounts.count)
        return selectedCardId != nil ? 210 + count * 52 + 60 : 182 + max(0, count - 1) * 52
    }

    private func cardOffset(index: Int, isSelected: Bool, hasSelection: Bool) -> CGFloat {
        let base = CGFloat(index) * 52
        if isSelected { return 0 }
        if hasSelection { return base + 135 }
        return base
    }
}

struct TransferSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var fromId: UUID?
    @State private var toId: UUID?
    @State private var amountText: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Dari Akun", selection: $fromId) {
                    ForEach(store.accounts) { acc in Text("\(acc.institution) (\(formatIDR(acc.balance)))").tag(Optional(acc.id)) }
                }
                Picker("Ke Akun", selection: $toId) {
                    ForEach(store.accounts) { acc in Text("\(acc.institution) (\(formatIDR(acc.balance)))").tag(Optional(acc.id)) }
                }
                TextField("Nominal Transfer (Rp)", text: $amountText).keyboardType(.numberPad)
            }
            .navigationTitle("Pindah Saldo")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { fromId = store.accounts.first?.id; toId = store.accounts.dropFirst().first?.id }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Transfer") {
                        if let f = fromId, let t = toId, let amt = Double(amountText.filter(\.isNumber)) {
                            store.transferFunds(from: f, to: t, amount: amt)
                            dismiss()
                        }
                    }.disabled(fromId == nil || toId == nil || fromId == toId)
                }
            }
        }
    }
}
