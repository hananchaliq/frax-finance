import SwiftUI

struct WalletView: View {
    @EnvironmentObject var store: FraxStore
    var initialSubTab: Int = 0
    var onOpenCalendar: () -> Void

    @State private var subTab: Int = 0 // 0=Dompet, 1=Kartu Kredit, 2=Kategori
    @State private var expandedAccountId: UUID?
    @State private var customizingAccount: WalletAccount?
    @State private var showAddAccount = false
    @State private var showAddCreditCard = false
    @State private var showAddCategory = false
    @State private var newCatName = ""
    @State private var newCatEmoji = "🏷️"

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Exact Savvr Top 3-Segment Liquid Glass Switch: Dompet | Kartu Kredit | Kategori
                    FraxGlassSegmentedControl(
                        items: ["Dompet", "Kartu Kredit", "Kategori"],
                        selectedIndex: $subTab
                    )
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    switch subTab {
                    case 0:
                        dompetContent
                    case 1:
                        kartuKreditContent
                    default:
                        kategoriContent
                    }
                }
                .padding(.bottom, 120)
            }
        }
        .onAppear {
            subTab = initialSubTab
            if ProcessInfo.processInfo.arguments.contains("-UITestAddCard") {
                showAddAccount = true
            }
        }
        .sheet(isPresented: $showAddAccount) { AddAccountSheet() }
        .sheet(item: $customizingAccount) { acc in CardCustomizerSheet(account: acc) }
        .sheet(isPresented: $showAddCreditCard) { AddCreditCardSheet() }
        .alert("Tambah Kategori Baru", isPresented: $showAddCategory) {
            TextField("Nama kategori (cth: Olahraga)", text: $newCatName)
            TextField("Emoji (cth: 🏋️)", text: $newCatEmoji)
            Button("Simpan") {
                store.addCategory(name: newCatName, emoji: newCatEmoji, kind: .expense)
                newCatName = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }

    // MARK: - Sub-Tab 0: Dompet (Savvr Header + Total Saldo + Frax 36 Textured EMV Cards + Langganan CDN)
    private var dompetContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Dompet")
                    .font(FraxFont.bold(26))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                FraxGlassCircleButton(icon: "plus", size: 40, isAccent: true) {
                    showAddAccount = true
                }
            }
            .padding(.horizontal, 18)

            // Exact Savvr "Total Saldo" Liquid Glass Card
            VStack(alignment: .leading, spacing: 6) {
                Text("Total Saldo")
                    .font(FraxFont.medium(13))
                    .foregroundStyle(FraxTheme.inkSecondary)
                Text(formatIDR(store.totalBalance, masked: store.hideBalances))
                    .font(FraxFont.extraBold(30))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.inkPrimary)
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .fraxGlassCard(cornerRadius: 22)
            .padding(.horizontal, 18)

            // Stacked Real-Texture EMV Gold-Chip Cards (Frax Signature!)
            if !store.accounts.isEmpty {
                VStack(spacing: 0) {
                    ForEach(Array(store.accounts.enumerated()), id: \.element.id) { index, acc in
                        let isExpanded = expandedAccountId == acc.id
                        let isLast = index == store.accounts.count - 1
                        CardTemplateView(
                            institution: acc.institution,
                            label: acc.name,
                            last4: acc.last4,
                            type: acc.type,
                            finish: acc.finish,
                            balance: acc.balance,
                            assetName: acc.assetName,
                            networkBadge: acc.networkBadge,
                            hasEmvChip: acc.hasEmvChip,
                            customImageData: acc.customImageData,
                            masked: store.hideBalances,
                            onCustomize: { customizingAccount = acc }
                        )
                        .scaleEffect(isExpanded ? 1.015 : 1.0)
                        .padding(.bottom, (isLast || isExpanded) ? 14 : -122)
                        .zIndex(Double(index) + (isExpanded ? 50 : 0))
                        .onTapGesture {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.spring(response: 0.42, dampingFraction: 0.8)) {
                                expandedAccountId = isExpanded ? nil : acc.id
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
            }

            // Langganan Aktif Strip with real CDN Brand Icons
            if !store.subscriptions.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Langganan Aktif")
                            .font(FraxFont.bold(16))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Spacer()
                        Button(action: onOpenCalendar) {
                            Text("\(formatIDR(store.monthlySubscriptionTotal, masked: store.hideBalances))/bln ›")
                                .font(FraxFont.semiBold(12))
                                .foregroundStyle(FraxTheme.goldLight)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 18)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(store.subscriptions) { sub in
                                Button(action: onOpenCalendar) {
                                    HStack(spacing: 10) {
                                        SubscriptionBrandIconView(
                                            name: sub.name,
                                            provider: sub.provider,
                                            fallbackSymbol: sub.sfSymbol,
                                            accentHex: sub.accentHex,
                                            size: 36
                                        )
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(sub.name)
                                                .font(FraxFont.bold(13))
                                                .foregroundStyle(FraxTheme.inkPrimary)
                                                .lineLimit(1)
                                            Text("\(formatIDR(sub.amount, masked: store.hideBalances)) • Tgl \(sub.billingDay)")
                                                .font(FraxFont.medium(11))
                                                .monospacedDigit()
                                                .foregroundStyle(FraxTheme.inkSecondary)
                                        }
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 10)
                                    .fraxGlassCard(cornerRadius: 16)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                }
            }
        }
    }

    // MARK: - Sub-Tab 1: Kartu Kredit (Exact Match to savvr_04.png!)
    private var kartuKreditContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Kartu Kredit")
                    .font(FraxFont.bold(26))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                FraxGlassCircleButton(icon: "plus", size: 40, isAccent: true) {
                    showAddCreditCard = true
                }
            }
            .padding(.horizontal, 18)

            // Total Terpakai / Tersedia / Limit Total Liquid Glass Summary Card
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Terpakai")
                        .font(FraxFont.medium(13))
                        .foregroundStyle(FraxTheme.inkSecondary)
                    Text(formatIDR(store.totalCreditUsed, masked: store.hideBalances))
                        .font(FraxFont.extraBold(28))
                        .monospacedDigit()
                        .foregroundStyle(FraxTheme.inkPrimary)
                }

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tersedia")
                            .font(FraxFont.medium(12))
                            .foregroundStyle(FraxTheme.inkSecondary)
                        Text(formatCompactIDR(max(0, store.totalCreditLimit - store.totalCreditUsed), masked: store.hideBalances))
                            .font(FraxFont.bold(16))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.emerald)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Limit Total")
                            .font(FraxFont.medium(12))
                            .foregroundStyle(FraxTheme.inkSecondary)
                        Text(formatCompactIDR(store.totalCreditLimit, masked: store.hideBalances))
                            .font(FraxFont.bold(16))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.inkPrimary)
                    }
                }
            }
            .padding(18)
            .fraxGlassCard(cornerRadius: 22)
            .padding(.horizontal, 18)

            // Textured Credit Card Visuals with Due Date Pill & Utilization Bar
            ForEach(store.creditCards) { card in
                let ratio = card.creditLimit > 0 ? min(1.0, card.usedAmount / card.creditLimit) : 0
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(card.bankLabel)
                                .font(FraxFont.semiBold(11))
                                .tracking(1.1)
                                .foregroundStyle(.white.opacity(0.78))
                            Text(card.cardTitle)
                                .font(FraxFont.bold(19))
                                .foregroundStyle(.white)
                        }
                        Spacer()
                        EMVGoldChipView()
                    }

                    Text("••••  ••••  ••••  \(card.last4)")
                        .font(FraxFont.bold(17))
                        .monospacedDigit()
                        .tracking(1.4)
                        .foregroundStyle(.white.opacity(0.92))

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Terpakai")
                                .font(FraxFont.medium(12))
                                .foregroundStyle(.white.opacity(0.8))
                            Spacer()
                            Text("\(formatCompactIDR(card.usedAmount, masked: store.hideBalances)) / \(formatCompactIDR(card.creditLimit, masked: store.hideBalances))")
                                .font(FraxFont.bold(12))
                                .monospacedDigit()
                                .foregroundStyle(.white)
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(.white.opacity(0.24))
                                Capsule()
                                    .fill(FraxTheme.goldLight)
                                    .frame(width: max(12, geo.size.width * ratio))
                            }
                        }
                        .frame(height: 6)
                    }

                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Jatuh tempo \(card.dueInDays) hari lagi")
                            .font(FraxFont.semiBold(11))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.18), in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.28), lineWidth: 0.8))
                }
                .padding(20)
                .background {
                    Image(card.assetName)
                        .resizable()
                        .scaledToFill()
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(FraxTheme.goldLight.opacity(0.55), lineWidth: 1.1)
                )
                .shadow(color: Color(hex: "2563EB").opacity(0.28), radius: 18, x: 0, y: 10)
                .padding(.horizontal, 18)
            }
        }
    }

    // MARK: - Sub-Tab 2: Kategori (Exact Match to savvr_10.png!)
    private var kategoriContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Kategori")
                    .font(FraxFont.bold(26))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                FraxGlassCircleButton(icon: "plus", size: 40, isAccent: true) {
                    showAddCategory = true
                }
            }
            .padding(.horizontal, 18)

            HStack {
                Text("Pengeluaran")
                    .font(FraxFont.medium(13))
                    .foregroundStyle(FraxTheme.inkSecondary)
                Spacer()
                Button {
                    showAddCategory = true
                } label: {
                    Text("+ Tambah")
                        .font(FraxFont.bold(13))
                        .foregroundStyle(FraxTheme.goldLight)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)

            VStack(spacing: 10) {
                ForEach(store.categories) { cat in
                    HStack(spacing: 14) {
                        Text(cat.emoji)
                            .font(.system(size: 20))
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.07), in: Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.1), lineWidth: 0.7))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(cat.name)
                                .font(FraxFont.bold(15))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text(cat.kind == .income ? "Pemasukan" : "Pengeluaran")
                                .font(FraxFont.regular(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }

                        Spacer()

                        Image(systemName: "ellipsis")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(FraxTheme.inkSecondary)
                    }
                    .padding(14)
                    .fraxGlassCard(cornerRadius: 20)
                }
            }
            .padding(.horizontal, 18)
        }
    }
}

struct AddCreditCardSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    @State private var bankLabel = "BCA PLATINUM"
    @State private var cardTitle = "BCA Platinum"
    @State private var last4 = "8842"
    @State private var limitText = "30000000"
    @State private var usedText = "0"
    @State private var dueInDays = 16

    var body: some View {
        NavigationStack {
            Form {
                Section("Detail Kartu Kredit") {
                    TextField("Bank (cth: BCA PLATINUM)", text: $bankLabel)
                    TextField("Nama Kartu", text: $cardTitle)
                    TextField("4 Digit Terakhir", text: $last4).keyboardType(.numberPad)
                    TextField("Limit Total (Rp)", text: $limitText).keyboardType(.numberPad)
                    TextField("Terpakai Saat Ini (Rp)", text: $usedText).keyboardType(.numberPad)
                    Stepper("Jatuh tempo: \(dueInDays) hari lagi", value: $dueInDays, in: 1...31)
                }
            }
            .navigationTitle("Tambah Kartu Kredit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Batal") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Simpan") {
                        store.addCreditCard(
                            bankLabel: bankLabel,
                            cardTitle: cardTitle,
                            last4: String(last4.filter(\.isNumber).prefix(4)),
                            limit: Double(limitText.filter(\.isNumber)) ?? 10_000_000,
                            used: Double(usedText.filter(\.isNumber)) ?? 0,
                            dueInDays: dueInDays,
                            assetName: "card_bca_tahapan"
                        )
                        dismiss()
                    }
                    .foregroundStyle(FraxTheme.goldLight)
                }
            }
        }
    }
}
