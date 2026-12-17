import Observation
import QuartzCore
import SwiftUI

private final class FraxDisplayLinkTarget: NSObject {
    var onFrame: ((CFTimeInterval) -> Void)?
    @objc func tick(_ link: CADisplayLink) { onFrame?(link.timestamp) }
}

private final class FraxDisplayLinkBox {
    var link: CADisplayLink?
    var target: FraxDisplayLinkTarget?
    deinit { link?.invalidate() }
}

/// Hardware-Adaptive 60/120fps ProMotion Spring Engine for Frax's 5-Slot Floating Obsidian Pill Dock
/// - Matches Video 1's iconic symmetrical 5-icon floating pill (`Beranda` · `Dompet` · `+` Gold · `Transaksi` · `Lainnya`)
/// - Auto-scales between true 120Hz ProMotion & silky 60Hz, and pauses CADisplayLink at 0% CPU once settled!
@Observable
@MainActor
final class FraxDockPhysics {
    static let slotCount: Int = 5
    private(set) var trackWidth: CGFloat = 310
    private(set) var pos: CGFloat = 0
    private(set) var squash: CGFloat = 0
    private(set) var activeSlot: Int = 0 // 0=Beranda, 1=Dompet, 3=Transaksi, 4=Lainnya (slot 2 is center Gold '+')

    @ObservationIgnored private var posTarget: CGFloat = 0
    @ObservationIgnored private var posVel: CGFloat = 0
    @ObservationIgnored private var squashVel: CGFloat = 0
    @ObservationIgnored private var lastTimestamp: CFTimeInterval = 0
    @ObservationIgnored private var hasSyncedWidth = false
    @ObservationIgnored private let linkBox = FraxDisplayLinkBox()

    var slotWidth: CGFloat { max(1, trackWidth / CGFloat(Self.slotCount)) }

    init(initialSlot: Int = 0) {
        activeSlot = initialSlot
        setupDisplayLink()
    }

    func updateTrackWidth(_ width: CGFloat) {
        guard width > 80 else { return }
        let changed = abs(width - trackWidth) > 0.5
        guard changed || !hasSyncedWidth else { return }
        trackWidth = width
        hasSyncedWidth = true
        let exact = CGFloat(activeSlot) * slotWidth
        pos = exact
        posTarget = exact
        posVel = 0
    }

    func moveToSlot(_ slot: Int) {
        guard slot != 2 else { return }
        let clamped = max(0, min(Self.slotCount - 1, slot))
        activeSlot = clamped
        posTarget = CGFloat(clamped) * slotWidth
        wake()
    }

    private func setupDisplayLink() {
        guard linkBox.link == nil else { return }
        let target = FraxDisplayLinkTarget()
        target.onFrame = { [weak self] ts in
            MainActor.assumeIsolated { self?.step(ts) }
        }
        let link = CADisplayLink(target: target, selector: #selector(FraxDisplayLinkTarget.tick(_:)))
        link.preferredFrameRateRange = FraxPerformanceEngine.preferredFrameRateRange
        link.isPaused = true
        link.add(to: .main, forMode: .common)
        linkBox.target = target
        linkBox.link = link
    }

    private func wake() {
        lastTimestamp = 0
        linkBox.link?.isPaused = false
    }

    private func step(_ ts: CFTimeInterval) {
        let dt = lastTimestamp == 0 ? FraxPerformanceEngine.frameInterval : min(0.032, max(0.004, ts - lastTimestamp))
        lastTimestamp = ts

        let posForce = (posTarget - pos) * 380 - posVel * 28
        posVel += posForce * CGFloat(dt)
        pos += posVel * CGFloat(dt)

        let desiredSquash = min(0.18, abs(posVel) / 1600.0)
        let sForce = (desiredSquash - squash) * 320 - squashVel * 22
        squashVel += sForce * CGFloat(dt)
        squash = max(-0.04, min(0.18, squash + squashVel * CGFloat(dt)))

        let settled = abs(posTarget - pos) < 0.2 && abs(posVel) < 0.4 && abs(squash) < 0.004
        if settled {
            pos = posTarget; posVel = 0; squash = 0; squashVel = 0
            linkBox.link?.isPaused = true
        }
    }
}

/// Video 1 Signature 5-Slot Floating Obsidian Pill Dock with Centered 24K Champagne Gold '+' Action!
struct FraxFingerTrackingLiquidDock: View {
    @Binding var selectedTab: Int // 0=Beranda, 1=Dompet, 2=Transaksi
    var lainnyaOpen: Bool
    var onOpenLainnya: () -> Void
    var onOpenAddTx: () -> Void

    @State private var physics = FraxDockPhysics(initialSlot: 0)

    private var currentSlot: Int {
        if lainnyaOpen { return 4 }
        switch selectedTab {
        case 0: return 0
        case 1: return 1
        default: return 3
        }
    }

    var body: some View {
        GeometryReader { geo in
            let pad: CGFloat = 6
            let trackW = max(120, geo.size.width - pad * 2)
            let slotW = trackW / 5.0

            ZStack(alignment: .leading) {
                // Crisp Pure-White Sliding Pill Highlight Behind Active Icon (Exact Video 1 Contrast!)
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white)
                    .frame(width: max(46, slotW - 4), height: 46)
                    .scaleEffect(x: 1.0 + physics.squash, y: 1.0 - physics.squash * 0.25)
                    .offset(x: pad + physics.pos + 2)
                    .shadow(color: Color.black.opacity(0.18), radius: 6, y: 2)

                HStack(spacing: 0) {
                    dockIconButton(slot: 0, symbol: "house.fill", label: "Beranda", active: currentSlot == 0) {
                        selectTab(0)
                    }
                    .frame(width: slotW)

                    dockIconButton(slot: 1, symbol: "wallet.bifold.fill", label: "Dompet", active: currentSlot == 1) {
                        selectTab(1)
                    }
                    .frame(width: slotW)

                    // Center Iconic 24K Champagne Gold '+' Circle!
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        onOpenAddTx()
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundStyle(FraxTheme.obsidian)
                            .frame(width: 48, height: 48)
                            .background(FraxTheme.goldLight, in: Circle())
                            .shadow(color: FraxTheme.goldLight.opacity(0.32), radius: 8, y: 2)
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .frame(width: slotW)
                    .accessibilityLabel("Catat Transaksi")

                    dockIconButton(slot: 3, symbol: "chart.pie.fill", label: "Transaksi", active: currentSlot == 3) {
                        selectTab(2)
                    }
                    .frame(width: slotW)

                    dockIconButton(slot: 4, symbol: "square.grid.2x2.fill", label: "Lainnya", active: currentSlot == 4) {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onOpenLainnya()
                    }
                    .frame(width: slotW)
                }
                .padding(.horizontal, pad)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                physics.updateTrackWidth(trackW)
                physics.moveToSlot(currentSlot)
            }
            .onChange(of: trackW) { _, nw in physics.updateTrackWidth(nw) }
            .onChange(of: currentSlot) { _, ns in physics.moveToSlot(ns) }
        }
        .frame(maxWidth: 332)
        .frame(height: 60)
        .background(Color(hex: "111318").opacity(0.96), in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.10), lineWidth: 0.75))
        .shadow(color: Color.black.opacity(0.28), radius: 20, x: 0, y: 10)
    }

    private func selectTab(_ tab: Int) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.snappy(duration: 0.24)) {
            selectedTab = tab
        }
    }

    private func dockIconButton(slot: Int, symbol: String, label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: active ? .semibold : .medium))
                .foregroundStyle(active ? FraxTheme.obsidian : Color.white.opacity(0.62))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
