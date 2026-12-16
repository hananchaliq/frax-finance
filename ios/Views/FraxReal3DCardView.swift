import CoreMotion
import SceneKit
import SwiftUI
import UIKit

/// True Hardware-Accelerated Native Apple SceneKit PBR 3D Physical Bank Card!
/// - Solid procedural rounded-rectangle 3D prism mesh (ISO-7810 ratio 3.44 × 2.16 × 0.185)
/// - Exact 0...1 front & non-mirrored back UV mapping — ZERO distortion, ZERO glare hotspot, ZERO resize jump!
/// - Gleaming CNC-milled Brushed 24K Gold PBR metallic side walls & beveled rim (unmistakably thick solid 3D!)
/// - Non-zero initial Metal frame + immediate `isPlaying = true` so cold-launch Welcome screen ALWAYS renders on frame 0!
/// - Real CoreMotion iPhone gyroscope parallax + interactive finger 3D orbit + silky 180° physical flip + 360° swap flourish!
struct FraxReal3DCardView<Front: View, Back: View>: UIViewRepresentable {
    let frontView: Front
    let backView: Back
    let renderKey: String
    @Binding var isFlipped: Bool
    var initialPitch: Float = -0.15   // ~ -8.5° showcases solid bottom 24K gold chamfer edge!
    var initialYaw: Float = 0.30      // ~ +17° showcases solid side 24K gold extruded metallic thickness immediately!
    var edgeColorHex: String = "E6C674"
    var enableGyro: Bool = true
    var onTapCard: (() -> Void)? = nil
    var onSwipeSwitch: ((Int) -> Void)? = nil // +1 next, -1 prev

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    func makeUIView(context: Context) -> SCNView {
        // Explicit non-zero initial frame + FraxSafeSCNView ensures CAMetalLayer creates its drawable immediately even on cold launch!
        let scnView = FraxSafeSCNView(frame: CGRect(x: 0, y: 0, width: 390, height: 268))
        scnView.backgroundColor = .clear
        scnView.isOpaque = false
        scnView.layer.isOpaque = false
        scnView.antialiasingMode = .multisampling4X
        scnView.allowsCameraControl = false
        scnView.autoenablesDefaultLighting = false
        scnView.preferredFramesPerSecond = 120
        scnView.rendersContinuously = true
        scnView.isPlaying = true

        let scene = SCNScene()
        scene.background.contents = UIColor.clear

        // Balanced Studio Softbox Reflection Map (velvety satin highlights, ZERO harsh sun-blob glare!)
        scene.lightingEnvironment.contents = Self.makeStudioEnvMap()
        scene.lightingEnvironment.intensity = 0.85

        // Precision Perspective Camera (tuned so 3.44×2.16 card renders bold ~322×203pt with ZERO mid-flip clip!)
        let cameraNode = SCNNode()
        let camera = SCNCamera()
        camera.fieldOfView = 30
        camera.projectionDirection = .vertical
        camera.zNear = 0.1
        camera.zFar = 50
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, 5.48)
        scene.rootNode.addChildNode(cameraNode)

        // 3-Point Luxury Studio Lighting (off-axis key eliminates white glare hotspot; warm gold rim lights extruded edge!)
        let keyLight = SCNNode()
        keyLight.light = SCNLight()
        keyLight.light?.type = .directional
        keyLight.light?.intensity = 680
        keyLight.light?.color = UIColor(red: 1.0, green: 0.98, blue: 0.95, alpha: 1.0)
        keyLight.eulerAngles = SCNVector3(-0.72, 0.85, 0)
        scene.rootNode.addChildNode(keyLight)

        let rimLight = SCNNode()
        rimLight.light = SCNLight()
        rimLight.light?.type = .directional
        rimLight.light?.intensity = 1250
        rimLight.light?.color = UIColor(red: 1.0, green: 0.90, blue: 0.64, alpha: 1.0)
        rimLight.eulerAngles = SCNVector3(0.32, -1.15, 0)
        scene.rootNode.addChildNode(rimLight)

        let fillLight = SCNNode()
        fillLight.light = SCNLight()
        fillLight.light?.type = .ambient
        fillLight.light?.intensity = 680
        fillLight.light?.color = UIColor.white
        scene.rootNode.addChildNode(fillLight)

        // Build Solid 3D Extruded Rounded Bank Card Mesh
        let (cardGeo, frontMat, backMat, edgeMat) = Self.buildSolid3DCardGeometry(edgeHex: edgeColorHex)
        let cardNode = SCNNode(geometry: cardGeo)
        cardNode.eulerAngles = SCNVector3(initialPitch, initialYaw + (isFlipped ? .pi : 0), 0)

        // Subtle continuous floating levitation breath (luxury physical presence)
        let floatUp = SCNAction.moveBy(x: 0, y: 0.045, z: 0, duration: 1.85)
        floatUp.timingMode = .easeInEaseOut
        let floatDown = floatUp.reversed()
        cardNode.runAction(.repeatForever(.sequence([floatUp, floatDown])), forKey: "levitate")

        scene.rootNode.addChildNode(cardNode)
        scnView.scene = scene

        context.coordinator.scnView = scnView
        context.coordinator.cardNode = cardNode
        context.coordinator.frontMat = frontMat
        context.coordinator.backMat = backMat
        context.coordinator.edgeMat = edgeMat
        context.coordinator.lastFlipped = isFlipped
        context.coordinator.lastRenderKey = ""

        // Native UIKit Gestures (Zero Ghost Touches + Silky 3D Orbit + Crisp Swipe & Tap!)
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        pan.maximumNumberOfTouches = 1
        scnView.addGestureRecognizer(tap)
        scnView.addGestureRecognizer(pan)

        context.coordinator.bakeTextures(front: frontView, back: backView, key: renderKey, animateSwap: false)
        if enableGyro {
            context.coordinator.startGyroscope()
        }

        // Guarantee crisp first-frame Metal render right after SwiftUI finishes cold-launch layout pass!
        DispatchQueue.main.async {
            scnView.isPlaying = true
            scnView.setNeedsDisplay()
        }

        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.parent = self
        if !uiView.isPlaying { uiView.isPlaying = true }
        if context.coordinator.lastRenderKey != renderKey {
            context.coordinator.bakeTextures(front: frontView, back: backView, key: renderKey, animateSwap: true)
        }
        if context.coordinator.lastFlipped != isFlipped {
            context.coordinator.lastFlipped = isFlipped
            context.coordinator.animateFlip(toFlipped: isFlipped)
        }
    }

    static func dismantleUIView(_ uiView: SCNView, coordinator: Coordinator) {
        coordinator.stopGyroscope()
    }

    // MARK: - Procedural Solid 3D Extruded Rounded-Rectangle Prism Mesh (Exact Front/Back UV + CNC Brushed 24K Gold Side Wall!)
    private static func buildSolid3DCardGeometry(edgeHex: String) -> (SCNGeometry, SCNMaterial, SCNMaterial, SCNMaterial) {
        let W: Float = 3.44
        let H: Float = 2.16
        let D: Float = 0.185 // Bold solid CNC-milled metal bullion slab thickness — unmistakably 3D!
        let R: Float = 0.21
        let halfW = W / 2
        let halfH = H / 2
        let halfD = D / 2
        let segsPerCorner = 12

        // Generate 48 smooth CCW perimeter points
        var perimeter: [(Float, Float)] = []
        let corners: [(Float, Float, Float, Float)] = [
            (halfW - R,  halfH - R, 0, .pi / 2),
            (-halfW + R, halfH - R, .pi / 2, .pi),
            (-halfW + R, -halfH + R, .pi, 3 * .pi / 2),
            (halfW - R,  -halfH + R, 3 * .pi / 2, 2 * .pi)
        ]
        for (cx, cy, a0, a1) in corners {
            for s in 0..<segsPerCorner {
                let t = Float(s) / Float(segsPerCorner)
                let ang = a0 + (a1 - a0) * t
                perimeter.append((cx + cos(ang) * R, cy + sin(ang) * R))
            }
        }
        let N = perimeter.count

        var positions: [SCNVector3] = []
        var normals: [SCNVector3] = []
        var uvs: [CGPoint] = []

        // 1. FRONT FACE (+Z)
        let frontCenterIdx = Int32(positions.count)
        positions.append(SCNVector3(0, 0, halfD))
        normals.append(SCNVector3(0, 0, 1))
        uvs.append(CGPoint(x: 0.5, y: 0.5))

        let frontRingStart = Int32(positions.count)
        for (px, py) in perimeter {
            positions.append(SCNVector3(px, py, halfD))
            normals.append(SCNVector3(0, 0, 1))
            let u = CGFloat((px + halfW) / W)
            let v = CGFloat(1.0 - (py + halfH) / H)
            uvs.append(CGPoint(x: u, y: v))
        }
        var frontIndices: [Int32] = []
        for i in 0..<N {
            let i0 = frontRingStart + Int32(i)
            let i1 = frontRingStart + Int32((i + 1) % N)
            frontIndices.append(contentsOf: [frontCenterIdx, i0, i1])
        }

        // 2. BACK FACE (-Z, non-mirrored UVs so reading when flipped 180° is 100% left-to-right!)
        let backCenterIdx = Int32(positions.count)
        positions.append(SCNVector3(0, 0, -halfD))
        normals.append(SCNVector3(0, 0, -1))
        uvs.append(CGPoint(x: 0.5, y: 0.5))

        let backRingStart = Int32(positions.count)
        for (px, py) in perimeter {
            positions.append(SCNVector3(px, py, -halfD))
            normals.append(SCNVector3(0, 0, -1))
            let u = CGFloat(1.0 - (px + halfW) / W)
            let v = CGFloat(1.0 - (py + halfH) / H)
            uvs.append(CGPoint(x: u, y: v))
        }
        var backIndices: [Int32] = []
        for i in 0..<N {
            let i0 = backRingStart + Int32(i)
            let i1 = backRingStart + Int32((i + 1) % N)
            backIndices.append(contentsOf: [backCenterIdx, i1, i0])
        }

        // 3. EXTRUDED SOLID CNC-MILLED METALLIC SIDE WALL (48 quads around full perimeter + smooth rounded corners!)
        var sideIndices: [Int32] = []
        for i in 0..<N {
            let (x0, y0) = perimeter[i]
            let (x1, y1) = perimeter[(i + 1) % N]
            let ex = x1 - x0
            let ey = y1 - y0
            let len = max(0.0001, sqrt(ex * ex + ey * ey))
            let n = SCNVector3(ey / len, -ex / len, 0)

            let base = Int32(positions.count)
            positions.append(SCNVector3(x0, y0, halfD))
            positions.append(SCNVector3(x1, y1, halfD))
            positions.append(SCNVector3(x1, y1, -halfD))
            positions.append(SCNVector3(x0, y0, -halfD))
            for _ in 0..<4 { normals.append(n) }
            let u0 = CGFloat(i) / CGFloat(N)
            let u1 = CGFloat(i + 1) / CGFloat(N)
            uvs.append(contentsOf: [CGPoint(x: u0, y: 0), CGPoint(x: u1, y: 0), CGPoint(x: u1, y: 1), CGPoint(x: u0, y: 1)])

            sideIndices.append(contentsOf: [base, base + 3, base + 2, base, base + 2, base + 1])
        }

        let posSource = SCNGeometrySource(vertices: positions)
        let normSource = SCNGeometrySource(normals: normals)
        let uvSource = SCNGeometrySource(textureCoordinates: uvs)

        let frontEl = SCNGeometryElement(indices: frontIndices, primitiveType: .triangles)
        let backEl = SCNGeometryElement(indices: backIndices, primitiveType: .triangles)
        let sideEl = SCNGeometryElement(indices: sideIndices, primitiveType: .triangles)

        let geo = SCNGeometry(sources: [posSource, normSource, uvSource], elements: [frontEl, backEl, sideEl])

        // Satin-Matte Luxury Card Face PBR Material — 100% rich vibrant colors, ZERO white sun-glare hotspot!
        let frontMat = SCNMaterial()
        frontMat.lightingModel = .physicallyBased
        frontMat.metalness.contents = 0.04
        frontMat.roughness.contents = 0.58
        frontMat.clearCoat.contents = 0.18
        frontMat.clearCoatRoughness.contents = 0.55
        frontMat.emission.intensity = 0.24
        frontMat.isDoubleSided = false

        let backMat = SCNMaterial()
        backMat.lightingModel = .physicallyBased
        backMat.metalness.contents = 0.04
        backMat.roughness.contents = 0.60
        backMat.clearCoat.contents = 0.15
        backMat.clearCoatRoughness.contents = 0.55
        backMat.emission.intensity = 0.24
        backMat.isDoubleSided = false

        // Gleaming Brushed 24K Champagne Gold Extruded Solid Side Rim!
        let brushedGoldImg = Self.makeBrushedGoldEdgeTexture(edgeHex: edgeHex)
        let edgeMat = SCNMaterial()
        edgeMat.lightingModel = .physicallyBased
        edgeMat.diffuse.contents = brushedGoldImg
        edgeMat.emission.contents = brushedGoldImg
        edgeMat.emission.intensity = 0.52
        edgeMat.metalness.contents = 0.88
        edgeMat.roughness.contents = 0.20
        edgeMat.isDoubleSided = false

        geo.materials = [frontMat, backMat, edgeMat]
        return (geo, frontMat, backMat, edgeMat)
    }

    /// Generates a bright micro-brushed 24K Champagne Gold metallic rim texture with top & bottom CNC chamfer highlight bevels!
    private static func makeBrushedGoldEdgeTexture(edgeHex: String) -> UIImage {
        let size = CGSize(width: 512, height: 64)
        let baseColor = UIColor(Color(hex: edgeHex))
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let colors = [
                UIColor(red: 1.0, green: 0.97, blue: 0.86, alpha: 1.0).cgColor, // Top specular chamfer bevel
                baseColor.cgColor,
                UIColor(red: 0.72, green: 0.55, blue: 0.22, alpha: 1.0).cgColor, // Brushed core groove
                UIColor(red: 0.98, green: 0.88, blue: 0.60, alpha: 1.0).cgColor, // Center gold gleam
                baseColor.cgColor,
                UIColor(red: 1.0, green: 0.96, blue: 0.84, alpha: 1.0).cgColor  // Bottom specular chamfer bevel
            ]
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 0.14, 0.42, 0.58, 0.86, 1.0]) {
                cg.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
            }
            cg.setStrokeColor(UIColor.white.withAlphaComponent(0.22).cgColor)
            cg.setLineWidth(1.0)
            for y in stride(from: CGFloat(8), to: size.height - 6, by: 5) {
                cg.move(to: CGPoint(x: 0, y: y))
                cg.addLine(to: CGPoint(x: size.width, y: y))
            }
            cg.strokePath()
        }
    }

    /// Smooth diffused studio environment gradient (eliminates sharp white spotlight artifacts!)
    private static func makeStudioEnvMap() -> UIImage {
        let size = CGSize(width: 256, height: 128)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cg = ctx.cgContext
            let colors = [
                UIColor(red: 0.24, green: 0.25, blue: 0.30, alpha: 1).cgColor,
                UIColor(red: 0.68, green: 0.64, blue: 0.54, alpha: 1).cgColor,
                UIColor(red: 0.32, green: 0.34, blue: 0.40, alpha: 1).cgColor,
                UIColor(red: 0.76, green: 0.72, blue: 0.62, alpha: 1).cgColor,
                UIColor(red: 0.20, green: 0.22, blue: 0.28, alpha: 1).cgColor
            ]
            if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 0.25, 0.5, 0.78, 1.0]) {
                cg.drawLinearGradient(grad, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            }
        }
    }

    // MARK: - Coordinator (3x Texture Baker + Native 3D Finger Orbit + CoreMotion Gyroscope!)
    @MainActor
    final class Coordinator: NSObject {
        var parent: FraxReal3DCardView
        weak var scnView: SCNView?
        weak var cardNode: SCNNode?
        var frontMat: SCNMaterial?
        var backMat: SCNMaterial?
        var edgeMat: SCNMaterial?
        var lastRenderKey: String = ""
        var lastFlipped: Bool = false

        private var userYaw: Float = 0
        private var userPitch: Float = 0
        private var gyroYaw: Float = 0
        private var gyroPitch: Float = 0
        private var isPanning: Bool = false
        private let motionManager = CMMotionManager()

        init(parent: FraxReal3DCardView) {
            self.parent = parent
        }

        func bakeTextures(front: Front, back: Back, key: String, animateSwap: Bool) {
            lastRenderKey = key
            let renderSize = CGSize(width: 344, height: 216)

            let frontRenderer = ImageRenderer(content: front.frame(width: renderSize.width, height: renderSize.height))
            frontRenderer.scale = 3.0
            if let fImg = frontRenderer.uiImage {
                frontMat?.diffuse.contents = fImg
                frontMat?.emission.contents = fImg
            }

            let backRenderer = ImageRenderer(content: back.frame(width: renderSize.width, height: renderSize.height))
            backRenderer.scale = 3.0
            if let bImg = backRenderer.uiImage {
                backMat?.diffuse.contents = bImg
                backMat?.emission.contents = bImg
            }

            if animateSwap, let node = cardNode {
                // Smooth 360° physical 3D flourish when switching bank cards!
                let pitch = parent.initialPitch
                let baseY = parent.initialYaw + (lastFlipped ? Float.pi : 0)
                let pullBack = SCNAction.moveBy(x: 0, y: 0, z: -0.35, duration: 0.20)
                pullBack.timingMode = .easeOut
                let pushFront = SCNAction.moveBy(x: 0, y: 0, z: 0.35, duration: 0.28)
                pushFront.timingMode = .easeOut
                let depthArc = SCNAction.sequence([pullBack, pushFront])

                let spin = SCNAction.rotateTo(x: CGFloat(pitch), y: CGFloat(baseY + .pi * 2), z: 0, duration: 0.48, usesShortestUnitArc: false)
                spin.timingMode = .easeOut
                let reset = SCNAction.run { n in
                    n.eulerAngles = SCNVector3(pitch, baseY, 0)
                }
                node.runAction(.group([depthArc, .sequence([spin, reset])]), forKey: "swap")
            }
        }

        func animateFlip(toFlipped: Bool) {
            guard let node = cardNode else { return }
            let pitch = parent.initialPitch
            let targetY = parent.initialYaw + (toFlipped ? Float.pi : 0)
            let pullBack = SCNAction.moveBy(x: 0, y: 0, z: -0.42, duration: 0.24)
            pullBack.timingMode = .easeOut
            let pushFront = SCNAction.moveBy(x: 0, y: 0, z: 0.42, duration: 0.30)
            pushFront.timingMode = .easeInEaseOut
            let rot = SCNAction.rotateTo(x: CGFloat(pitch), y: CGFloat(targetY), z: 0, duration: 0.54, usesShortestUnitArc: false)
            rot.timingMode = .easeInEaseOut
            node.runAction(.group([.sequence([pullBack, pushFront]), rot]), forKey: "flip")
        }

        @objc func handleTap(_ gr: UITapGestureRecognizer) {
            guard gr.state == .ended else { return }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            if let cb = parent.onTapCard {
                cb()
            } else {
                parent.isFlipped.toggle()
            }
        }

        @objc func handlePan(_ gr: UIPanGestureRecognizer) {
            guard let view = scnView, let node = cardNode else { return }
            let translation = gr.translation(in: view)
            let velocity = gr.velocity(in: view)

            switch gr.state {
            case .began, .changed:
                isPanning = true
                node.removeAction(forKey: "flip")
                node.removeAction(forKey: "springBack")
                let clampedYaw = max(-0.88, min(0.88, Float(translation.x) / 130.0))
                let clampedPitch = max(-0.52, min(0.52, Float(translation.y) / 170.0))
                userYaw = clampedYaw
                userPitch = clampedPitch
                let baseY = parent.initialYaw + (lastFlipped ? Float.pi : 0)
                SCNTransaction.begin()
                SCNTransaction.animationDuration = 0.04
                node.eulerAngles = SCNVector3(parent.initialPitch + userPitch, baseY + userYaw, 0)
                SCNTransaction.commit()

            case .ended, .cancelled:
                isPanning = false
                if let onSwipe = parent.onSwipeSwitch, abs(translation.x) > 54 || abs(velocity.x) > 460 {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onSwipe(translation.x < 0 ? 1 : -1)
                } else if parent.onSwipeSwitch == nil && (abs(translation.x) > 76 || abs(velocity.x) > 620) {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    parent.isFlipped.toggle()
                }
                userYaw = 0
                userPitch = 0
                let baseY = parent.initialYaw + (lastFlipped ? Float.pi : 0)
                let springBack = SCNAction.rotateTo(x: CGFloat(parent.initialPitch), y: CGFloat(baseY), z: 0, duration: 0.42, usesShortestUnitArc: true)
                springBack.timingMode = .easeOut
                node.runAction(springBack, forKey: "springBack")

            default:
                break
            }
        }

        func startGyroscope() {
            guard motionManager.isDeviceMotionAvailable else { return }
            motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
            motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
                guard let self, let m = motion else { return }
                Task { @MainActor [weak self] in
                    guard let self, !self.isPanning, let node = self.cardNode else { return }
                    let roll = Float(max(-0.26, min(0.26, m.attitude.roll * 0.34)))
                    let pitch = Float(max(-0.18, min(0.18, (m.attitude.pitch - 0.65) * 0.25)))
                    self.gyroYaw = roll
                    self.gyroPitch = pitch
                    let baseY = self.parent.initialYaw + (self.lastFlipped ? Float.pi : 0)
                    if node.action(forKey: "flip") == nil && node.action(forKey: "swap") == nil && node.action(forKey: "springBack") == nil {
                        SCNTransaction.begin()
                        SCNTransaction.animationDuration = 0.08
                        node.eulerAngles = SCNVector3(self.parent.initialPitch + self.gyroPitch, baseY + self.gyroYaw, 0)
                        SCNTransaction.commit()
                    }
                }
            }
        }

        func stopGyroscope() {
            motionManager.stopDeviceMotionUpdates()
        }
    }
}

/// Ensures Metal-backed SceneKit reliably initializes & begins rendering even when created during cold-launch window attachment.
private final class FraxSafeSCNView: SCNView {
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            isPlaying = true
            setNeedsDisplay()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if bounds.width > 0 && bounds.height > 0 {
            if !isPlaying { isPlaying = true }
            setNeedsDisplay()
        }
    }
}
