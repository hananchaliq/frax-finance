import SwiftUI

struct TransactionsView: View {
    @EnvironmentObject var store: FraxStore
    var onOpenAddTx: () -> Void

    @State private var filterIdx: Int = 0 // 0=Semua, 1=Masuk, 2=Keluar, 3=Transfer
    @State private var searchText: String = ""
    @State private var showSearch: Bool = false
    @State private var selectedTx: FinanceTransaction?

    private let filterTabs = ["Semua", "Masuk", "Keluar", "Transfer"]

    private var filteredTransactions: [FinanceTransaction] {
        store.transactions.filter { tx in
            let matchesTab: Bool = {
                switch filterIdx {
                case 1: return tx.type == .income
                case 2: return tx.type == .expense
                case 3: return tx.type == .transfer
                default: return true
                }
            }()
            let matchesSearch = searchText.isEmpty
                || tx.title.localizedCaseInsensitiveContains(searchText)
                || tx.merchant.localizedCaseInsensitiveContains(searchText)
                || tx.category.localizedCaseInsensitiveContains(searchText)
            return matchesTab && matchesSearch
        }
    }

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    // Exact Savvr Top Header: "Transaksi" + Search + Filter + Glowing Gold '+'
                    HStack {
                        Text("Transaksi")
                            .font(FraxFont.bold(28))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Spacer()
                        HStack(spacing: 8) {
                            FraxGlassCircleButton(icon: "magnifyingglass", size: 40) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    showSearch.toggle()
                                }
                            }
                            FraxGlassCircleButton(icon: "line.3.horizontal.decrease.circle", size: 40) {
                                withAnimation { filterIdx = (filterIdx + 1) % filterTabs.count }
                            }
                            FraxGlassCircleButton(icon: "plus", size: 40, isAccent: true, action: onOpenAddTx)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    if showSearch {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass").foregroundStyle(FraxTheme.inkSecondary)
                            TextField("", text: $searchText, prompt: Text("Cari merchant atau kategori...").foregroundStyle(FraxTheme.inkSecondary))
                                .font(FraxFont.medium(14))
                                .foregroundStyle(FraxTheme.inkPrimary)
                        }
                        .padding(12)
                        .fraxGlassCard(cornerRadius: 16)
                        .padding(.horizontal, 18)
                    }

                    // Exact Savvr 4 Filter Pills: Semua | Masuk | Keluar | Transfer
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(filterTabs.enumerated()), id: \.offset) { idx, title in
                                let active = filterIdx == idx
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                        filterIdx = idx
                                    }
                                } label: {
                                    Text(title)
                                        .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                        .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.inkSecondary)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 10)
                                        .background {
                                            if active {
                                                Capsule().fill(LinearGradient(colors: [FraxTheme.goldGlow, FraxTheme.goldLight], startPoint: .top, endPoint: .bottom))
                                            } else {
                                                Capsule().fill(Color(hex: "1A1C22").opacity(0.9))
                                            }
                                        }
                                        .overlay(
                                            Capsule().stroke(active ? Color.white.opacity(0.35) : Color.white.opacity(0.1), lineWidth: 0.8)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    // Date-grouped Single Liquid Glass Transaction Container (exact savvr_06.png!)
                    VStack(alignment: .leading, spacing: 10) {
                        Text(Date().formatted(.dateTime.weekday(.wide).day().month(.abbreviated).locale(Locale(identifier: "id_ID"))))
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .padding(.horizontal, 18)

                        if filteredTransactions.isEmpty {
                            VStack(spacing: 8) {
                                Image(systemName: "tray")
                                    .font(.title2)
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                Text("Belum ada transaksi untuk filter ini.")
                                    .font(FraxFont.medium(13))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(28)
                            .fraxGlassCard(cornerRadius: 22)
                            .padding(.horizontal, 18)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(filteredTransactions.enumerated()), id: \.element.id) { idx, tx in
                                    Button {
                                        selectedTx = tx
                                    } label: {
                                        HStack(spacing: 14) {
                                            Text(emojiForCategory(tx.category))
                                                .font(.system(size: 20))
                                                .frame(width: 44, height: 44)
                                                .background(Color.white.opacity(0.07), in: Circle())
                                                .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 0.7))

                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(tx.title)
                                                    .font(FraxFont.bold(15))
                                                    .foregroundStyle(FraxTheme.inkPrimary)
                                                    .lineLimit(1)
                                                Text(tx.merchant.isEmpty ? "—" : tx.merchant)
                                                    .font(FraxFont.regular(12))
                                                    .foregroundStyle(FraxTheme.inkSecondary)
                                                    .lineLimit(1)
                                            }

                                            Spacer()

                                            VStack(alignment: .trailing, spacing: 3) {
                                                let sign = tx.type == .income ? "+" : (tx.type == .transfer ? "⇄" : "-")
                                                Text("\(sign)\(formatIDR(tx.amount, masked: store.hideBalances))")
                                                    .font(FraxFont.bold(15))
                                                    .monospacedDigit()
                                                    .foregroundStyle(tx.type == .income ? FraxTheme.emerald : FraxTheme.inkPrimary)
                                                Text(tx.timestamp.formatted(date: .omitted, time: .shortened))
                                                    .font(FraxFont.regular(11))
                                                    .monospacedDigit()
                                                    .foregroundStyle(FraxTheme.inkSecondary)
                                            }
                                        }
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 14)
                                    }
                                    .buttonStyle(.plain)

                                    if idx < filteredTransactions.count - 1 {
                                        Divider()
                                            .background(Color.white.opacity(0.08))
                                            .padding(.horizontal, 16)
                                    }
                                }
                            }
                            .fraxGlassCard(cornerRadius: 22)
                            .padding(.horizontal, 18)
                        }
                    }
                }
                .padding(.bottom, 120)
            }
        }
        .sheet(item: $selectedTx) { tx in
            TransactionDetailSheet(transaction: tx)
        }
    }
}
