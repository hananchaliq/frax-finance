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

    private static let dayHeaderFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "id_ID")
        f.dateFormat = "EEEE, d MMM"
        return f
    }()

    private var groupedByDay: [(title: String, items: [FinanceTransaction])] {
        let cal = Calendar.current
        let fmt = Self.dayHeaderFormatter

        let dict = Dictionary(grouping: filteredTransactions) { cal.startOfDay(for: $0.timestamp) }
        return dict.keys.sorted(by: >).map { day in
            let label: String
            if cal.isDateInToday(day) { label = "Hari ini" }
            else if cal.isDateInYesterday(day) { label = "Kemarin" }
            else { label = fmt.string(from: day) }
            return (label, dict[day] ?? [])
        }
    }

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Transaksi")
                            .font(FraxFont.bold(28))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Spacer()
                        FraxGlassContainer(spacing: 8) {
                            HStack(spacing: 4) {
                                FraxGlassCircleButton(icon: "magnifyingglass", size: 38, accessibilityLabelText: "Cari") {
                                    withAnimation(.easeOut(duration: 0.2)) { showSearch.toggle() }
                                }
                                FraxGlassCircleButton(icon: "line.3.horizontal.decrease", size: 38, accessibilityLabelText: "Filter") {
                                    withAnimation(.easeOut(duration: 0.2)) { filterIdx = (filterIdx + 1) % filterTabs.count }
                                }
                                FraxGlassCircleButton(icon: "plus", size: 38, isAccent: true, accessibilityLabelText: "Tambah Transaksi", action: onOpenAddTx)
                            }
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
                            if !searchText.isEmpty {
                                Button { searchText = "" } label: {
                                    Image(systemName: "xmark.circle.fill").foregroundStyle(FraxTheme.inkSecondary)
                                }
                            }
                        }
                        .padding(12)
                        .fraxGlassCard(cornerRadius: 14)
                        .padding(.horizontal, 18)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(filterTabs.enumerated()), id: \.offset) { idx, title in
                                let active = filterIdx == idx
                                Button {
                                    UISelectionFeedbackGenerator().selectionChanged()
                                    withAnimation(.easeOut(duration: 0.2)) { filterIdx = idx }
                                } label: {
                                    Text(title)
                                        .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                        .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 9)
                                        .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: Capsule())
                                        .overlay(Capsule().stroke(active ? FraxTheme.goldLight.opacity(0.32) : FraxTheme.hairline, lineWidth: 0.75))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    if groupedByDay.isEmpty {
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
                        .fraxGlassCard(cornerRadius: 20)
                        .padding(.horizontal, 18)
                    } else {
                        ForEach(groupedByDay, id: \.title) { group in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(group.title)
                                    .font(FraxFont.medium(12))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .padding(.horizontal, 20)

                                VStack(spacing: 0) {
                                    ForEach(Array(group.items.enumerated()), id: \.element.id) { idx, tx in
                                        Button {
                                            selectedTx = tx
                                        } label: {
                                            HStack(spacing: 14) {
                                                Image(systemName: symbolForCategory(tx.category))
                                                    .font(.system(size: 16, weight: .semibold))
                                                    .foregroundStyle(tx.type == .income ? FraxTheme.emerald : FraxTheme.goldDeep)
                                                    .frame(width: 40, height: 40)
                                                    .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(tx.title)
                                                        .font(FraxFont.semiBold(15))
                                                        .foregroundStyle(FraxTheme.inkPrimary)
                                                        .lineLimit(1)
                                                    Text("\(tx.merchant.isEmpty ? tx.category : tx.merchant) • \(tx.source.rawValue)")
                                                        .font(FraxFont.regular(12))
                                                        .foregroundStyle(FraxTheme.inkSecondary)
                                                        .lineLimit(1)
                                                }

                                                Spacer()

                                                VStack(alignment: .trailing, spacing: 2) {
                                                    let sign = tx.type == .income ? "+" : (tx.type == .transfer ? "⇄" : "-")
                                                    Text("\(sign)\(formatIDR(tx.amount, masked: store.hideBalances))")
                                                        .font(FraxFont.bold(14))
                                                        .monospacedDigit()
                                                        .foregroundStyle(tx.type == .income ? FraxTheme.emerald : FraxTheme.inkPrimary)
                                                    Text(tx.timestamp.formatted(date: .omitted, time: .shortened))
                                                        .font(FraxFont.regular(11))
                                                        .monospacedDigit()
                                                        .foregroundStyle(FraxTheme.mutedInk)
                                                }
                                            }
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 13)
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())

                                        if idx < group.items.count - 1 {
                                            Divider().background(FraxTheme.hairline).padding(.leading, 70)
                                        }
                                    }
                                }
                                .fraxGlassCard(cornerRadius: 20)
                                .padding(.horizontal, 18)
                            }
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
