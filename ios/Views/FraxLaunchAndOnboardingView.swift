import Pow
import SwiftUI

// MARK: - 1. Iconic Gliding Lying-Down Card Wall Launch Splash (Top-to-Mid Moving Cards + Pure Icon & "Frax" Slightly Below Center!)
struct FraxLyingCardWallView: View {
    var width: CGFloat
    var height: CGFloat = 380
    @State private var drift: Bool = false

    private let row1: [(String, String, String)] = [
        ("card_bca_prioritas", "BCA Prioritas", "VISA"),
        ("card_mandiri_gold", "Mandiri Gold", "VISA"),
        ("card_bri_britama", "BRI BritAma", "GPN"),
        ("card_bank_ntt", "Bank NTT", "GPN"),
        ("card_bni_taplus", "BNI Taplus", "MC"),
        ("card_bsi_hasanah", "BSI Hasanah", "GPN")
    ]

    private let row2: [(String, String, String)] = [
        ("card_shopeepay", "ShopeePay", "QRIS"),
        ("card_bank_jago", "Bank Jago", "VISA"),
        ("card_gopay_plus", "GoPay", "QRIS"),
        ("card_seabank", "SeaBank", "QRIS"),
        ("card_ovo_premier", "OVO", "QRIS"),
        ("card_dana_premium", "DANA", "QRIS")
    ]

    private let row3: [(String, String, String)] = [
        ("card_bca_tahapan", "BCA Tahapan", "GPN"),
        ("card_blu_bca", "blu BCA", "MC"),
        ("card_frax_bullion", "Frax Vault", "24K"),
        ("card_cimb_octo", "CIMB Niaga", "MC"),
        ("card_jenius_mcard", "Jenius", "VISA"),
        ("card_permatame", "Permata", "VISA")
    ]

    private let row4: [(String, String, String)] = [
        ("card_ocbc_nyala", "OCBC Nyala", "VISA"),
        ("card_mandiri_platinum", "Mandiri Plat", "VISA"),
        ("card_bni_emerald", "BNI Emerald", "MC"),
        ("card_jago_syariah", "Jago Syariah", "VISA"),
        ("card_linkaja", "LinkAja", "QRIS"),
        ("card_astrapay", "AstraPay", "QRIS")
    ]

    var body: some View {
        // Color.clear anchors exact screen width so the wide drifting card lanes NEVER expand the parent VStack!
        Color.clear
            .frame(width: width, height: height)
            .overlay(alignment: .center) {
                VStack(spacing: 10) {
                    cardLane(cards: row1, baseOffset: -30, shift: drift ? 46 : -26)
                    cardLane(cards: row2, baseOffset: 10, shift: drift ? -50 : 24)
                    cardLane(cards: row3, baseOffset: -20, shift: drift ? 42 : -30)
                    cardLane(cards: row4, baseOffset: 16, shift: drift ? -44 : 26)
                }
                .fixedSize()
                // Lying-down perspective tilt (subtle architectural tabletop angle, clean & lightweight!)
                .rotation3DEffect(.degrees(26), axis: (x: 1, y: 0, z: 0), perspective: 0.45)
                .rotationEffect(.degrees(-4.0))
                .scaleEffect(1.04)
            }
            .clipped()
            // Silky feather mask melting smoothly into Warm Pearl canvas at top & bottom edges
            .mask(
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.0),
                        .init(color: .black, location: 0.14),
                        .init(color: .black, location: 0.74),
                        .init(color: .clear, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .onAppear {
                withAnimation(.easeInOut(duration: 11.0).repeatForever(autoreverses: true)) {
                    drift = true
                }
            }
    }

    private func cardLane(cards: [(String, String, String)], baseOffset: CGFloat, shift: CGFloat) -> some View {
        HStack(spacing: 11) {
            ForEach(Array(cards.enumerated()), id: \.offset) { _, card in
                lyingMiniCard(assetId: card.0, title: card.1, badge: card.2)
            }
        }
        .drawingGroup(opaque: false)
        .offset(x: baseOffset + shift)
    }

    private func lyingMiniCard(assetId: String, title: String, badge: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(FraxFont.semiBold(9.5))
                    .foregroundStyle(.white.opacity(0.95))
                    .lineLimit(1)
                Spacer(minLength: 4)
                Text(badge)
                    .font(FraxFont.bold(7))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.horizontal, 4.5)
                    .padding(.vertical, 1.5)
                    .background(.black.opacity(0.32), in: RoundedRectangle(cornerRadius: 3.5, style: .continuous))
            }
            Spacer()
            HStack {
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(LinearGradient(colors: [Color(hex: "FBF0B2"), Color(hex: "B88B2E")], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 18, height: 13)
                Spacer()
                Text("••••")
                    .font(FraxFont.medium(8))
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .padding(9)
        .frame(width: 134, height: 84)
        .background {
            ZStack {
                FraxCardArtworkView(assetId: assetId)
                LinearGradient(colors: [Color.black.opacity(0.20), Color.clear, Color.black.opacity(0.32)], startPoint: .top, endPoint: .bottom)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(Color.white.opacity(0.36), lineWidth: 0.65))
    }
}

/// SAVVR-Inspired Minimalist Frax Loading Screen (60% Pearl / 30% Obsidian / 20% 24K Gold, Zero Lag 120Hz!)
/// - Clean centered breathing Savvr-inspired geometric arrow-F emblem + iconic "frax." wordmark + sleek gold shimmer progress bar!
struct FraxLaunchSplashView: View {
    var onFinished: () -> Void

    @State private var logoRevealed = false
    @State private var barProgress: CGFloat = 0.0
    @State private var breathe = false
    @State private var dismissOpacity: Double = 1.0

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 18) {
                    Image("frax_brand_icon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 82, height: 82)
                        .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                        .shadow(color: FraxTheme.obsidian.opacity(0.16), radius: 18, x: 0, y: 8)
                        .scaleEffect(logoRevealed ? (breathe ? 1.03 : 0.99) : 0.84)

                    HStack(spacing: 0) {
                        Text("frax")
                            .font(FraxFont.displayHeavy(34))
                            .tracking(-1.3)
                            .foregroundStyle(FraxTheme.inkPrimary)
                        Text(".")
                            .font(FraxFont.displayHeavy(34))
                            .foregroundStyle(FraxTheme.gold)
                    }

                    // Sleek Savvr-inspired ultra-thin animated loading progress bar
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(FraxTheme.hairlineStrong)
                            .frame(width: 88, height: 3.5)
                        Capsule()
                            .fill(FraxTheme.darkCard)
                            .frame(width: max(18, 88 * barProgress), height: 3.5)
                    }
                    .padding(.top, 4)
                }
                .opacity(logoRevealed ? 1.0 : 0)

                Spacer()
            }
        }
        .opacity(dismissOpacity)
        .onAppear {
            let isCISplash = ProcessInfo.processInfo.arguments.contains("-UITestSplash")
            if isCISplash {
                logoRevealed = true
                barProgress = 0.68
            } else {
                withAnimation(.spring(response: 0.48, dampingFraction: 0.82)) {
                    logoRevealed = true
                }
                withAnimation(.easeInOut(duration: 1.05)) {
                    barProgress = 1.0
                }
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                    breathe = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.15) {
                    withAnimation(.easeOut(duration: 0.24)) {
                        dismissOpacity = 0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) {
                        onFinished()
                    }
                }
            }
        }
    }
}

/// Reusable Sculpted 3D Mini Luxury Bank Card for Animated Launch Splash & Fintech Login Hero!
struct FraxMiniFloatingCardView: View {
    let assetId: String
    let bankName: String
    let badge: String
    let digits: String
    let balance: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(bankName)
                    .font(FraxFont.bold(10.5))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Spacer()
                Text(badge)
                    .font(FraxFont.extraBold(7.5))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(.black.opacity(0.4), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            }
            Spacer()
            // Mini Metallic EMV Gold Chip
            RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "FBF0B2"), Color(hex: "B88B2E")], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 24, height: 17)
                .overlay(RoundedRectangle(cornerRadius: 3.5, style: .continuous).stroke(.white.opacity(0.6), lineWidth: 0.5))
            Spacer()
            HStack {
                Text(digits)
                    .font(FraxFont.medium(8.5))
                    .monospacedDigit()
                    .foregroundStyle(.white.opacity(0.82))
                Spacer()
                Text(balance)
                    .font(FraxFont.bold(10.5))
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
        }
        .padding(11)
        .frame(width: 172, height: 108)
        .background {
            FraxCardArtworkView(assetId: assetId)
        }
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(
                    LinearGradient(colors: [Color.white.opacity(0.75), FraxTheme.goldLight.opacity(0.55), Color.white.opacity(0.16)], startPoint: .top, endPoint: .bottom),
                    lineWidth: 1.05
                )
        )
        .background(
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "1B1E26"), FraxTheme.goldLight.opacity(0.75), Color(hex: "101218")], startPoint: .leading, endPoint: .trailing))
                .offset(y: 3.0)
        )
        .shadow(color: Color.black.opacity(0.48), radius: 14, x: 0, y: 8)
    }
}

// MARK: - 2. Luxury 60/30/20 Shimmer Skeleton Loading Wireframe (ZERO Empty Blank Screens!)
struct FraxShimmerModifier: ViewModifier {
    var onDark: Bool = false
    @State private var phase: CGFloat = -1.2

    func body(content: Content) -> some View {
        content
            .overlay {
                GeometryReader { geo in
                    let w = geo.size.width
                    LinearGradient(
                        colors: [
                            Color.clear,
                            (onDark ? FraxTheme.goldLight : Color.white).opacity(onDark ? 0.16 : 0.65),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .frame(width: w * 0.85)
                    .offset(x: phase * w * 1.4)
                }
                .clipped()
            }
            .onAppear {
                withAnimation(.linear(duration: 1.25).repeatForever(autoreverses: false)) {
                    phase = 1.4
                }
            }
    }
}

struct FraxDashboardSkeletonView: View {
    var statusText: String = "Menyinkronkan Brankas Akun..."

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 18) {
                // Header Skeleton
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        skeletonBlock(width: 96, height: 12, radius: 6)
                        skeletonBlock(width: 152, height: 22, radius: 8)
                    }
                    Spacer()
                    HStack(spacing: 8) {
                        ForEach(0..<4, id: \.self) { _ in
                            Circle()
                                .fill(FraxTheme.surface)
                                .frame(width: 38, height: 38)
                                .overlay(Circle().stroke(FraxTheme.hairline, lineWidth: 0.75))
                                .modifier(FraxShimmerModifier())
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)

                // 30% Dark Obsidian Hero Net Worth Skeleton
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        skeletonBlock(width: 130, height: 13, radius: 6, onDark: true)
                        Spacer()
                        skeletonBlock(width: 84, height: 22, radius: 11, onDark: true)
                    }
                    skeletonBlock(width: 220, height: 36, radius: 10, onDark: true)
                    skeletonBlock(width: .infinity, height: 7, radius: 4, onDark: true)
                    HStack {
                        skeletonBlock(width: 115, height: 12, radius: 6, onDark: true)
                        Spacer()
                        skeletonBlock(width: 72, height: 12, radius: 6, onDark: true)
                    }
                }
                .padding(20)
                .fraxDarkCard(cornerRadius: 22)
                .padding(.horizontal, 18)

                // Status indicator badge
                HStack(spacing: 8) {
                    ProgressView().tint(FraxTheme.goldDeep).scaleEffect(0.82)
                    Text(statusText)
                        .font(FraxFont.medium(12))
                        .foregroundStyle(FraxTheme.inkSecondary)
                }
                .frame(maxWidth: .infinity)

                // Forecasting White Card Skeleton
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        skeletonBlock(width: 148, height: 15, radius: 6)
                        Spacer()
                        skeletonBlock(width: 64, height: 22, radius: 11)
                    }
                    HStack {
                        skeletonBlock(width: 120, height: 26, radius: 8)
                        Spacer()
                        skeletonBlock(width: 84, height: 20, radius: 8)
                    }
                    skeletonBlock(width: .infinity, height: 7, radius: 4)
                }
                .padding(18)
                .fraxGlassCard(cornerRadius: 20)
                .padding(.horizontal, 18)

                // Unified 3-Col Cashflow Skeleton
                HStack(spacing: 12) {
                    ForEach(0..<3, id: \.self) { _ in
                        VStack(alignment: .leading, spacing: 8) {
                            skeletonBlock(width: 68, height: 11, radius: 5)
                            skeletonBlock(width: 82, height: 18, radius: 6)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(18)
                .fraxGlassCard(cornerRadius: 20)
                .padding(.horizontal, 18)

                // Chart Skeleton
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        skeletonBlock(width: 90, height: 16, radius: 6)
                        Spacer()
                        skeletonBlock(width: 110, height: 24, radius: 12)
                    }
                    HStack(alignment: .bottom, spacing: 14) {
                        ForEach([36.0, 58.0, 28.0, 72.0, 48.0, 62.0, 44.0], id: \.self) { h in
                            RoundedRectangle(cornerRadius: 6, style: .continuous)
                                .fill(FraxTheme.surfaceElevated)
                                .frame(maxWidth: .infinity)
                                .frame(height: h)
                                .modifier(FraxShimmerModifier())
                        }
                    }
                    .frame(height: 82)
                }
                .padding(18)
                .fraxGlassCard(cornerRadius: 20)
                .padding(.horizontal, 18)

                Spacer()
            }
        }
    }

    @ViewBuilder
    private func skeletonBlock(width: CGFloat, height: CGFloat, radius: CGFloat, onDark: Bool = false) -> some View {
        let base = RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(onDark ? FraxTheme.darkCardElevated : FraxTheme.surfaceElevated)
            .frame(height: height)
            .modifier(FraxShimmerModifier(onDark: onDark))

        if width.isInfinite {
            base.frame(maxWidth: .infinity)
        } else {
            base.frame(width: width)
        }
    }
}

// MARK: - 3. Post-Registration 5-Step Welcome Q&A, Security Setup (PIN/Face ID) & Mini-Guide Tour!
struct FraxOnboardingQuizView: View {
    @EnvironmentObject var store: FraxStore
    var onComplete: () -> Void

    @State private var step: Int = 0 // 0=Discovery Q&A, 1=Goal, 2=Banks, 3=Savings & PIN/FaceID, 4=Quick 30s Guide
    @State private var discoverySource: String = "Threads / X"
    @State private var selectedGoal: String = "Satukan Semua Bank & E-Wallet"
    @State private var selectedInstitutions: Set<String> = ["BCA", "Mandiri", "Bank NTT", "ShopeePay"]
    @State private var targetSavings: Double = 30
    @State private var enableReminders: Bool = true
    @State private var enableCloudSync: Bool = true
    @State private var enableFaceID: Bool = false
    @State private var enablePin: Bool = false
    @State private var showPinSetup: Bool = false

    private let discoveryOptions: [(title: String, subtitle: String, icon: String)] = [
        ("Threads / X", "Melihat preview atau rekomendasi di lini masa", "bubble.left.and.text.bubble.right.fill"),
        ("TikTok / Instagram Reels", "Menemukan tampilan Frax di video singkat", "play.rectangle.fill"),
        ("Rekomendasi Teman", "Diajak teman, keluarga, atau komunitas", "person.2.fill"),
        ("App Store / Pencarian", "Mencari aplikasi pengelola keuangan & kartu", "magnifyingglass")
    ]

    private let goals: [(title: String, subtitle: String, icon: String)] = [
        ("Satukan Semua Bank & E-Wallet", "Pantau kartu & saldo lintas rekening", "creditcard.fill"),
        ("Kontrol Pengeluaran Harian", "Anggaran 44-tick, Safe-to-Spend & catat cepat", "chart.pie.fill"),
        ("Tumbuhkan Portofolio & Aset", "Pantau saham, emas, crypto & net worth live", "chart.line.uptrend.xyaxis"),
        ("Kelola Tagihan & Bebas Cicilan", "Kalender langganan otomatis & pengingat H-1", "calendar.badge.clock")
    ]

    private let banks = ["BCA", "Mandiri", "BRI", "BNI", "BSI", "Bank NTT", "Jago", "SeaBank", "GoPay", "OVO", "ShopeePay", "DANA"]

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                VStack(spacing: 14) {
                    HStack {
                        HStack(spacing: 8) {
                            Image("frax_brand_icon")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 28, height: 28)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            Text("Selamat Datang di Frax")
                                .font(FraxFont.bold(15))
                                .foregroundStyle(FraxTheme.inkPrimary)
                        }
                        Spacer()
                        Text("Langkah \(step + 1) / 5")
                            .font(FraxFont.semiBold(12))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.goldDeep)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(FraxTheme.goldLight.opacity(0.24), in: Capsule())
                    }

                    HStack(spacing: 6) {
                        ForEach(0..<5, id: \.self) { idx in
                            Capsule()
                                .fill(idx <= step ? FraxTheme.gold : FraxTheme.hairlineStrong)
                                .frame(height: 4.5)
                                .animation(.spring(response: 0.36, dampingFraction: 0.82), value: step)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 16)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        Group {
                            switch step {
                            case 0: stepDiscoveryView
                            case 1: stepGoalView
                            case 2: stepBanksView
                            case 3: stepSecurityAndSavingsView
                            default: stepQuickGuideTourView
                            }
                        }
                        .id(step)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }

                HStack(spacing: 12) {
                    if step > 0 {
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) { step -= 1 }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(FraxTheme.inkPrimary)
                                .frame(width: 54, height: 54)
                                .background(FraxTheme.surface, in: Circle())
                                .overlay(Circle().stroke(FraxTheme.hairlineStrong, lineWidth: 0.8))
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }

                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        if step < 4 {
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) { step += 1 }
                        } else {
                            let profile = FraxUserProfile(
                                primaryGoal: selectedGoal,
                                preferredInstitutions: Array(selectedInstitutions),
                                targetSavingsPercent: Int(targetSavings),
                                remindersEnabled: enableReminders,
                                cloudSyncEnabled: enableCloudSync,
                                completedOnboarding: true,
                                discoverySource: discoverySource
                            )
                            store.completeOnboarding(profile: profile, enableFaceID: enableFaceID, enablePin: enablePin)
                            onComplete()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(step < 4 ? "Lanjutkan" : "Buka Brankas Frax")
                                .font(FraxFont.bold(16))
                            Image(systemName: step < 4 ? "arrow.right" : "checkmark")
                                .font(.system(size: 14, weight: .bold))
                        }
                        .foregroundStyle(FraxTheme.goldLight)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(FraxTheme.darkCard, in: Capsule())
                        .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.38), lineWidth: 0.9))
                        .shadow(color: FraxTheme.obsidian.opacity(0.18), radius: 12, x: 0, y: 6)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(FraxTheme.canvas)
            }
        }
        .sheet(isPresented: $showPinSetup) {
            FraxPinSetupSheet { _ in
                enablePin = true
            }
        }
    }

    private var stepDiscoveryView: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Dari mana kamu\nmengenal Frax?")
                .font(FraxFont.extraBold(28))
                .foregroundStyle(FraxTheme.inkPrimary)
            Text("Bantu kami mengenalmu agar pengalaman awal, panduan, dan personalisasi brankas lebih pas.")
                .font(FraxFont.regular(14))
                .foregroundStyle(FraxTheme.inkSecondary)

            VStack(spacing: 12) {
                ForEach(discoveryOptions, id: \.title) { opt in
                    let active = discoverySource == opt.title
                    Button {
                        UISelectionFeedbackGenerator().selectionChanged()
                        withAnimation(.snappy(duration: 0.24)) { discoverySource = opt.title }
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: opt.icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.goldDeep)
                                .frame(width: 44, height: 44)
                                .background(active ? FraxTheme.goldLight : FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(opt.title)
                                    .font(FraxFont.bold(15))
                                    .foregroundStyle(active ? FraxTheme.darkInkPrimary : FraxTheme.inkPrimary)
                                Text(opt.subtitle)
                                    .font(FraxFont.regular(12))
                                    .foregroundStyle(active ? FraxTheme.darkInkSecondary : FraxTheme.inkSecondary)
                            }
                            Spacer()
                            Image(systemName: active ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20))
                                .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.hairlineStrong)
                        }
                        .padding(16)
                        .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(active ? FraxTheme.goldLight.opacity(0.5) : FraxTheme.hairline, lineWidth: active ? 1.2 : 0.8))
                        .shadow(color: FraxTheme.obsidian.opacity(active ? 0.14 : 0.04), radius: 10, x: 0, y: 4)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
            }
            .padding(.top, 4)
        }
    }

    private var stepGoalView: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Apa fokus keuanganmu\nsaat ini?")
                .font(FraxFont.extraBold(28))
                .foregroundStyle(FraxTheme.inkPrimary)
            Text("Frax akan menyesuaikan dashboard, skor kesehatan, dan rekomendasi otomatis sesuai targetmu.")
                .font(FraxFont.regular(14))
                .foregroundStyle(FraxTheme.inkSecondary)

            VStack(spacing: 12) {
                ForEach(goals, id: \.title) { g in
                    let active = selectedGoal == g.title
                    Button {
                        UISelectionFeedbackGenerator().selectionChanged()
                        withAnimation(.snappy(duration: 0.24)) { selectedGoal = g.title }
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: g.icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(active ? FraxTheme.obsidian : FraxTheme.goldDeep)
                                .frame(width: 44, height: 44)
                                .background(active ? FraxTheme.goldLight : FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(g.title)
                                    .font(FraxFont.bold(15))
                                    .foregroundStyle(active ? FraxTheme.darkInkPrimary : FraxTheme.inkPrimary)
                                Text(g.subtitle)
                                    .font(FraxFont.regular(12))
                                    .foregroundStyle(active ? FraxTheme.darkInkSecondary : FraxTheme.inkSecondary)
                            }
                            Spacer()
                            Image(systemName: active ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20))
                                .foregroundStyle(active ? FraxTheme.goldLight : FraxTheme.hairlineStrong)
                        }
                        .padding(16)
                        .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(active ? FraxTheme.goldLight.opacity(0.5) : FraxTheme.hairline, lineWidth: active ? 1.2 : 0.8))
                        .shadow(color: FraxTheme.obsidian.opacity(active ? 0.14 : 0.04), radius: 10, x: 0, y: 4)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
            }
            .padding(.top, 4)
        }
    }

    private var stepBanksView: some View {
        let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
        return VStack(alignment: .leading, spacing: 14) {
            Text("Bank & E-Wallet yang\nsering kamu pakai?")
                .font(FraxFont.extraBold(28))
                .foregroundStyle(FraxTheme.inkPrimary)
            Text("Pilih minimal 1 — Frax akan menyiapkan deteksi mutasi dan shortcut kartu tercepat.")
                .font(FraxFont.regular(14))
                .foregroundStyle(FraxTheme.inkSecondary)

            LazyVGrid(columns: cols, spacing: 10) {
                ForEach(banks, id: \.self) { bank in
                    let active = selectedInstitutions.contains(bank)
                    Button {
                        UISelectionFeedbackGenerator().selectionChanged()
                        withAnimation(.snappy(duration: 0.22)) {
                            if active { selectedInstitutions.remove(bank) }
                            else { selectedInstitutions.insert(bank) }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            if active {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(FraxTheme.goldLight)
                            }
                            Text(bank)
                                .font(active ? FraxFont.bold(13) : FraxFont.medium(13))
                                .foregroundStyle(active ? FraxTheme.darkInkPrimary : FraxTheme.inkPrimary)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                        .background(active ? FraxTheme.darkCard : FraxTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(active ? FraxTheme.goldLight : FraxTheme.hairline, lineWidth: active ? 1.1 : 0.8))
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
            }
            .padding(.top, 6)
        }
    }

    private var stepSecurityAndSavingsView: some View {
        let savePct = Int(targetSavings)
        return VStack(alignment: .leading, spacing: 14) {
            Text("Target tabungan &\nkeamanan brankas")
                .font(FraxFont.extraBold(28))
                .foregroundStyle(FraxTheme.inkPrimary)
            Text("Atur rasio tabungan serta aktifkan PIN 6 digit & \(BiometricAuth.biometryLabel) agar brankasmu tetap privat.")
                .font(FraxFont.regular(13.5))
                .foregroundStyle(FraxTheme.inkSecondary)

            VStack(spacing: 12) {
                HStack {
                    Text("TARGET TABUNGAN BULANAN")
                        .font(FraxFont.bold(10.5))
                        .tracking(1.4)
                        .foregroundStyle(FraxTheme.goldLight)
                    Spacer()
                    FraxRollingText(text: "\(savePct)%", font: FraxFont.extraBold(26), color: FraxTheme.darkInkPrimary)
                }
                Slider(value: $targetSavings, in: 10...60, step: 5).tint(FraxTheme.goldLight)
            }
            .padding(16)
            .fraxDarkCard(cornerRadius: 20)

            VStack(spacing: 0) {
                onboardingToggleRow(icon: "lock.fill", title: "Kunci PIN 6 Digit", subtitle: enablePin ? "PIN 6 digit aktif" : "Ketuk untuk membuat PIN brankas", isOn: Binding(
                    get: { enablePin && FraxPinVault.hasPin },
                    set: { want in
                        if want { showPinSetup = true } else { FraxPinVault.clearPin(); enablePin = false }
                    }
                ))
                Divider().background(FraxTheme.hairline).padding(.horizontal, 16)
                onboardingToggleRow(icon: BiometricAuth.biometryIcon, title: "Gunakan \(BiometricAuth.biometryLabel)", subtitle: "Buka kunci otomatis dengan biometrik", isOn: Binding(
                    get: { enableFaceID },
                    set: { want in
                        if want {
                            Task {
                                let res = await BiometricAuth.authenticate(reason: "Aktifkan \(BiometricAuth.biometryLabel) untuk Frax")
                                await MainActor.run { enableFaceID = res.success }
                            }
                        } else {
                            enableFaceID = false
                        }
                    }
                ))
                Divider().background(FraxTheme.hairline).padding(.horizontal, 16)
                onboardingToggleRow(icon: "icloud.and.arrow.up.fill", title: "Cloud Sync Akun 3-Lapis", subtitle: "Logout & pindah HP tetap utuh tanpa hilang data", isOn: $enableCloudSync)
            }
            .fraxGlassCard(cornerRadius: 20)
        }
    }

    private var stepQuickGuideTourView: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Panduan cepat 30 detik\nsebelum mulai")
                .font(FraxFont.extraBold(28))
                .foregroundStyle(FraxTheme.inkPrimary)
            Text("Akunmu sudah siap! Ini 3 fitur inti Frax agar pengelolaan uangmu langsung terasa nyaman:")
                .font(FraxFont.regular(13.5))
                .foregroundStyle(FraxTheme.inkSecondary)

            VStack(spacing: 12) {
                miniGuideCard(
                    stepNum: "01",
                    icon: "creditcard.fill",
                    title: "Kartu & Riwayat Arus Kas",
                    body: "Buka Dompet, ketuk kartu untuk melihat detailnya, lalu ketuk sekali lagi untuk membalik dan melihat grafik 7 hari."
                )
                miniGuideCard(
                    stepNum: "02",
                    icon: "envelope.badge.fill",
                    title: "Catat Notifikasi & Email",
                    body: "Hubungkan Automasi iOS Shortcuts (frax://ingest) di menu Koneksi atau baca langsung dari teks notifikasi yang disalin."
                )
                miniGuideCard(
                    stepNum: "03",
                    icon: "lock.icloud.fill",
                    title: "Edit Kartu & Simpan Akun",
                    body: "Ketuk ikon pensil kecil di kartu untuk edit saldo, corak, atau hapus kartu. Data akun tersimpan aman saat kamu keluar."
                )
            }
        }
    }

    private func miniGuideCard(stepNum: String, icon: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(FraxTheme.obsidian)
                    .frame(width: 40, height: 40)
                    .background(FraxTheme.goldLight, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text(stepNum)
                    .font(FraxFont.extraBold(10))
                    .foregroundStyle(FraxTheme.goldDeep)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(FraxFont.bold(14.5))
                    .foregroundStyle(FraxTheme.inkPrimary)
                Text(body)
                    .font(FraxFont.regular(12.5))
                    .foregroundStyle(FraxTheme.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(15)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fraxGlassCard(cornerRadius: 18)
    }

    private func onboardingToggleRow(icon: String, title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(FraxTheme.goldDeep)
                .frame(width: 40, height: 40)
                .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(FraxFont.bold(14)).foregroundStyle(FraxTheme.inkPrimary)
                Text(subtitle).font(FraxFont.regular(12)).foregroundStyle(FraxTheme.inkSecondary)
            }
            Spacer()
            FraxLiquidToggle(isOn: isOn)
        }
        .padding(16)
    }
}
