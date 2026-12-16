import SwiftUI

/// Frax v10.0 Creative Editorial Welcome & Auth Showcase (60% Pearl / 30% Obsidian / 20% 24K Gold):
/// - Leads with an INTERACTIVE 3D Physical Thick Bank Card Showcase users can drag/tilt/swipe — NOT a boring form!
/// - Zero AI slop: Swiss private-banking editorial typography, 3 interactive value stories,
///   floating 30% Obsidian Command Dock, and sleek slide-up Liquid Glass Auth Form Sheet!
struct AuthView: View {
    @EnvironmentObject var store: FraxStore

    @State private var activeStory: Int = 0
    @State private var cardIndex: Int = 0
    @State private var isShowcaseFlipped: Bool = false
    @State private var stageMounted: Bool = false
    @State private var showAuthSheet: Bool = false
    @State private var authSheetRegister: Bool = true
    @State private var showGuideSheet: Bool = false

    private struct WelcomeCardData {
        let shortPill: String
        let institution: String
        let label: String
        let last4: String
        let type: AccountType
        let balance: Double
        let assetName: String
        let badge: String
        let startHex: String
        let endHex: String
    }

    private let showcaseCards: [WelcomeCardData] = [
        WelcomeCardData(shortPill: "Mandiri", institution: "Mandiri Livin' Gold", label: "Tabungan Utama", last4: "9012", type: .bank, balance: 18_500_000, assetName: "card_mandiri_gold", badge: "VISA", startHex: "003D79", endHex: "FFB81C"),
        WelcomeCardData(shortPill: "BCA", institution: "BCA Prioritas", label: "Private Vault", last4: "4821", type: .bank, balance: 34_200_000, assetName: "card_bca_prioritas", badge: "VISA", startHex: "0C0E14", endHex: "C9A24D"),
        WelcomeCardData(shortPill: "Bank NTT", institution: "Bank NTT", label: "Tabungan Flobamora", last4: "7734", type: .bank, balance: 7_840_000, assetName: "card_bank_ntt", badge: "GPN", startHex: "00264D", endHex: "FFD100"),
        WelcomeCardData(shortPill: "ShopeePay", institution: "Shopee Pay", label: "Dompet Harian", last4: "3319", type: .ewallet, balance: 2_450_000, assetName: "card_shopeepay", badge: "QRIS", startHex: "EE4D2D", endHex: "FF7337")
    ]

    private func previewAccount(for card: WelcomeCardData) -> WalletAccount {
        WalletAccount(
            id: UUID(),
            name: card.label,
            institution: card.institution,
            type: card.type,
            finish: .brand,
            last4: card.last4,
            balance: card.balance,
            startHex: card.startHex,
            endHex: card.endHex,
            assetName: card.assetName,
            networkBadge: card.badge,
            hasEmvChip: true,
            customImageData: nil,
            isConnected: true,
            lastSyncedAt: Date()
        )
    }

    private var previewMetrics: AccountCardMetrics {
        AccountCardMetrics(
            totalIncome: 14_850_000,
            totalExpense: 4_320_000,
            netFlow: 10_530_000,
            dailyBuckets: [
                CashflowBucket(id: "d1", label: "Sen", income: 4_200_000, expense: 480_000),
                CashflowBucket(id: "d2", label: "Sel", income: 0, expense: 620_000),
                CashflowBucket(id: "d3", label: "Rab", income: 2_500_000, expense: 910_000),
                CashflowBucket(id: "d4", label: "Kam", income: 0, expense: 540_000),
                CashflowBucket(id: "d5", label: "Jum", income: 5_400_000, expense: 820_000),
                CashflowBucket(id: "d6", label: "Sab", income: 1_250_000, expense: 610_000),
                CashflowBucket(id: "d7", label: "Min", income: 1_500_000, expense: 340_000)
            ],
            recentTransactions: []
        )
    }

    private let stories: [(headline: String, subtitle: String, pill: String)] = [
        ("Semua Kartumu.\nSatu Brankas Hidup.", "Kartu 3D berketebalan nyata dari 59+ bank resmi — balik 180° untuk lihat grafik arus kas terukir.", "Kartu 3D & Grafik ATM"),
        ("Notif & Email Masuk.\nTercatat Akurat 99,9%.", "Bedakan otomatis pemasukan vs pengeluaran dari notifikasi & email akun tanpa duplikasi.", "Auto-Detect Real-Time"),
        ("PIN, Face ID & Cloud.\nLogout Tanpa Cemas.", "Data diarsipkan terenkripsi AES-256 3-lapis. Pindah HP cukup login dengan akunmu.", "Keamanan Private Vault")
    ]

    private var savedSummary: SavedAccountSummary? {
        AuthSyncService.shared.lastAccountSummary
    }

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            // Subtle architectural top-right champagne ambient halo on Pearl
            Circle()
                .fill(RadialGradient(colors: [FraxTheme.goldLight.opacity(0.24), Color.clear], center: .center, startRadius: 10, endRadius: 200))
                .frame(width: 380, height: 380)
                .offset(x: 110, y: -260)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // 1. Minimal Editorial Top Bar
                HStack {
                    HStack(spacing: 9) {
                        Image("frax_brand_icon")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 36, height: 36)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(FraxTheme.gold.opacity(0.4), lineWidth: 0.85))
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Frax")
                                .font(FraxFont.extraBold(20))
                                .foregroundStyle(FraxTheme.inkPrimary)
                            Text("PRIVATE WEALTH")
                                .font(FraxFont.bold(8.5))
                                .tracking(1.6)
                                .foregroundStyle(FraxTheme.goldDeep)
                        }
                    }

                    Spacer()

                    Button {
                        showGuideSheet = true
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "book.pages.fill").font(.system(size: 11, weight: .bold))
                            Text("Panduan").font(FraxFont.bold(12))
                        }
                        .foregroundStyle(FraxTheme.goldDeep)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(FraxTheme.surface, in: Capsule())
                        .overlay(Capsule().stroke(FraxTheme.hairlineStrong, lineWidth: 0.85))
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
                .padding(.horizontal, 22)
                .padding(.top, 10)

                Spacer(minLength: 8)

                // 2. TRUE HARDWARE-ACCELERATED SCENEKIT PBR 3D PHYSICAL CARD STAGE!
                // Real solid CNC-milled 24K gold edges + CoreMotion gyro + interactive 3D finger orbit + 180° flip + instant bank switcher!
                let front = showcaseCards[cardIndex % showcaseCards.count]
                VStack(spacing: 10) {
                    ZStack {
                        // Subtle watchmaker concentric arc backdrop
                        Circle()
                            .stroke(FraxTheme.gold.opacity(0.20), lineWidth: 1)
                            .frame(width: 248, height: 248)
                        Circle()
                            .stroke(FraxTheme.hairline, style: StrokeStyle(lineWidth: 0.8, dash: [4, 6]))
                            .frame(width: 298, height: 298)

                        // Soft grounded 3D contact shadow beneath levitating solid card
                        Ellipse()
                            .fill(FraxTheme.obsidian.opacity(0.22))
                            .frame(width: 240, height: 18)
                            .blur(radius: 11)
                            .offset(y: 108)

                        if stageMounted {
                            FraxReal3DCardView(
                                frontView: CardTemplateView(
                                    institution: front.institution,
                                    label: front.label,
                                    last4: front.last4,
                                    type: front.type,
                                    finish: .brand,
                                    balance: front.balance,
                                    assetName: front.assetName,
                                    networkBadge: front.badge,
                                    hasEmvChip: true,
                                    customImageData: nil,
                                    masked: false,
                                    showFlipCue: true,
                                    cardHeight: 216,
                                    includeThickness: false
                                ),
                                backView: CardBackAnalyticsView(
                                    account: previewAccount(for: front),
                                    metrics: previewMetrics,
                                    masked: false,
                                    cardHeight: 216,
                                    includeThickness: false
                                ),
                                renderKey: "welcome_\(front.assetName)_\(cardIndex)",
                                isFlipped: $isShowcaseFlipped,
                                initialPitch: -0.15,
                                initialYaw: 0.30,
                                edgeColorHex: "E6C674",
                                enableGyro: true,
                                onTapCard: {
                                    isShowcaseFlipped.toggle()
                                },
                                onSwipeSwitch: { delta in
                                    withAnimation(.spring(response: 0.36, dampingFraction: 0.82)) {
                                        cardIndex = (cardIndex + delta + showcaseCards.count) % showcaseCards.count
                                        activeStory = cardIndex % stories.count
                                        isShowcaseFlipped = false
                                    }
                                }
                            )
                            .frame(maxWidth: .infinity)
                            .frame(height: 246)
                            .transition(.opacity)
                        } else {
                            Color.clear.frame(height: 246)
                        }
                    }

                    // 4 Tactile Clickable Official Bank Switcher Pills + Instant 180° Flip Toggle!
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 7) {
                            ForEach(Array(showcaseCards.enumerated()), id: \.offset) { idx, card in
                                let active = idx == (cardIndex % showcaseCards.count)
                                Button {
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                                        cardIndex = idx
                                        activeStory = idx % stories.count
                                        isShowcaseFlipped = false
                                    }
                                } label: {
                                    Text(card.shortPill)
                                        .font(active ? FraxFont.bold(11.5) : FraxFont.medium(11.5))
                                        .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6.5)
                                        .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: Capsule())
                                        .overlay(Capsule().stroke(active ? FraxTheme.goldLight.opacity(0.55) : FraxTheme.hairline, lineWidth: 0.85))
                                }
                                .buttonStyle(FraxTactileButtonStyle())
                            }

                            Button {
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                                isShowcaseFlipped.toggle()
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.system(size: 10, weight: .bold))
                                    Text(isShowcaseFlipped ? "Depan" : "180°")
                                        .font(FraxFont.bold(11.5))
                                }
                                .foregroundStyle(FraxTheme.obsidian)
                                .padding(.horizontal, 11)
                                .padding(.vertical, 6.5)
                                .background(FraxTheme.goldLight, in: Capsule())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 20)
                    }
                }

                Spacer(minLength: 10)

                // 3. Editorial Feature Story Copy + Animated Pagination Dots
                let story = stories[activeStory]
                VStack(spacing: 8) {
                    Text(story.pill.uppercased())
                        .font(FraxFont.extraBold(10))
                        .tracking(1.6)
                        .foregroundStyle(FraxTheme.goldDeep)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 4)
                        .background(FraxTheme.goldLight.opacity(0.24), in: Capsule())

                    Text(story.headline)
                        .font(FraxFont.extraBold(28))
                        .foregroundStyle(FraxTheme.inkPrimary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(1)
                        .id("hl_\(activeStory)")
                        .transition(.opacity.combined(with: .offset(y: 6)))

                    Text(story.subtitle)
                        .font(FraxFont.regular(13))
                        .foregroundStyle(FraxTheme.inkSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 28)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 6) {
                        ForEach(0..<stories.count, id: \.self) { idx in
                            Capsule()
                                .fill(activeStory == idx ? FraxTheme.darkCard : FraxTheme.hairlineStrong)
                                .frame(width: activeStory == idx ? 22 : 6, height: 6)
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
                                        activeStory = idx
                                        cardIndex = idx
                                    }
                                }
                        }
                    }
                    .padding(.top, 4)
                }
                .animation(.spring(response: 0.36, dampingFraction: 0.84), value: activeStory)

                Spacer(minLength: 14)

                // 4. 30% Deep Obsidian Floating Command Dock (Zero Cluttered Form on First Impression!)
                VStack(spacing: 12) {
                    if let saved = savedSummary {
                        Button {
                            authSheetRegister = false
                            showAuthSheet = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(FraxTheme.emeraldBright)
                                Text("Akun tersimpan: \(saved.email) (\(saved.accountCount) Kartu)")
                                    .font(FraxFont.semiBold(11.5))
                                    .foregroundStyle(FraxTheme.darkInkPrimary)
                                    .lineLimit(1)
                                Spacer()
                                Text("Lanjut ›")
                                    .font(FraxFont.bold(11.5))
                                    .foregroundStyle(FraxTheme.goldLight)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.emeraldBright.opacity(0.32), lineWidth: 0.8))
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }

                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        authSheetRegister = true
                        showAuthSheet = true
                    } label: {
                        HStack(spacing: 8) {
                            Text("Buat Brankas Frax")
                                .font(FraxFont.bold(16))
                            Image(systemName: "arrow.right")
                                .font(.system(size: 14, weight: .bold))
                        }
                        .foregroundStyle(FraxTheme.obsidian)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(FraxTheme.goldLight, in: Capsule())
                    }
                    .buttonStyle(FraxTactileButtonStyle())

                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        authSheetRegister = false
                        showAuthSheet = true
                    } label: {
                        Text("Sudah Punya Akun? Masuk & Pulihkan Cloud")
                            .font(FraxFont.semiBold(13.5))
                            .foregroundStyle(FraxTheme.darkInkPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.white.opacity(0.08), in: Capsule())
                            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 0.8))
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
                .padding(18)
                .fraxDarkCard(cornerRadius: 28)
                .padding(.horizontal, 18)
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            DispatchQueue.main.async {
                stageMounted = true
            }
        }
        .sheet(isPresented: $showAuthSheet) {
            FraxAuthFormSheet(initialIsRegister: authSheetRegister)
        }
        .sheet(isPresented: $showGuideSheet) {
            FraxGuideSheet()
        }
    }
}

/// Sleek Obsidian Slide-Up Auth Sheet (Clean Email/Password + Eye Toggle + Offline FRAX1 Restore)
struct FraxAuthFormSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    let initialIsRegister: Bool

    @State private var isRegister: Bool = true
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showPassword: Bool = false
    @State private var showRestoreSheet: Bool = false
    @State private var restoreToken: String = ""
    @State private var restorePassphrase: String = ""
    @State private var errorMsg: String?

    var body: some View {
        NavigationStack {
            ZStack {
                FraxTheme.darkCard.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        Image("frax_brand_icon")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 60, height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.goldLight.opacity(0.35), lineWidth: 0.9))
                            .padding(.top, 8)

                        VStack(spacing: 4) {
                            Text(isRegister ? "Buat Akun Brankas" : "Masuk ke Brankas")
                                .font(FraxFont.extraBold(22))
                                .foregroundStyle(FraxTheme.darkInkPrimary)
                            Text("Data kartu, saldo & riwayatmu dienkripsi AES-256 dan aman saat logout atau pindah HP.")
                                .font(FraxFont.regular(12.5))
                                .foregroundStyle(FraxTheme.darkInkSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 18)
                        }

                        HStack(spacing: 4) {
                            modePill("Masuk", active: !isRegister) { isRegister = false; errorMsg = nil }
                            modePill("Daftar Baru", active: isRegister) { isRegister = true; errorMsg = nil }
                        }
                        .padding(4)
                        .background(Color.white.opacity(0.08), in: Capsule())

                        VStack(spacing: 12) {
                            if isRegister {
                                fieldRow(icon: "person.fill", prompt: "Nama Panggilan / Lengkap", text: $name)
                            }
                            fieldRow(icon: "envelope.fill", prompt: "Email Akun", text: $email, isEmail: true)

                            HStack(spacing: 10) {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(FraxTheme.goldLight)
                                    .frame(width: 20)
                                if showPassword {
                                    TextField("", text: $password, prompt: Text("Kata Sandi Brankas (min. 4)").foregroundStyle(Color.white.opacity(0.45)))
                                        .font(FraxFont.medium(14.5))
                                        .foregroundStyle(.white)
                                        .tint(FraxTheme.goldLight)
                                        .autocorrectionDisabled()
                                        .textInputAutocapitalization(.never)
                                } else {
                                    SecureField("", text: $password, prompt: Text("Kata Sandi Brankas (min. 4)").foregroundStyle(Color.white.opacity(0.45)))
                                        .font(FraxFont.medium(14.5))
                                        .foregroundStyle(.white)
                                        .tint(FraxTheme.goldLight)
                                }
                                Button { showPassword.toggle() } label: {
                                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                        .foregroundStyle(Color.white.opacity(0.55))
                                }
                            }
                            .padding(14)
                            .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.darkHairlineStrong, lineWidth: 0.8))
                        }

                        if let errorMsg {
                            Text(errorMsg)
                                .font(FraxFont.medium(12))
                                .foregroundStyle(FraxTheme.coralBright)
                                .multilineTextAlignment(.center)
                        }

                        Button {
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            submit()
                        } label: {
                            Text(isRegister ? "Daftar & Lanjut ke Panduan →" : "Masuk & Muat Semua Data")
                                .font(FraxFont.bold(15.5))
                                .foregroundStyle(FraxTheme.obsidian)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(FraxTheme.goldLight, in: Capsule())
                        }
                        .buttonStyle(FraxTactileButtonStyle())

                        Button {
                            showRestoreSheet = true
                        } label: {
                            Label("Pulihkan Offline Backup (Token FRAX1)", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                                .font(FraxFont.semiBold(12.5))
                                .foregroundStyle(FraxTheme.goldLight)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 30)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Tutup") { dismiss() }
                        .foregroundStyle(FraxTheme.goldLight)
                }
            }
            .onAppear {
                isRegister = initialIsRegister
                if !isRegister, let saved = AuthSyncService.shared.lastAccountSummary {
                    email = saved.email
                }
            }
            .sheet(isPresented: $showRestoreSheet) {
                NavigationStack {
                    Form {
                        Section("Token Vault (FRAX1:...)") { TextEditor(text: $restoreToken).frame(minHeight: 110) }
                        Section("Passphrase Enkripsi") { SecureField("Passphrase", text: $restorePassphrase) }
                    }
                    .navigationTitle("Pulihkan Data HP Lain")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("Batal") { showRestoreSheet = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Pulihkan") {
                                if store.restoreVaultToken(restoreToken, passphrase: restorePassphrase) {
                                    store.register(email: email.isEmpty ? "restored@frax.app" : email, name: "Frax Member", password: password.isEmpty ? restorePassphrase : password)
                                    showRestoreSheet = false
                                    dismiss()
                                } else {
                                    errorMsg = "Token atau passphrase tidak cocok."
                                }
                            }
                            .foregroundStyle(FraxTheme.goldDeep)
                        }
                    }
                }
                .preferredColorScheme(.light)
            }
        }
        .preferredColorScheme(.dark)
        .presentationDetents([.medium, .large])
    }

    private func modePill(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            UISelectionFeedbackGenerator().selectionChanged()
            withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) { action() }
        } label: {
            Text(title)
                .font(FraxFont.bold(13.5))
                .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.68))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(active ? FraxTheme.goldLight : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func fieldRow(icon: String, prompt: String, text: Binding<String>, isEmail: Bool = false) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(FraxTheme.goldLight)
                .frame(width: 20)
            TextField("", text: text, prompt: Text(prompt).foregroundStyle(Color.white.opacity(0.45)))
                .font(FraxFont.medium(14.5))
                .keyboardType(isEmail ? .emailAddress : .default)
                .textInputAutocapitalization(isEmail ? .never : .words)
                .autocorrectionDisabled(isEmail)
                .foregroundStyle(.white)
                .tint(FraxTheme.goldLight)
        }
        .padding(14)
        .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(FraxTheme.darkHairlineStrong, lineWidth: 0.8))
    }

    private func submit() {
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanEmail.contains("@"), password.count >= 4 else {
            errorMsg = "Masukkan email valid & sandi minimal 4 karakter."
            return
        }
        if isRegister {
            store.register(email: cleanEmail, name: name, password: password)
            dismiss()
        } else {
            if store.login(email: cleanEmail, password: password) {
                dismiss()
            } else {
                errorMsg = "Email atau sandi tidak cocok. Pastikan sandi benar, atau pilih Daftar Baru."
            }
        }
    }
}
