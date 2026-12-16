import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss
    var isModal: Bool = false

    @State private var displayedMonthOffset: Int = 0
    @State private var selectedDay: Int = 20
    @State private var showAddSheet = false

    private let weekdays = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    private var currentMonthDate: Date {
        Calendar.current.date(byAdding: .month, value: displayedMonthOffset, to: Date()) ?? Date()
    }

    private var monthTitle: String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "id_ID")
        fmt.dateFormat = "LLLL yyyy"
        return fmt.string(from: currentMonthDate).capitalized
    }

    private var daysInMonth: Int {
        Calendar.current.range(of: .day, in: .month, for: currentMonthDate)?.count ?? 30
    }

    private var leadingBlankCells: Int {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: currentMonthDate)
        guard let first = cal.date(from: comps) else { return 0 }
        let weekday = cal.component(.weekday, from: first) // 1=Sun, 2=Mon...
        return (weekday + 5) % 7 // Mon=0 ... Sun=6
    }

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    if isModal {
                        HStack {
                            Spacer()
                            Button("Tutup") { dismiss() }
                                .font(FraxFont.semiBold(15))
                                .foregroundStyle(FraxTheme.goldDeep)
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 12)
                    }

                    // Working Month Switcher (Zero Dead Buttons!)
                    HStack {
                        Text(monthTitle)
                            .font(FraxFont.bold(26))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Spacer()
                        FraxGlassContainer(spacing: 6) {
                            HStack(spacing: 4) {
                                FraxGlassCircleButton(icon: "chevron.left", size: 36, accessibilityLabelText: "Bulan sebelumnya") {
                                    withAnimation(.easeOut(duration: 0.2)) { displayedMonthOffset -= 1 }
                                }
                                FraxGlassCircleButton(icon: "chevron.right", size: 36, accessibilityLabelText: "Bulan berikutnya") {
                                    withAnimation(.easeOut(duration: 0.2)) { displayedMonthOffset += 1 }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 18)

                    // 30% Deep Obsidian 2-Column Summary Strip
                    HStack(spacing: 0) {
                        calendarSummaryCol(icon: "arrow.down.left", color: FraxTheme.emerald, title: "Pemasukan", amount: store.totalIncome)
                        Rectangle().fill(FraxTheme.darkHairline).frame(width: 0.75, height: 40)
                        calendarSummaryCol(icon: "calendar.badge.clock", color: FraxTheme.coral, title: "Tagihan / Bln", amount: store.monthlySubscriptionTotal)
                    }
                    .padding(.vertical, 14)
                    .fraxDarkCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    // Weekday Row
                    HStack(spacing: 6) {
                        ForEach(weekdays, id: \.self) { wd in
                            Text(wd)
                                .font(FraxFont.medium(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 18)

                    // Real Calendar Grid with True Weekday Alignment & CDN Subscription Icons
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(0..<leadingBlankCells, id: \.self) { idx in
                            Color.clear.frame(height: 56).id("blank_\(idx)")
                        }
                        ForEach(1...daysInMonth, id: \.self) { day in
                            let subs = store.subscriptions(onDay: day)
                            let isSelected = selectedDay == day
                            VStack(spacing: 4) {
                                Text("\(day)")
                                    .font(isSelected ? FraxFont.bold(13) : FraxFont.medium(13))
                                    .monospacedDigit()
                                    .foregroundStyle(isSelected ? FraxTheme.goldLight : FraxTheme.inkPrimary)

                                if let first = subs.first {
                                    SubscriptionBrandIconView(
                                        name: first.name,
                                        provider: first.provider,
                                        fallbackSymbol: first.sfSymbol,
                                        accentHex: first.accentHex,
                                        size: 20
                                    )
                                } else {
                                    Color.clear.frame(height: 20)
                                }

                                Circle()
                                    .fill(subs.isEmpty ? Color.clear : (isSelected ? FraxTheme.goldLight : FraxTheme.goldDeep))
                                    .frame(width: 4, height: 4)
                            }
                            .frame(height: 56)
                            .frame(maxWidth: .infinity)
                            .background {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(FraxTheme.darkCard)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(FraxTheme.goldLight.opacity(0.45), lineWidth: 1)
                                        )
                                } else if !subs.isEmpty {
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(FraxTheme.surface)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                .stroke(FraxTheme.gold.opacity(0.45), lineWidth: 0.9)
                                        )
                                }
                            }
                            .onTapGesture {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.easeOut(duration: 0.2)) { selectedDay = day }
                            }
                        }
                    }
                    .padding(.horizontal, 14)

                    // Selected Day Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Tanggal \(selectedDay)")
                                .font(FraxFont.bold(16))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Spacer()
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                showAddSheet = true
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "plus").font(.system(size: 12, weight: .bold))
                                    Text("Tambah").font(FraxFont.bold(13))
                                }
                                .foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(FraxTheme.goldLight, in: Capsule())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }

                        let daySubs = store.subscriptions(onDay: selectedDay)
                        if daySubs.isEmpty {
                            Text("Tidak ada tagihan jatuh tempo di tanggal \(selectedDay).")
                                .font(FraxFont.regular(13))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        } else {
                            ForEach(daySubs) { sub in
                                subscriptionGlassRow(sub)
                            }
                        }
                    }
                    .padding(16)
                    .fraxGlassCard(cornerRadius: 20)
                    .padding(.horizontal, 18)

                    if !store.subscriptions.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Semua Langganan & Pengingat H-1")
                                .font(FraxFont.semiBold(15))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .padding(.horizontal, 18)

                            VStack(spacing: 0) {
                                let sorted = store.subscriptions.sorted(by: { $0.billingDay < $1.billingDay })
                                ForEach(Array(sorted.enumerated()), id: \.element.id) { idx, sub in
                                    subscriptionGlassRow(sub)
                                        .padding(14)
                                    if idx < sorted.count - 1 {
                                        Divider().background(FraxTheme.hairline).padding(.leading, 66)
                                    }
                                }
                            }
                            .fraxGlassCard(cornerRadius: 20)
                            .padding(.horizontal, 18)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .sheet(isPresented: $showAddSheet) { AddSubscriptionSheet(defaultDay: selectedDay) }
    }

    private func calendarSummaryCol(icon: String, color: Color, title: String, amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 11, weight: .bold)).foregroundStyle(color)
                Text(title).font(FraxFont.medium(12)).foregroundStyle(FraxTheme.darkInkSecondary)
            }
            Text(formatIDR(amount, masked: store.hideBalances))
                .font(FraxFont.bold(16)).monospacedDigit().foregroundStyle(FraxTheme.darkInkPrimary)
                .lineLimit(1).minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
    }

    private func subscriptionGlassRow(_ sub: SubscriptionItem) -> some View {
        let acc = store.accounts.first(where: { $0.id == sub.accountId })
        return HStack(spacing: 12) {
            SubscriptionBrandIconView(name: sub.name, provider: sub.provider, fallbackSymbol: sub.sfSymbol, accentHex: sub.accentHex, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(sub.name).font(FraxFont.semiBold(14)).foregroundStyle(FraxTheme.inkPrimary)
                HStack(spacing: 5) {
                    Text("Tgl \(sub.billingDay) • \(acc?.institution ?? "Multi-Akun")")
                    Image(systemName: "bell.badge.fill").foregroundStyle(FraxTheme.goldDeep)
                }
                .font(FraxFont.medium(11))
                .foregroundStyle(FraxTheme.inkSecondary)
            }
            Spacer()
            Text(formatIDR(sub.amount, masked: store.hideBalances))
                .font(FraxFont.bold(14)).monospacedDigit().foregroundStyle(FraxTheme.inkPrimary)
        }
    }
}

struct AddSubscriptionSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    let defaultDay: Int
    @State private var name = ""
    @State private var provider = ""
    @State private var category: SubscriptionCategory = .ai
    @State private var amountText = ""
    @State private var billingDay = 1
    @State private var selectedAccountId: UUID?
    @State private var isAutoRenew = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Detail Tagihan / Langganan") {
                    TextField("Nama (cth: Netflix, ChatGPT, PLN, Spotify)", text: $name)
                    TextField("Provider (opsional)", text: $provider)
                    Picker("Kategori", selection: $category) {
                        ForEach(SubscriptionCategory.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Nominal per Bulan (Rp)", text: Binding(
                        get: { amountText },
                        set: { amountText = formatLiveRupiahInput($0) }
                    )).keyboardType(.numberPad)
                    Stepper("Jatuh Tempo: Tgl \(billingDay)", value: $billingDay, in: 1...31)
                    HStack {
                        Text("Pengingat H-1 & Auto-Renew")
                        Spacer()
                        FraxLiquidToggle(isOn: $isAutoRenew)
                    }
                }
                if !store.accounts.isEmpty {
                    Section("Sumber Dana") {
                        Picker("Akun", selection: $selectedAccountId) {
                            ForEach(store.accounts) { acc in Text(acc.institution).tag(Optional(acc.id)) }
                        }
                    }
                }
            }
            .navigationTitle("Tambah Tagihan")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { billingDay = defaultDay; selectedAccountId = store.accounts.first?.id }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        let amt = parseRupiahDigits(amountText)
                        store.addSubscription(name: name.isEmpty ? category.rawValue : name, provider: provider, category: category, amount: amt, billingDay: billingDay, accountId: selectedAccountId ?? UUID(), isAutoRenew: isAutoRenew)
                        dismiss()
                    }
                    .foregroundStyle(FraxTheme.goldDeep)
                }
            }
        }
        .preferredColorScheme(.light)
    }
}
