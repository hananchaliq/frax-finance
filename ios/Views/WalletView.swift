import SwiftUI

/// Frax v15.0 Unified Dompet · Kredit · Kategori Split-Stage Experience!
/// - ALL 3 Sub-Tabs (`Dompet`, `Kredit`, `Kategori`) stay inside the cohesive Obsidian Top Stage + Pure White Sheet architecture!
/// - Interactive Swipe-to-Cycle Cards: swipe the front card RIGHT (or left) to send it smoothly behind the stack!
/// - Tap front card -> in-place 180° flip revealing DENSE 30-day monthly finger-scrubbable trend chart!
/// - Tap any peeking card slit -> promotes it smoothly to the front!
struct WalletView: View {
    @EnvironmentObject var store: FraxStore
    var initialSubTab: Int = 0
    @Binding var isCardPopupOpen: Bool
    var onOpenCalendar: () -> Void
    var onOpenLaporan: () -> Void = {}
    var onOpenSettings: () -> Void = {}

    @State private var subTab: Int = 0 // 0=Dompet, 1=Kredit, 2=Kategori
    @State private var selectedCardId: UUID?
    @State private var selectedCreditId: UUID?
    @State private var isCardFlipped: Bool = false
    @State private var cardDragX: CGFloat = 0
    @State private var creditDragX: CGFloat = 0
    @State private var catFilterKind: TransactionType = .expense

    @State private var editingAccount: WalletAccount?
    @State private var customizingAccount: WalletAccount?
    @State private var selectedTx: FinanceTransaction?
    @State private var showKelolaDompet = false
    @State private var showAddAccount = false
    @State private var showAddCreditCard = false
    @State private var showAddCategory = false
    @State private var showQuickEntry = false
    @State private var payingCreditCard: CreditCardAccount?
    @State private var payAmountText = ""
    @State private var newCatName = ""

    private var activeAccount: WalletAccount? {
        if let id = selectedCardId, let found = store.accounts.first(where: { $0.id == id }) {
            return found
        }
        return store.accounts.first
    }

    private var orderedDeck: [WalletAccount] {
        guard let active = activeAccount else { return [] }
        let others = store.accounts.filter { $0.id != active.id }
        return others + [active]
    }

    private var activeCreditCard: CreditCardAccount? {
        if let id = selectedCreditId, let found = store.creditCards.first(where: { $0.id == id }) {
            return found
        }
        return store.creditCards.first
    }

    private var orderedCreditDeck: [CreditCardAccount] {
        guard let active = activeCreditCard else { return [] }
        let others = store.creditCards.filter { $0.id != active.id }
        return others + [active]
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "0C0E13").ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // UNIFIED OBSIDIAN TOP HEADER BAR (Shared seamlessly across Dompet · Kredit · Kategori!)
                    HStack(spacing: 8) {
                        Button(action: onOpenSettings) {
                            FraxProfileAvatarView(
                                displayName: store.currentUser?.displayName ?? "F",
                                photoData: store.profilePhotoData,
                                size: 34,
                                showGoldRing: true
                            )
                        }
                        .buttonStyle(FraxTactileButtonStyle())

                        // Crisp 3-Way Pill Switcher (Dompet · Kredit · Kategori)
                        HStack(spacing: 2) {
                            subTabPill("Dompet", idx: 0)
                            subTabPill("Kredit", idx: 1)
                            subTabPill("Kategori", idx: 2)
                        }
                        .padding(3)
                        .background(Color.white.opacity(0.08), in: Capsule())

                        Spacer(minLength: 4)

                        if subTab == 0 {
                            Button {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                showKelolaDompet = true
                            } label: {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(Color.white.opacity(0.09), in: Circle())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                            .accessibilityLabel("Kelola Dompet")
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            if subTab == 0 { showAddAccount = true }
                            else if subTab == 1 { showAddCreditCard = true }
                            else { showAddCategory = true }
                        } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(width: 34, height: 34)
                                .background(FraxTheme.goldLight, in: Circle())
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                        .accessibilityLabel("Tambah")
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 8)
                    .padding(.bottom, 12)

                    // COHESIVE SPLIT-STAGE BODY FOR ALL 3 SUB-TABS!
                    switch subTab {
                    case 0:
                        dompetStageBody
                    case 1:
                        kreditStageBody
                    default:
                        kategoriStageBody
                    }
                }
            }
        }
        .onAppear {
            subTab = initialSubTab
            if selectedCardId == nil { selectedCardId = store.accounts.first?.id }
            if selectedCreditId == nil { selectedCreditId = store.creditCards.first?.id }

            let args = ProcessInfo.processInfo.arguments
            if args.contains("-UITestAddCard") || args.contains("-UITestDesignGallery") {
                showAddAccount = true
            } else if args.contains("-UITestWalletFlipped") {
                selectedCardId = store.accounts.first?.id
                isCardFlipped = true
            } else if args.contains("-UITestWalletPopup") {
                selectedCardId = store.accounts.first?.id
                showKelolaDompet = true
            } else if args.contains("-UITestEditCard") {
                editingAccount = store.accounts.first
            }
        }
        .sheet(isPresented: $showKelolaDompet) { KelolaDompetSheet() }
        .sheet(isPresented: $showAddAccount) { AddAccountSheet() }
        .sheet(isPresented: $showQuickEntry) { QuickEntrySheet(mode: .manual) }
        .sheet(item: $selectedTx) { tx in TransactionDetailSheet(transaction: tx).preferredColorScheme(.light) }
        .sheet(item: $editingAccount) { acc in
            EditAccountSheet(account: acc) {
                isCardFlipped = false
                selectedCardId = store.accounts.first?.id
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
                store.addCategory(name: newCatName, sfSymbol: symbolForCategory(newCatName), kind: catFilterKind)
                newCatName = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }

    // MARK: - SUB-TAB 0: DOMPET (Interactive Swipe-to-Back Deck + Tap 180° Monthly Scrub Chart!)
    private var dompetStageBody: some View {
        let deck = orderedDeck
        let slitStep: CGFloat = 34
        let stackHeight: CGFloat = FRAX_CARD_HEIGHT + CGFloat(max(0, deck.count - 1)) * slitStep + 8
        let includedCount = store.accounts.filter(\.isIncludedInTotal).count

        return VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        showKelolaDompet = true
                    } label: {
                        HStack(spacing: 5) {
                            Text("\(includedCount) dompet · total saldo")
                                .font(FraxFont.medium(12.5))
                                .foregroundStyle(Color.white.opacity(0.56))
                            Image(systemName: "chevron.down")
                                .font(.system(size: 9.5, weight: .semibold))
                                .foregroundStyle(Color.white.opacity(0.45))
                        }
                    }
                    .buttonStyle(.plain)

                    FraxSplitBalanceText(amount: store.totalBalance, masked: store.hideBalances, size: 33)
                }
                .padding(.horizontal, 18)

                if !deck.isEmpty {
                    ZStack(alignment: .top) {
                        ForEach(Array(deck.enumerated()), id: \.element.id) { index, acc in
                            let isFront = (index == deck.count - 1)
                            let depthFromFront = CGFloat(deck.count - 1 - index)
                            let cardScale = max(0.92, 1.0 - depthFromFront * 0.024)

                            if isFront {
                                let metrics = store.accountMetrics(for: acc.id)
                                ZStack {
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
                                        cardHeight: FRAX_CARD_HEIGHT,
                                        sheenOffset: cardDragX * 0.45,
                                        onEditCard: { editingAccount = acc }
                                    )
                                    .opacity(isCardFlipped ? 0 : 1)
                                    .allowsHitTesting(!isCardFlipped)

                                    CardBackAnalyticsView(
                                        account: acc,
                                        metrics: metrics,
                                        masked: store.hideBalances,
                                        cardHeight: FRAX_CARD_HEIGHT,
                                        onEditCard: { editingAccount = acc }
                                    )
                                    .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                                    .opacity(isCardFlipped ? 1 : 0)
                                    .allowsHitTesting(isCardFlipped)
                                }
                                .frame(height: FRAX_CARD_HEIGHT)
                                .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                .rotation3DEffect(.degrees(isCardFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0), perspective: 0.48)
                                .offset(x: isCardFlipped ? 0 : cardDragX)
                                .rotationEffect(.degrees(isCardFlipped ? 0 : Double(cardDragX) / 26.0))
                                .scaleEffect(isCardFlipped ? 1.0 : max(0.94, 1.0 - abs(cardDragX) / 1400.0))
                                .onTapGesture {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.spring(response: 0.44, dampingFraction: 0.84)) {
                                        isCardFlipped.toggle()
                                    }
                                }
                                // INTERACTIVE SWIPE-TO-CYCLE: Drag front card right (or left) -> sends it smoothly to back of stack!
                                .simultaneousGesture(
                                    DragGesture(minimumDistance: 16)
                                        .onChanged { val in
                                            guard !isCardFlipped, store.accounts.count > 1 else { return }
                                            if abs(val.translation.width) > abs(val.translation.height) * 1.15 {
                                                cardDragX = val.translation.width
                                            }
                                        }
                                        .onEnded { val in
                                            guard !isCardFlipped, store.accounts.count > 1 else {
                                                withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) { cardDragX = 0 }
                                                return
                                            }
                                            if abs(val.translation.width) > 72 || abs(val.predictedEndTranslation.width) > 150 {
                                                let dir: CGFloat = val.translation.width >= 0 ? 1 : -1
                                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                                withAnimation(.easeIn(duration: 0.14)) {
                                                    cardDragX = dir * 220
                                                }
                                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.13) {
                                                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                                                        cycleActiveWalletCard(forward: dir > 0)
                                                        cardDragX = 0
                                                    }
                                                }
                                            } else {
                                                withAnimation(.spring(response: 0.34, dampingFraction: 0.78)) {
                                                    cardDragX = 0
                                                }
                                            }
                                        }
                                )
                                .padding(.top, CGFloat(index) * slitStep)
                                .zIndex(Double(index))
                            } else {
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                                        isCardFlipped = false
                                        selectedCardId = acc.id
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
                                    .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                                }
                                .buttonStyle(.plain)
                                .padding(.top, CGFloat(index) * slitStep)
                                .zIndex(Double(index))
                            }
                        }
                    }
                    .frame(height: stackHeight, alignment: .top)
                    .padding(.horizontal, 18)
                } else {
                    emptyWalletPrompt(title: "Tambah kartu pertamamu") { showAddAccount = true }
                }
            }
            .padding(.bottom, 16)

            // PURE WHITE AKTIVITAS BOTTOM SHEET
            if let active = activeAccount {
                let cardTxs = store.transactions.filter { $0.accountId == active.id }
                VStack(alignment: .leading, spacing: 16) {
                    sheetGrabber

                    HStack {
                        Text("Aktivitas \(active.institution)")
                            .font(FraxFont.displaySemi(16.5))
                            .foregroundStyle(FraxTheme.inkPrimary)
                            .lineLimit(1)
                        Spacer()
                        Button {
                            editingAccount = active
                        } label: {
                            Text("Edit kartu")
                                .font(FraxFont.semiBold(12.5))
                                .foregroundStyle(FraxTheme.goldDeep)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 20)

                    HStack(spacing: 0) {
                        walletCircleAction(icon: "plus", title: "Catat", isGold: true) { showQuickEntry = true }
                        walletCircleAction(icon: "arrow.left.arrow.right", title: "Transfer", isGold: false) { showQuickEntry = true }
                        walletCircleAction(icon: "arrow.triangle.2.circlepath", title: "Rutin", isGold: false) { onOpenCalendar() }
                        walletCircleAction(icon: "chart.bar.xaxis", title: "Analitik", isGold: false) { onOpenLaporan() }
                    }
                    .padding(.horizontal, 12)

                    Divider().background(FraxTheme.hairline).padding(.horizontal, 20)

                    if cardTxs.isEmpty {
                        VStack(spacing: 6) {
                            Text("Belum ada aktivitas")
                                .font(FraxFont.semiBold(14.5))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("Geser kartu ke kanan untuk ganti kartu, atau ketuk kartu untuk lihat grafik 30 hari.")
                                .font(FraxFont.regular(12.5))
                                .foregroundStyle(FraxTheme.inkSecondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .padding(.horizontal, 24)
                    } else {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(cardTxs.prefix(12).enumerated()), id: \.element.id) { idx, tx in
                                Button { selectedTx = tx } label: { cardTxRow(tx) }
                                    .buttonStyle(.plain)
                                if idx < min(12, cardTxs.count) - 1 {
                                    Divider().background(FraxTheme.hairline).padding(.leading, 68)
                                }
                            }
                        }
                        .padding(.horizontal, 6)
                    }
                }
                .padding(.bottom, 118)
                .frame(maxWidth: .infinity, minHeight: 340, alignment: .top)
                .background(pureWhiteBottomSheetBg)
            }
        }
    }

    // MARK: - SUB-TAB 1: KREDIT (Cohesive Obsidian Credit-Card Stage + Pure White Tagihan Sheet!)
    private var kreditStageBody: some View {
        let deck = orderedCreditDeck
        let slitStep: CGFloat = 34
        let stackHeight: CGFloat = FRAX_CARD_HEIGHT + CGFloat(max(0, deck.count - 1)) * slitStep + 8
        let usedRatio = store.totalCreditLimit > 0 ? min(1.0, store.totalCreditUsed / store.totalCreditLimit) : 0

        return VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                // Total Credit Used & Utilization Bar
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("\(store.creditCards.count) kartu kredit · terpakai")
                            .font(FraxFont.medium(12.5))
                            .foregroundStyle(Color.white.opacity(0.56))
                        Spacer()
                        Text("Limit \(formatCompactIDR(store.totalCreditLimit, masked: store.hideBalances))")
                            .font(FraxFont.mono(11))
                            .foregroundStyle(FraxTheme.goldLight)
                    }

                    FraxSplitBalanceText(amount: store.totalCreditUsed, masked: store.hideBalances, size: 32)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.12))
                            Capsule()
                                .fill(usedRatio > 0.7 ? FraxTheme.coralBright : FraxTheme.goldLight)
                                .frame(width: max(10, geo.size.width * usedRatio))
                        }
                    }
                    .frame(height: 5)
                }
                .padding(.horizontal, 18)

                // Interactive Stacked & Swipeable Credit Card Deck!
                if !deck.isEmpty {
                    ZStack(alignment: .top) {
                        ForEach(Array(deck.enumerated()), id: \.element.id) { index, cc in
                            let isFront = (index == deck.count - 1)
                            let depthFromFront = CGFloat(deck.count - 1 - index)
                            let cardScale = max(0.92, 1.0 - depthFromFront * 0.024)

                            creditCardVisual(cc)
                                .scaleEffect(isFront ? 1.0 : cardScale, anchor: .top)
                                .offset(x: isFront ? creditDragX : 0)
                                .rotationEffect(.degrees(isFront ? Double(creditDragX) / 26.0 : 0))
                                .onTapGesture {
                                    if !isFront {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                                            selectedCreditId = cc.id
                                        }
                                    }
                                }
                                .simultaneousGesture(
                                    DragGesture(minimumDistance: 16)
                                        .onChanged { val in
                                            guard isFront, store.creditCards.count > 1 else { return }
                                            if abs(val.translation.width) > abs(val.translation.height) * 1.15 {
                                                creditDragX = val.translation.width
                                            }
                                        }
                                        .onEnded { val in
                                            guard isFront, store.creditCards.count > 1 else {
                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { creditDragX = 0 }
                                                return
                                            }
                                            if abs(val.translation.width) > 72 {
                                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                                withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                                                    cycleActiveCreditCard()
                                                    creditDragX = 0
                                                }
                                            } else {
                                                withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) { creditDragX = 0 }
                                            }
                                        }
                                )
                                .padding(.top, CGFloat(index) * slitStep)
                                .zIndex(Double(index))
                        }
                    }
                    .frame(height: stackHeight, alignment: .top)
                    .padding(.horizontal, 18)
                } else {
                    emptyWalletPrompt(title: "Tambah kartu kredit pertamamu") { showAddCreditCard = true }
                }
            }
            .padding(.bottom, 16)

            // PURE WHITE TAGIHAN KREDIT BOTTOM SHEET
            VStack(alignment: .leading, spacing: 16) {
                sheetGrabber

                if let active = activeCreditCard {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Tagihan \(active.cardTitle)")
                                .font(FraxFont.displaySemi(16.5))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("Jatuh tempo \(active.dueInDays) hari lagi · Sisa limit \(formatCompactIDR(max(0, active.creditLimit - active.usedAmount)))")
                                .font(FraxFont.regular(12))
                                .foregroundStyle(FraxTheme.inkSecondary)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 20)

                    HStack(spacing: 0) {
                        walletCircleAction(icon: "checkmark.circle.fill", title: "Bayar", isGold: true) {
                            payAmountText = formatLiveRupiahInput(String(Int(active.usedAmount)))
                            payingCreditCard = active
                        }
                        walletCircleAction(icon: "plus", title: "Tambah CC", isGold: false) { showAddCreditCard = true }
                        walletCircleAction(icon: "calendar", title: "Jadwal", isGold: false) { onOpenCalendar() }
                        walletCircleAction(icon: "chart.bar.xaxis", title: "Analitik", isGold: false) { onOpenLaporan() }
                    }
                    .padding(.horizontal, 12)

                    Divider().background(FraxTheme.hairline).padding(.horizontal, 20)

                    // All Credit Cards Breakdown Rows
                    VStack(spacing: 10) {
                        ForEach(store.creditCards) { cc in
                            let util = cc.creditLimit > 0 ? Int((cc.usedAmount / cc.creditLimit) * 100) : 0
                            HStack(spacing: 12) {
                                FraxOfficialBankLogoView(institution: cc.cardTitle, shortCode: String(cc.bankLabel.prefix(3)), tintHex: "12141A", size: 38, cornerRadius: 11)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(cc.cardTitle) ••\(cc.last4)")
                                        .font(FraxFont.semiBold(14))
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                    Text("Terpakai \(util)% · Jatuh tempo \(cc.dueInDays) hari")
                                        .font(FraxFont.regular(11.5))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                }
                                Spacer()
                                Button {
                                    payAmountText = formatLiveRupiahInput(String(Int(cc.usedAmount)))
                                    payingCreditCard = cc
                                } label: {
                                    Text(formatCompactIDR(cc.usedAmount, masked: store.hideBalances))
                                        .font(FraxFont.monoBold(12))
                                        .foregroundStyle(FraxTheme.obsidian)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(FraxTheme.goldLight, in: Capsule())
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }
                            .padding(12)
                            .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                    .padding(.horizontal, 18)
                }
            }
            .padding(.bottom, 118)
            .frame(maxWidth: .infinity, minHeight: 360, alignment: .top)
            .background(pureWhiteBottomSheetBg)
        }
    }

    // MARK: - SUB-TAB 2: KATEGORI (Cohesive Obsidian Analytics Top Stage + Pure White Category Directory Sheet!)
    private var kategoriStageBody: some View {
        let filteredCats = store.categories.filter { $0.kind == catFilterKind }
        let totalKindAmount = catFilterKind == .expense ? store.totalExpense : store.totalIncome

        return VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(filteredCats.count) kategori \(catFilterKind == .expense ? "pengeluaran" : "pemasukan")")
                            .font(FraxFont.medium(12.5))
                            .foregroundStyle(Color.white.opacity(0.56))
                        FraxSplitBalanceText(amount: totalKindAmount, masked: store.hideBalances, size: 32)
                    }
                    Spacer()
                }
                .padding(.horizontal, 18)

                // Expense vs Income Dark Pill Toggle
                HStack(spacing: 6) {
                    catKindPill("Pengeluaran", kind: .expense)
                    catKindPill("Pemasukan", kind: .income)
                }
                .padding(4)
                .background(Color.white.opacity(0.08), in: Capsule())
                .padding(.horizontal, 18)

                // Top 3 Category Horizontal Proportional Breakdown Bar!
                let ranked = filteredCats
                    .map { ($0, store.spentForCategory($0.name)) }
                    .sorted { $0.1 > $1.1 }
                let topSum = max(1, ranked.prefix(3).reduce(0) { $0 + $1.1 })

                if !ranked.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 4) {
                            ForEach(Array(ranked.prefix(3).enumerated()), id: \.offset) { idx, item in
                                let frac = max(0.14, item.1 / topSum)
                                Capsule()
                                    .fill(idx == 0 ? FraxTheme.goldLight : (idx == 1 ? FraxTheme.emeraldBright : Color.white.opacity(0.45)))
                                    .frame(maxWidth: .infinity)
                                    .scaleEffect(x: CGFloat(min(1.0, frac * 1.4)), anchor: .leading)
                            }
                        }
                        .frame(height: 6)

                        HStack(spacing: 12) {
                            ForEach(Array(ranked.prefix(3).enumerated()), id: \.offset) { idx, item in
                                HStack(spacing: 5) {
                                    Circle()
                                        .fill(idx == 0 ? FraxTheme.goldLight : (idx == 1 ? FraxTheme.emeraldBright : Color.white.opacity(0.45)))
                                        .frame(width: 6, height: 6)
                                    Text(item.0.name)
                                        .font(FraxFont.medium(11))
                                        .foregroundStyle(Color.white.opacity(0.75))
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(Color(hex: "151821"), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 0.75))
                    .padding(.horizontal, 18)
                }
            }
            .padding(.bottom, 18)

            // PURE WHITE KATEGORI BOTTOM SHEET
            VStack(alignment: .leading, spacing: 14) {
                sheetGrabber

                HStack {
                    Text("Daftar Kategori")
                        .font(FraxFont.displaySemi(16.5))
                        .foregroundStyle(FraxTheme.inkPrimary)
                    Spacer()
                    Button {
                        showAddCategory = true
                    } label: {
                        Text("+ Tambah")
                            .font(FraxFont.semiBold(12.5))
                            .foregroundStyle(FraxTheme.goldDeep)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)

                LazyVStack(spacing: 0) {
                    ForEach(Array(filteredCats.enumerated()), id: \.element.id) { idx, cat in
                        let spent = store.spentForCategory(cat.name)
                        HStack(spacing: 13) {
                            Image(systemName: cat.sfSymbol)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(cat.kind == .income ? FraxTheme.emerald : FraxTheme.goldDeep)
                                .frame(width: 40, height: 40)
                                .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(cat.name)
                                    .font(FraxFont.semiBold(14.5))
                                    .foregroundStyle(FraxTheme.inkPrimary)
                                Text(spent > 0 ? "Tercatat \(formatCompactIDR(spent, masked: store.hideBalances))" : "Siap digunakan")
                                    .font(FraxFont.regular(11.5))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                            }

                            Spacer()

                            Menu {
                                Button("Hapus Kategori", role: .destructive) { store.deleteCategory(id: cat.id) }
                            } label: {
                                Image(systemName: "ellipsis")
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .frame(width: 34, height: 34)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 11)

                        if idx < filteredCats.count - 1 {
                            Divider().background(FraxTheme.hairline).padding(.leading, 70)
                        }
                    }
                }
            }
            .padding(.bottom, 118)
            .frame(maxWidth: .infinity, minHeight: 380, alignment: .top)
            .background(pureWhiteBottomSheetBg)
        }
    }

    // MARK: - Helpers
    private func cycleActiveWalletCard(forward: Bool) {
        guard store.accounts.count > 1, let active = activeAccount,
              let curIdx = store.accounts.firstIndex(where: { $0.id == active.id }) else { return }
        let nextIdx = forward
            ? (curIdx + 1) % store.accounts.count
            : (curIdx - 1 + store.accounts.count) % store.accounts.count
        selectedCardId = store.accounts[nextIdx].id
    }

    private func cycleActiveCreditCard() {
        guard store.creditCards.count > 1, let active = activeCreditCard,
              let curIdx = store.creditCards.firstIndex(where: { $0.id == active.id }) else { return }
        selectedCreditId = store.creditCards[(curIdx + 1) % store.creditCards.count].id
    }

    private func creditCardVisual(_ card: CreditCardAccount) -> some View {
        let ratio = card.creditLimit > 0 ? min(1.0, card.usedAmount / card.creditLimit) : 0
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(card.bankLabel)
                        .font(FraxFont.mono(9.5))
                        .tracking(1.0)
                        .foregroundStyle(.white.opacity(0.75))
                    Text(card.cardTitle)
                        .font(FraxFont.displaySemi(16))
                        .foregroundStyle(.white)
                }
                Spacer()
                Text(formatIDR(card.usedAmount, masked: store.hideBalances))
                    .font(FraxFont.displaySemi(14))
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }

            Spacer(minLength: 10)

            HStack {
                EMVGoldChipView()
                Image(systemName: "wave.3.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.leading, 4)
                Spacer()
                Text("KREDIT")
                    .font(FraxFont.monoBold(9))
                    .foregroundStyle(FraxTheme.goldLight)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.black.opacity(0.4), in: Capsule())
            }

            Spacer(minLength: 10)

            VStack(alignment: .leading, spacing: 6) {
                Text("••••  ••••  ••••  \(card.last4)")
                    .font(FraxFont.monoBold(12.5))
                    .foregroundStyle(.white.opacity(0.90))
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.22))
                        Capsule().fill(FraxTheme.goldLight).frame(width: max(10, geo.size.width * ratio))
                    }
                }
                .frame(height: 4.5)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .frame(height: FRAX_CARD_HEIGHT)
        .background {
            ZStack {
                FraxCardArtworkView(assetId: card.assetName, showWatermark: true)
                LinearGradient(colors: [Color.black.opacity(0.28), Color.clear, Color.black.opacity(0.38)], startPoint: .top, endPoint: .bottom)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.35), lineWidth: 0.9))
        .shadow(color: .black.opacity(0.26), radius: 14, y: 7)
    }

    private var sheetGrabber: some View {
        Capsule()
            .fill(Color.black.opacity(0.12))
            .frame(width: 36, height: 4)
            .frame(maxWidth: .infinity)
            .padding(.top, 10)
    }

    private var pureWhiteBottomSheetBg: some View {
        Color.white
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous))
    }

    private func emptyWalletPrompt(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(FraxTheme.goldLight)
                Text(title)
                    .font(FraxFont.semiBold(14))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 160)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.12), style: StrokeStyle(lineWidth: 1, dash: [5, 5])))
        }
        .buttonStyle(FraxTactileButtonStyle())
        .padding(.horizontal, 18)
    }

    private func subTabPill(_ title: String, idx: Int) -> some View {
        let active = subTab == idx
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) { subTab = idx }
        } label: {
            Text(title)
                .font(active ? FraxFont.semiBold(11.5) : FraxFont.medium(11.5))
                .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.66))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(active ? Color.white : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func catKindPill(_ title: String, kind: TransactionType) -> some View {
        let active = catFilterKind == kind
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.snappy(duration: 0.22)) { catFilterKind = kind }
        } label: {
            Text(title)
                .font(active ? FraxFont.bold(12.5) : FraxFont.medium(12.5))
                .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.68))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8.5)
                .background(active ? Color.white : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func walletCircleAction(icon: String, title: String, isGold: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            VStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(FraxTheme.obsidian)
                    .frame(width: 48, height: 48)
                    .background(isGold ? FraxTheme.goldLight : FraxTheme.canvas, in: Circle())
                Text(title)
                    .font(FraxFont.medium(11.5))
                    .foregroundStyle(FraxTheme.inkPrimary)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(FraxTactileButtonStyle())
    }

    private func cardTxRow(_ tx: FinanceTransaction) -> some View {
        let isIncome = tx.type == .income
        return HStack(spacing: 12) {
            Image(systemName: symbolForCategory(tx.category))
                .font(.system(size: 14.5, weight: .semibold))
                .foregroundStyle(isIncome ? FraxTheme.emerald : FraxTheme.inkPrimary)
                .frame(width: 38, height: 38)
                .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(tx.merchant)
                    .font(FraxFont.semiBold(14))
                    .foregroundStyle(FraxTheme.inkPrimary)
                    .lineLimit(1)
                Text(tx.category)
                    .font(FraxFont.regular(11.5))
                    .foregroundStyle(FraxTheme.inkSecondary)
            }
            Spacer()
            Text("\(isIncome ? "+" : "-")\(formatIDR(tx.amount, masked: store.hideBalances))")
                .font(FraxFont.displaySemi(13.5))
                .monospacedDigit()
                .foregroundStyle(isIncome ? FraxTheme.emerald : FraxTheme.inkPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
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
                    TextField("Limit Total (Rp)", text: Binding(get: { limitText }, set: { limitText = formatLiveRupiahInput($0) })).keyboardType(.numberPad)
                    TextField("Terpakai Saat Ini (Rp)", text: Binding(get: { usedText }, set: { usedText = formatLiveRupiahInput($0) })).keyboardType(.numberPad)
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
                            assetName: "v2_bca_black"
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
