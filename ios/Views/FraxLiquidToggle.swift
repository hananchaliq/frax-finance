import SwiftUI

/// Custom iOS Liquid Glass On/Off Switch:
/// When pressed or toggled, the thumb stretches into an elongated liquid-glass droplet with gold specular shimmer.
struct FraxLiquidToggle: View {
    @Binding var isOn: Bool
    @State private var isPressed: Bool = false

    var body: some View {
        ZStack(alignment: isOn ? .trailing : .leading) {
            Capsule()
                .fill(
                    isOn
                    ? LinearGradient(colors: [FraxTheme.gold, FraxTheme.goldLight], startPoint: .leading, endPoint: .trailing)
                    : LinearGradient(colors: [Color.black.opacity(0.14), Color.black.opacity(0.08)], startPoint: .leading, endPoint: .trailing)
                )
                .frame(width: 56, height: 32)
                .overlay(
                    Capsule()
                        .stroke(isOn ? FraxTheme.goldLight.opacity(0.8) : Color.black.opacity(0.12), lineWidth: 1)
                )

            // Liquid glass droplet thumb
            Capsule()
                .fill(isPressed ? AnyShapeStyle(.ultraThinMaterial) : AnyShapeStyle(Color.white))
                .frame(width: isPressed ? 34 : 26, height: isPressed ? 28 : 26)
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.85), lineWidth: isPressed ? 1.5 : 0.5)
                )
                .shadow(color: Color.black.opacity(0.22), radius: isPressed ? 8 : 4, x: 0, y: 2)
                .padding(.horizontal, 3)
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.68), value: isOn)
        .animation(.spring(response: 0.25, dampingFraction: 0.65), value: isPressed)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isPressed { isPressed = true }
                }
                .onEnded { _ in
                    isPressed = false
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    isOn.toggle()
                }
        )
    }
}
