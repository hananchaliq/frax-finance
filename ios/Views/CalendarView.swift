import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss
    var isModal: Bool = false

    @State private var selectedDay: Int = 20
    @State private var showAddSheet = false

    private let days = Array(1...31)
    private let weekdays = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 7)

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    if isModal {
                        HStack {
                            Spacer()
                            Button("Tutup") { dismiss() }
                                .font(FraxFont.semiBold(16))
                                .foregroundStyle(FraxTheme.goldLight)
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 12)
                    }

                    // Exact Savvr Month Header + Circular Glass Prev/Next Arrows (savvr_05.png)
                    HStack {
                        Text("Desember 2026")
                            .font(FraxFont.bold(26))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Spacer()
                        HStack(spacing: 8) {
                            FraxGlassCircleButton(icon: "chevron.left", size: 36) {}
                            FraxGlassCircleButton(icon: "chevron.right", size: 36) {}
                        }
                    }
                    .padding(.horizontal, 18)

                    // 2-Column Pemasukan & Pengeluaran Liquid Glass Cards
                    HStack(spacing: 12) {
                        calendarSummaryBox(icon: "arrow.up.right", color: FraxTheme.emerald, title: "Pemasukan", amount: store.totalIncome)
                        calendarSummaryBox(icon: "arrow.down.right", color: FraxTheme.coral, title: "Tagihan / Bln", amount: store.monthlySubscriptionTotal)
                    }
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

                    // Dark OLED Calendar Grid with Real CDN Brand Logos + Glowing Gold Selected Day Square!
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(days, id: \.self) { day in
                            let subs = store.subscriptions(onDay: day)
                            let isSelected = selectedDay == day
                            VStack(spacing: 4) {
                                Text("\(day)")
                                    .font(isSelected ? FraxFont.extraBold(14) : FraxFont.semiBold(13))
                                    .monospacedDigit()
                                    .foregroundStyle(isSelected ? FraxTheme.obsidian : FraxTheme.inkPrimary)

                                if let first = subs.first {
                                    SubscriptionBrandIconView(
                                        name: first.name,
                                        provider: first.provider,
                                        fallbackSymbol: first.sfSymbol,
                                        accentHex: first.accentHex,
                                        size: 20
                                    )
                                } else {
                                    Circle()
                                        .fill(Color.clear)
                                        .frame(width: 5, height: 5)
                                }

                                Circle()
                                    .fill(subs.isEmpty ? Color.clear : (isSelected ? FraxTheme.obsidian : FraxTheme.goldLight))
                                    .frame(width: 4, height: 4)
                            }
                            .frame(height: 58)
                            .frame(maxWidth: .infinity)
                            .background {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(LinearGradient(colors: [FraxTheme.goldGlow, FraxTheme.goldLight], startPoint: .top, endPoint: .bottom))
                                        .shadow(color: FraxTheme.goldLight.opacity(0.4), radius: 8, y: 2)
                                } else if !subs.isEmpty {
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color(hex: "1B1E24").opacity(0.85))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .stroke(FraxTheme.goldLight.opacity(0.38), lineWidth: 0.9)
                                        )
                                }
                            }
                            .onTapGesture {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                    selectedDay = day
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 14)

                    // Exact Savvr Bottom "Hari Ini / Jatuh Tempo" Card with Glowing "+ Tambah" Pill
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Tanggal \(selectedDay)")
                                .font(FraxFont.bold(17))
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
                            .buttonStyle(.plain)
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
                    .fraxGlassCard(cornerRadius: 22)
                    .padding(.horizontal, 18)

                    // All Subscriptions & H-1 Reminders Section
                    if !store.subscriptions.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Semua Langganan & Pengingat H-1")
                                .font(FraxFont.bold(16))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .padding(.horizontal, 18)

                            VStack(spacing: 10) {
                                ForEach(store.subscriptions.sorted(by: { $0.billingDay < $1.billingDay })) { sub in
                                    subscriptionGlassRow(sub)
                                        .padding(14)
                                        .fraxGlassCard(cornerRadius: 18)
                                }
                            }
                            .padding(.horizontal, 18)
                        }
                    }
                }
                .padding(.bottom, 50)
            }
        }
        .sheet(isPresented: $showAddSheet) { AddSubscriptionSheet(defaultDay: selectedDay) }
    }

    private func calendarSummaryBox(icon: String, color: Color, title: String, amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 11, weight: .bold)).foregroundStyle(color)
                Text(title).font(FraxFont.medium(12)).foregroundStyle(color)
            }
            Text(formatIDR(amount, masked: store.hideBalances))
                .font(FraxFont.bold(17))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .fraxGlassCard(cornerRadius: 18)
    }

    private func subscriptionGlassRow(_ sub: SubscriptionItem) -> some View {
        let acc = store.accounts.first(where: { $0.id == sub.accountId })
        return HStack(spacing: 12) {
            SubscriptionBrandIconView(
                name: sub.name,
                provider: sub.provider,
                fallbackSymbol: sub.sfSymbol,
                accentHex: sub.accentHex,
                size: 40
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(sub.name)
                    .font(FraxFont.bold(14))
                    .foregroundStyle(FraxTheme.inkPrimary)
                HStack(spacing: 5) {
                    Text("Tgl \(sub.billingDay) • \(acc?.institution ?? "Multi-Akun")")
                    Image(systemName: "bell.badge.fill").foregroundStyle(FraxTheme.goldLight)
                }
                .font(FraxFont.medium(11))
                .foregroundStyle(FraxTheme.inkSecondary)
            }
            Spacer()
            Text(formatIDR(sub.amount, masked: store.hideBalances))
                .font(FraxFont.bold(14))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkPrimary)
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
                    TextField("Nominal per Bulan (Rp)", text: $amountText).keyboardType(.numberPad)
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
                        let amt = Double(amountText.filter(\.isNumber)) ?? 0
                        store.addSubscription(name: name.isEmpty ? category.rawValue : name, provider: provider, category: category, amount: amt, billingDay: billingDay, accountId: selectedAccountId ?? UUID(), isAutoRenew: isAutoRenew)
                        dismiss()
                    }
                    .foregroundStyle(FraxTheme.goldLight)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
