import SwiftUI

// MARK: - Original Frax 6-Tier Streak Level System (TikTok-Inspired Fluid Animation, 100% Frax Original Visuals!)
enum FraxStreakTier: Int, CaseIterable, Identifiable {
    case spark = 1
    case ember = 2
    case forge = 3
    case aurelia = 4
    case obsidian = 5
    case sovereign = 6

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .spark: return "Spark"
        case .ember: return "Ember"
        case .forge: return "Forge"
        case .aurelia: return "Aurelia"
        case .obsidian: return "Obsidian Flame"
        case .sovereign: return "Sovereign"
        }
    }

    var minDays: Int {
        switch self {
        case .spark: return 1
        case .ember: return 3
        case .forge: return 7
        case .aurelia: return 14
        case .obsidian: return 30
        case .sovereign: return 90
        }
    }

    var nextTierMinDays: Int? {
        FraxStreakTier(rawValue: rawValue + 1)?.minDays
    }

    var subtitle: String {
        switch self {
        case .spark: return "Langkah awal disiplin finansial"
        case .ember: return "Konsistensi harian mulai menyala"
        case .forge: return "Ritme 1 minggu penuh tanpa putus"
        case .aurelia: return "Aura emas 14 hari — kebiasaan elite"
        case .obsidian: return "Api Obsidian langka 30 hari penuh"
        case .sovereign: return "Kasta tertinggi penjaga kekayaan"
        }
    }

    var outerColors: [Color] {
        switch self {
        case .spark: return [Color(hex: "FDE68A"), Color(hex: "F59E0B"), Color(hex: "B45309")]
        case .ember: return [Color(hex: "FEF08A"), Color(hex: "E2C478"), Color(hex: "C2410C")]
        case .forge: return [Color(hex: "FDBA74"), Color(hex: "F97316"), Color(hex: "DC2626")]
        case .aurelia: return [Color(hex: "A7F3D0"), Color(hex: "E2C478"), Color(hex: "059669")]
        case .obsidian: return [Color(hex: "F5E1A4"), Color(hex: "B89038"), Color(hex: "12141A")]
        case .sovereign: return [Color(hex: "FFFBEB"), Color(hex: "E2C478"), Color(hex: "9333EA")]
        }
    }

    var coreColor: Color {
        switch self {
        case .spark: return Color(hex: "FFFBEB")
        case .ember: return Color(hex: "FEF3C7")
        case .forge: return Color(hex: "FEF08A")
        case .aurelia: return Color(hex: "ECFDF5")
        case .obsidian: return Color(hex: "14161D")
        case .sovereign: return Color(hex: "FFFFFF")
        }
    }

    var glowColor: Color {
        switch self {
        case .spark: return Color(hex: "F59E0B")
        case .ember: return Color(hex: "E2C478")
        case .forge: return Color(hex: "F97316")
        case .aurelia: return Color(hex: "10B981")
        case .obsidian: return Color(hex: "E2C478")
        case .sovereign: return Color(hex: "F3D38C")
        }
    }

    static func forDays(_ days: Int) -> FraxStreakTier {
        switch days {
        case 90...: return .sovereign
        case 30..<90: return .obsidian
        case 14..<30: return .aurelia
        case 7..<14: return .forge
        case 3..<7: return .ember
        default: return .spark
        }
    }
}

/// 120fps Hardware-Accelerated Looping Animated Frax Streak Flame (Original Multi-Layer Sculpted Bezier Flame + Orbiting Embers!)
struct FraxAnimatedStreakFlame: View {
    let tier: FraxStreakTier
    var size: CGFloat = 24
    var interactive: Bool = false

    @State private var burst: Bool = false

    var body: some View {
        TimelineView(.animation(minimumInterval: FraxPerformanceEngine.frameInterval)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let sway = CGFloat(sin(t * 4.4)) * (size * 0.06)
            let stretch = 1.0 + CGFloat(sin(t * 5.2)) * 0.055
            let pulse = 0.78 + 0.22 * sin(t * 3.6)

            ZStack {
                // Soft ambient radial aura
                Circle()
                    .fill(RadialGradient(colors: [tier.glowColor.opacity(0.42 * pulse), Color.clear], center: .center, startRadius: 1, endRadius: size * 0.56))
                    .frame(width: size * 1.15, height: size * 1.15)

                // Rising micro-ember sparks (Lv.2+)
                if tier.rawValue >= 2 {
                    ForEach(0..<(tier.rawValue >= 4 ? 4 : 2), id: \.self) { i in
                        let phase = (t * 0.95 + Double(i) * 0.31).truncatingRemainder(dividingBy: 1.0)
                        let xDrift = CGFloat(sin(phase * .pi * 2 + Double(i))) * (size * 0.24)
                        Circle()
                            .fill(i % 2 == 0 ? FraxTheme.goldLight : tier.glowColor)
                            .frame(width: max(2.2, size * 0.085), height: max(2.2, size * 0.085))
                            .offset(x: xDrift, y: size * 0.14 - CGFloat(phase) * (size * 0.68))
                            .opacity(sin(phase * .pi))
                    }
                }

                // Outer Sculpted Twin-Tongue Flame Silhouette
                FraxFlameShape(tipShift: sway)
                    .fill(
                        LinearGradient(
                            colors: tier.outerColors,
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.72, height: size * 0.88)
                    .scaleEffect(x: 1.0 / sqrt(stretch), y: stretch, anchor: .bottom)

                // Inner Luminous Core Tongue (or Rare Matte Obsidian Core for Lv.5!)
                FraxFlameShape(tipShift: -sway * 0.75)
                    .fill(tier.coreColor)
                    .frame(width: size * 0.38, height: size * 0.48)
                    .offset(y: size * 0.14)
                    .scaleEffect(x: 1.0, y: 0.94 + CGFloat(cos(t * 6.0)) * 0.08, anchor: .bottom)
                    .overlay {
                        if tier == .obsidian {
                            FraxFlameShape(tipShift: -sway * 0.75)
                                .stroke(FraxTheme.goldLight.opacity(0.85), lineWidth: max(0.8, size * 0.035))
                                .frame(width: size * 0.38, height: size * 0.48)
                                .offset(y: size * 0.14)
                        }
                    }

                // Sovereign Crown Sparkle (Lv.6)
                if tier == .sovereign {
                    Image(systemName: "sparkle")
                        .font(.system(size: size * 0.26, weight: .bold))
                        .foregroundStyle(FraxTheme.goldGlow)
                        .offset(y: -size * 0.46 + CGFloat(sin(t * 3.8)) * 2)
                }
            }
            .frame(width: size, height: size)
            .scaleEffect(burst ? 1.24 : 1.0)
            .animation(.spring(response: 0.26, dampingFraction: 0.48), value: burst)
        }
        .onTapGesture {
            guard interactive else { return }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            burst = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) { burst = false }
        }
    }
}

private struct FraxFlameShape: Shape {
    var tipShift: CGFloat

    var animatableData: CGFloat {
        get { tipShift }
        set { tipShift = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: w * 0.50, y: h))
        p.addCurve(
            to: CGPoint(x: w * 0.10, y: h * 0.56),
            control1: CGPoint(x: w * 0.18, y: h),
            control2: CGPoint(x: w * 0.04, y: h * 0.78)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.52 + tipShift, y: 0),
            control1: CGPoint(x: w * 0.14, y: h * 0.30),
            control2: CGPoint(x: w * 0.38 + tipShift * 0.6, y: h * 0.16)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.90, y: h * 0.58),
            control1: CGPoint(x: w * 0.74 + tipShift * 0.4, y: h * 0.22),
            control2: CGPoint(x: w * 0.96, y: h * 0.36)
        )
        p.addCurve(
            to: CGPoint(x: w * 0.50, y: h),
            control1: CGPoint(x: w * 0.92, y: h * 0.82),
            control2: CGPoint(x: w * 0.78, y: h)
        )
        p.closeSubpath()
        return p
    }
}

/// Compact Animated Streak Pill for Beranda Header (`🔥 14 · Lv.4`)
struct FraxStreakHeaderPill: View {
    let streak: FraxStreakData
    var onTap: () -> Void

    var body: some View {
        let tier = streak.tier
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            onTap()
        } label: {
            HStack(spacing: 6) {
                FraxAnimatedStreakFlame(tier: tier, size: 22)
                Text("\(streak.currentStreak)")
                    .font(FraxFont.monoBold(12.5))
                    .foregroundStyle(.white)
                Text("Lv.\(tier.rawValue)")
                    .font(FraxFont.monoBold(10))
                    .foregroundStyle(FraxTheme.obsidian)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(FraxTheme.goldLight, in: Capsule())
            }
            .padding(.leading, 8)
            .padding(.trailing, 7)
            .padding(.vertical, 5)
            .background(Color.white.opacity(0.08), in: Capsule())
            .overlay(Capsule().stroke(tier.glowColor.opacity(0.36), lineWidth: 0.8))
        }
        .buttonStyle(FraxTactileButtonStyle())
        .accessibilityLabel("Streak \(streak.currentStreak) hari Level \(tier.rawValue)")
    }
}

/// Dedicated Interactive TikTok-Style Streak & Level Progression Sheet (Original Frax Obsidian + Pearl Design!)
struct FraxStreakSheet: View {
    @EnvironmentObject var store: FraxStore
    @Environment(\.dismiss) private var dismiss

    private let dayLabels = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"]

    var body: some View {
        let streak = store.streak
        let tier = streak.tier
        let nextDays = tier.nextTierMinDays
        let progressToNext: Double = {
            guard let target = nextDays else { return 1.0 }
            let span = max(1, target - tier.minDays)
            return min(1.0, max(0.08, Double(streak.currentStreak - tier.minDays) / Double(span)))
        }()

        ZStack {
            Color(hex: "0E1015").ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // TOP OBSIDIAN HERO STAGE
                    VStack(spacing: 14) {
                        HStack {
                            Text("Frax Streak")
                                .font(FraxFont.displaySemi(17))
                                .foregroundStyle(.white)
                            Spacer()
                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 13.5, weight: .bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 34, height: 34)
                                    .background(Color.white.opacity(0.10), in: Circle())
                            }
                            .buttonStyle(FraxTactileButtonStyle())
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                        // Giant Animated Interactive Flame
                        FraxAnimatedStreakFlame(tier: tier, size: 108, interactive: true)
                            .padding(.top, 4)

                        VStack(spacing: 4) {
                            HStack(spacing: 8) {
                                Text("\(streak.currentStreak) Hari")
                                    .font(FraxFont.displayHeavy(38))
                                    .monospacedDigit()
                                    .foregroundStyle(.white)
                                Text("LV.\(tier.rawValue)")
                                    .font(FraxFont.monoBold(12))
                                    .foregroundStyle(FraxTheme.obsidian)
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 4)
                                    .background(FraxTheme.goldLight, in: Capsule())
                            }

                            Text("\(tier.title) · \(tier.subtitle)")
                                .font(FraxFont.medium(13))
                                .foregroundStyle(Color.white.opacity(0.66))
                        }

                        // Level Progress Bar
                        VStack(spacing: 6) {
                            HStack {
                                Text("XP \(streak.xp)")
                                    .font(FraxFont.monoBold(11))
                                    .foregroundStyle(FraxTheme.goldLight)
                                Spacer()
                                if let target = nextDays, let nextTier = FraxStreakTier(rawValue: tier.rawValue + 1) {
                                    Text("\(max(0, target - streak.currentStreak)) hari menuju \(nextTier.title)")
                                        .font(FraxFont.medium(11.5))
                                        .foregroundStyle(Color.white.opacity(0.60))
                                } else {
                                    Text("Kasta Maksimal Tercapai")
                                        .font(FraxFont.medium(11.5))
                                        .foregroundStyle(FraxTheme.goldLight)
                                }
                            }

                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.white.opacity(0.10))
                                    Capsule()
                                        .fill(LinearGradient(colors: [FraxTheme.goldLight, tier.glowColor], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: max(14, geo.size.width * progressToNext))
                                }
                            }
                            .frame(height: 7)
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 4)

                        // 7-Day Weekly Activity Chain (Sen - Min)
                        HStack(spacing: 8) {
                            ForEach(1...7, id: \.self) { dayNum in
                                let active = streak.activeWeekdays.contains(dayNum)
                                VStack(spacing: 6) {
                                    ZStack {
                                        Circle()
                                            .fill(active ? FraxTheme.goldLight : Color.white.opacity(0.08))
                                            .frame(width: 34, height: 34)
                                        if active {
                                            Image(systemName: "flame.fill")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundStyle(FraxTheme.obsidian)
                                        } else {
                                            Circle()
                                                .fill(Color.white.opacity(0.18))
                                                .frame(width: 6, height: 6)
                                        }
                                    }
                                    Text(dayLabels[dayNum - 1])
                                        .font(FraxFont.mono(10))
                                        .foregroundStyle(active ? FraxTheme.goldLight : Color.white.opacity(0.44))
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 8)
                        .padding(.bottom, 22)
                    }

                    // BOTTOM PURE WHITE SHEET: Stats + 6-Tier Roadmap
                    VStack(alignment: .leading, spacing: 18) {
                        Capsule()
                            .fill(Color.black.opacity(0.12))
                            .frame(width: 36, height: 4)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 10)

                        HStack(spacing: 10) {
                            streakStatCard(label: "Rekor Terbaik", value: "\(streak.longestStreak) Hari", icon: "trophy.fill")
                            streakStatCard(label: "Total Check-in", value: "\(streak.totalCheckIns)x", icon: "checkmark.seal.fill")
                        }
                        .padding(.horizontal, 20)

                        Text("Tingkatan Api Frax")
                            .font(FraxFont.displaySemi(16))
                            .foregroundStyle(FraxTheme.inkPrimary)
                            .padding(.horizontal, 20)

                        VStack(spacing: 10) {
                            ForEach(FraxStreakTier.allCases) { item in
                                let unlocked = streak.currentStreak >= item.minDays
                                let isCurrent = tier == item
                                HStack(spacing: 12) {
                                    FraxAnimatedStreakFlame(tier: item, size: 32)
                                        .opacity(unlocked ? 1.0 : 0.35)

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 6) {
                                            Text("Lv.\(item.rawValue) · \(item.title)")
                                                .font(FraxFont.semiBold(14))
                                                .foregroundStyle(unlocked ? FraxTheme.inkPrimary : FraxTheme.mutedInk)
                                            if isCurrent {
                                                Text("AKTIF")
                                                    .font(FraxFont.monoBold(9))
                                                    .foregroundStyle(FraxTheme.obsidian)
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(FraxTheme.goldLight, in: Capsule())
                                            }
                                        }
                                        Text(item.subtitle)
                                            .font(FraxFont.regular(11.5))
                                            .foregroundStyle(FraxTheme.inkSecondary)
                                    }

                                    Spacer()

                                    Text("\(item.minDays)H+")
                                        .font(FraxFont.monoBold(11.5))
                                        .foregroundStyle(unlocked ? FraxTheme.goldDeep : FraxTheme.mutedInk)
                                }
                                .padding(13)
                                .background(isCurrent ? FraxTheme.goldLight.opacity(0.14) : FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(isCurrent ? FraxTheme.gold : FraxTheme.hairline, lineWidth: isCurrent ? 1.2 : 0.7)
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 34)
                    .frame(maxWidth: .infinity)
                    .background(
                        Color.white
                            .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 28, style: .continuous))
                    )
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func streakStatCard(label: String, value: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(FraxTheme.goldDeep)
                .frame(width: 36, height: 36)
                .background(FraxTheme.goldLight.opacity(0.24), in: RoundedRectangle(cornerRadius: 11, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(FraxFont.regular(11))
                    .foregroundStyle(FraxTheme.inkSecondary)
                Text(value)
                    .font(FraxFont.displaySemi(16))
                    .monospacedDigit()
                    .foregroundStyle(FraxTheme.inkPrimary)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(FraxTheme.canvas, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
