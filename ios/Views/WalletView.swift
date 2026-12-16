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
    @State private var showGuide = false
    @State private var showConnections = false
    @State private var showQuickTransfer = false
    @State private var payingCreditCard: CreditCardAccount?
    @State private var payAmountText = ""
    @State private var newCatName = ""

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
            // ZERO GHOST TOUCHES: Lock & smoothly blur underlying wallet while a 3D card is floating!
            .allowsHitTesting(floatingAccountId == nil)
            .blur(radius: floatingAccountId != nil ? 6 : 0)
            .scaleEffect(floatingAccountId != nil ? 0.97 : 1.0)
            .animation(.spring(response: 0.34, dampingFraction: 0.84), value: floatingAccountId != nil)

            // Floating True SceneKit PBR 3D Pop-Out Card Overlay (+ Live Card Switcher ‹ 1/4 › + 180° ATM Back Flip!)
            if floatingAccountId != nil, !store.accounts.isEmpty {
                FloatingCard3DOverlay(
                    accounts: store.accounts,
                    selectedAccountId: $floatingAccountId,
                    isFlipped: $isFloatingCardFlipped,
                    onDismiss: {
                        withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                            floatingAccountId = nil
                            isFloatingCardFlipped = false
                        }
                    },
                    onEdit: { targetAcc in
                        editingAccount = targetAcc
                    },
                    onCustomize: { targetAcc in
                        customizingAccount = targetAcc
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
        .sheet(isPresented: $showGuide) { FraxGuideSheet() }
        .sheet(isPresented: $showConnections) { ConnectionsView() }
        .sheet(isPresented: $showQuickTransfer) { QuickEntrySheet(mode: .manual) }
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

            // 30% Deep Obsidian Rich Vault Hero Card (Live Balance + Monthly Cashflow Pulse!)
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 6) {
                        Circle().fill(FraxTheme.emeraldBright).frame(width: 7, height: 7)
                        Text("Total Saldo Likuid")
                            .font(FraxFont.medium(13))
                            .foregroundStyle(FraxTheme.darkInkSecondary)
                    }
                    Spacer()
                    Text("\(store.accounts.count) Kartu Aktif")
                        .font(FraxFont.bold(11))
                        .foregroundStyle(FraxTheme.goldLight)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(FraxTheme.goldLight.opacity(0.14), in: Capsule())
                }

                FraxRollingText(
                    text: formatIDR(store.totalBalance, masked: store.hideBalances),
                    font: FraxFont.extraBold(31),
                    color: FraxTheme.darkInkPrimary
                )
                .minimumScaleFactor(0.75)
                .lineLimit(1)

                // Internal Live Cashflow Pulse Bar
                HStack(spacing: 0) {
                    HStack(spacing: 5) {
                        Image(systemName: "arrow.down.left").font(.system(size: 10, weight: .bold)).foregroundStyle(FraxTheme.emeraldBright)
                        Text("Masuk \(formatCompactIDR(store.totalIncome, masked: store.hideBalances))")
                            .font(FraxFont.semiBold(11.5)).monospacedDigit().foregroundStyle(FraxTheme.darkInkPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Rectangle().fill(FraxTheme.darkHairline).frame(width: 0.75, height: 18)

                    HStack(spacing: 5) {
                        Image(systemName: "arrow.up.right").font(.system(size: 10, weight: .bold)).foregroundStyle(FraxTheme.coralBright)
                        Text("Keluar \(formatCompactIDR(store.totalExpense, masked: store.hideBalances))")
                            .font(FraxFont.semiBold(11.5)).monospacedDigit().foregroundStyle(FraxTheme.darkInkPrimary)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .fraxDarkCard(cornerRadius: 22)
            .padding(.horizontal, 18)

            // 4-Button Tactile Quick-Action Strip (Non-Plain, Functional Private-Wealth Controls!)
            HStack(spacing: 10) {
                walletQuickAction(icon: "plus.circle.fill", title: "Tambah", accent: true) { showAddAccount = true }
                walletQuickAction(icon: "arrow.left.arrow.right", title: "Catat", accent: false) { showQuickTransfer = true }
                walletQuickAction(icon: "antenna.radiowaves.left.and.right", title: "Auto-Sync", accent: false) { showConnections = true }
                walletQuickAction(icon: "book.pages.fill", title: "Panduan", accent: false) { showGuide = true }
            }
            .padding(.horizontal, 18)

            if !store.accounts.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Dompet Kartu 3D")
                            .font(FraxFont.bold(15))
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Spacer()
                        Text("Ketuk kartu → maju & balik 180°")
                            .font(FraxFont.medium(11))
                            .foregroundStyle(FraxTheme.goldDeep)
                    }
                    .padding(.horizontal, 20)

                    // Quick One-Tap Card Switcher Strip (guaranteed instant selection for ANY card!)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(store.accounts) { acc in
                                Button {
                                    guard floatingAccountId == nil else { return }
                                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                    isFloatingCardFlipped = false
                                    withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                                        floatingAccountId = acc.id
                                    }
                                } label: {
                                    HStack(spacing: 6) {
                                        Circle()
                                            .fill(FraxTheme.goldLight)
                                            .frame(width: 6, height: 6)
                                        Text(acc.institution)
                                            .font(FraxFont.bold(11.5))
                                            .foregroundStyle(FraxTheme.inkPrimary)
                                            .lineLimit(1)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(FraxTheme.surface, in: Capsule())
                                    .overlay(Capsule().stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                        }
                        .padding(.horizontal, 18)
                    }

                    // Physical Non-Clipping 3D Stacked Wallet Deck Inside Handcrafted Obsidian Leather Pocket!
                    // Uses real layout `.padding(.top, ...)` + `Button` BEFORE padding so EVERY slit (including back card 0)
                    // has 100% exact hit-testing — front cards NEVER steal taps from back cards!
                    let totalCards = store.accounts.count
                    let slitStep: CGFloat = 60
                    let deckHeight: CGFloat = FRAX_CARD_HEIGHT + CGFloat(max(0, totalCards - 1)) * slitStep + 18

                    ZStack(alignment: .top) {
                        // Subtle Handcrafted Obsidian Leather Pocket Backplate framing the deck cleanly
                        RoundedRectangle(cornerRadius: 26, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "1B1E26"), Color(hex: "101218")],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 26, style: .continuous)
                                    .stroke(FraxTheme.goldLight.opacity(0.28), lineWidth: 1)
                            )
                            .padding(.top, 26)
                            .padding(.horizontal, -6)
                            .shadow(color: FraxTheme.obsidian.opacity(0.24), radius: 18, x: 0, y: 10)

                        ForEach(Array(store.accounts.enumerated()), id: \.element.id) { index, acc in
                            let depthFromFront = CGFloat(totalCards - 1 - index)
                            let cardScale = max(0.93, 1.0 - depthFromFront * 0.020)
                            let isCurrentlyFloating = floatingAccountId == acc.id

                            Button {
                                guard floatingAccountId == nil else { return }
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                isFloatingCardFlipped = false
                                withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                                    floatingAccountId = acc.id
                                }
                            } label: {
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
                                    cardHeight: FRAX_CARD_HEIGHT
                                )
                                .scaleEffect(cardScale, anchor: .top)
                                .contentShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .padding(.top, CGFloat(index) * slitStep)
                            .opacity(isCurrentlyFloating ? 0.0 : 1.0)
                            .zIndex(Double(index))
                        }
                    }
                    .frame(height: deckHeight, alignment: .top)
                    .padding(.horizontal, 22)
                }

                // Live Allocation Breakdown Card (Bank vs E-Wallet vs e-Money vs Tunai)
                walletAllocationCard
                    .padding(.horizontal, 18)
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

    private func walletQuickAction(icon: String, title: String, accent: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(accent ? FraxTheme.obsidian : FraxTheme.goldDeep)
                    .frame(width: 40, height: 40)
                    .background(accent ? FraxTheme.goldLight : FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                Text(title)
                    .font(FraxFont.semiBold(11))
                    .foregroundStyle(FraxTheme.inkPrimary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .fraxGlassCard(cornerRadius: 16)
        }
        .buttonStyle(FraxTactileButtonStyle())
    }

    private var walletAllocationCard: some View {
        let total = max(1, store.totalBalance)
        let bankSum = store.accounts.filter { $0.type == .bank }.reduce(0) { $0 + $1.balance }
        let ewSum = store.accounts.filter { $0.type == .ewallet }.reduce(0) { $0 + $1.balance }
        let emSum = store.accounts.filter { $0.type == .emoney }.reduce(0) { $0 + $1.balance }
        let cashSum = store.accounts.filter { $0.type == .cash }.reduce(0) { $0 + $1.balance }
        let bankPct = Int(round(bankSum / total * 100))
        let ewPct = Int(round(ewSum / total * 100))

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Distribusi Dana Dompet")
                    .font(FraxFont.bold(14))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                Text("Bank \(bankPct)% • E-Wallet \(ewPct)%")
                    .font(FraxFont.semiBold(11))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.goldDeep)
            }

            GeometryReader { geo in
                HStack(spacing: 3) {
                    if bankSum > 0 {
                        Capsule().fill(FraxTheme.darkCard).frame(width: max(12, geo.size.width * CGFloat(bankSum / total) - 3))
                    }
                    if ewSum > 0 {
                        Capsule().fill(FraxTheme.gold).frame(width: max(12, geo.size.width * CGFloat(ewSum / total) - 3))
                    }
                    if emSum > 0 {
                        Capsule().fill(FraxTheme.emerald).frame(width: max(8, geo.size.width * CGFloat(emSum / total) - 3))
                    }
                    if cashSum > 0 {
                        Capsule().fill(FraxTheme.amber).frame(width: max(8, geo.size.width * CGFloat(cashSum / total) - 3))
                    }
                }
            }
            .frame(height: 8)

            HStack(spacing: 14) {
                allocationDot(color: FraxTheme.darkCard, label: "Bank \(formatCompactIDR(bankSum, masked: store.hideBalances))")
                allocationDot(color: FraxTheme.gold, label: "E-Wallet \(formatCompactIDR(ewSum, masked: store.hideBalances))")
                Spacer()
            }
        }
        .padding(16)
        .fraxGlassCard(cornerRadius: 20)
    }

    private func allocationDot(color: Color, label: String) -> some View {
        HStack(spacing: 5) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label)
                .font(FraxFont.medium(11))
                .monospacedDigit()
                .foregroundStyle(FraxTheme.inkSecondary)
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
