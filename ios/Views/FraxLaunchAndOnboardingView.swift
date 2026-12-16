import Pow
import SwiftUI

// MARK: - 1. Cinematic 3D Floating Cards Launch Splash Animation (Plays on Every App Open!)
struct FraxLaunchSplashView: View {
    var onFinished: () -> Void

    @State private var stageVisible = false
    @State private var cardsFanned = false
    @State private var floatingPhase = false
    @State private var shineTrigger = false
    @State private var wordmarkVisible = false
    @State private var dismissScale: CGFloat = 1.0
    @State private var dismissOpacity: Double = 1.0

    var body: some View {
        ZStack {
            FraxTheme.darkCard.ignoresSafeArea()

            // Subtle luxury gold orbital radial glow behind the 3D card showcase (restrained zero-slop depth)
            RadialGradient(
                colors: [FraxTheme.goldLight.opacity(0.20), FraxTheme.gold.opacity(0.05), Color.clear],
                center: .center,
                startRadius: 16,
                endRadius: 230
            )
            .ignoresSafeArea()
            .scaleEffect(stageVisible ? 1.06 : 0.72)

            VStack(spacing: 28) {
                // Choreographed 3D Floating Luxury Card Fan + Minimalist Liquid Glass "F" Emblem!
                ZStack {
                    // Subtle concentric gold watchmaker orbital rings
                    Circle()
                        .stroke(FraxTheme.goldLight.opacity(0.14), lineWidth: 0.9)
                        .frame(width: 248, height: 248)
                        .scaleEffect(cardsFanned ? 1.0 : 0.75)
                    Circle()
                        .stroke(Color.white.opacity(0.07), style: StrokeStyle(lineWidth: 0.8, dash: [4, 6]))
                        .frame(width: 292, height: 292)
                        .rotationEffect(.degrees(floatingPhase ? 12 : -8))

                    // Left Fanned Card: Nusantara Tenun Ikat Ende
                    FraxMiniFloatingCardView(
                        assetId: "proc_tenun_ende",
                        bankName: "Tenun Ende",
                        badge: "GPN",
                        digits: "•••• 7734",
                        balance: "Rp4,8Jt"
                    )
                    .rotationEffect(.degrees(cardsFanned ? -18 : 0))
                    .rotation3DEffect(.degrees(cardsFanned ? 14 : 0), axis: (x: 0.3, y: 1, z: 0), perspective: 0.5)
                    .offset(x: cardsFanned ? -68 : 0, y: cardsFanned ? (floatingPhase ? 16 : 24) : 0)
                    .scaleEffect(cardsFanned ? 0.88 : 0.55)
                    .opacity(cardsFanned ? 0.94 : 0)

                    // Right Fanned Card: BCA Prioritas Carbon Obsidian
                    FraxMiniFloatingCardView(
                        assetId: "card_bca_prioritas",
                        bankName: "BCA Prioritas",
                        badge: "VISA",
                        digits: "•••• 4821",
                        balance: "Rp18,5Jt"
                    )
                    .rotationEffect(.degrees(cardsFanned ? 18 : 0))
                    .rotation3DEffect(.degrees(cardsFanned ? -14 : 0), axis: (x: 0.3, y: 1, z: 0), perspective: 0.5)
                    .offset(x: cardsFanned ? 68 : 0, y: cardsFanned ? (floatingPhase ? 18 : 10) : 0)
                    .scaleEffect(cardsFanned ? 0.88 : 0.55)
                    .opacity(cardsFanned ? 0.94 : 0)

                    // Center-Top Hero Card: 24K Gold Bullion
                    FraxMiniFloatingCardView(
                        assetId: "card_frax_bullion",
                        bankName: "Frax 24K Vault",
                        badge: "PRIVATE",
                        digits: "•••• 9012",
                        balance: "Rp56,7Jt"
                    )
                    .rotation3DEffect(.degrees(cardsFanned ? 8 : 22), axis: (x: 1, y: 0, z: 0), perspective: 0.45)
                    .offset(y: cardsFanned ? (floatingPhase ? -34 : -26) : 14)
                    .scaleEffect(cardsFanned ? 0.96 : 0.68)
                    .opacity(cardsFanned ? 1.0 : 0)

                    // Sculpted Minimalist Liquid Glass Brand Emblem Anchoring Foreground
                    Image("frax_brand_icon")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 82, height: 82)
                        .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 21, style: .continuous).stroke(FraxTheme.goldLight.opacity(0.45), lineWidth: 1.0))
                        .shadow(color: Color.black.opacity(0.65), radius: 20, x: 0, y: 10)
                        .offset(y: 62)
                        .scaleEffect(stageVisible ? 1.0 : 0.72)
                        .opacity(stageVisible ? 1.0 : 0)
                        .changeEffect(.shine, value: shineTrigger)
                }
                .frame(height: 256)

                VStack(spacing: 7) {
                    Text("Frax")
                        .font(FraxFont.extraBold(34))
                        .tracking(wordmarkVisible ? 0.8 : 5.5)
                        .foregroundStyle(FraxTheme.darkInkPrimary)
                    Text("PRIVATE WEALTH VAULT")
                        .font(FraxFont.semiBold(10.5))
                        .tracking(2.6)
                        .foregroundStyle(FraxTheme.goldLight)
                    Text("\(ALL_ACCOUNT_PRESETS.count)+ Bank Resmi • Enkripsi AES-256")
                        .font(FraxFont.medium(11))
                        .foregroundStyle(FraxTheme.darkInkSecondary)
                        .padding(.top, 4)
                }
                .opacity(wordmarkVisible ? 1.0 : 0)
                .offset(y: wordmarkVisible ? 0 : 12)
            }
            .scaleEffect(dismissScale)
            .opacity(dismissOpacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.56, dampingFraction: 0.76)) {
                stageVisible = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                withAnimation(.spring(response: 0.68, dampingFraction: 0.78)) {
                    cardsFanned = true
                }
                withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                    floatingPhase = true
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                shineTrigger = true
                withAnimation(.spring(response: 0.52, dampingFraction: 0.84)) {
                    wordmarkVisible = true
                }
            }
            if !ProcessInfo.processInfo.arguments.contains("-UITestSplash") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.35) {
                    withAnimation(.easeInOut(duration: 0.30)) {
                        dismissScale = 1.05
                        dismissOpacity = 0
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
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
                    LinearGradient(colors: [Color.white.opacity(0.65), FraxTheme.goldLight.opacity(0.5), Color.white.opacity(0.14)], startPoint: .top, endPoint: .bottom),
                    lineWidth: 1.0
                )
        )
        .shadow(color: Color.black.opacity(0.45), radius: 14, x: 0, y: 8)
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

// MARK: - 3. Personalized Post-Login Onboarding Interview (Tailors Frax to the User!)
struct FraxOnboardingQuizView: View {
    @EnvironmentObject var store: FraxStore
    var onComplete: () -> Void

    @State private var step: Int = 0
    @State private var selectedGoal: String = "Satukan Semua Bank & E-Wallet"
    @State private var selectedInstitutions: Set<String> = ["BCA", "Mandiri", "ShopeePay"]
    @State private var targetSavings: Double = 30
    @State private var enableReminders: Bool = true
    @State private var enableCloudSync: Bool = true
    @State private var enableFaceID: Bool = true

    private let goals: [(title: String, subtitle: String, icon: String)] = [
        ("Satukan Semua Bank & E-Wallet", "Kartu bertumpuk real-time & saldo lintas rekening", "creditcard.fill"),
        ("Kontrol Pengeluaran Harian", "Anggaran 44-tick, Safe-to-Spend & catat cepat", "chart.pie.fill"),
        ("Tumbuhkan Portofolio & Aset", "Pantau saham, emas, crypto & net worth live", "chart.line.uptrend.xyaxis"),
        ("Kelola Tagihan & Bebas Cicilan", "Kalender langganan otomatis & pengingat H-1", "calendar.badge.clock")
    ]

    private let banks = ["BCA", "Mandiri", "BRI", "BNI", "BSI", "Jago", "SeaBank", "GoPay", "OVO", "ShopeePay", "DANA", "Blu"]

    var body: some View {
        ZStack {
            FraxTheme.canvas.ignoresSafeArea()

            VStack(spacing: 0) {
                // Top Progress Bar & Skip
                VStack(spacing: 14) {
                    HStack {
                        HStack(spacing: 8) {
                            Image("frax_brand_icon")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 28, height: 28)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            Text("Personalisasi Frax")
                                .font(FraxFont.bold(15))
                                .foregroundStyle(FraxTheme.inkPrimary)
                        }
                        Spacer()
                        Text("Langkah \(step + 1) / 4")
                            .font(FraxFont.semiBold(12))
                            .monospacedDigit()
                            .foregroundStyle(FraxTheme.goldDeep)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(FraxTheme.goldLight.opacity(0.24), in: Capsule())
                    }

                    // Animated 24K Gold Step Progress Bar
                    HStack(spacing: 6) {
                        ForEach(0..<4, id: \.self) { idx in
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
                            case 0: stepGoalView
                            case 1: stepBanksView
                            case 2: stepSavingsView
                            default: stepSmartFeaturesView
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

                // Bottom Navigation Bar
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
                        if step < 3 {
                            withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) { step += 1 }
                        } else {
                            let profile = FraxUserProfile(
                                primaryGoal: selectedGoal,
                                preferredInstitutions: Array(selectedInstitutions),
                                targetSavingsPercent: Int(targetSavings),
                                remindersEnabled: enableReminders,
                                cloudSyncEnabled: enableCloudSync,
                                completedOnboarding: true
                            )
                            store.completeOnboarding(profile: profile, enableFaceID: enableFaceID)
                            onComplete()
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(step < 3 ? "Lanjutkan" : "Mulai Kelola Keuangan")
                                .font(FraxFont.bold(16))
                            Image(systemName: step < 3 ? "arrow.right" : "checkmark")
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

    private var stepSavingsView: some View {
        let savePct = Int(targetSavings)
        let needsPct = min(60, 100 - savePct - 20)
        let wantsPct = max(10, 100 - savePct - needsPct)

        return VStack(alignment: .leading, spacing: 16) {
            Text("Target rasio tabungan\nbulananmu?")
                .font(FraxFont.extraBold(28))
                .foregroundStyle(FraxTheme.inkPrimary)
            Text("Digunakan untuk menghitung Safe-to-Spend harian dan Skor Kesehatan Keuanganmu.")
                .font(FraxFont.regular(14))
                .foregroundStyle(FraxTheme.inkSecondary)

            // 30% Dark Anchor Preview Card
            VStack(spacing: 16) {
                Text("TARGET TABUNGAN")
                    .font(FraxFont.bold(11))
                    .tracking(1.6)
                    .foregroundStyle(FraxTheme.goldLight)

                FraxRollingText(
                    text: "\(savePct)%",
                    font: FraxFont.extraBold(48),
                    color: FraxTheme.darkInkPrimary
                )

                Slider(value: $targetSavings, in: 10...60, step: 5)
                    .tint(FraxTheme.goldLight)

                HStack(spacing: 0) {
                    ratioCol("Kebutuhan", "\(needsPct)%")
                    Rectangle().fill(FraxTheme.darkHairline).frame(width: 0.75, height: 30)
                    ratioCol("Gaya Hidup", "\(wantsPct)%")
                    Rectangle().fill(FraxTheme.darkHairline).frame(width: 0.75, height: 30)
                    ratioCol("Tabungan", "\(savePct)%", highlight: true)
                }
                .padding(.vertical, 10)
                .background(FraxTheme.darkCardElevated, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(20)
            .fraxDarkCard(cornerRadius: 22)
        }
    }

    private func ratioCol(_ label: String, _ value: String, highlight: Bool = false) -> some View {
        VStack(spacing: 2) {
            Text(label).font(FraxFont.medium(11)).foregroundStyle(FraxTheme.darkInkSecondary)
            Text(value).font(FraxFont.bold(15)).monospacedDigit().foregroundStyle(highlight ? FraxTheme.goldLight : FraxTheme.darkInkPrimary)
        }
        .frame(maxWidth: .infinity)
    }

    private var stepSmartFeaturesView: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Keamanan & sinkronisasi\nlintas perangkat")
                .font(FraxFont.extraBold(28))
                .foregroundStyle(FraxTheme.inkPrimary)
            Text("Data keuanganmu terenkripsi AES-256-GCM dan otomatis ikut ke HP baru cukup dengan login akun.")
                .font(FraxFont.regular(14))
                .foregroundStyle(FraxTheme.inkSecondary)

            VStack(spacing: 0) {
                onboardingToggleRow(icon: "icloud.and.arrow.up.fill", title: "Cloud Sync Akun Otomatis", subtitle: "Pindah HP cukup login akun — saldo & riwayat utuh", isOn: $enableCloudSync)
                Divider().background(FraxTheme.hairline).padding(.horizontal, 16)
                onboardingToggleRow(icon: "bell.badge.fill", title: "Pengingat Tagihan H-1", subtitle: "Notifikasi jatuh tempo AI, listrik, WiFi & streaming", isOn: $enableReminders)
                Divider().background(FraxTheme.hairline).padding(.horizontal, 16)
                onboardingToggleRow(icon: "faceid", title: "Kunci Brankas Face ID", subtitle: "Lindungi seluruh saldo & kartu dengan biometrik", isOn: $enableFaceID)
            }
            .fraxGlassCard(cornerRadius: 20)
            .padding(.top, 6)
        }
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
