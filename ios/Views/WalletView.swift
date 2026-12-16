import SwiftUI

struct WalletView: View {
    @EnvironmentObject var store: FraxStore
    var initialSubTab: Int = 0
    @Binding var isCardPopupOpen: Bool
    var onOpenCalendar: () -> Void

    @State private var subTab: Int = 0 // 0=Dompet, 1=Kartu Kredit, 2=Kategori
    @State private var floatingAccountId: UUID?
    @State private var isFloatingCardFlipped: Bool = false
    @State private var editingAccount: WalletAccount?
    @State private var customizingAccount: WalletAccount?
    @State private var showAddAccount = false
    @State private var showAddCreditCard = false
    @State private var showAddCategory = false
    @State private var payingCreditCard: CreditCardAccount?
    @State private var payAmountText = ""
    @State private var newCatName = ""

    private var activeFloatingAccount: WalletAccount? {
        guard let fid = floatingAccountId else { return nil }
        return store.accounts.first(where: { $0.id == fid })
    }

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    FraxGlassSegmentedControl(
                        items: ["Dompet", "Kartu Kredit", "Kategori"],
                        selectedIndex: $subTab
                    )
                    .padding(.horizontal, 18)
                    .padding(.top, 8)

                    switch subTab {
                    case 0: dompetContent
                    case 1: kartuKreditContent
                    default: kategoriContent
                    }
                }
                .padding(.bottom, 120)
            }

            // Floating 3D Pop-Out Card Overlay (Tap Card = 180° Flip Analytics, Tap Outside = Glide Back!)
            if let floating = activeFloatingAccount {
                FloatingCard3DOverlay(
                    account: floating,
                    isFlipped: $isFloatingCardFlipped,
                    onDismiss: {
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                            floatingAccountId = nil
                            isFloatingCardFlipped = false
                        }
                    },
                    onEdit: {
                        editingAccount = floating
                    },
                    onCustomize: {
                        customizingAccount = floating
                    }
                )
                .zIndex(80)
                .transition(.opacity)
            }
        }
        .onChange(of: floatingAccountId) { _, newVal in
            isCardPopupOpen = (newVal != nil)
        }
        .onAppear {
            subTab = initialSubTab
            let args = ProcessInfo.processInfo.arguments
            if args.contains("-UITestAddCard") {
                showAddAccount = true
            } else if args.contains("-UITestWalletFlipped") {
                floatingAccountId = store.accounts.first?.id
                isFloatingCardFlipped = true
                isCardPopupOpen = true
            } else if args.contains("-UITestWalletPopup") {
                floatingAccountId = store.accounts.first?.id
                isFloatingCardFlipped = false
                isCardPopupOpen = true
            } else if args.contains("-UITestEditCard") {
                editingAccount = store.accounts.first
            }
        }
        .sheet(isPresented: $showAddAccount) { AddAccountSheet() }
        .sheet(item: $editingAccount) { acc in
            EditAccountSheet(account: acc) {
                floatingAccountId = nil
                isFloatingCardFlipped = false
            }
        }
        .sheet(item: $customizingAccount) { acc in CardCustomizerSheet(account: acc) }
        .sheet(isPresented: $showAddCreditCard) { AddCreditCardSheet() }
        .alert("Bayar Tagihan \(payingCreditCard?.cardTitle ?? "")", isPresented: Binding(get: { payingCreditCard != nil }, set: { if !$0 { payingCreditCard = nil } })) {
            TextField("Nominal bayar (Rp)", text: Binding(
                get: { payAmountText },
                set: { payAmountText = formatLiveRupiahInput($0) }
            )).keyboardType(.numberPad)
            Button("Bayar Sekarang") {
                let amt = parseRupiahDigits(payAmountText)
                if let cc = payingCreditCard, let acc = store.accounts.first, amt > 0 {
                    store.payCreditCard(cardId: cc.id, fromAccountId: acc.id, amount: amt)
                }
                payingCreditCard = nil
            }
            Button("Batal", role: .cancel) { payingCreditCard = nil }
        }
        .alert("Tambah Kategori Baru", isPresented: $showAddCategory) {
            TextField("Nama kategori (cth: Olahraga)", text: $newCatName)
            Button("Simpan") {
                store.addCategory(name: newCatName, sfSymbol: symbolForCategory(newCatName), kind: .expense)
                newCatName = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }

    // MARK: - Sub-Tab 0: Dompet
    private var dompetContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Dompet")
                    .font(FraxFont.bold(26))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                FraxGlassCircleButton(icon: "plus", size: 40, isAccent: true, accessibilityLabelText: "Tambah Kartu") {
                    showAddAccount = true
                }
            }
            .padding(.horizontal, 18)

            // 30% Deep Obsidian Hero Vault Card
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Total Saldo Likuid")
                        .font(FraxFont.medium(13))
                        .foregroundStyle(FraxTheme.darkInkSecondary)
                    Spacer()
                    Text("\(store.accounts.count) Kartu")
                        .font(FraxFont.bold(11))
                        .foregroundStyle(FraxTheme.goldLight)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(FraxTheme.goldLight.opacity(0.14), in: Capsule())
                }
                Text(formatIDR(store.totalBalance, masked: store.hideBalances))
                    .font(FraxFont.extraBold(30))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.darkInkPrimary)
                    .minimumScaleFactor(0.75)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .fraxDarkCard(cornerRadius: 20)
            .padding(.horizontal, 18)

            if !store.accounts.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Dompet Kartu 3D")
                            .font(FraxFont.semiBold(14))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Spacer()
                        Text("Tap kartu → maju • Tap lagi → grafik")
                            .font(FraxFont.medium(11))
                            .foregroundStyle(FraxTheme.goldDeep)
                    }
                    .padding(.horizontal, 20)

                    // Real Physical 3D Tightly-Stacked Leather Wallet Deck!
                    // Tight 58pt visible top slit shows Institution Logo + Name + Type/Digits + Balance for EVERY card (even the back one!)
                    let totalCards = store.accounts.count
                    let slitStep: CGFloat = 58
                    let deckHeight: CGFloat = 196 + CGFloat(max(0, totalCards - 1)) * slitStep

                    ZStack(alignment: .top) {
                        ForEach(Array(store.accounts.enumerated()), id: \.element.id) { index, acc in
                            let depthFromFront = CGFloat(totalCards - 1 - index)
                            let cardScale = max(0.91, 1.0 - depthFromFront * 0.022)
                            let cardTilt = depthFromFront == 0 ? 0.0 : -4.2 - Double(depthFromFront) * 0.6
                            let isCurrentlyFloating = floatingAccountId == acc.id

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
                            .scaleEffect(cardScale, anchor: .top)
                            .rotation3DEffect(.degrees(cardTilt), axis: (x: 1, y: 0, z: 0), perspective: 0.44)
                            .shadow(color: FraxTheme.obsidian.opacity(0.32), radius: 12, x: 0, y: -4)
                            .offset(y: CGFloat(index) * slitStep)
                            .opacity(isCurrentlyFloating ? 0.08 : 1.0)
                            .zIndex(Double(index))
                            .onTapGesture {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                withAnimation(.spring(response: 0.42, dampingFraction: 0.80)) {
                                    isFloatingCardFlipped = false
                                    floatingAccountId = acc.id
                                }
                            }
                        }
                    }
                    .frame(height: deckHeight, alignment: .top)
                    .padding(.horizontal, 18)
                }
            }

            if !store.subscriptions.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Langganan Aktif")
                            .font(FraxFont.semiBold(15))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Spacer()
                        Button(action: onOpenCalendar) {
                            Text("\(formatIDR(store.monthlySubscriptionTotal, masked: store.hideBalances))/bln ›")
                                .font(FraxFont.semiBold(12))
                                .foregroundStyle(FraxTheme.goldDeep)
                        }
                        .buttonStyle(FraxTactileButtonStyle())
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
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                }
            }
        }
    }

    // MARK: - Sub-Tab 1: Kartu Kredit (with working Bayar Tagihan action!)
    private var kartuKreditContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Kartu Kredit")
                    .font(FraxFont.bold(26))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                FraxGlassCircleButton(icon: "plus", size: 40, isAccent: true, accessibilityLabelText: "Tambah Kartu Kredit") {
                    showAddCreditCard = true
                }
            }
            .padding(.horizontal, 18)

            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Terpakai")
                        .font(FraxFont.medium(13))
                        .foregroundStyle(FraxTheme.darkInkSecondary)
                    Text(formatIDR(store.totalCreditUsed, masked: store.hideBalances))
                        .font(FraxFont.extraBold(28))
                        .monospacedDigit()
                        .foregroundStyle(FraxTheme.darkInkPrimary)
                }

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tersedia").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.darkInkSecondary)
                        Text(formatCompactIDR(max(0, store.totalCreditLimit - store.totalCreditUsed), masked: store.hideBalances))
                            .font(FraxFont.bold(16)).monospacedDigit().foregroundStyle(FraxTheme.emerald)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Limit Total").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.darkInkSecondary)
                        Text(formatCompactIDR(store.totalCreditLimit, masked: store.hideBalances))
                            .font(FraxFont.bold(16)).monospacedDigit().foregroundStyle(FraxTheme.darkInkPrimary)
                    }
                }
            }
            .padding(18)
            .fraxDarkCard(cornerRadius: 20)
            .padding(.horizontal, 18)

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
                        .font(FraxFont.bold(16))
                        .monospacedDigit()
                        .tracking(1.3)
                        .foregroundStyle(.white.opacity(0.92))

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Terpakai").font(FraxFont.medium(12)).foregroundStyle(.white.opacity(0.8))
                            Spacer()
                            Text("\(formatCompactIDR(card.usedAmount, masked: store.hideBalances)) / \(formatCompactIDR(card.creditLimit, masked: store.hideBalances))")
                                .font(FraxFont.bold(12)).monospacedDigit().foregroundStyle(.white)
                        }

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(.white.opacity(0.22))
                                Capsule().fill(FraxTheme.goldLight)
                                    .frame(width: max(10, geo.size.width * ratio))
                            }
                        }
                        .frame(height: 6)
                    }

                    HStack {
                        HStack(spacing: 6) {
                            Image(systemName: "calendar").font(.system(size: 11, weight: .semibold))
                            Text("Jatuh tempo \(card.dueInDays) hari lagi").font(FraxFont.semiBold(11))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 6)
                        .background(.black.opacity(0.32), in: Capsule())

                        Spacer()

                        if card.usedAmount > 0 {
                            Button {
                                payAmountText = formatLiveRupiahInput(String(Int(card.usedAmount)))
                                payingCreditCard = card
                            } label: {
                                Text("Bayar")
                                    .font(FraxFont.bold(12))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(FraxTheme.goldLight, in: Capsule())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                    }
                }
                .padding(20)
                .background {
                    FraxCardArtworkView(assetId: card.assetName)
                }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.white.opacity(0.16), lineWidth: 0.8))
                .padding(.horizontal, 18)
            }
        }
    }

    // MARK: - Sub-Tab 2: Kategori (100% Vector SF Symbols, Single Cohesive Grouped List!)
    private var kategoriContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Kategori")
                    .font(FraxFont.bold(26))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                FraxGlassCircleButton(icon: "plus", size: 40, isAccent: true, accessibilityLabelText: "Tambah Kategori") {
                    showAddCategory = true
                }
            }
            .padding(.horizontal, 18)

            VStack(spacing: 0) {
                ForEach(Array(store.categories.enumerated()), id: \.element.id) { idx, cat in
                    HStack(spacing: 14) {
                        Image(systemName: cat.sfSymbol)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(cat.kind == .income ? FraxTheme.emerald : FraxTheme.goldDeep)
                            .frame(width: 40, height: 40)
                            .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(cat.name)
                                .font(FraxFont.semiBold(15))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text(cat.kind == .income ? "Pemasukan" : "Pengeluaran")
                                .font(FraxFont.regular(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }

                        Spacer()

                        Menu {
                            Button("Hapus Kategori", role: .destructive) {
                                store.deleteCategory(id: cat.id)
                            }
                        } label: {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .frame(width: 36, height: 36)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)

                    if idx < store.categories.count - 1 {
                        Divider().background(FraxTheme.hairline).padding(.leading, 70)
                    }
                }
            }
            .fraxGlassCard(cornerRadius: 20)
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
    @State private var limitText = "Rp 30.000.000"
    @State private var usedText = "Rp 0"
    @State private var dueInDays = 16

    var body: some View {
        NavigationStack {
            Form {
                Section("Detail Kartu Kredit") {
                    TextField("Bank (cth: BCA PLATINUM)", text: $bankLabel)
                    TextField("Nama Kartu", text: $cardTitle)
                    TextField("4 Digit Terakhir", text: $last4).keyboardType(.numberPad)
                    TextField("Limit Total (Rp)", text: Binding(
                        get: { limitText },
                        set: { limitText = formatLiveRupiahInput($0) }
                    )).keyboardType(.numberPad)
                    TextField("Terpakai Saat Ini (Rp)", text: Binding(
                        get: { usedText },
                        set: { usedText = formatLiveRupiahInput($0) }
                    )).keyboardType(.numberPad)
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
                            limit: { let v = parseRupiahDigits(limitText); return v > 0 ? v : 10_000_000 }(),
                            used: parseRupiahDigits(usedText),
                            dueInDays: dueInDays,
                            assetName: "card_bca_tahapan"
                        )
                        dismiss()
                    }
                    .foregroundStyle(FraxTheme.goldDeep)
                }
            }
        }
        .preferredColorScheme(.light)
    }
}
