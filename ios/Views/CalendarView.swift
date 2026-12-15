import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var store: FraxStore
    @State private var selectedDay: Int = 20
    @State private var showAddSheet = false

    private let days = Array(1...31)
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)

    var body: some View {
        ZStack {
            FraxTheme.pearl.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Tagihan Bulanan")
                                .font(FraxFont.medium(12))
                                .foregroundStyle(FraxTheme.mutedInk)
                            Text(formatIDR(store.monthlySubscriptionTotal, masked: store.hideBalances))
                                .font(FraxFont.extraBold(26))
                                .monospacedDigit()
                                .foregroundStyle(FraxTheme.obsidian)
                        }
                        Spacer()
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showAddSheet = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.headline.weight(.bold))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 40, height: 40)
                                .background(FraxTheme.goldLight, in: Circle())
                        }.buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    // Calendar Grid showing real CDN Subscription Brand Icons right on due dates!
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(days, id: \.self) { day in
                            let subs = store.subscriptions(onDay: day)
                            let isSelected = selectedDay == day
                            VStack(spacing: 4) {
                                Text("\(day)")
                                    .font(FraxFont.bold(12))
                                    .monospacedDigit()
                                    .foregroundStyle(isSelected ? .white : FraxTheme.obsidian)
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
                            }
                            .frame(height: 52).frame(maxWidth: .infinity)
                            .background(isSelected ? FraxTheme.obsidian : FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(subs.isEmpty ? Color.clear : FraxTheme.gold, lineWidth: 1.2))
                            .onTapGesture {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selectedDay = day }
                            }
                        }
                    }
                    .padding(14)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal)

                    // Selected Day Details
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Jatuh Tempo Tanggal \(selectedDay)")
                            .font(FraxFont.bold(16))
                            .foregroundStyle(FraxTheme.obsidian)
                            .padding(.horizontal)
                        let daySubs = store.subscriptions(onDay: selectedDay)
                        if daySubs.isEmpty {
                            ContentUnavailableView("Tidak Ada Tagihan", systemImage: "calendar.badge.checkmark", description: Text("Aman! Tidak ada tagihan di tanggal \(selectedDay)."))
                        } else {
                            ForEach(daySubs) { sub in
                                subscriptionRow(sub)
                            }
                        }
                    }

                    // All Subscriptions List with Reminders badge
                    if !store.subscriptions.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Semua Langganan & Pengingat H-1")
                                .font(FraxFont.bold(16))
                                .foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal)
                            ForEach(store.subscriptions.sorted(by: { $0.billingDay < $1.billingDay })) { sub in
                                subscriptionRow(sub)
                            }
                        }
                    }
                }
                .padding(.top, 10)
                .padding(.bottom, 120)
            }
        }
        .sheet(isPresented: $showAddSheet) { AddSubscriptionSheet(defaultDay: selectedDay) }
    }

    private func subscriptionRow(_ sub: SubscriptionItem) -> some View {
        let acc = store.accounts.first(where: { $0.id == sub.accountId })
        return HStack(spacing: 12) {
            SubscriptionBrandIconView(
                name: sub.name,
                provider: sub.provider,
                fallbackSymbol: sub.sfSymbol,
                accentHex: sub.accentHex,
                size: 42
            )
            VStack(alignment: .leading, spacing: 2) {
                Text(sub.name)
                    .font(FraxFont.semiBold(14))
                    .foregroundStyle(FraxTheme.obsidian)
                HStack(spacing: 5) {
                    Text("Tgl \(sub.billingDay) • \(acc?.institution ?? "Multi-Akun")")
                    Image(systemName: "bell.badge.fill").foregroundStyle(FraxTheme.gold)
                }
                .font(FraxFont.medium(11))
                .foregroundStyle(FraxTheme.mutedInk)
            }
            Spacer()
            Text(formatIDR(sub.amount, masked: store.hideBalances))
                .font(FraxFont.bold(14))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.obsidian)
        }
        .padding(14)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .padding(.horizontal)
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
                }
            }
        }
    }
}
