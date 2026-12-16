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

                    // 30% Deep Obsidian Summary Card
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Nilai Portofolio Saat Ini")
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.darkInkSecondary)
                        Text(formatIDR(store.totalAssetsValue, masked: store.hideBalances))
                            .font(FraxFont.extraBold(32))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.darkInkPrimary)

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
                            .background((pl >= 0 ? FraxTheme.emerald : FraxTheme.coral).opacity(0.18), in: Capsule())

                            Text("Modal \(formatCompactIDR(store.totalAssetsInvested, masked: store.hideBalances))")
                                .font(FraxFont.medium(12))
                                .monospacedDigit()
                                .foregroundStyle(FraxTheme.darkInkSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxDarkCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Holdings List (single cohesive container with hairlines — zero card clutter!)
                    VStack(spacing: 0) {
                        ForEach(Array(store.assets.enumerated()), id: \.element.id) { idx, item in
                            HStack(spacing: 14) {
                                Image(systemName: item.assetClass.sfSymbol)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(FraxTheme.goldDeep)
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
                        TextField("Modal Awal (Rp)", text: Binding(
                            get: { investedText },
                            set: { investedText = formatLiveRupiahInput($0) }
                        )).keyboardType(.numberPad)
                        TextField("Nilai Saat Ini (Rp)", text: Binding(
                            get: { currentText },
                            set: { currentText = formatLiveRupiahInput($0) }
                        )).keyboardType(.numberPad)
                    }
                }
                .navigationTitle("Tambah Aset")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Batal") { showAdd = false } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Simpan") {
                            let inv = parseRupiahDigits(investedText)
                            let curRaw = parseRupiahDigits(currentText)
                            let cur = curRaw > 0 ? curRaw : inv
                            store.addAsset(symbol: symbol.isEmpty ? "ASET" : symbol, name: name.isEmpty ? assetClass.rawValue : name, assetClass: assetClass, invested: inv, current: cur, qty: qtyLabel.isEmpty ? "1 Unit" : qtyLabel)
                            symbol = ""; name = ""; investedText = ""; currentText = ""; qtyLabel = ""
                            showAdd = false
                        }
                        .foregroundStyle(FraxTheme.goldDeep)
                    }
                }
            }
            .preferredColorScheme(.light)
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
                            .foregroundStyle(FraxTheme.darkInkSecondary)
                        Text(formatIDR(totalSaved, masked: store.hideBalances))
                            .font(FraxFont.extraBold(30))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.darkInkPrimary)
                        Text("Dari total target \(formatCompactIDR(totalTarget, masked: store.hideBalances))")
                            .font(FraxFont.medium(12))
                            .foregroundStyle(FraxTheme.goldLight)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxDarkCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    VStack(spacing: 12) {
                        ForEach(store.goals) { goal in
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(spacing: 12) {
                                    Image(systemName: goal.sfSymbol)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(FraxTheme.goldDeep)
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
                                        topUpAmount = formatLiveRupiahInput("500000")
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
                                        Capsule().fill(FraxTheme.surfaceElevated)
                                        Capsule().fill(FraxTheme.gold)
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
            TextField("Nominal setor (Rp)", text: Binding(
                get: { topUpAmount },
                set: { topUpAmount = formatLiveRupiahInput($0) }
            )).keyboardType(.numberPad)
            Button("Konfirmasi") {
                let amt = parseRupiahDigits(topUpAmount)
                if let g = topUpGoal, let acc = store.accounts.first, amt > 0 {
                    store.contributeToGoal(goalId: g.id, fromAccountId: acc.id, amount: amt)
                }
                topUpGoal = nil
            }
            Button("Batal", role: .cancel) { topUpGoal = nil }
        }
        .alert("Tambah Target Tabungan", isPresented: $showAdd) {
            TextField("Nama target (cth: Rumah Pertama)", text: $newTitle)
            TextField("Nominal target (Rp)", text: Binding(
                get: { newTarget },
                set: { newTarget = formatLiveRupiahInput($0) }
            )).keyboardType(.numberPad)
            TextField("Target waktu (cth: Des 2027)", text: $newDate)
            Button("Simpan") {
                let rawT = parseRupiahDigits(newTarget)
                let target = rawT > 0 ? rawT : 5_000_000
                store.addGoal(title: newTitle.isEmpty ? "Target Baru" : newTitle, target: target, saved: 0, dateLabel: newDate, symbol: "target")
                newTitle = ""; newTarget = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }
}

// MARK: - 3. Real Per-Category Monthly Budgets (Finnit-Style 44-Tick Radial Gauge + Live "HARI INI" Needle!)
struct BudgetSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategoryFilter: String? = nil
    @State private var showAdd = false
    @State private var catName = "Makanan"
    @State private var limitText = ""

    private var activeTint: Color {
        guard let filter = selectedCategoryFilter else { return FraxTheme.goldLight }
        if filter.lowercased().contains("makan") { return FraxTheme.emerald }
        if filter.lowercased().contains("belanja") { return FraxTheme.amber }
        if filter.lowercased().contains("util") { return FraxTheme.coral }
        return FraxTheme.goldLight
    }

    var body: some View {
        let filteredBudgets = selectedCategoryFilter == nil
            ? store.budgets
            : store.budgets.filter { $0.categoryName == selectedCategoryFilter }
        let totalLimit = filteredBudgets.reduce(0) { $0 + $1.monthlyLimit }
        let totalSpent = filteredBudgets.reduce(0) { $0 + store.spentForCategory($1.categoryName) }
        let remaining = max(0, totalLimit - totalSpent)
        let spentRatio = totalLimit > 0 ? min(1.0, totalSpent / totalLimit) : 0
        let leftPct = Int(max(0, (1.0 - spentRatio) * 100))
        let dayOfMonth = Calendar.current.component(.day, from: Date())
        let daysInMonth = Calendar.current.range(of: .day, in: .month, for: Date())?.count ?? 30
        let daysLeft = max(1, daysInMonth - dayOfMonth + 1)
        let todayRatio = Double(dayOfMonth) / Double(daysInMonth)

        ZStack(alignment: .top) {
            FraxTheme.canvas.ignoresSafeArea()

            // Subtle category-adaptive ambient top wash (Finnit-inspired, restrained zero-slop opacity)
            LinearGradient(colors: [activeTint.opacity(0.11), Color.clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 280)
                .ignoresSafeArea(edges: .top)
                .animation(.easeInOut(duration: 0.35), value: selectedCategoryFilter)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    modalHeader(title: "Anggaran Bulanan", onAdd: { showAdd = true }, onDismiss: { dismiss() })

                    // Category Filter Pills
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            budgetFilterChip(title: "Semua", icon: "circle.grid.2x2.fill", active: selectedCategoryFilter == nil) {
                                withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) { selectedCategoryFilter = nil }
                            }
                            ForEach(store.budgets) { b in
                                budgetFilterChip(title: b.categoryName, icon: symbolForCategory(b.categoryName), active: selectedCategoryFilter == b.categoryName) {
                                    withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) { selectedCategoryFilter = b.categoryName }
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    // 30% Deep Obsidian Card — Finnit-Inspired 44-Tick Precision Semicircular Budget Gauge + Live "HARI INI" Needle
                    VStack(spacing: 10) {
                        FraxTickRadialGauge(
                            progress: spentRatio,
                            tickCount: 44,
                            accentColor: spentRatio >= 0.9 ? FraxTheme.coral : activeTint,
                            todayMarkerRatio: todayRatio,
                            centerTitle: formatCompactIDR(remaining, masked: store.hideBalances),
                            centerSubtitle: "\(Int(spentRatio * 100))% terpakai • Hari ke-\(dayOfMonth)/\(daysInMonth)",
                            topBadge: "\(leftPct)% tersisa",
                            diameter: 224
                        )
                        .fraxPowShine(trigger: selectedCategoryFilter ?? "all")

                        // Unified 2-Col Hairline Summary Strip (Sisa Harian | Batas Bulanan)
                        HStack(spacing: 0) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Aman / Hari")
                                    .font(FraxFont.medium(11))
                                    .foregroundStyle(FraxTheme.darkInkSecondary)
                                FraxRollingText(
                                    text: formatCompactIDR(remaining / Double(daysLeft), masked: store.hideBalances),
                                    font: FraxFont.bold(16),
                                    color: FraxTheme.darkInkPrimary
                                )
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)

                            Rectangle().fill(FraxTheme.darkHairline).frame(width: 0.75, height: 34)

                            VStack(alignment: .leading, spacing: 3) {
                                Text("Batas Bulanan")
                                    .font(FraxFont.medium(11))
                                    .foregroundStyle(FraxTheme.darkInkSecondary)
                                FraxRollingText(
                                    text: formatCompactIDR(totalLimit, masked: store.hideBalances),
                                    font: FraxFont.bold(16),
                                    color: FraxTheme.goldLight
                                )
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 16)
                        }
                        .padding(.vertical, 12)
                        .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .fraxDarkCard(cornerRadius: 22)
                    .padding(.horizontal, 18)

                    VStack(spacing: 0) {
                        ForEach(Array(filteredBudgets.enumerated()), id: \.element.id) { idx, budget in
                            let spent = store.spentForCategory(budget.categoryName)
                            let ratio = budget.monthlyLimit > 0 ? min(1.0, spent / budget.monthlyLimit) : 0
                            let barColor = ratio >= 0.9 ? FraxTheme.coral : (ratio >= 0.7 ? FraxTheme.amber : FraxTheme.emerald)
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Image(systemName: symbolForCategory(budget.categoryName))
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(FraxTheme.goldDeep)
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
                                        Capsule().fill(FraxTheme.surfaceElevated)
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

                            if idx < filteredBudgets.count - 1 {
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
            TextField("Batas Bulanan (Rp)", text: Binding(
                get: { limitText },
                set: { limitText = formatLiveRupiahInput($0) }
            )).keyboardType(.numberPad)
            Button("Simpan") {
                let rawL = parseRupiahDigits(limitText)
                let lim = rawL > 0 ? rawL : 1_000_000
                store.setBudget(categoryName: catName, limit: lim)
                limitText = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }

    private func budgetFilterChip(title: String, icon: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UISelectionFeedbackGenerator().selectionChanged()
            action()
        } label: {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 11, weight: .semibold))
                Text(title).font(active ? FraxFont.bold(12) : FraxFont.medium(12))
            }
            .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: Capsule())
            .overlay(Capsule().stroke(active ? FraxTheme.goldLight.opacity(0.3) : FraxTheme.hairline, lineWidth: 0.75))
        }
        .buttonStyle(FraxTactileButtonStyle())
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
                            .foregroundStyle(FraxTheme.darkInkSecondary)
                        Text(formatIDR(totalRem, masked: store.hideBalances))
                            .font(FraxFont.extraBold(28))
                            .monospacedDigit()
                            .foregroundStyle(segment == 0 ? FraxTheme.coral : FraxTheme.emerald)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxDarkCard(cornerRadius: 20)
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
                                        Capsule().fill(FraxTheme.surfaceElevated)
                                        Capsule().fill(segment == 0 ? FraxTheme.gold : FraxTheme.emerald)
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
            TextField("Total Nominal (Rp)", text: Binding(
                get: { totalText },
                set: { totalText = formatLiveRupiahInput($0) }
            )).keyboardType(.numberPad)
            Button("Simpan") {
                let amt = parseRupiahDigits(totalText)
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
                            .foregroundStyle(FraxTheme.darkInkSecondary)
                        Text(formatIDR(store.monthlyInstallmentTotal, masked: store.hideBalances))
                            .font(FraxFont.extraBold(28))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.darkInkPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
                    .fraxDarkCard(cornerRadius: 20)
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
                                        Capsule().fill(FraxTheme.surfaceElevated)
                                        Capsule().fill(FraxTheme.gold)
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
            TextField("Cicilan per bulan (Rp)", text: Binding(
                get: { monthlyText },
                set: { monthlyText = formatLiveRupiahInput($0) }
            )).keyboardType(.numberPad)
            TextField("Tenor bulan (cth: 12)", text: $tenorText).keyboardType(.numberPad)
            Button("Simpan") {
                let m = parseRupiahDigits(monthlyText)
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
                            Text("Per Bulan").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.darkInkSecondary)
                            Text(formatIDR(store.monthlySubscriptionTotal, masked: store.hideBalances))
                                .font(FraxFont.bold(19)).monospacedDigit().foregroundStyle(FraxTheme.darkInkPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .fraxDarkCard(cornerRadius: 18)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Proyeksi / Tahun").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.darkInkSecondary)
                            Text(formatCompactIDR(store.monthlySubscriptionTotal * 12, masked: store.hideBalances))
                                .font(FraxFont.bold(19)).monospacedDigit().foregroundStyle(FraxTheme.goldLight)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .fraxDarkCard(cornerRadius: 18)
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
                .foregroundStyle(FraxTheme.goldDeep)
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
