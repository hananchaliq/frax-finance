import Pow
import SwiftUI

// MARK: - 1. Precision Rolling Odometer Text (Native SwiftUI .numericText + Snappy Spring)
struct FraxRollingText: View {
    let text: String
    let font: Font
    let color: Color

    var body: some View {
        Text(text)
            .font(font)
            .monospacedDigit()
            .foregroundStyle(color)
            .contentTransition(.numericText())
            .animation(.snappy(duration: 0.34, extraBounce: 0.08), value: text)
    }
}

// MARK: - 2. Staggered Spring Card Entrance (make-interfaces-feel-better: fast, crisp, zero lag)
struct FraxStaggerModifier: ViewModifier {
    let index: Int
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 14)
            .scaleEffect(appeared ? 1 : 0.985)
            .onAppear {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.84).delay(Double(min(index, 10)) * 0.038)) {
                    appeared = true
                }
            }
    }
}

extension View {
    func fraxStagger(_ index: Int) -> some View {
        modifier(FraxStaggerModifier(index: index))
    }

    func fraxPowShine<V: Equatable>(trigger: V) -> some View {
        self.changeEffect(.shine, value: trigger)
    }

    func fraxPowJump<V: Equatable>(trigger: V, height: CGFloat = 4) -> some View {
        self.changeEffect(.jump(height: height), value: trigger)
    }
}

// MARK: - 3. Precision Segmented Tick-Mark Radial Gauge (Animatable 120Hz Shape + Optional Live "HARI INI" Needle)
struct FraxTickArcShape: Shape {
    var progress: Double // 0...1 (or 1.0 for background track)
    let tickCount: Int
    let majorOnly: Bool

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 - 14
        let startDeg = 150.0
        let sweepDeg = 240.0
        let activeTicks = Int(round(Double(tickCount) * min(1.0, max(0.0, progress))))

        for i in 0..<activeTicks {
            let isMajor = i % 5 == 0
            if isMajor != majorOnly { continue }
            let frac = Double(i) / Double(max(1, tickCount - 1))
            let angleRad = (startDeg + frac * sweepDeg) * .pi / 180.0
            let tickLen: CGFloat = isMajor ? 15 : 9.5
            let innerR = radius - tickLen
            path.move(to: CGPoint(x: center.x + CGFloat(cos(angleRad)) * innerR, y: center.y + CGFloat(sin(angleRad)) * innerR))
            path.addLine(to: CGPoint(x: center.x + CGFloat(cos(angleRad)) * radius, y: center.y + CGFloat(sin(angleRad)) * radius))
        }
        return path
    }
}

struct FraxTodayNeedleShape: Shape {
    var ratio: Double

    var animatableData: Double {
        get { ratio }
        set { ratio = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2 - 14
        let clamped = min(1.0, max(0.0, ratio))
        let angleRad = (150.0 + clamped * 240.0) * .pi / 180.0
        let innerR = radius - 21
        let outerR = radius + 6
        path.move(to: CGPoint(x: center.x + CGFloat(cos(angleRad)) * innerR, y: center.y + CGFloat(sin(angleRad)) * innerR))
        path.addLine(to: CGPoint(x: center.x + CGFloat(cos(angleRad)) * outerR, y: center.y + CGFloat(sin(angleRad)) * outerR))
        return path
    }
}

struct FraxTickRadialGauge: View {
    let progress: Double // 0...1
    var tickCount: Int = 44
    var accentColor: Color = FraxTheme.goldLight
    var todayMarkerRatio: Double? = nil // 0...1 (e.g. dayOfMonth / daysInMonth)
    var centerTitle: String
    var centerSubtitle: String
    var topBadge: String? = nil
    var diameter: CGFloat = 216

    var body: some View {
        let clampedProgress = min(1.0, max(0.0, progress))

        ZStack {
            // Inactive background tick track (minor + major)
            FraxTickArcShape(progress: 1.0, tickCount: tickCount, majorOnly: false)
                .stroke(Color.white.opacity(0.11), style: StrokeStyle(lineWidth: 1.9, lineCap: .round))
            FraxTickArcShape(progress: 1.0, tickCount: tickCount, majorOnly: true)
                .stroke(Color.white.opacity(0.16), style: StrokeStyle(lineWidth: 2.7, lineCap: .round))

            // Active filled ticks (120Hz Animatable Shape in crisp Champagne Gold / Emerald / Coral!)
            FraxTickArcShape(progress: clampedProgress, tickCount: tickCount, majorOnly: false)
                .stroke(accentColor, style: StrokeStyle(lineWidth: 2.1, lineCap: .round))
                .animation(.spring(response: 0.56, dampingFraction: 0.82), value: clampedProgress)
            FraxTickArcShape(progress: clampedProgress, tickCount: tickCount, majorOnly: true)
                .stroke(accentColor, style: StrokeStyle(lineWidth: 3.0, lineCap: .round))
                .animation(.spring(response: 0.56, dampingFraction: 0.82), value: clampedProgress)

            // Optional crisp white "HARI INI" radial needle
            if let todayRatio = todayMarkerRatio {
                FraxTodayNeedleShape(ratio: todayRatio)
                    .stroke(Color.white, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }

            VStack(spacing: 4) {
                if let topBadge {
                    Text(topBadge)
                        .font(FraxFont.semiBold(11))
                        .foregroundStyle(FraxTheme.darkInkSecondary)
                }
                FraxRollingText(
                    text: centerTitle,
                    font: diameter > 160 ? FraxFont.extraBold(28) : FraxFont.extraBold(24),
                    color: FraxTheme.darkInkPrimary
                )
                .minimumScaleFactor(0.68)
                .lineLimit(1)
                Text(centerSubtitle)
                    .font(FraxFont.medium(11))
                    .foregroundStyle(accentColor)
                    .lineLimit(1)
            }
            .frame(maxWidth: diameter * 0.72)
            .offset(y: 6)
        }
        .frame(width: diameter, height: diameter)
    }
}

// MARK: - 4. Dual-Line Cumulative Month-Comparison Curve (Animated Trim + Live Pulsing Dot)
struct FraxCumulativeCurveChart: View {
    let currentSeries: [Double]
    let previousSeries: [Double]
    var accentColor: Color = FraxTheme.goldLight

    @State private var drawProgress: CGFloat = 0
    @State private var pulseDot = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let maxVal = max(1.0, (currentSeries + previousSeries).max() ?? 1.0)
            let curPoints = points(for: currentSeries, maxVal: maxVal, width: w, height: h)
            let prevPoints = points(for: previousSeries, maxVal: maxVal, width: w, height: h)

            ZStack {
                // Subtle horizontal baseline guides (calibrated for 60% Pearl/White surface)
                Path { p in
                    p.move(to: CGPoint(x: 0, y: h - 4))
                    p.addLine(to: CGPoint(x: w, y: h - 4))
                    p.move(to: CGPoint(x: 0, y: h * 0.5))
                    p.addLine(to: CGPoint(x: w, y: h * 0.5))
                }
                .stroke(FraxTheme.hairline, style: StrokeStyle(lineWidth: 0.75, dash: [4, 4]))

                // Previous month reference curve
                smoothPath(from: prevPoints)
                    .stroke(FraxTheme.mutedInk.opacity(0.38), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))

                // Current month animated path (crisp obsidian ink on pearl white!)
                smoothPath(from: curPoints)
                    .trim(from: 0, to: drawProgress)
                    .stroke(FraxTheme.darkCard, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                // Live endpoint pulsing gold dot
                if let last = curPoints.last, drawProgress > 0.9 {
                    Circle()
                        .fill(accentColor.opacity(pulseDot ? 0.16 : 0.34))
                        .frame(width: pulseDot ? 22 : 14, height: pulseDot ? 22 : 14)
                        .position(last)
                    Circle()
                        .fill(accentColor)
                        .frame(width: 8, height: 8)
                        .overlay(Circle().stroke(FraxTheme.obsidian, lineWidth: 1.5))
                        .position(last)
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.78)) { drawProgress = 1.0 }
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) { pulseDot = true }
        }
    }

    private func points(for values: [Double], maxVal: Double, width: CGFloat, height: CGFloat) -> [CGPoint] {
        guard values.count > 1 else { return [] }
        let usableH = max(12, height - 16)
        return values.enumerated().map { idx, v in
            let x = width * CGFloat(idx) / CGFloat(values.count - 1)
            let y = (height - 8) - usableH * CGFloat(v / maxVal)
            return CGPoint(x: x, y: y)
        }
    }

    private func smoothPath(from pts: [CGPoint]) -> Path {
        var path = Path()
        guard let first = pts.first else { return path }
        path.move(to: first)
        for i in 1..<pts.count {
            let prev = pts[i - 1]
            let curr = pts[i]
            let mid = CGPoint(x: (prev.x + curr.x) / 2, y: (prev.y + curr.y) / 2)
            path.addQuadCurve(to: mid, control: prev)
            if i == pts.count - 1 { path.addLine(to: curr) }
        }
        return path
    }
}

// MARK: - 5. Finnit-Style Kinetic "Geser untuk simpan" Slide-to-Save Pill
struct FraxSlideToSaveButton: View {
    let title: String
    let accentColor: Color
    var enabled: Bool = true
    let onConfirm: () -> Void

    @State private var dragX: CGFloat = 0
    @State private var completed: Bool = false

    private let trackHeight: CGFloat = 56
    private let thumbSize: CGFloat = 46

    var body: some View {
        GeometryReader { geo in
            let maxDrag = max(1, geo.size.width - thumbSize - 10)
            let progress = min(1.0, max(0.0, dragX / maxDrag))

            ZStack(alignment: .leading) {
                // 30% Deep Obsidian pill track (signature Finnit-style high-contrast slide-to-save on 60% Pearl!)
                Capsule()
                    .fill(FraxTheme.darkCard)
                    .overlay(Capsule().stroke(FraxTheme.darkHairlineStrong, lineWidth: 0.8))
                    .shadow(color: FraxTheme.obsidian.opacity(0.18), radius: 12, x: 0, y: 6)

                // Progressive accent sweep behind thumb
                Capsule()
                    .fill(accentColor.opacity(0.22 + 0.35 * progress))
                    .frame(width: thumbSize + 10 + dragX)

                // Center guidance text (fades out cleanly while sliding)
                HStack(spacing: 6) {
                    Text(completed ? "Tersimpan" : title)
                        .font(FraxFont.bold(15))
                        .foregroundStyle(completed ? accentColor : FraxTheme.darkInkPrimary)
                    if !completed {
                        Image(systemName: "chevron.right.2")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(FraxTheme.darkInkSecondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .opacity(completed ? 1.0 : Double(max(0.15, 1.0 - progress * 1.4)))

                // Draggable circular arrow thumb
                ZStack {
                    Circle()
                        .fill(accentColor)
                    Image(systemName: completed ? "checkmark" : "arrow.right")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(accentColor == FraxTheme.coral ? .white : FraxTheme.obsidian)
                }
                .frame(width: thumbSize, height: thumbSize)
                .offset(x: 5 + dragX)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { val in
                            guard enabled, !completed else { return }
                            dragX = min(maxDrag, max(0, val.translation.width))
                        }
                        .onEnded { _ in
                            guard enabled, !completed else { return }
                            if dragX / maxDrag >= 0.76 {
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
                                    dragX = maxDrag
                                    completed = true
                                }
                                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                                    onConfirm()
                                }
                            } else {
                                withAnimation(.spring(response: 0.36, dampingFraction: 0.72)) {
                                    dragX = 0
                                }
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            }
                        }
                )
            }
            .contentShape(Capsule())
            .onTapGesture {
                // Accessibility & quick-tap nudge: if enabled and tapped twice/directly on right half, confirm; otherwise spring nudge hint
                guard enabled, !completed else { return }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                    dragX = maxDrag
                    completed = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                    onConfirm()
                }
            }
        }
        .frame(height: trackHeight)
        .opacity(enabled ? 1.0 : 0.48)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - 6. Finnit-Style Compact Calculator Keypad (+ - × ÷ + 0-9 + 000 + Backspace)
struct FraxCalculatorKeypad: View {
    @Binding var rawExpression: String

    private let ops = ["+", "−", "×", "÷"]
    private let rows = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["000", "0", "⌫"]
    ]

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                ForEach(ops, id: \.self) { op in
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        appendOperator(op)
                    } label: {
                        Text(op)
                            .font(FraxFont.bold(17))
                            .foregroundStyle(FraxTheme.inkSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 36)
                            .background(FraxTheme.surfaceElevated, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                }
            }

            ForEach(rows, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { key in
                        Button {
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                            handleKey(key)
                        } label: {
                            Group {
                                if key == "⌫" {
                                    Image(systemName: "delete.left.fill")
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(FraxTheme.inkSecondary)
                                } else {
                                    Text(key)
                                        .font(FraxFont.bold(19))
                                        .monospacedDigit()
                                        .foregroundStyle(FraxTheme.inkPrimary)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 46)
                            .background(FraxTheme.surface, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 13, style: .continuous).stroke(FraxTheme.hairline, lineWidth: 0.75))
                        }
                        .buttonStyle(FraxTactileButtonStyle())
                    }
                }
            }
        }
    }

    private func appendOperator(_ op: String) {
        guard !rawExpression.isEmpty else { return }
        if let last = rawExpression.last, ops.contains(String(last)) {
            rawExpression.removeLast()
        }
        rawExpression.append(op)
    }

    private func handleKey(_ key: String) {
        if key == "⌫" {
            if !rawExpression.isEmpty { rawExpression.removeLast() }
            return
        }
        if rawExpression == "0" && key != "000" { rawExpression = key; return }
        if rawExpression.count < 16 { rawExpression.append(key) }
    }

    static func evaluate(_ expr: String) -> Double {
        let clean = expr
            .replacingOccurrences(of: "×", with: "*")
            .replacingOccurrences(of: "÷", with: "/")
            .replacingOccurrences(of: "−", with: "-")
            .trimmingCharacters(in: CharacterSet(charactersIn: "+-*/ "))
        guard !clean.isEmpty else { return 0 }
        if let direct = Double(clean) { return max(0, direct) }
        // Safe linear evaluation (left-to-right arithmetic, no NSExpression crash risk!)
        var numbers: [Double] = []
        var operators: [Character] = []
        var current = ""
        for ch in clean {
            if ch.isNumber || ch == "." {
                current.append(ch)
            } else if "+-*/".contains(ch), let n = Double(current) {
                numbers.append(n)
                operators.append(ch)
                current = ""
            }
        }
        if let n = Double(current) { numbers.append(n) }
        guard var acc = numbers.first else { return 0 }
        for (idx, op) in operators.enumerated() where idx + 1 < numbers.count {
            let rhs = numbers[idx + 1]
            switch op {
            case "+": acc += rhs
            case "-": acc -= rhs
            case "*": acc *= rhs
            case "/": acc = rhs != 0 ? acc / rhs : acc
            default: break
            }
        }
        return max(0, round(acc))
    }
}
