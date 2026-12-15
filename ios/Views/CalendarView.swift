import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var store: FraxStore
    @State private var selectedDay: Int = Calendar.current.component(.day, from: Date())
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
                            Text("Tagihan Bulanan").font(.caption).foregroundStyle(.secondary)
                            Text(formatIDR(store.monthlySubscriptionTotal, masked: store.hideBalances))
                                .font(.title2.weight(.bold)).monospacedDigit().foregroundStyle(FraxTheme.obsidian)
                        }
                        Spacer()
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showAddSheet = true
                        } label: {
                            Image(systemName: "plus")
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 40, height: 40)
                                .background(FraxTheme.goldLight, in: Circle())
                        }.buttonStyle(.plain)
                    }
                    .padding(.horizontal)

                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(days, id: \.self) { day in
                            let subs = store.subscriptions(onDay: day)
                            let isSelected = selectedDay == day
                            VStack(spacing: 4) {
                                Text("\(day)")
                                    .font(.caption.weight(isSelected ? .bold : .medium))
                                    .foregroundStyle(isSelected ? .white : FraxTheme.obsidian)
                                if let first = subs.first {
                                    Image(systemName: first.sfSymbol)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundStyle(isSelected ? FraxTheme.goldLight : Color(hex: first.accentHex))
                                } else {
                                    Color.clear.frame(height: 12)
                                }
                            }
                            .frame(height: 46).frame(maxWidth: .infinity)
                            .background(isSelected ? FraxTheme.obsidian : FraxTheme.pearl, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(subs.isEmpty ? Color.clear : FraxTheme.gold, lineWidth: 1))
                            .onTapGesture {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selectedDay = day }
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Jatuh Tempo Tanggal \(selectedDay)").font(.headline.weight(.bold)).foregroundStyle(FraxTheme.obsidian).padding(.horizontal)
                        let daySubs = store.subscriptions(onDay: selectedDay)
                        if daySubs.isEmpty {
                            ContentUnavailableView("Tidak Ada Tagihan", systemImage: "calendar.badge.checkmark", description: Text("Aman! Tidak ada tagihan atau langganan di tanggal \(selectedDay)."))
                        } else {
                            ForEach(daySubs) { sub in
                                let acc = store.accounts.first(where: { $0.id == sub.accountId })
                                HStack(spacing: 12) {
                                    Image(systemName: sub.sfSymbol)
                                        .foregroundStyle(.white)
                                        .frame(width: 42, height: 42)
                                        .background(Color(hex: sub.accentHex), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(sub.name).font(.subheadline.weight(.semibold)).foregroundStyle(FraxTheme.obsidian)
                                        Text("Tgl \(sub.billingDay) • \(acc?.institution ?? "Multi-Akun")").font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text(formatIDR(sub.amount, masked: store.hideBalances)).font(.subheadline.weight(.bold)).monospacedDigit()
                                }
                                .padding(14)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.top, 10)
                .padding(.bottom, 100)
            }
        }
        .sheet(isPresented: $showAddSheet) { AddSubscriptionSheet(defaultDay: selectedDay) }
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
                    TextField("Nama (cth: ChatGPT, PLN, PDAM, WiFi)", text: $name)
                    TextField("Provider", text: $provider)
                    Picker("Kategori", selection: $category) {
                        ForEach(SubscriptionCategory.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Nominal per Bulan (Rp)", text: $amountText).keyboardType(.numberPad)
                    Stepper("Jatuh Tempo: Tgl \(billingDay)", value: $billingDay, in: 1...31)
                    HStack {
                        Text("Perpanjang Otomatis")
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
