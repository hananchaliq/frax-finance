import QuartzCore
import SwiftUI

/// Frax v15.0 Original Asymmetric Dual-Island Liquid Glass Navigation (`FraxFingerTrackingLiquidDock`)
/// - 100% Original Frax Architectural Silhouette (NOT a 5-circle SAVVR clone!)
/// - Left Sculpted Obsidian Frosted Rail: 4 tabs (`Beranda`, `Dompet`, `Mutasi`, `Ruang`) with fluid 120fps
///   expanding Warm-Ivory/Gold active capsule + live finger-drag scrubbing across all 4 tabs!
/// - Right Detached Sculpted 24K Champagne Gold Squircle Action Key (`+`) for effortless one-handed thumb reach!
struct FraxFingerTrackingLiquidDock: View {
    @Binding var selectedTab: Int // 0=Beranda, 1=Dompet, 2=Mutasi/Transaksi
    var lainnyaOpen: Bool
    var onOpenLainnya: () -> Void
    var onOpenAddTx: () -> Void

    @Namespace private var pillNamespace
    @State private var dragHoverIndex: Int? = nil

    private struct DockItem: Identifiable {
        let id: Int
        let title: String
        let icon: String
    }

    private let items: [DockItem] = [
        DockItem(id: 0, title: "Beranda", icon: "square.grid.2x2.fill"),
        DockItem(id: 1, title: "Dompet", icon: "creditcard.fill"),
        DockItem(id: 2, title: "Mutasi", icon: "arrow.left.arrow.right"),
        DockItem(id: 3, title: "Ruang", icon: "sparkles")
    ]

    private var activeIndex: Int {
        if let hover = dragHoverIndex { return hover }
        if lainnyaOpen { return 3 }
        return min(2, max(0, selectedTab))
    }

    var body: some View {
        HStack(spacing: 10) {
            // LEFT ISLAND: Sculpted Obsidian Expanding Pill Rail (4 Tabs + Finger-Scrub!)
            GeometryReader { geo in
                HStack(spacing: 4) {
                    ForEach(items) { item in
                        let active = activeIndex == item.id
                        Button {
                            triggerIndex(item.id)
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: item.icon)
                                    .font(.system(size: 16, weight: active ? .bold : .semibold))
                                if active {
                                    Text(item.title)
                                        .font(FraxFont.displaySemi(12.5))
                                        .lineLimit(1)
                                        .transition(.opacity.combined(with: .scale(scale: 0.88)))
                                }
                            }
                            .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.60))
                            .frame(maxWidth: active ? .infinity : 50, maxHeight: .infinity)
                            .padding(.horizontal, active ? 13 : 0)
                            .background {
                                if active {
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.white, Color(hex: "F8F5EC")],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .matchedGeometryEffect(id: "frax_active_pill", in: pillNamespace)
                                        .shadow(color: Color.black.opacity(0.22), radius: 8, y: 2)
                                }
                            }
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(item.title)
                    }
                }
                .padding(5)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .simultaneousGesture(
                    DragGesture(minimumDistance: 10)
                        .onChanged { val in
                            let ratio = min(0.999, max(0, val.location.x / max(1, geo.size.width)))
                            let idx = Int(ratio * 4.0)
                            if dragHoverIndex != idx {
                                UISelectionFeedbackGenerator().selectionChanged()
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.82)) {
                                    dragHoverIndex = idx
                                }
                            }
                        }
                        .onEnded { _ in
                            if let idx = dragHoverIndex {
                                triggerIndex(idx)
                            }
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.84)) {
                                dragHoverIndex = nil
                            }
                        }
                )
            }
            .frame(height: 58)
            .background(Color(hex: "111319").opacity(0.96), in: Capsule())
            .overlay(
                Capsule().stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.18), FraxTheme.goldLight.opacity(0.18), Color.white.opacity(0.06)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.85
                )
            )
            .shadow(color: Color.black.opacity(0.30), radius: 20, x: 0, y: 10)

            // RIGHT DETACHED ISLAND: Sculpted 24K Champagne Gold Squircle Action Key (`+`)!
            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                onOpenAddTx()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 21, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [FraxTheme.goldGlow, FraxTheme.goldLight, FraxTheme.gold],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: 21, style: .continuous)
                        .stroke(Color.white.opacity(0.55), lineWidth: 0.85)
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(FraxTheme.obsidian)
                }
                .frame(width: 58, height: 58)
                .shadow(color: FraxTheme.gold.opacity(0.38), radius: 14, x: 0, y: 6)
            }
            .buttonStyle(FraxTactileButtonStyle())
            .accessibilityLabel("Catat Transaksi")
        }
        .animation(.spring(response: 0.34, dampingFraction: 0.82), value: activeIndex)
    }

    private func triggerIndex(_ idx: Int) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        if idx == 3 {
            onOpenLainnya()
        } else {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) {
                selectedTab = idx
            }
        }
    }
}
