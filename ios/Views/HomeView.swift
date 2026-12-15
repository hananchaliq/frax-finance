import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: FraxStore
    var onNavigateToWallet: () -> Void
    var onNavigateToAnalytics: () -> Void
    var onOpenQuickEntry: () -> Void

    @State private var selectedPeriod: String = "Semua Periode"
    @State private var txFilter: String = "Semua"
    @State private var selectedTx: FinanceTransaction?
    @State private var showConnectionsSheet = false

    private let periods = ["Semua Periode", "Bulan Ini", "Minggu Ini"]
    private let txFilters = ["Semua", "Pemasukan", "Pengeluaran"]

    private var filteredTransactions: [FinanceTransaction] {
        let now = Date()
        let cal = Calendar.current
        return store.transactions.filter { tx in
            let matchesPeriod: Bool
            switch selectedPeriod {
            case "Minggu Ini": matchesPeriod = cal.isDate(tx.timestamp, equalTo: now, toGranularity: .weekOfYear)
            case "Bulan Ini": matchesPeriod = cal.isDate(tx.timestamp, equalTo: now, toGranularity: .month)
            default: matchesPeriod = true
            }
            let matchesType: Bool
            switch txFilter {
            case "Pemasukan": matchesType = tx.type == .income
            case "Pengeluaran": matchesType = tx.type == .expense
            default: matchesType = true
            }
            return matchesPeriod && matchesType
        }
    }

    private var groupedDays: [(key: String, total: Double, items: [FinanceTransaction])] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: filteredTransactions) { cal.startOfDay(for: $0.timestamp) }
        return grouped.keys.sorted(by: >).map { day in
            let items = grouped[day] ?? []
            let label = cal.isDateInToday(day) ? "Hari ini" : (cal.isDateInYesterday(day) ? "Kemarin" : day.formatted(.dateTime.day().month(.abbreviated)))
            let net = items.reduce(0.0) { $0 + ($1.type == .income ? $1.amount : -$1.amount) }
            return (key: label, total: net, items: items)
        }
    }

    var body: some View {
        ZStack {
            FraxTheme.pearl.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    // Top Bar: Gear, Period Pill, Eye Toggle
                    HStack {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showConnectionsSheet = true
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.body)
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 40, height: 40)
                                .background(Color.white, in: Circle())
                                .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Menu {
                            ForEach(periods, id: \.self) { p in Button(p) { selectedPeriod = p } }
                        } label: {
                            HStack(spacing: 6) {
                                Text(selectedPeriod).font(.subheadline.weight(.semibold))
                                Image(systemName: "chevron.down").font(.caption2.weight(.bold))
                            }
                            .foregroundStyle(FraxTheme.obsidian)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.white, in: Capsule())
                            .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Button {
                            UISelectionFeedbackGenerator().selectionChanged()
                            store.toggleHideBalances()
                        } label: {
                            Image(systemName: store.hideBalances ? "eye.slash.fill" : "eye.fill")
                                .font(.body)
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 40, height: 40)
                                .background(Color.white, in: Circle())
                                .shadow(color: .black.opacity(0.06), radius: 6, y: 3)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    // 30% Obsidian Hero Vault Card + 20% Gold Accents (Savvr Safe-to-Spend)
                    VStack(spacing: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("TOTAL KEKAYAAN • FRAX")
                                    .font(.caption2.weight(.bold))
                                    .tracking(1.2)
                                    .foregroundStyle(FraxTheme.goldLight)
                                Text(formatIDR(store.totalBalance, masked: store.hideBalances))
                                    .font(.system(size: 32, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                                    .foregroundStyle(.white)
                            }
                            Spacer()
                            Text("F")
                                .font(.title2.weight(.black).leading(.tight))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 40, height: 40)
                                .background(
                                    LinearGradient(colors: [FraxTheme.goldLight, FraxTheme.gold], startPoint: .top, endPoint: .bottom),
                                    in: Circle()
                                )
                        }

                        Divider().overlay(Color.white.opacity(0.14))

                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Safe-to-Spend Harian")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.68))
                                Text(formatIDR(store.dailySafeToSpend, masked: store.hideBalances))
                                    .font(.subheadline.weight(.bold))
                                    .monospacedDigit()
                                    .foregroundStyle(FraxTheme.goldLight)
                            }
                            Spacer()
                            Button { onNavigateToAnalytics() } label: {
                                Text("50 / 30 / 20 Detail ›")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(FraxTheme.goldLight, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                    .background(FraxTheme.obsidian, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(FraxTheme.gold.opacity(0.4), lineWidth: 1))
                    .shadow(color: FraxTheme.obsidian.opacity(0.22), radius: 14, y: 8)
                    .padding(.horizontal)

                    // White Card Container: Keuangan Anda + Transaksi
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            Text("Keuangan Anda")
                                .font(.title3.weight(.bold))
                                .foregroundStyle(FraxTheme.obsidian)
                            Spacer()
                            Button { onNavigateToAnalytics() } label: {
                                Text("Detail ›")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(FraxTheme.pearl, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }

                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 12) {
                                Image(systemName: "arrow.down.left.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(FraxTheme.emerald)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Pemasukan").font(.caption).foregroundStyle(.secondary)
                                    Text(formatIDR(store.totalIncome, masked: store.hideBalances))
                                        .font(.headline.weight(.bold))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.obsidian)
                                }
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                            VStack(alignment: .leading, spacing: 12) {
                                Image(systemName: "arrow.up.right.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(FraxTheme.coral)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Pengeluaran").font(.caption).foregroundStyle(.secondary)
                                    Text(formatIDR(store.totalExpense, masked: store.hideBalances))
                                        .font(.headline.weight(.bold))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.obsidian)
                                }
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        }

                        HStack {
                            Text("Transaksi")
                                .font(.title3.weight(.bold))
                                .foregroundStyle(FraxTheme.obsidian)
                            Spacer()
                            Menu {
                                ForEach(txFilters, id: \.self) { f in Button(f) { txFilter = f } }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(txFilter)
                                    Image(systemName: "chevron.down")
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(FraxTheme.pearl, in: Capsule())
                            }
                            .buttonStyle(.plain)
                        }

                        if store.accounts.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "creditcard.and.123")
                                    .font(.largeTitle)
                                    .foregroundStyle(FraxTheme.gold)
                                Text("Brankas Masih Bersih")
                                    .font(.headline)
                                    .foregroundStyle(FraxTheme.obsidian)
                                Text("Tambahkan kartu bank, e-wallet, atau tunai aslimu untuk mulai memantau kekayaan secara real-time.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                Button {
                                    onNavigateToWallet()
                                } label: {
                                    Text("Tambah Kartu Pertama")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(FraxTheme.obsidian)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 11)
                                        .background(FraxTheme.goldLight, in: Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(18)
                            .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        } else if groupedDays.isEmpty {
                            VStack(spacing: 8) {
                                Text("Belum ada transaksi")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(FraxTheme.obsidian)
                                Text("Gunakan tombol + di kanan bawah untuk Asisten Suara, Scan Nota, atau Input Manual.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                Button("Catat Sekarang") { onOpenQuickEntry() }
                                    .buttonStyle(.bordered)
                                    .tint(FraxTheme.gold)
                                    .clipShape(Capsule())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(16)
                        } else {
                            ForEach(groupedDays, id: \.key) { group in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(group.key).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                        Spacer()
                                        Text("\(group.total >= 0 ? "+" : "-") \(formatIDR(abs(group.total), masked: store.hideBalances))")
                                            .font(.caption.weight(.bold))
                                            .monospacedDigit()
                                            .foregroundStyle(group.total >= 0 ? FraxTheme.emerald : .secondary)
                                    }

                                    ForEach(group.items) { tx in
                                        let acc = store.accounts.first(where: { $0.id == tx.accountId })
                                        Button {
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                            selectedTx = tx
                                        } label: {
                                            HStack(spacing: 12) {
                                                Image(systemName: tx.type == .income ? "arrow.down.left.circle.fill" : "bag.fill")
                                                    .font(.subheadline.weight(.semibold))
                                                    .foregroundStyle(tx.type == .income ? FraxTheme.emerald : FraxTheme.gold)
                                                    .frame(width: 40, height: 40)
                                                    .background(FraxTheme.obsidian, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                                VStack(alignment: .leading, spacing: 2) {
                                                    Text(tx.title)
                                                        .font(.subheadline.weight(.semibold))
                                                        .foregroundStyle(FraxTheme.obsidian)
                                                    Text("\(acc?.institution ?? "Akun") • \(tx.category)")
                                                        .font(.caption2)
                                                        .foregroundStyle(.secondary)
                                                }
                                                Spacer()
                                                VStack(alignment: .trailing, spacing: 2) {
                                                    Text("\(tx.type == .income ? "+" : "-") \(formatIDR(tx.amount, masked: store.hideBalances))")
                                                        .font(.subheadline.weight(.bold))
                                                        .monospacedDigit()
                                                        .foregroundStyle(tx.type == .income ? FraxTheme.emerald : FraxTheme.obsidian)
                                                    Text(tx.timestamp.formatted(date: .omitted, time: .shortened))
                                                        .font(.caption2)
                                                        .foregroundStyle(.secondary)
                                                }
                                            }
                                            .padding(12)
                                            .background(FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                    .padding(18)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
                    .padding(.horizontal)
                }
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
        }
        .sheet(item: $selectedTx) { tx in TransactionDetailSheet(transaction: tx) }
        .sheet(isPresented: $showConnectionsSheet) { ConnectionsView() }
    }
}
