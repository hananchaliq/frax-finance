import Observation
import Pow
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

/// 120Hz ProMotion Finger-Tracking Spring Engine for Frax's WhatsApp-iOS-Style Liquid Glass Dock:
/// - Zero tap delay (immediate touch-down response via DragGesture(minimumDistance: 0))
/// - Continuous magnifying Liquid Glass droplet loupe following your finger smoothly across all 4 tabs
/// - Velocity-driven jelly squash & stretch + rubber-band overscroll (* 0.22) at ends
/// - Auto-pauses CADisplayLink at 0% CPU the moment springs settle
@Observable
@MainActor
final class FraxDockPhysics {
    static let tabCount: Int = 4
    private(set) var trackWidth: CGFloat = 280
    private(set) var pos: CGFloat = 0
    private(set) var morph: CGFloat = 0 // 0 = resting capsule, 1 = inflated finger-tracking glass droplet
    private(set) var squash: CGFloat = 0
    private(set) var hoveredIndex: Int? = nil
    private(set) var activeIndex: Int = 0
    private(set) var tapPopIndex: Int? = nil

    @ObservationIgnored private var posTarget: CGFloat = 0
    @ObservationIgnored private var posVel: CGFloat = 0
    @ObservationIgnored private var morphVel: CGFloat = 0
    @ObservationIgnored private var squashVel: CGFloat = 0
    @ObservationIgnored private var flightBoost: Double = 0
    @ObservationIgnored private var isPointerDown: Bool = false
    @ObservationIgnored private var isDragging: Bool = false
    @ObservationIgnored private var startX: CGFloat = 0
    @ObservationIgnored private var lastTimestamp: CFTimeInterval = 0
    @ObservationIgnored private var hasSyncedWidth = false
    @ObservationIgnored private let linkBox = FraxDisplayLinkBox()

    var tabWidth: CGFloat { max(1, trackWidth / CGFloat(Self.tabCount)) }

    var lensScaleX: CGFloat {
        let base = 1.0 + morph * 0.10
        return max(0.84, base * (1.0 + squash))
    }

    var lensScaleY: CGFloat {
        let base = 1.0 + morph * 0.14
        return max(0.82, base * (1.0 - squash * 0.34))
    }

    init(initialIndex: Int = 0) {
        activeIndex = max(0, min(Self.tabCount - 1, initialIndex))
        setupDisplayLink()
    }

    func updateTrackWidth(_ width: CGFloat) {
        guard width > 40 else { return }
        let changed = abs(width - trackWidth) > 0.5
        guard changed || !hasSyncedWidth else { return }
        trackWidth = width
        hasSyncedWidth = true
        let exact = CGFloat(activeIndex) * tabWidth
        pos = exact
        posTarget = exact
        posVel = 0
    }

    func syncExternalTab(_ idx: Int) {
        let clamped = max(0, min(Self.tabCount - 1, idx))
        guard clamped != activeIndex else { return }
        activeIndex = clamped
        if !isPointerDown {
            posTarget = CGFloat(clamped) * tabWidth
            flightBoost = 0.26
            wake()
        }
    }

    func handleDragChanged(localX: CGFloat, onHoverChange: (Int) -> Void) {
        if !isPointerDown {
            isPointerDown = true
            isDragging = false
            startX = localX
            let left = localXToPillLeft(localX)
            let pressedIdx = slotIndex(for: left)
            hoveredIndex = pressedIdx
            posTarget = left
            wake()
            return
        }

        if !isDragging && abs(localX - startX) > 3 {
            isDragging = true
        }

        let left = localXToPillLeft(localX)
        posTarget = left
        let idx = slotIndex(for: left)
        if hoveredIndex != idx {
            hoveredIndex = idx
            onHoverChange(idx)
        }
        wake()
    }

    func handleDragEnded(localX: CGFloat, onCommit: (Int) -> Void) {
        guard isPointerDown else { return }
        isPointerDown = false
        let wasDragging = isDragging
        isDragging = false

        let left = localXToPillLeft(localX)
        let targetIdx = slotIndex(for: left)
        let switched = targetIdx != activeIndex
        activeIndex = targetIdx
        hoveredIndex = nil
        posTarget = CGFloat(targetIdx) * tabWidth

        if !wasDragging {
            flightBoost = switched ? 0.26 : 0.14
            triggerPop(targetIdx)
        }
        onCommit(targetIdx)
        wake()
    }

    func cancelTouch() {
        guard isPointerDown else { return }
        isPointerDown = false
        isDragging = false
        hoveredIndex = nil
        posTarget = CGFloat(activeIndex) * tabWidth
        wake()
    }

    private func triggerPop(_ idx: Int) {
        tapPopIndex = idx
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 180_000_000)
            if self?.tapPopIndex == idx { self?.tapPopIndex = nil }
        }
    }

    private func localXToPillLeft(_ localX: CGFloat) -> CGFloat {
        let tw = tabWidth
        var desired = localX - tw / 2.0
        let maxLeft = max(0, trackWidth - tw)
        if desired < 0 { desired *= 0.22 }
        else if desired > maxLeft { desired = maxLeft + (desired - maxLeft) * 0.22 }
        return desired
    }

    private func slotIndex(for left: CGFloat) -> Int {
        let raw = Int(floor((left + tabWidth / 2.0) / tabWidth))
        return max(0, min(Self.tabCount - 1, raw))
    }

    private func setupDisplayLink() {
        guard linkBox.link == nil else { return }
        let target = FraxDisplayLinkTarget()
        target.onFrame = { [weak self] ts in
            MainActor.assumeIsolated { self?.step(ts) }
        }
        let link = CADisplayLink(target: target, selector: #selector(FraxDisplayLinkTarget.tick(_:)))
        if #available(iOS 15.0, *) {
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        }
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
        let dt = lastTimestamp == 0 ? (1.0 / 120.0) : min(0.032, max(0.004, ts - lastTimestamp))
        lastTimestamp = ts

        if flightBoost > 0 { flightBoost = max(0, flightBoost - dt) }

        // Position spring (snappier under finger, smooth glide when releasing)
        let stiff: CGFloat = isPointerDown ? 520 : 300
        let damp: CGFloat = isPointerDown ? 34 : 24
        let posForce = (posTarget - pos) * stiff - posVel * damp
        posVel += posForce * CGFloat(dt)
        pos += posVel * CGFloat(dt)

        // Inflate / deflate glass loupe morph spring
        let mTarget: CGFloat = (isPointerDown || flightBoost > 0) ? 1.0 : 0.0
        let mStiff: CGFloat = mTarget > 0.5 ? 360 : 220
        let mDamp: CGFloat = 22
        let mForce = (mTarget - morph) * mStiff - morphVel * mDamp
        morphVel += mForce * CGFloat(dt)
        morph = max(0, min(1.25, morph + morphVel * CGFloat(dt)))

        // Velocity-driven jelly squash & stretch
        let desiredSquash = min(0.22, abs(posVel) / 1450.0)
        let sForce = (desiredSquash - squash) * 320 - squashVel * 20
        squashVel += sForce * CGFloat(dt)
        squash = max(-0.08, min(0.24, squash + squashVel * CGFloat(dt)))

        let settled = !isPointerDown && flightBoost <= 0
            && abs(posTarget - pos) < 0.25 && abs(posVel) < 0.5
            && abs(mTarget - morph) < 0.01 && abs(squash) < 0.005
        if settled {
            pos = posTarget; posVel = 0; morph = 0; morphVel = 0; squash = 0; squashVel = 0
            linkBox.link?.isPaused = true
        }
    }
}

/// WhatsApp-iOS-Style Ultra-Responsive Liquid Glass Navigation Dock + Detached 24K Gold '+' FAB
struct FraxFingerTrackingLiquidDock: View {
    @Binding var selectedTab: Int
    var lainnyaOpen: Bool
    var onOpenLainnya: () -> Void
    var onOpenAddTx: () -> Void

    @State private var physics = FraxDockPhysics(initialIndex: 0)
    @GestureState private var isTouchingDock = false

    private let tabs: [(title: String, icon: String)] = [
        ("Beranda", "house.fill"),
        ("Dompet", "creditcard.fill"),
        ("Transaksi", "arrow.left.arrow.right"),
        ("Lainnya", "square.grid.2x2.fill")
    ]

    var body: some View {
        FraxGlassContainer(spacing: 10) {
            HStack(spacing: 10) {
                // Continuous 4-Tab Finger-Tracking Liquid Glass Capsule
                GeometryReader { geo in
                    let trackW = max(80, geo.size.width - 10)
                    let tabW = trackW / CGFloat(tabs.count)
                    let highlightedIdx = physics.hoveredIndex ?? (lainnyaOpen ? 3 : selectedTab)

                    ZStack(alignment: .leading) {
                        // Interactive Magnifying Liquid Glass Droplet Lens (tracks finger 120Hz!)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        FraxTheme.goldLight.opacity(0.28 + 0.14 * Double(physics.morph)),
                                        FraxTheme.gold.opacity(0.16 + 0.10 * Double(physics.morph))
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                Capsule()
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color.white.opacity(0.55), FraxTheme.goldLight.opacity(0.55), Color.white.opacity(0.15)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 0.9 + 0.5 * physics.morph
                                    )
                            )
                            .shadow(color: FraxTheme.goldLight.opacity(0.24 * Double(physics.morph)), radius: 10, x: 0, y: 2)
                            .frame(width: tabW, height: 50)
                            .scaleEffect(x: physics.lensScaleX, y: physics.lensScaleY)
                            .offset(x: 5 + physics.pos)

                        // 4 Crisp Navigation Items (Zero delay, magnifying hover pop!)
                        HStack(spacing: 0) {
                            ForEach(Array(tabs.enumerated()), id: \.offset) { idx, item in
                                let isActive = highlightedIdx == idx
                                let isHover = physics.hoveredIndex == idx
                                let isPop = physics.tapPopIndex == idx

                                VStack(spacing: 3) {
                                    Image(systemName: item.icon)
                                        .font(.system(size: 17, weight: isActive ? .bold : .medium))
                                        .scaleEffect(isPop ? 1.18 : (isHover ? 1.10 : 1.0))
                                        .animation(.spring(response: 0.22, dampingFraction: 0.62), value: isPop)
                                        .animation(.spring(response: 0.22, dampingFraction: 0.72), value: isHover)
                                    Text(item.title)
                                        .font(isActive ? FraxFont.bold(10) : FraxFont.medium(10))
                                        .lineLimit(1)
                                }
                                .foregroundStyle(isActive ? FraxTheme.goldLight : Color.white.opacity(0.62))
                                .frame(width: tabW, height: 52)
                            }
                        }
                        .padding(.horizontal, 5)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Capsule())
                    .onAppear { physics.updateTrackWidth(trackW); physics.syncExternalTab(lainnyaOpen ? 3 : selectedTab) }
                    .onChange(of: trackW) { _, nw in physics.updateTrackWidth(nw) }
                    .onChange(of: selectedTab) { _, nt in if !lainnyaOpen { physics.syncExternalTab(nt) } }
                    .onChange(of: lainnyaOpen) { _, open in physics.syncExternalTab(open ? 3 : selectedTab) }
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 0, coordinateSpace: .local)
                            .updating($isTouchingDock) { _, state, _ in state = true }
                            .onChanged { value in
                                let localX = value.location.x - 5
                                physics.handleDragChanged(localX: localX) { _ in
                                    UISelectionFeedbackGenerator().selectionChanged()
                                }
                            }
                            .onEnded { value in
                                let localX = value.location.x - 5
                                physics.handleDragEnded(localX: localX) { idx in
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                    if idx == 3 {
                                        onOpenLainnya()
                                    } else {
                                        withAnimation(.snappy(duration: 0.24)) {
                                            selectedTab = idx
                                        }
                                    }
                                }
                            }
                    )
                    .onChange(of: isTouchingDock) { _, touching in
                        if !touching { physics.cancelTouch() }
                    }
                }
                .frame(height: 60)
                .fraxNativeGlassCapsule(tint: FraxTheme.darkCard.opacity(0.92), interactive: true)
                .environment(\.colorScheme, .dark)
                .shadow(color: FraxTheme.obsidian.opacity(0.24), radius: 18, x: 0, y: 8)

                // Detached 24K Gold Liquid Glass '+' FAB (zero obstruction for finger-tracking!)
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    onOpenAddTx()
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(FraxTheme.obsidian)
                        .frame(width: 58, height: 58)
                        .fraxNativeGlassCircle(tint: FraxTheme.goldLight.opacity(0.96), interactive: true)
                        .overlay(Circle().stroke(Color.white.opacity(0.45), lineWidth: 0.8))
                        .shadow(color: FraxTheme.gold.opacity(0.32), radius: 12, x: 0, y: 6)
                }
                .buttonStyle(FraxTactileButtonStyle())
                .accessibilityLabel("Tambah Transaksi")
            }
        }
    }
}
