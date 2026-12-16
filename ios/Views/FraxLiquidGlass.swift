import SwiftUI

/// Native iOS 26 Liquid Glass Container with graceful refractive glass fallback on iOS 17–25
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

/// Refractive Liquid Glass Surface Modifier (Powers every card, tile, pill & floating sheet in Frax)
struct FraxLiquidGlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 22
    var glowColor: Color? = nil
    var interactive: Bool = false
    var useNativeGlass: Bool = false

    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if useNativeGlass, #available(iOS 26.0, *) {
            content
                .background {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(FraxTheme.glassSurface.opacity(0.42))
                }
                .glassEffect(
                    interactive ? .regular.tint(FraxTheme.obsidian.opacity(0.35)).interactive() : .regular.tint(FraxTheme.obsidian.opacity(0.35)),
                    in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                )
        } else {
            fallbackGlass(content)
        }
        #else
        fallbackGlass(content)
        #endif
    }

    private func fallbackGlass(_ content: Content) -> some View {
        content
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .environment(\.colorScheme, .dark)

                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "1F222A").opacity(0.76),
                                    Color(hex: "121419").opacity(0.88)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    if let glowColor {
                        RadialGradient(
                            colors: [glowColor.opacity(0.24), Color.clear],
                            center: .topTrailing,
                            startRadius: 8,
                            endRadius: 200
                        )
                        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                    }

                    // Specular top caustic sheen
                    LinearGradient(
                        colors: [Color.white.opacity(0.11), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.22),
                                (glowColor ?? FraxTheme.goldLight).opacity(0.16),
                                Color.white.opacity(0.05)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.9
                    )
            )
            .shadow(color: .black.opacity(0.35), radius: 14, x: 0, y: 8)
    }
}

extension View {
    func fraxGlassCard(cornerRadius: CGFloat = 22, glow: Color? = nil, interactive: Bool = false, nativeGlass: Bool = false) -> some View {
        modifier(FraxLiquidGlassCardModifier(cornerRadius: cornerRadius, glowColor: glow, interactive: interactive, useNativeGlass: nativeGlass))
    }

    @ViewBuilder
    func fraxNativeGlassCapsule(tint: Color = FraxTheme.obsidian.opacity(0.5), interactive: Bool = true) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(
                interactive ? .regular.tint(tint).interactive() : .regular.tint(tint),
                in: Capsule()
            )
        } else {
            self
                .background(.ultraThinMaterial, in: Capsule())
                .background(tint, in: Capsule())
                .overlay(
                    Capsule().stroke(
                        LinearGradient(colors: [.white.opacity(0.26), FraxTheme.goldLight.opacity(0.22), .white.opacity(0.06)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 0.9
                    )
                )
        }
        #else
        self
            .background(.ultraThinMaterial, in: Capsule())
            .background(tint, in: Capsule())
            .overlay(
                Capsule().stroke(
                    LinearGradient(colors: [.white.opacity(0.26), FraxTheme.goldLight.opacity(0.22), .white.opacity(0.06)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 0.9
                )
            )
        #endif
    }
}

/// Exact Savvr-style Circular Liquid Glass Icon Button (Top bar 5 actions & header '+')
struct FraxGlassCircleButton: View {
    let icon: String
    var size: CGFloat = 38
    var isAccent: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: size * 0.44, weight: isAccent ? .bold : .semibold))
                .foregroundStyle(isAccent ? FraxTheme.obsidian : Color.white.opacity(0.88))
                .frame(width: size, height: size)
                .background {
                    if isAccent {
                        Circle()
                            .fill(LinearGradient(colors: [FraxTheme.goldGlow, FraxTheme.goldLight, FraxTheme.gold], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .shadow(color: FraxTheme.goldLight.opacity(0.45), radius: 10, y: 2)
                    } else {
                        Circle()
                            .fill(Color(hex: "1C1F26").opacity(0.82))
                    }
                }
                .overlay(
                    Circle().stroke(
                        isAccent ? Color.white.opacity(0.45) : Color.white.opacity(0.14),
                        lineWidth: 0.85
                    )
                )
        }
        .buttonStyle(.plain)
    }
}

/// Exact Savvr-style Top 3-Segment / 2-Segment Liquid Glass Switcher with spring glide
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
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                        selectedIndex = idx
                    }
                } label: {
                    Text(title)
                        .font(isActive ? FraxFont.bold(13) : FraxFont.medium(13))
                        .foregroundStyle(isActive ? FraxTheme.obsidian : FraxTheme.inkSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background {
                            if isActive {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(LinearGradient(colors: [FraxTheme.goldGlow, FraxTheme.goldLight], startPoint: .top, endPoint: .bottom))
                                    .matchedGeometryEffect(id: "SEG_GLIDE", in: segNS)
                                    .shadow(color: FraxTheme.goldLight.opacity(0.32), radius: 8, y: 2)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .fraxGlassCard(cornerRadius: 18)
    }
}
