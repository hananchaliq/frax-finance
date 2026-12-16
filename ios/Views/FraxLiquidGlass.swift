import SwiftUI

/// Tactile press button style (make-interfaces-feel-better: 0.97 scale, crisp opacity, zero layout shift)
struct FraxTactileButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.86 : 1.0)
            .animation(.easeOut(duration: 0.14), value: configuration.isPressed)
    }
}

/// Native iOS 26 GlassEffectContainer wrapper (liquid-glass-design skill: ALWAYS group sibling glass views!)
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

/// Clean Matte OLED Content Card (ui-unslop: NO muddy foggy top gradient, NO gratuitous radial glow blobs!)
/// Reserves real Liquid Glass strictly for floating interactive chrome & navigation layers.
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
    }
}

extension View {
    /// Clean Matte OLED card for content (zero AI-slop glow/fog)
    func fraxGlassCard(cornerRadius: CGFloat = 20, glow: Color? = nil, interactive: Bool = false, nativeGlass: Bool = false) -> some View {
        modifier(FraxSurfaceCardModifier(cornerRadius: cornerRadius))
    }

    /// True Native iOS 26 Liquid Glass Capsule (ONLY for floating navigation bars, floating controls & interactive toolbars!)
    @ViewBuilder
    func fraxNativeGlassCapsule(tint: Color = Color(hex: "14161C").opacity(0.65), interactive: Bool = true) -> some View {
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
                .overlay(Capsule().stroke(FraxTheme.hairlineStrong, lineWidth: 0.75))
        }
        #else
        self
            .background(.ultraThinMaterial, in: Capsule())
            .background(tint, in: Capsule())
            .overlay(Capsule().stroke(FraxTheme.hairlineStrong, lineWidth: 0.75))
        #endif
    }

    /// True Native iOS 26 Liquid Glass Circle (for floating circular toolbar controls & center '+' FAB)
    @ViewBuilder
    func fraxNativeGlassCircle(tint: Color = Color(hex: "181B22").opacity(0.65), interactive: Bool = true) -> some View {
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
                .overlay(Circle().stroke(FraxTheme.hairlineStrong, lineWidth: 0.75))
        }
        #else
        self
            .background(.ultraThinMaterial, in: Circle())
            .background(tint, in: Circle())
            .overlay(Circle().stroke(FraxTheme.hairlineStrong, lineWidth: 0.75))
        #endif
    }
}

/// Real Native Liquid Glass Circular Icon Control (44pt minimum accessible touch target!)
struct FraxGlassCircleButton: View {
    let icon: String
    var size: CGFloat = 40
    var isAccent: Bool = false
    var accessibilityLabelText: String = ""
    let action: () -> Void

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: 16, weight: isAccent ? .bold : .semibold))
                .foregroundStyle(isAccent ? FraxTheme.obsidian : FraxTheme.inkPrimary)
                .frame(width: size, height: size)
                .fraxNativeGlassCircle(
                    tint: isAccent ? FraxTheme.goldLight.opacity(0.92) : Color(hex: "181B22").opacity(0.62),
                    interactive: true
                )
        }
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Circle())
        .buttonStyle(FraxTactileButtonStyle())
        .accessibilityLabel(accessibilityLabelText.isEmpty ? icon : accessibilityLabelText)
    }
}

/// Concentric Segmented Control (outer radius 16pt = inner 12pt + 4pt padding — make-interfaces-feel-better!)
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
                        .foregroundStyle(isActive ? FraxTheme.obsidian : FraxTheme.inkSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.84)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 38)
                        .background {
                            if isActive {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(FraxTheme.goldLight)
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
    }
}
