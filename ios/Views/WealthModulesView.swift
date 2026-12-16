import SwiftUI

// MARK: - 1. Real Investment Portfolio (Aset: Saham, Emas, Crypto, Deposito)
struct PortfolioAssetsSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var showAdd = false
    @State private var symbol = ""
    @State private var name = ""
    @State private var assetClass: AssetClass = .stock
    @State private var investedText = ""
    @State private var currentText = ""
    @State private var qtyLabel = ""

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    modalHeader(title: "Portofolio Aset", onAdd: { showAdd = true }, onDismiss: { dismiss() })

                    // Summary Matte OLED Card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Nilai Portofolio Saat Ini")
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                        Text(formatIDR(store.totalAssetsValue, masked: store.hideBalances))
                            .font(FraxFont.extraBold(32))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.inkPrimary)

                        let pl = store.totalAssetsValue - store.totalAssetsInvested
                        HStack(spacing: 12) {
                            HStack(spacing: 4) {
                                Image(systemName: pl >= 0 ? "arrow.up.right" : "arrow.down.right")
                                    .font(.system(size: 11, weight: .bold))
                                Text("\(pl >= 0 ? "+" : "")\(formatCompactIDR(pl, masked: store.hideBalances)) (\(String(format: "%.1f%%", store.totalAssetsROI)))")
                                    .font(FraxFont.bold(12))
                                    .monospacedDigit()
                            }
                            .foregroundStyle(pl >= 0 ? FraxTheme.emerald : FraxTheme.coral)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background((pl >= 0 ? FraxTheme.emerald : FraxTheme.coral).opacity(0.14), in: Capsule())

                            Text("Modal \(formatCompactIDR(store.totalAssetsInvested, masked: store.hideBalances))")
                                .font(FraxFont.medium(12))
                                .monospacedDigit()
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Holdings List (single cohesive container with hairlines — zero card clutter!)
                    VStack(spacing: 0) {
                        ForEach(Array(store.assets.enumerated()), id: \.element.id) { idx, item in
                            HStack(spacing: 14) {
                                Image(systemName: item.assetClass.sfSymbol)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(FraxTheme.goldLight)
                                    .frame(width: 40, height: 40)
                                    .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                VStack(alignment: .leading, spacing: 2) {
                                    HStack(spacing: 6) {
                                        Text(item.symbol)
                                            .font(FraxFont.bold(15))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text(item.assetClass.rawValue)
                                            .font(FraxFont.medium(10))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(FraxTheme.surfaceElevated, in: Capsule())
                                    }
                                    Text("\(item.name) • \(item.quantityLabel)")
                                        .font(FraxFont.regular(12))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                        .lineLimit(1)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(formatIDR(item.currentValue, masked: store.hideBalances))
                                        .font(FraxFont.bold(14))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Text(String(format: "%@%.1f%%", item.roiPercent >= 0 ? "+" : "", item.roiPercent))
                                        .font(FraxFont.semiBold(12))
                                        .monospacedDigit()
                                        .foregroundStyle(item.roiPercent >= 0 ? FraxTheme.emerald : FraxTheme.coral)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)

                            if idx < store.assets.count - 1 {
                                Divider().background(FraxTheme.hairline).padding(.leading, 70)
                            }
                        }
                    }
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 36)
            }
        }
        .sheet(isPresented: $showAdd) {
            NavigationStack {
                Form {
                    Section("Aset Investasi") {
                        TextField("Kode / Ticker (cth: BBCA, BTC, ANTM)", text: $symbol)
                        TextField("Nama Aset", text: $name)
                        Picker("Kelas Aset", selection: $assetClass) {
                            ForEach(AssetClass.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        TextField("Jumlah / Unit (cth: 5 Gram, 10 Lot)", text: $qtyLabel)
                        TextField("Modal Awal (Rp)", text: $investedText).keyboardType(.numberPad)
                        TextField("Nilai Saat Ini (Rp)", text: $currentText).keyboardType(.numberPad)
                    }
                }
                .navigationTitle("Tambah Aset")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Batal") { showAdd = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Simpan") {
                            let inv = Double(investedText.filter(\.isNumber)) ?? 0
                            let cur = Double(currentText.filter(\.isNumber)) ?? inv
                            store.addAsset(symbol: symbol.isEmpty ? "ASET" : symbol, name: name.isEmpty ? assetClass.rawValue : name, assetClass: assetClass, invested: inv, current: cur, qty: qtyLabel.isEmpty ? "1 Unit" : qtyLabel)
                            symbol = ""; name = ""; investedText = ""; currentText = ""; qtyLabel = ""
                            showAdd = false
                        }
                        .foregroundStyle(FraxTheme.goldLight)
                    }
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}

// MARK: - 2. Real Savings Goals with Top-Up Deduction
struct GoalsSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var showAdd = false
    @State private var topUpGoal: SavingsGoal?
    @State private var topUpAmount = ""
    @State private var newTitle = ""
    @State private var newTarget = ""
    @State private var newDate = "Des 2027"

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    modalHeader(title: "Target Tabungan", onAdd: { showAdd = true }, onDismiss: { dismiss() })

                    let totalSaved = store.goals.reduce(0) { $0 + $1.savedAmount }
                    let totalTarget = store.goals.reduce(0) { $0 + $1.targetAmount }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Terkumpul di \(store.goals.count) Target")
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                        Text(formatIDR(totalSaved, masked: store.hideBalances))
                            .font(FraxFont.extraBold(30))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Text("Dari total target \(formatCompactIDR(totalTarget, masked: store.hideBalances))")
                            .font(FraxFont.medium(12))
                            .foregroundStyle(FraxTheme.inkSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    VStack(spacing: 12) {
                        ForEach(store.goals) { goal in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 12) {
                                    Image(systemName: goal.sfSymbol)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(FraxTheme.goldLight)
                                        .frame(width: 40, height: 40)
                                        .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(goal.title)
                                            .font(FraxFont.bold(15))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text("Target \(goal.targetDateLabel) • \(Int(goal.progress * 100))%")
                                            .font(FraxFont.medium(12))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    Spacer()
                                    Button {
                                        topUpAmount = "500000"
                                        topUpGoal = goal
                                    } label: {
                                        Text("Setor")
                                            .font(FraxFont.bold(12))
                                            .foregroundStyle(FraxTheme.obsidian)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 7)
                                            .background(FraxTheme.goldLight, in: Capsule())
                                    }
                                    .buttonStyle(FraxTactileButtonStyle())
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.white.opacity(0.08))
                                        Capsule().fill(FraxTheme.goldLight)
                                            .frame(width: max(8, geo.size.width * goal.progress))
                                    }
                                }
                                .frame(height: 6)

                                HStack {
                                    Text(formatIDR(goal.savedAmount, masked: store.hideBalances))
                                        .font(FraxFont.bold(13)).monospacedDigit().foregroundStyle(FraxTheme.inkPrimary)
                                    Spacer()
                                    Text("Target \(formatCompactIDR(goal.targetAmount, masked: store.hideBalances))")
                                        .font(FraxFont.medium(12)).monospacedDigit().foregroundStyle(FraxTheme.inkSecondary)
                                }
                            }
                            .padding(16)
                            .fraxGlassCard(cornerRadius: 20)
                        }
                    }
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 36)
            }
        }
        .alert("Setor ke \(topUpGoal?.title ?? "")", isPresented: Binding(get: { topUpGoal != nil }, set: { if !$0 { topUpGoal = nil } })) {
            TextField("Nominal setor (Rp)", text: $topUpAmount).keyboardType(.numberPad)
            Button("Konfirmasi") {
                if let g = topUpGoal, let acc = store.accounts.first, let amt = Double(topUpAmount.filter(\.isNumber)), amt > 0 {
                    store.contributeToGoal(goalId: g.id, fromAccountId: acc.id, amount: amt)
                }
                topUpGoal = nil
            }
            Button("Batal", role: .cancel) { topUpGoal = nil }
        }
        .alert("Tambah Target Tabungan", isPresented: $showAdd) {
            TextField("Nama target (cth: Rumah Pertama)", text: $newTitle)
            TextField("Nominal target (Rp)", text: $newTarget).keyboardType(.numberPad)
            TextField("Target waktu (cth: Des 2027)", text: $newDate)
            Button("Simpan") {
                let target = Double(newTarget.filter(\.isNumber)) ?? 5_000_000
                store.addGoal(title: newTitle.isEmpty ? "Target Baru" : newTitle, target: target, saved: 0, dateLabel: newDate, symbol: "target")
                newTitle = ""; newTarget = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }
}

// MARK: - 3. Real Per-Category Monthly Budgets (Live Computed from Transactions)
struct BudgetSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var showAdd = false
    @State private var catName = "Makanan"
    @State private var limitText = ""

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    modalHeader(title: "Anggaran Bulanan", onAdd: { showAdd = true }, onDismiss: { dismiss() })

                    let totalLimit = store.budgets.reduce(0) { $0 + $1.monthlyLimit }
                    let totalSpent = store.budgets.reduce(0) { $0 + store.spentForCategory($1.categoryName) }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Terpakai dari Total Anggaran")
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                        Text("\(formatIDR(totalSpent, masked: store.hideBalances))")
                            .font(FraxFont.extraBold(28))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Text("Batas bulanan \(formatIDR(totalLimit, masked: store.hideBalances))")
                            .font(FraxFont.medium(12))
                            .foregroundStyle(FraxTheme.inkSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    VStack(spacing: 0) {
                        ForEach(Array(store.budgets.enumerated()), id: \.element.id) { idx, budget in
                            let spent = store.spentForCategory(budget.categoryName)
                            let ratio = budget.monthlyLimit > 0 ? min(1.0, spent / budget.monthlyLimit) : 0
                            let barColor = ratio >= 0.9 ? FraxTheme.coral : (ratio >= 0.7 ? FraxTheme.amber : FraxTheme.emerald)
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: symbolForCategory(budget.categoryName))
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(FraxTheme.goldLight)
                                        .frame(width: 32, height: 32)
                                        .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    Text(budget.categoryName)
                                        .font(FraxFont.bold(15))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Spacer()
                                    Text("\(Int(ratio * 100))%")
                                        .font(FraxFont.bold(12))
                                        .monospacedDigit()
                                        .foregroundStyle(barColor)
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.white.opacity(0.08))
                                        Capsule().fill(barColor)
                                            .frame(width: max(6, geo.size.width * ratio))
                                    }
                                }
                                .frame(height: 6)

                                HStack {
                                    Text("Terpakai \(formatCompactIDR(spent, masked: store.hideBalances))")
                                        .font(FraxFont.medium(12)).monospacedDigit().foregroundStyle(FraxTheme.inkSecondary)
                                    Spacer()
                                    Text("Sisa \(formatCompactIDR(max(0, budget.monthlyLimit - spent), masked: store.hideBalances))")
                                        .font(FraxFont.semiBold(12)).monospacedDigit().foregroundStyle(FraxTheme.inkPrimary)
                                }
                            }
                            .padding(16)

                            if idx < store.budgets.count - 1 {
                                Divider().background(FraxTheme.hairline).padding(.horizontal, 16)
                            }
                        }
                    }
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 36)
            }
        }
        .alert("Atur Batas Anggaran", isPresented: $showAdd) {
            TextField("Kategori (cth: Makanan, Belanja)", text: $catName)
            TextField("Batas Bulanan (Rp)", text: $limitText).keyboardType(.numberPad)
            Button("Simpan") {
                let lim = Double(limitText.filter(\.isNumber)) ?? 1_000_000
                store.setBudget(categoryName: catName, limit: lim)
                limitText = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }
}

// MARK: - 4. Real Debt & Receivable Tracker (Hutang & Piutang)
struct DebtsSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var segment = 0 // 0=Hutang, 1=Piutang
    @State private var showAdd = false
    @State private var person = ""
    @State private var note = ""
    @State private var totalText = ""

    private var filtered: [DebtItem] {
        let dir: DebtDirection = segment == 0 ? .payable : .receivable
        return store.debts.filter { $0.direction == dir }
    }

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    modalHeader(title: "Hutang & Piutang", onAdd: { showAdd = true }, onDismiss: { dismiss() })

                    FraxGlassSegmentedControl(items: ["Hutang Saya", "Piutang"], selectedIndex: $segment)
                        .padding(.horizontal, 18)

                    let totalRem = segment == 0 ? store.totalPayableDebt : store.totalReceivableDebt
                    VStack(alignment: .leading, spacing: 6) {
                        Text(segment == 0 ? "Sisa Kewajiban Hutang" : "Sisa Piutang Belum Masuk")
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                        Text(formatIDR(totalRem, masked: store.hideBalances))
                            .font(FraxFont.extraBold(28))
                            .monospacedDigit()
                            .foregroundStyle(segment == 0 ? FraxTheme.coral : FraxTheme.emerald)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    VStack(spacing: 12) {
                        ForEach(filtered) { item in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.personName)
                                            .font(FraxFont.bold(15))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text("\(item.note) • Tempo \(item.dueDateLabel)")
                                            .font(FraxFont.regular(12))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    Spacer()
                                    if item.remaining > 0 {
                                        Button {
                                            store.recordDebtPayment(debtId: item.id, amount: min(item.remaining, 500_000))
                                        } label: {
                                            Text("Catat Bayar")
                                                .font(FraxFont.bold(11))
                                                .foregroundStyle(FraxTheme.obsidian)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(FraxTheme.goldLight, in: Capsule())
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    }
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.white.opacity(0.08))
                                        Capsule().fill(segment == 0 ? FraxTheme.goldLight : FraxTheme.emerald)
                                            .frame(width: max(6, geo.size.width * item.progress))
                                    }
                                }
                                .frame(height: 6)

                                HStack {
                                    Text("Sisa \(formatIDR(item.remaining, masked: store.hideBalances))")
                                        .font(FraxFont.bold(13)).monospacedDigit().foregroundStyle(FraxTheme.inkPrimary)
                                    Spacer()
                                    Text("Total \(formatCompactIDR(item.totalAmount, masked: store.hideBalances))")
                                        .font(FraxFont.medium(12)).monospacedDigit().foregroundStyle(FraxTheme.inkSecondary)
                                }
                            }
                            .padding(16)
                            .fraxGlassCard(cornerRadius: 20)
                        }
                    }
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 36)
            }
        }
        .alert("Tambah \(segment == 0 ? "Hutang" : "Piutang")", isPresented: $showAdd) {
            TextField("Nama pihak", text: $person)
            TextField("Keterangan", text: $note)
            TextField("Total Nominal (Rp)", text: $totalText).keyboardType(.numberPad)
            Button("Simpan") {
                let amt = Double(totalText.filter(\.isNumber)) ?? 0
                if amt > 0 {
                    store.addDebt(person: person.isEmpty ? "Pihak Lain" : person, note: note.isEmpty ? "Catatan" : note, total: amt, due: "Bulan Depan", direction: segment == 0 ? .payable : .receivable)
                }
                person = ""; note = ""; totalText = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }
}

// MARK: - 5. Real Installments Tracker (Cicilan & Tenor)
struct InstallmentsSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var showAdd = false
    @State private var title = ""
    @State private var provider = ""
    @State private var monthlyText = ""
    @State private var tenorText = "12"

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    modalHeader(title: "Cicilan & Tenor", onAdd: { showAdd = true }, onDismiss: { dismiss() })

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Komitmen Cicilan per Bulan")
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.inkSecondary)
                        Text(formatIDR(store.monthlyInstallmentTotal, masked: store.hideBalances))
                            .font(FraxFont.extraBold(28))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.inkPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    VStack(spacing: 12) {
                        ForEach(store.installments) { item in
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.title)
                                            .font(FraxFont.bold(15))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                        Text("\(item.provider) • Tgl \(item.billingDay) • \(item.paidMonths)/\(item.totalMonths) bln")
                                            .font(FraxFont.medium(12))
                                            .monospacedDigit()
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }
                                    Spacer()
                                    if item.remainingMonths > 0 {
                                        Button {
                                            if let acc = store.accounts.first {
                                                store.payInstallmentMonth(installmentId: item.id, fromAccountId: acc.id)
                                            }
                                        } label: {
                                            Text("Bayar 1 Bln")
                                                .font(FraxFont.bold(11))
                                                .foregroundStyle(FraxTheme.obsidian)
                                                .padding(.horizontal, 12)
                                                .padding(.vertical, 6)
                                                .background(FraxTheme.goldLight, in: Capsule())
                                        }
                                        .buttonStyle(FraxTactileButtonStyle())
                                    }
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule().fill(Color.white.opacity(0.08))
                                        Capsule().fill(FraxTheme.goldLight)
                                            .frame(width: max(6, geo.size.width * item.progress))
                                    }
                                }
                                .frame(height: 6)

                                HStack {
                                    Text("\(formatIDR(item.monthlyAmount, masked: store.hideBalances))/bln")
                                        .font(FraxFont.bold(13)).monospacedDigit().foregroundStyle(FraxTheme.inkPrimary)
                                    Spacer()
                                    Text("Sisa \(item.remainingMonths) bln (\(formatCompactIDR(item.remainingTotal)))")
                                        .font(FraxFont.medium(12)).monospacedDigit().foregroundStyle(FraxTheme.inkSecondary)
                                }
                            }
                            .padding(16)
                            .fraxGlassCard(cornerRadius: 20)
                        }
                    }
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 36)
            }
        }
        .alert("Tambah Cicilan", isPresented: $showAdd) {
            TextField("Nama barang / kontrak", text: $title)
            TextField("Penyedia (cth: BCA 0%)", text: $provider)
            TextField("Cicilan per bulan (Rp)", text: $monthlyText).keyboardType(.numberPad)
            TextField("Tenor bulan (cth: 12)", text: $tenorText).keyboardType(.numberPad)
            Button("Simpan") {
                let m = Double(monthlyText.filter(\.isNumber)) ?? 0
                let t = max(1, Int(tenorText.filter(\.isNumber)) ?? 12)
                if m > 0 { store.addInstallment(title: title.isEmpty ? "Cicilan" : title, provider: provider.isEmpty ? "Bank" : provider, monthly: m, paid: 0, total: t, billingDay: 15) }
                title = ""; provider = ""; monthlyText = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }
}

// MARK: - 6. Dedicated Subscriptions Manager (Langganan & Auto-Renew Liquid Toggles)
struct SubscriptionsManagerSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss
    @State private var showAdd = false

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    modalHeader(title: "Langganan Rutin", onAdd: { showAdd = true }, onDismiss: { dismiss() })

                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Per Bulan").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.inkSecondary)
                            Text(formatIDR(store.monthlySubscriptionTotal, masked: store.hideBalances))
                                .font(FraxFont.bold(19)).monospacedDigit().foregroundStyle(FraxTheme.inkPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .fraxGlassCard(cornerRadius: 18)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Proyeksi / Tahun").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.inkSecondary)
                            Text(formatCompactIDR(store.monthlySubscriptionTotal * 12, masked: store.hideBalances))
                                .font(FraxFont.bold(19)).monospacedDigit().foregroundStyle(FraxTheme.goldLight)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .fraxGlassCard(cornerRadius: 18)
                    }
                    .padding(.horizontal, 18)

                    VStack(spacing: 0) {
                        ForEach(Array(store.subscriptions.sorted(by: { $0.billingDay < $1.billingDay }).enumerated()), id: \.element.id) { idx, sub in
                            HStack(spacing: 12) {
                                SubscriptionBrandIconView(name: sub.name, provider: sub.provider, fallbackSymbol: sub.sfSymbol, accentHex: sub.accentHex, size: 42)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(sub.name).font(FraxFont.bold(15)).foregroundStyle(FraxTheme.inkPrimary)
                                    Text("Tgl \(sub.billingDay) • \(formatIDR(sub.amount, masked: store.hideBalances))")
                                        .font(FraxFont.medium(12)).monospacedDigit().foregroundStyle(FraxTheme.inkSecondary)
                                }
                                Spacer()
                                FraxLiquidToggle(isOn: Binding(
                                    get: { sub.isAutoRenew },
                                    set: { _ in store.toggleSubscriptionAutoRenew(id: sub.id) }
                                ))
                            }
                            .padding(16)

                            if idx < store.subscriptions.count - 1 {
                                Divider().background(FraxTheme.hairline).padding(.leading, 70)
                            }
                        }
                    }
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 36)
            }
        }
        .sheet(isPresented: $showAdd) { AddSubscriptionSheet(defaultDay: 20) }
    }
}

private func modalHeader(title: String, onAdd: @escaping () -> Void, onDismiss: @escaping () -> Void) -> some View {
    VStack(alignment: .leading, spacing: 8) {
        HStack {
            Spacer()
            Button("Tutup", action: onDismiss)
                .font(FraxFont.semiBold(15))
                .foregroundStyle(FraxTheme.goldLight)
        }
        .padding(.top, 12)

        HStack {
            Text(title)
                .font(FraxFont.bold(26))
                .foregroundStyle(FraxTheme.inkPrimary)
            Spacer()
            FraxGlassCircleButton(icon: "plus", size: 40, isAccent: true, accessibilityLabelText: "Tambah", action: onAdd)
        }
    }
    .padding(.horizontal, 18)
}
