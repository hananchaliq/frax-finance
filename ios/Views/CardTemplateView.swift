import SwiftUI

/// Fixed ISO-7810 Physical Card Height so Front & Back are ALWAYS 100% Identical Dimensions (Zero Resize Glitch!)
let FRAX_CARD_HEIGHT: CGFloat = 212

/// Realistic 3D EMV Gold Chip with metallic bevel & laser-etched contact pads
struct EMVGoldChipView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "FFF5C2"), Color(hex: "D8B152"), Color(hex: "8A6414")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 7) {
                Rectangle().fill(Color(hex: "5E4211").opacity(0.62)).frame(height: 0.9)
                Rectangle().fill(Color(hex: "5E4211").opacity(0.62)).frame(height: 0.9)
            }
            HStack(spacing: 12) {
                Rectangle().fill(Color(hex: "5E4211").opacity(0.62)).frame(width: 0.9)
                Rectangle().fill(Color(hex: "5E4211").opacity(0.62)).frame(width: 0.9)
            }
            RoundedRectangle(cornerRadius: 3)
                .stroke(Color(hex: "5E4211").opacity(0.58), lineWidth: 0.9)
                .frame(width: 14, height: 14)
        }
        .frame(width: 42, height: 30)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(Color.white.opacity(0.72), lineWidth: 0.85)
        )
        .shadow(color: .black.opacity(0.38), radius: 2.5, x: 0, y: 1.5)
    }
}

/// Real Physical 3D Extruded Card Slab — adds genuine PVC/Metal laminated edge thickness (3.5pt brushed core)
/// & dynamic specular reflection sheen so cards look physically tangible in 3D space!
struct FraxCard3DThicknessModifier: ViewModifier {
    var thickness: CGFloat = 3.5
    var coreColor: Color = Color(hex: "D5B567")
    var sheenOffset: CGFloat = 0

    func body(content: Content) -> some View {
        if thickness <= 0 {
            content
        } else {
            content
                .overlay {
                    // Subtle dynamic studio specular highlight gliding over laminated PVC/metal surface
                    LinearGradient(
                        colors: [Color.clear, Color.white.opacity(0.16), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .offset(x: sheenOffset)
                    .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
                    .allowsHitTesting(false)
                }
                // Strictly `.background` so extruded metallic thickness layers ALWAYS lock 1:1 to exact card bounds!
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: 21, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "1B1E26"), coreColor.opacity(0.82), Color(hex: "101218")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .offset(y: thickness)
                            .shadow(color: Color.black.opacity(0.36), radius: 14, x: 0, y: 9)

                        RoundedRectangle(cornerRadius: 21, style: .continuous)
                            .fill(coreColor.opacity(0.45))
                            .offset(y: thickness * 0.52)
                    }
                }
        }
    }
}

struct CardTemplateView: View {
    let institution: String
    let label: String
    let last4: String
    let type: AccountType
    let finish: CardFinish
    let balance: Double
    let assetName: String
    let networkBadge: String
    let hasEmvChip: Bool
    let customImageData: Data?
    let masked: Bool
    var showFlipCue: Bool = false
    var cardHeight: CGFloat = FRAX_CARD_HEIGHT
    var sheenOffset: CGFloat = 0
    var includeThickness: Bool = true
    var onCustomize: (() -> Void)? = nil

    private var resolvedAsset: String {
        finish.overrideAssetName ?? assetName
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top Row (Crisply readable in 56pt visible wallet pocket slit!)
            HStack(alignment: .center, spacing: 10) {
                brandHeader
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 1) {
                    Text(formatIDR(balance, masked: masked))
                        .font(FraxFont.bold(16.5))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .shadow(color: .black.opacity(0.55), radius: 2, y: 1)
                    Text(last4 == "0000" ? type.rawValue.uppercased() : "\(type.rawValue.uppercased()) • \(last4)")
                        .font(FraxFont.semiBold(9.5))
                        .monospacedDigit()
                        .tracking(0.5)
                        .foregroundStyle(.white.opacity(0.84))
                        .shadow(color: .black.opacity(0.4), radius: 1, y: 0.5)
                }
            }

            Spacer(minLength: 10)

            // Middle Row: Realistic 3D EMV Gold Chip + Contactless + Official Network Seal
            HStack(alignment: .center) {
                if hasEmvChip {
                    EMVGoldChipView()
                    Image(systemName: "wave.3.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.88))
                        .padding(.leading, 6)
                } else {
                    Text("PRIVATE VAULT")
                        .font(FraxFont.extraBold(10))
                        .tracking(1.6)
                        .foregroundStyle(FraxTheme.goldLight)
                }
                Spacer()
                officialNetworkSeal
            }

            Spacer(minLength: 10)

            // Bottom Row: Embossed Cardholder Label + Masked PAN + Flip/Style Pill
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label.uppercased())
                        .font(FraxFont.semiBold(11))
                        .tracking(0.8)
                        .foregroundStyle(.white.opacity(0.95))
                        .shadow(color: .black.opacity(0.45), radius: 1.5, y: 1)
                    Text(last4 == "0000" ? type.rawValue.uppercased() : "••••  ••••  ••••  \(last4)")
                        .font(FraxFont.bold(12.5))
                        .monospacedDigit()
                        .tracking(1.0)
                        .foregroundStyle(.white.opacity(0.90))
                        .shadow(color: .black.opacity(0.5), radius: 1.5, y: 1)
                }

                Spacer()

                if showFlipCue {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 10, weight: .bold))
                        Text("Balik 180°")
                            .font(FraxFont.bold(10.5))
                    }
                    .foregroundStyle(FraxTheme.goldLight)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.black.opacity(0.52), in: Capsule())
                    .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.5), lineWidth: 0.75))
                } else if let onCustomize {
                    Button(action: onCustomize) {
                        HStack(spacing: 4) {
                            Image(systemName: "paintbrush.fill")
                            Text("Style")
                        }
                        .font(FraxFont.bold(11))
                        .foregroundStyle(FraxTheme.obsidian)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 5)
                        .background(FraxTheme.goldLight, in: Capsule())
                    }
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight)
        .background {
            ZStack {
                if let data = customImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                    LinearGradient(
                        colors: [Color.black.opacity(0.36), Color.black.opacity(0.06), Color.black.opacity(0.46)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                } else {
                    FraxCardArtworkView(assetId: resolvedAsset)
                }

                // Soft bottom vignette for embossed white number legibility
                LinearGradient(
                    colors: [Color.black.opacity(0.22), Color.clear, Color.black.opacity(0.34)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: includeThickness ? 21 : 0, style: .continuous))
        .overlay(
            // Physical laminated top catch-light bevel + hairline micro-border
            RoundedRectangle(cornerRadius: includeThickness ? 21 : 0, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.80), FraxTheme.goldLight.opacity(0.45), Color.white.opacity(0.16)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: includeThickness ? 1.25 : 0
                )
        )
        .modifier(FraxCard3DThicknessModifier(thickness: includeThickness ? 3.5 : 0, coreColor: FraxTheme.goldLight, sheenOffset: sheenOffset))
    }

    @ViewBuilder
    private var officialNetworkSeal: some View {
        let net = networkBadge.uppercased()
        if net == "MASTERCARD" {
            HStack(spacing: -6) {
                Circle().fill(Color(hex: "EB001B").opacity(0.92)).frame(width: 18, height: 18)
                Circle().fill(Color(hex: "F79E1B").opacity(0.88)).frame(width: 18, height: 18)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(.black.opacity(0.28), in: Capsule())
        } else {
            Text(networkBadge)
                .font(FraxFont.extraBold(10))
                .tracking(1.1)
                .foregroundStyle(.white)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(.black.opacity(0.38), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(.white.opacity(0.28), lineWidth: 0.6))
        }
    }

    private var brandHeader: some View {
        let lower = institution.lowercased()
        return HStack(spacing: 8) {
            if lower.contains("bca") && !lower.contains("blu") {
                Image(systemName: "leaf.circle.fill")
                    .font(.title3)
                    .foregroundStyle(.white)
            } else if lower.contains("mandiri") {
                Image(systemName: "water.waves")
                    .font(.caption.weight(.black))
                    .foregroundStyle(Color(hex: "FFB81C"))
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "003D79"), in: Circle())
                    .overlay(Circle().stroke(Color(hex: "FFB81C").opacity(0.6), lineWidth: 0.8))
            } else if lower.contains("gopay") {
                Image(systemName: "wallet.bifold.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "00AA13"), in: Circle())
            } else if lower.contains("shopee") {
                Text("S")
                    .font(FraxFont.extraBold(14))
                    .foregroundStyle(Color(hex: "EE4D2D"))
                    .frame(width: 28, height: 28)
                    .background(.white, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else if lower.contains("bri") {
                Text("BRI")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(Color(hex: "00529C"))
                    .frame(width: 28, height: 28)
                    .background(.white, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else if lower.contains("bni") {
                Text("BNI")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(Color(hex: "F15A22"))
                    .frame(width: 28, height: 28)
                    .background(.white, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else if lower.contains("bsi") {
                Text("BSI")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "00A39D"), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).stroke(Color(hex: "F8AD3C"), lineWidth: 0.9))
            } else if lower.contains("ntt") {
                Text("NTT")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(Color(hex: "00264D"))
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "FFD100"), in: Circle())
            } else if lower.contains("ovo") {
                Text("OVO")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "4C3494"), in: Circle())
            } else if lower.contains("dana") {
                Image(systemName: "creditcard.and.123")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "118EEA"), in: Circle())
            } else {
                Text(institution.prefix(3).uppercased())
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(FraxTheme.obsidian)
                    .frame(width: 28, height: 28)
                    .background(FraxTheme.goldLight, in: Circle())
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(institution)
                    .font(FraxFont.bold(15))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                Text(label)
                    .font(FraxFont.medium(10))
                    .foregroundStyle(.white.opacity(0.80))
                    .lineLimit(1)
            }
        }
    }
}
