import SwiftUI

/// Frax v14.0 Dompet — Video 1 Exact Split-Stage Architecture (30% Deep Obsidian Card Stage + 60% Pure White Aktivitas Sheet!)
/// - Tight stacked cards in the Obsidian top stage: tap ANY peeking back card strip to promote it instantly!
/// - Tap the active front card -> silky in-place 180° 3D flip revealing live finger-scrubbable balance trend chart!
/// - Tiny discreet pencil icon on the card corner enters Edit Mode directly (zero modal clutter!)
/// - Bottom Pure White Rounded Sheet shows live filtered `Aktivitas <Selected Bank>` + 4 circular quick actions!
struct WalletView: View {
    @EnvironmentObject var store: FraxStore
    var initialSubTab: Int = 0
    @Binding var isCardPopupOpen: Bool
    var onOpenCalendar: () -> Void
    var onOpenLaporan: () -> Void = {}

    @State private var subTab: Int = 0 // 0=Dompet, 1=Kartu Kredit, 2=Kategori
    @State private var selectedCardId: UUID?
    @State private var isCardFlipped: Bool = false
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

    /// Reordered visual deck: non-selected cards stack tightly behind, active selected card sits cleanly in front!
    private var orderedDeck: [WalletAccount] {
        guard let active = activeAccount else { return [] }
        let others = store.accounts.filter { $0.id != active.id }
        return others + [active]
    }

    private var userInitial: String {
        let name = (store.currentUser?.displayName ?? "F").trimmingCharacters(in: .whitespacesAndNewlines)
        return String((name.first ?? "F")).uppercased()
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "0E1015").ignoresSafeArea()

            if subTab == 0 {
                dompetSplitStage
            } else {
                secondarySubTabsView
            }
        }
        .onAppear {
            subTab = initialSubTab
            if selectedCardId == nil {
                selectedCardId = store.accounts.first?.id
            }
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
                store.addCategory(name: newCatName, sfSymbol: symbolForCategory(newCatName), kind: .expense)
                newCatName = ""
            }
            Button("Batal", role: .cancel) {}
        }
    }

    // MARK: - Sub-Tab 0: Video 1 Iconic Split Two-Tone Dompet (Obsidian Card Stage + Pure White Aktivitas Sheet!)
    private var dompetSplitStage: some View {
        let deck = orderedDeck
        let slitStep: CGFloat = 34
        let stackHeight: CGFloat = FRAX_CARD_HEIGHT + CGFloat(max(0, deck.count - 1)) * slitStep + 6
        let includedCount = store.accounts.filter(\.isIncludedInTotal).count

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // TOP 30% DEEP OBSIDIAN CARD STAGE
                VStack(alignment: .leading, spacing: 14) {
                    // Header Bar: Avatar + Kelola Sliders + "+ Tambah" Pill (Exact Video 1 00:03!)
                    HStack(spacing: 10) {
                        Text(userInitial)
                            .font(FraxFont.bold(15))
                            .foregroundStyle(FraxTheme.obsidian)
                            .frame(width: 34, height: 34)
                            .background(FraxTheme.goldLight, in: Circle())

                        // Subtle Sub-Tab Switcher (Dompet · Kredit · Kategori)
                        HStack(spacing: 2) {
                            subTabPill("Dompet", idx: 0)
                            subTabPill("Kredit", idx: 1)
                        }
                        .padding(3)
                        .background(Color.white.opacity(0.08), in: Capsule())

                        Spacer()

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showKelolaDompet = true
                        } label: {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 14.5, weight: .semibold))
                                .foregroundStyle(FraxTheme.darkInkPrimary)
                                .frame(width: 36, height: 36)
                                .background(Color.white.opacity(0.09), in: Circle())
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                        .accessibilityLabel("Kelola Dompet")

                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            showAddAccount = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                    .font(.system(size: 12, weight: .bold))
                                Text("Tambah")
                                    .font(FraxFont.semiBold(12.5))
                            }
                            .foregroundStyle(FraxTheme.darkInkPrimary)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 8.5)
                            .background(Color.white.opacity(0.09), in: Capsule())
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 6)

                    // Split-Tone Wallet Total ("4 dompet · total saldo" + "Rp31.550" bright + ".000" muted!)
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

                        FraxSplitBalanceText(
                            amount: store.totalBalance,
                            masked: store.hideBalances,
                            size: 32
                        )
                    }
                    .padding(.horizontal, 18)

                    // TIGHT STACKED CARD DECK + IN-PLACE 180° FLIP TO INTERACTIVE SCRUB-GRAPH!
                    if !deck.isEmpty {
                        ZStack(alignment: .top) {
                            ForEach(Array(deck.enumerated()), id: \.element.id) { index, acc in
                                let isFront = (index == deck.count - 1)
                                let depthFromFront = CGFloat(deck.count - 1 - index)
                                let cardScale = max(0.92, 1.0 - depthFromFront * 0.024)

                                if isFront {
                                    // ACTIVE FRONT CARD — Tap to flip 180° IN-PLACE to live scrub-graph back!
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
                                    .onTapGesture {
                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                        withAnimation(.spring(response: 0.44, dampingFraction: 0.84)) {
                                            isCardFlipped.toggle()
                                        }
                                    }
                                    .padding(.top, CGFloat(index) * slitStep)
                                    .zIndex(Double(index))
                                } else {
                                    // TIGHT PEEKING BACK CARD — Tap strip to immediately promote to front!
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
                        Button { showAddAccount = true } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 26))
                                    .foregroundStyle(FraxTheme.goldLight)
                                Text("Tambah kartu pertamamu")
                                    .font(FraxFont.semiBold(14))
                                    .foregroundStyle(FraxTheme.darkInkPrimary)
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 160)
                            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.12), style: StrokeStyle(lineWidth: 1, dash: [5, 5])))
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                        .padding(.horizontal, 18)
                    }
                }
                .padding(.bottom, 16)

                // BOTTOM 60% PURE WHITE ROUNDED SHEET ("Aktivitas <Active Bank>" — Exact Video 1 00:03!)
                if let active = activeAccount {
                    let cardTxs = store.transactions.filter { $0.accountId == active.id }
                    VStack(alignment: .leading, spacing: 16) {
                        Capsule()
                            .fill(Color.black.opacity(0.12))
                            .frame(width: 36, height: 4)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)

                        HStack {
                            Text("Aktivitas \(active.institution)")
                                .font(FraxFont.bold(16))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .lineLimit(1)
                            Spacer()
                            Button {
                                editingAccount = active
                            } label: {
                                Text("Edit kartu")
                                    .font(FraxFont.medium(12.5))
                                    .foregroundStyle(FraxTheme.goldDeep)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)

                        // 4 Crisp Circular Quick Actions (Exact Video 1 00:03: Catat · Transfer · Rutin · Analitik!)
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
                                Text("Transaksi \(active.institution) akan muncul otomatis di sini.")
                                    .font(FraxFont.regular(12.5))
                                    .foregroundStyle(FraxTheme.inkSecondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 28)
                            .padding(.horizontal, 24)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(Array(cardTxs.prefix(10).enumerated()), id: \.element.id) { idx, tx in
                                    Button {
                                        selectedTx = tx
                                    } label: {
                                        cardTxRow(tx)
                                    }
                                    .buttonStyle(.plain)

                                    if idx < min(10, cardTxs.count) - 1 {
                                        Divider().background(FraxTheme.hairline).padding(.leading, 68)
                                    }
                                }
                            }
                            .padding(.horizontal, 6)
                        }
                    }
                    .padding(.bottom, 118)
                    .frame(maxWidth: .infinity, minHeight: 340, alignment: .top)
                    .background(
                        Color.white
                            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous))
                    )
                }
            }
        }
    }

    private func subTabPill(_ title: String, idx: Int) -> some View {
        let active = subTab == idx
        return Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.snappy(duration: 0.22)) { subTab = idx }
        } label: {
            Text(title)
                .font(active ? FraxFont.semiBold(12) : FraxFont.medium(12))
                .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.66))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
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
                .background(FraxTheme.canvas, in: Circle())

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
                .font(FraxFont.bold(13.5))
                .monospacedDigit()
                .foregroundStyle(isIncome ? FraxTheme.emerald : FraxTheme.inkPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    // MARK: - Sub-Tabs 1 & 2 (Kartu Kredit & Kategori)
    private var secondarySubTabsView: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    FraxGlassSegmentedControl(items: ["Dompet", "Kartu Kredit", "Kategori"], selectedIndex: $subTab)
                        .padding(.horizontal, 18)
                        .padding(.top, 10)

                    if subTab == 1 {
                        kartuKreditContent
                    } else {
                        kategoriContent
                    }
                }
                .padding(.bottom, 120)
            }
        }
    }

    private var kartuKreditContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Kartu Kredit")
                    .font(FraxFont.bold(24))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                FraxGlassCircleButton(icon: "plus", size: 38, isAccent: true, accessibilityLabelText: "Tambah Kartu Kredit") {
                    showAddCreditCard = true
                }
            }
            .padding(.horizontal, 18)

            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Terpakai").font(FraxFont.medium(13)).foregroundStyle(FraxTheme.darkInkSecondary)
                    Text(formatIDR(store.totalCreditUsed, masked: store.hideBalances))
                        .font(FraxFont.bold(28)).monospacedDigit().foregroundStyle(FraxTheme.darkInkPrimary)
                }
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Tersedia").font(FraxFont.medium(12)).foregroundStyle(FraxTheme.darkInkSecondary)
                        Text(formatCompactIDR(max(0, store.totalCreditLimit - store.totalCreditUsed), masked: store.hideBalances))
                            .font(FraxFont.bold(16)).monospacedDigit().foregroundStyle(FraxTheme.emeraldBright)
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
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(card.bankLabel).font(FraxFont.semiBold(11)).tracking(1.0).foregroundStyle(.white.opacity(0.75))
                            Text(card.cardTitle).font(FraxFont.bold(18)).foregroundStyle(.white)
                        }
                        Spacer()
                        EMVGoldChipView()
                    }
                    Text("••••  ••••  ••••  \(card.last4)")
                        .font(FraxFont.semiBold(15)).monospacedDigit().tracking(1.2).foregroundStyle(.white.opacity(0.90))
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.22))
                            Capsule().fill(FraxTheme.goldLight).frame(width: max(10, geo.size.width * ratio))
                        }
                    }
                    .frame(height: 5)
                    HStack {
                        Text("Jatuh tempo \(card.dueInDays) hari lagi").font(FraxFont.medium(11)).foregroundStyle(.white.opacity(0.85))
                        Spacer()
                        if card.usedAmount > 0 {
                            Button {
                                payAmountText = formatLiveRupiahInput(String(Int(card.usedAmount)))
                                payingCreditCard = card
                            } label: {
                                Text("Bayar")
                                    .font(FraxFont.bold(12))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(.horizontal, 14).padding(.vertical, 6)
                                    .background(FraxTheme.goldLight, in: Capsule())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                    }
                }
                .padding(18)
                .background { FraxCardArtworkView(assetId: card.assetName) }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(.horizontal, 18)
            }
        }
    }

    private var kategoriContent: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Kategori").font(FraxFont.bold(24)).foregroundStyle(FraxTheme.inkPrimary)
                Spacer()
                FraxGlassCircleButton(icon: "plus", size: 38, isAccent: true, accessibilityLabelText: "Tambah Kategori") { showAddCategory = true }
            }
            .padding(.horizontal, 18)

            VStack(spacing: 0) {
                ForEach(Array(store.categories.enumerated()), id: \.element.id) { idx, cat in
                    HStack(spacing: 14) {
                        Image(systemName: cat.sfSymbol)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(cat.kind == .income ? FraxTheme.emerald : FraxTheme.goldDeep)
                            .frame(width: 38, height: 38)
                            .background(FraxTheme.surfaceElevated, in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(cat.name).font(FraxFont.semiBold(14.5)).foregroundStyle(FraxTheme.inkPrimary)
                            Text(cat.kind == .income ? "Pemasukan" : "Pengeluaran").font(FraxFont.regular(12)).foregroundStyle(FraxTheme.inkSecondary)
                        }
                        Spacer()
                        Menu {
                            Button("Hapus Kategori", role: .destructive) { store.deleteCategory(id: cat.id) }
                        } label: {
                            Image(systemName: "ellipsis").foregroundStyle(FraxTheme.inkSecondary).frame(width: 36, height: 36)
                        }
                    }
                    .padding(.horizontal, 16).padding(.vertical, 11)
                    if idx < store.categories.count - 1 { Divider().background(FraxTheme.hairline).padding(.leading, 68) }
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
