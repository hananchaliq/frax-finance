import SwiftUI

/// Telegram-Style Silky 60/120fps Looping Animated Weather & Time Emoji Sticker!
/// - Hardware-accelerated layered glossy vector animation (TimelineView + drawingGroup, ZERO lag, ZERO GIF bloat!)
/// - Expressive squash-and-stretch breathing physics, blinking sun eyes, falling rain droplets, rocking crescent moon & twinkling stars!
/// - Tap for Telegram-style elastic squish pop + sparkle burst + light haptic feedback.
struct FraxAnimatedWeatherSticker: View {
    let mood: FraxWeatherMood
    var size: CGFloat = 46
    var onTap: (() -> Void)? = nil

    @State private var tapPop: Bool = false
    @State private var burstPhase: CGFloat = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: FraxPerformanceEngine.frameInterval)) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            ZStack {
                // Subtle golden tap reaction sparkle ring (Telegram-style burst!)
                if burstPhase > 0.01 && burstPhase < 0.99 {
                    ForEach(0..<6, id: \.self) { idx in
                        let angle = Double(idx) * (.pi / 3.0) + 0.3
                        let dist = size * 0.52 * burstPhase
                        Circle()
                            .fill(FraxTheme.goldLight)
                            .frame(width: 4 * (1 - burstPhase), height: 4 * (1 - burstPhase))
                            .offset(x: cos(angle) * dist, y: sin(angle) * dist)
                            .opacity(Double(1 - burstPhase))
                    }
                }

                stickerBody(t: t)
                    .drawingGroup(opaque: false)
            }
            .frame(width: size, height: size)
            .scaleEffect(x: tapPop ? 1.18 : 1.0, y: tapPop ? 0.86 : 1.0)
            .animation(.spring(response: 0.28, dampingFraction: 0.45), value: tapPop)
        }
        .contentShape(Circle())
        .onTapGesture {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            tapPop = true
            burstPhase = 0.01
            withAnimation(.easeOut(duration: 0.42)) {
                burstPhase = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                tapPop = false
            }
            onTap?()
        }
    }

    @ViewBuilder
    private func stickerBody(t: TimeInterval) -> some View {
        switch mood {
        case .sunnyMorning, .brightDay:
            smilingSunSticker(t: t, warmTone: mood == .sunnyMorning)
        case .goldenAfternoon:
            goldenSunsetSticker(t: t)
        case .clearNight:
            crescentMoonSticker(t: t)
        case .partlyCloudy:
            partlyCloudySticker(t: t)
        case .rainy:
            rainCloudSticker(t: t)
        case .stormy:
            stormCloudSticker(t: t)
        }
    }

    // MARK: - 1. Telegram-Style Glossy Smiling Sun (Rotating Rays + Squishy Bounce + Happy Blinking Eyes!)
    private func smilingSunSticker(t: TimeInterval, warmTone: Bool) -> some View {
        let bob = sin(t * 2.6) * (size * 0.045)
        let squish = 1.0 + sin(t * 2.6) * 0.035
        let rayAngle = Angle.degrees(t * 26.0)
        // Smooth blink every ~3.4s
        let blinkCycle = t.truncatingRemainder(dividingBy: 3.4)
        let eyeHeightFactor: CGFloat = (blinkCycle > 3.16 && blinkCycle < 3.30) ? 0.16 : 1.0

        return ZStack {
            // Soft warm halo
            Circle()
                .fill(RadialGradient(colors: [Color(hex: "FFD54F").opacity(0.45), Color.clear], center: .center, startRadius: size * 0.12, endRadius: size * 0.50))
                .scaleEffect(1.0 + sin(t * 3.0) * 0.07)

            // 10 Glossy Sunbeam Petals rotating smoothly
            ZStack {
                ForEach(0..<10, id: \.self) { i in
                    Capsule()
                        .fill(LinearGradient(colors: [Color(hex: "FFE082"), Color(hex: "F59E0B")], startPoint: .top, endPoint: .bottom))
                        .frame(width: size * 0.095, height: size * 0.17)
                        .offset(y: -size * 0.36)
                        .rotationEffect(.degrees(Double(i) * 36.0))
                }
            }
            .rotationEffect(rayAngle)

            // Plump 3D-shaded Glossy Sun Orb
            Circle()
                .fill(
                    RadialGradient(
                        colors: warmTone
                            ? [Color(hex: "FFF3B0"), Color(hex: "FBBF24"), Color(hex: "EA580C")]
                            : [Color(hex: "FEF08A"), Color(hex: "F59E0B"), Color(hex: "D97706")],
                        center: UnitPoint(x: 0.34, y: 0.28),
                        startRadius: 1,
                        endRadius: size * 0.36
                    )
                )
                .frame(width: size * 0.56, height: size * 0.56)
                .overlay(
                    // Glossy specular top highlight
                    Ellipse()
                        .fill(Color.white.opacity(0.42))
                        .frame(width: size * 0.24, height: size * 0.11)
                        .offset(x: -size * 0.06, y: -size * 0.16)
                        .rotationEffect(.degrees(-18))
                )
                .shadow(color: Color(hex: "F59E0B").opacity(0.35), radius: 4, y: 2)

            // Cute Telegram-Style Expressive Blinking Face
            VStack(spacing: size * 0.04) {
                HStack(spacing: size * 0.13) {
                    Capsule()
                        .fill(Color(hex: "5C2D0C"))
                        .frame(width: size * 0.068, height: size * 0.082 * eyeHeightFactor)
                    Capsule()
                        .fill(Color(hex: "5C2D0C"))
                        .frame(width: size * 0.068, height: size * 0.082 * eyeHeightFactor)
                }
                // Tiny smile arc
                Path { p in
                    let w = size * 0.15
                    p.move(to: CGPoint(x: 0, y: 0))
                    p.addQuadCurve(to: CGPoint(x: w, y: 0), control: CGPoint(x: w * 0.5, y: size * 0.075))
                }
                .stroke(Color(hex: "5C2D0C"), style: StrokeStyle(lineWidth: max(1.3, size * 0.036), lineCap: .round))
                .frame(width: size * 0.15, height: size * 0.06)
            }
            .offset(y: size * 0.025)
        }
        .scaleEffect(x: squish, y: 2.0 - squish)
        .offset(y: bob)
    }

    // MARK: - 2. Golden Afternoon Sunset Sticker (Warm Amber Orb + Drifting Cloud)
    private func goldenSunsetSticker(t: TimeInterval) -> some View {
        let sunBob = sin(t * 2.1) * (size * 0.05)
        let cloudDrift = sin(t * 1.5) * (size * 0.06)

        return ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color(hex: "FDE68A"), Color(hex: "F97316"), Color(hex: "DC2626")], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 1, endRadius: size * 0.36))
                .frame(width: size * 0.56, height: size * 0.56)
                .offset(x: size * 0.06, y: -size * 0.06 + sunBob)

            fluffyCloudShape(size: size * 0.72, topColor: Color(hex: "FFF7ED"), bottomColor: Color(hex: "FED7AA"))
                .offset(x: -size * 0.04 + cloudDrift, y: size * 0.14)
        }
    }

    // MARK: - 3. Crescent Moon & Twinkling Stars Sticker (Gentle Rocking Cradle!)
    private func crescentMoonSticker(t: TimeInterval) -> some View {
        let rock = Angle.degrees(sin(t * 1.8) * 9.0)
        let bob = sin(t * 2.2) * (size * 0.04)
        let star1 = 0.45 + 0.55 * abs(sin(t * 2.8))
        let star2 = 0.45 + 0.55 * abs(sin(t * 2.8 + 1.4))
        let star3 = 0.45 + 0.55 * abs(sin(t * 2.8 + 2.6))

        return ZStack {
            // Soft midnight indigo ambient disc
            Circle()
                .fill(RadialGradient(colors: [Color(hex: "312E81").opacity(0.28), Color.clear], center: .center, startRadius: 2, endRadius: size * 0.48))

            // Sculpted Glossy Crescent Moon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "FEF3C7"), Color(hex: "E2C478"), Color(hex: "B89038")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: size * 0.58, height: size * 0.58)
                    .mask(
                        ZStack {
                            Rectangle().fill(.white)
                            Circle()
                                .fill(.black)
                                .frame(width: size * 0.50, height: size * 0.50)
                                .offset(x: size * 0.17, y: -size * 0.10)
                        }
                        .compositingGroup()
                        .luminanceToAlpha()
                    )
            }
            .shadow(color: Color(hex: "E2C478").opacity(0.4), radius: 4, y: 1)
            .rotationEffect(rock)
            .offset(x: -size * 0.05, y: bob)

            // 3 Orbiting Twinkling 4-Point Sparkles
            sparkleStar(size: size * 0.17)
                .fill(Color(hex: "FDE68A"))
                .scaleEffect(0.75 + 0.35 * star1)
                .opacity(star1)
                .offset(x: size * 0.25, y: -size * 0.22)

            sparkleStar(size: size * 0.12)
                .fill(Color(hex: "FFFBEB"))
                .scaleEffect(0.75 + 0.35 * star2)
                .opacity(star2)
                .offset(x: size * 0.30, y: size * 0.04)

            sparkleStar(size: size * 0.10)
                .fill(Color(hex: "E2C478"))
                .scaleEffect(0.75 + 0.35 * star3)
                .opacity(star3)
                .offset(x: -size * 0.28, y: -size * 0.26)
        }
    }

    // MARK: - 4. Sun Peeking Behind Fluffy Drifting Cloud
    private func partlyCloudySticker(t: TimeInterval) -> some View {
        let sunBob = sin(t * 2.4) * (size * 0.04)
        let cloudDrift = sin(t * 1.7) * (size * 0.055)

        return ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color(hex: "FEF08A"), Color(hex: "F59E0B")], center: UnitPoint(x: 0.35, y: 0.3), startRadius: 1, endRadius: size * 0.26))
                .frame(width: size * 0.44, height: size * 0.44)
                .offset(x: size * 0.15, y: -size * 0.13 + sunBob)

            fluffyCloudShape(size: size * 0.78, topColor: .white, bottomColor: Color(hex: "CBD5E1"))
                .offset(x: -size * 0.03 + cloudDrift, y: size * 0.09)
        }
    }

    // MARK: - 5. Plush Rain Cloud with Continuously Cascading Rain Droplets
    private func rainCloudSticker(t: TimeInterval) -> some View {
        let cloudBob = sin(t * 2.2) * (size * 0.035)

        return ZStack {
            // 4 Staggered Falling Raindrops (loop seamlessly 0...1!)
            ForEach(0..<4, id: \.self) { i in
                let phase = (t * 1.35 + Double(i) * 0.27).truncatingRemainder(dividingBy: 1.0)
                let xOffsets: [CGFloat] = [-0.21, -0.07, 0.07, 0.21]
                Capsule()
                    .fill(LinearGradient(colors: [Color(hex: "93C5FD"), Color(hex: "2563EB")], startPoint: .top, endPoint: .bottom))
                    .frame(width: size * 0.065, height: size * 0.15)
                    .rotationEffect(.degrees(12))
                    .offset(
                        x: size * xOffsets[i] - CGFloat(phase) * (size * 0.05),
                        y: size * 0.10 + CGFloat(phase) * (size * 0.32)
                    )
                    .opacity(sin(phase * .pi))
            }

            fluffyCloudShape(size: size * 0.80, topColor: Color(hex: "E2E8F0"), bottomColor: Color(hex: "64748B"))
                .offset(y: -size * 0.08 + cloudBob)
        }
    }

    // MARK: - 6. Thunder Storm Cloud with Crisp Electric Gold Lightning Flash
    private func stormCloudSticker(t: TimeInterval) -> some View {
        let cloudBob = sin(t * 2.8) * (size * 0.03)
        let cycle = t.truncatingRemainder(dividingBy: 2.2)
        let flashOn = (cycle > 1.55 && cycle < 1.72) || (cycle > 1.80 && cycle < 1.94)

        return ZStack {
            // Crisp electric gold bolt
            Image(systemName: "bolt.fill")
                .font(.system(size: size * 0.34, weight: .bold))
                .foregroundStyle(LinearGradient(colors: [Color(hex: "FEF08A"), Color(hex: "F59E0B")], startPoint: .top, endPoint: .bottom))
                .scaleEffect(flashOn ? 1.14 : 0.90)
                .opacity(flashOn ? 1.0 : 0.38)
                .offset(x: 0, y: size * 0.24)
                .shadow(color: Color(hex: "FACC15").opacity(flashOn ? 0.7 : 0), radius: 5)

            fluffyCloudShape(size: size * 0.80, topColor: Color(hex: "94A3B8"), bottomColor: Color(hex: "334155"))
                .offset(y: -size * 0.10 + cloudBob)
        }
    }

    // MARK: - Shared Glossy 3D Cloud Primitive & 4-Point Sparkle
    private func fluffyCloudShape(size w: CGFloat, topColor: Color, bottomColor: Color) -> some View {
        ZStack {
            HStack(spacing: -w * 0.22) {
                Circle().frame(width: w * 0.38, height: w * 0.38).offset(y: w * 0.05)
                Circle().frame(width: w * 0.50, height: w * 0.50).offset(y: -w * 0.06)
                Circle().frame(width: w * 0.36, height: w * 0.36).offset(y: w * 0.07)
            }
            Capsule()
                .frame(width: w * 0.78, height: w * 0.26)
                .offset(y: w * 0.13)
        }
        .foregroundStyle(
            LinearGradient(colors: [topColor, bottomColor], startPoint: .top, endPoint: .bottom)
        )
        .shadow(color: Color.black.opacity(0.14), radius: 3, y: 2)
    }

    private func sparkleStar(size s: CGFloat) -> Path {
        Path { p in
            let mid = s / 2
            p.move(to: CGPoint(x: mid, y: 0))
            p.addQuadCurve(to: CGPoint(x: s, y: mid), control: CGPoint(x: mid, y: mid))
            p.addQuadCurve(to: CGPoint(x: mid, y: s), control: CGPoint(x: mid, y: mid))
            p.addQuadCurve(to: CGPoint(x: 0, y: mid), control: CGPoint(x: mid, y: mid))
            p.addQuadCurve(to: CGPoint(x: mid, y: 0), control: CGPoint(x: mid, y: mid))
            p.closeSubpath()
        }
    }
}
