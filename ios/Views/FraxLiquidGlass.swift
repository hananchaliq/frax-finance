import SwiftUI

/// Tactile press button style (make-interfaces-feel-better: crisp 0.97 scale, instant feel, zero lag)
struct FraxTactileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Native iOS 26 GlassEffectContainer wrapper (ALWAYS groups sibling Liquid Glass controls)
struct FraxGlassContainer<Content: View>: View {
    let spacing: CGFloat
    @ViewBuilder let content: () -> Content

    init(spacing: CGFloat = 10, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = content
    }

    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content()
            }
        } else {
            content()
        }
        #else
        content()
        #endif
    }
}

/// 60% Crisp Pure White Card Surface on Pearl Canvas (zero foggy AI slop, whisper-clean luxury elevation)
struct FraxSurfaceCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    var elevated: Bool = false

    func body(content: Content) -> some View {
        content
            .background(
                elevated ? FraxTheme.surfaceElevated : FraxTheme.surface,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(FraxTheme.hairline, lineWidth: 0.75)
            )
            .shadow(color: FraxTheme.obsidian.opacity(0.045), radius: 10, x: 0, y: 4)
    }
}

/// 30% Deep Obsidian Charcoal Anchor Card (for Hero Net Worth, Financial Forecasting, Gauges & Dark Modals)
struct FraxDarkAnchorCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        content
            .background(
                FraxTheme.darkCard,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(FraxTheme.darkHairline, lineWidth: 0.8)
            )
            .shadow(color: FraxTheme.obsidian.opacity(0.16), radius: 16, x: 0, y: 8)
    }
}

extension View {
    /// 60% Pearl/White primary content card
    func fraxGlassCard(cornerRadius: CGFloat = 20, glow: Color? = nil, interactive: Bool = false, nativeGlass: Bool = false) -> some View {
        modifier(FraxSurfaceCardModifier(cornerRadius: cornerRadius))
    }

    /// 30% Deep Obsidian Charcoal luxury anchor card
    func fraxDarkCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(FraxDarkAnchorCardModifier(cornerRadius: cornerRadius))
    }

    /// True Native iOS 26 Liquid Glass Capsule (exclusively for floating navigation & chrome controls!)
    @ViewBuilder
    func fraxNativeGlassCapsule(tint: Color = Color(hex: "14161C").opacity(0.78), interactive: Bool = true) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(
                interactive ? .regular.tint(tint).interactive() : .regular.tint(tint),
                in: .capsule
            )
        } else {
            self
                .background(.ultraThinMaterial, in: Capsule())
                .background(tint, in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 0.8))
        }
        #else
        self
            .background(.ultraThinMaterial, in: Capsule())
            .background(tint, in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 0.8))
        #endif
    }

    /// True Native iOS 26 Liquid Glass Circle (floating circular toolbar controls & detached '+' FAB)
    @ViewBuilder
    func fraxNativeGlassCircle(tint: Color = Color.white.opacity(0.86), interactive: Bool = true) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(
                interactive ? .regular.tint(tint).interactive() : .regular.tint(tint),
                in: .circle
            )
        } else {
            self
                .background(.ultraThinMaterial, in: Circle())
                .background(tint, in: Circle())
                .overlay(Circle().stroke(FraxTheme.hairline, lineWidth: 0.75))
        }
        #else
        self
            .background(.ultraThinMaterial, in: Circle())
            .background(tint, in: Circle())
            .overlay(Circle().stroke(FraxTheme.hairline, lineWidth: 0.75))
        #endif
    }
}

/// Real Native Liquid Glass Circular Icon Control (44pt minimum touch hitbox, calibrated for 60/30/20!)
struct FraxGlassCircleButton: View {
    let icon: String
    var size: CGFloat = 40
    var isAccent: Bool = false
    var onDark: Bool = false
    var accessibilityLabelText: String = ""
    let action: () -> Void

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 16, weight: isAccent ? .bold : .semibold))
                .foregroundStyle(
                    isAccent ? FraxTheme.obsidian : (onDark ? FraxTheme.darkInkPrimary : FraxTheme.inkPrimary)
                )
                .frame(width: size, height: size)
                .fraxNativeGlassCircle(
                    tint: isAccent
                        ? FraxTheme.goldLight.opacity(0.95)
                        : (onDark ? Color(hex: "1D212B").opacity(0.82) : Color.white.opacity(0.90)),
                    interactive: true
                )
                .overlay(
                    Circle().stroke(isAccent ? Color.clear : (onDark ? FraxTheme.darkHairlineStrong : FraxTheme.hairline), lineWidth: 0.75)
                )
                .shadow(color: FraxTheme.obsidian.opacity(isAccent ? 0.14 : 0.05), radius: 6, x: 0, y: 2)
        }
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Circle())
        .buttonStyle(FraxTactileButtonStyle())
        .accessibilityLabel(accessibilityLabelText.isEmpty ? icon : accessibilityLabelText)
    }
}

/// Concentric Segmented Control (60/30/20: White/Stone track + Deep Obsidian active pill with 24K Gold text!)
struct FraxGlassSegmentedControl: View {
    let items: [String]
    @Binding var selectedIndex: Int
    @Namespace private var segNS

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(items.enumerated()), id: \.offset) { idx, title in
                let isActive = selectedIndex == idx
                Button {
                    UISelectionFeedbackGenerator().selectionChanged()
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                        selectedIndex = idx
                    }
                } label: {
                    Text(title)
                        .font(isActive ? FraxFont.bold(13) : FraxFont.medium(13))
                        .foregroundStyle(isActive ? FraxTheme.goldLight : FraxTheme.inkSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.84)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 38)
                        .background {
                            if isActive {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(FraxTheme.darkCard)
                                    .matchedGeometryEffect(id: "SEG_GLIDE", in: segNS)
                            }
                        }
                }
                .buttonStyle(FraxTactileButtonStyle())
            }
        }
        .padding(4)
        .background(FraxTheme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(FraxTheme.hairline, lineWidth: 0.75))
        .shadow(color: FraxTheme.obsidian.opacity(0.04), radius: 6, x: 0, y: 2)
    }
}

/// Live Rupiah Formula Input Field: formats every keystroke immediately into "Rp 1.250.000"!
struct FraxRupiahTextField: View {
    let placeholder: String
    @Binding var text: String
    var onDark: Bool = false

    var body: some View {
        HStack(spacing: 8) {
            TextField("", text: $text, prompt: Text(placeholder).foregroundStyle(onDark ? FraxTheme.darkInkSecondary : FraxTheme.mutedInk))
                .font(FraxFont.bold(16))
                .monospacedDigit()
                .keyboardType(.numberPad)
                .foregroundStyle(onDark ? FraxTheme.darkInkPrimary : FraxTheme.inkPrimary)
                .onChange(of: text) { _, newValue in
                    let formatted = formatLiveRupiahInput(newValue)
                    if formatted != newValue {
                        text = formatted
                    }
                }

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(onDark ? FraxTheme.darkInkSecondary : FraxTheme.mutedInk)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(onDark ? FraxTheme.darkCardElevated : FraxTheme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(onDark ? FraxTheme.darkHairlineStrong : FraxTheme.hairlineStrong, lineWidth: 0.8))
    }
}
