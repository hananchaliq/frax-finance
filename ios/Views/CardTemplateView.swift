import SwiftUI

/// Realistic 3D EMV Gold Chip with metallic bevel & clipped contact pads
struct EMVGoldChipView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "FBF0B2"), Color(hex: "D2AB4E"), Color(hex: "8A6414")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 7) {
                Rectangle().fill(Color(hex: "5E4211").opacity(0.6)).frame(height: 0.9)
                Rectangle().fill(Color(hex: "5E4211").opacity(0.6)).frame(height: 0.9)
            }
            HStack(spacing: 12) {
                Rectangle().fill(Color(hex: "5E4211").opacity(0.6)).frame(width: 0.9)
                Rectangle().fill(Color(hex: "5E4211").opacity(0.6)).frame(width: 0.9)
            }
            RoundedRectangle(cornerRadius: 3)
                .stroke(Color(hex: "5E4211").opacity(0.55), lineWidth: 0.9)
                .frame(width: 14, height: 14)
        }
        .frame(width: 40, height: 29)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(Color.white.opacity(0.65), lineWidth: 0.8)
        )
        .shadow(color: .black.opacity(0.4), radius: 3, x: 0, y: 1.5)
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
    var onCustomize: (() -> Void)? = nil

    private var resolvedAsset: String {
        finish.overrideAssetName ?? assetName
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top Row (ALWAYS VISIBLE EVEN IN TIGHT 3D STACKED WALLET SLIT!):
            // Shows Official Brand Emblem + Institution Name + Card Type/Last4 + Exact Tabular Balance
            HStack(alignment: .center, spacing: 10) {
                brandHeader
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 1) {
                    Text(formatIDR(balance, masked: masked))
                        .font(FraxFont.bold(16))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                    Text(last4 == "0000" ? type.rawValue.uppercased() : "\(type.rawValue.uppercased()) • \(last4)")
                        .font(FraxFont.semiBold(9.5))
                        .monospacedDigit()
                        .tracking(0.5)
                        .foregroundStyle(.white.opacity(0.78))
                }
            }

            Spacer(minLength: 10)

            // Middle Row: Realistic 3D EMV Gold Chip + NFC Contactless + Network Badge
            HStack(alignment: .center) {
                if hasEmvChip {
                    EMVGoldChipView()
                    Image(systemName: "wave.3.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.86))
                        .padding(.leading, 6)
                } else {
                    Text("VAULT CASH")
                        .font(FraxFont.extraBold(10))
                        .tracking(1.6)
                        .foregroundStyle(FraxTheme.goldLight)
                }
                Spacer()
                Text(networkBadge)
                    .font(FraxFont.extraBold(10))
                    .tracking(1.1)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(.black.opacity(0.36), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(.white.opacity(0.28), lineWidth: 0.6))
            }

            Spacer(minLength: 10)

            // Bottom Row: Label + Masked Digits + Style / Flip Cue
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(FraxFont.semiBold(12))
                        .foregroundStyle(.white.opacity(0.95))
                    Text(last4 == "0000" ? type.rawValue.uppercased() : "••••  ••••  ••••  \(last4)")
                        .font(FraxFont.medium(11))
                        .monospacedDigit()
                        .tracking(0.8)
                        .foregroundStyle(.white.opacity(0.84))
                }

                Spacer()

                if showFlipCue {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.system(size: 10, weight: .bold))
                        Text("Tap Balik")
                            .font(FraxFont.bold(10.5))
                    }
                    .foregroundStyle(FraxTheme.goldLight)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.black.opacity(0.45), in: Capsule())
                    .overlay(Capsule().stroke(FraxTheme.goldLight.opacity(0.45), lineWidth: 0.7))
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
        .padding(.top, 13)
        .padding(.bottom, 15)
        .frame(maxWidth: .infinity)
        .frame(height: 196)
        .background {
            ZStack {
                if let data = customImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                    LinearGradient(
                        colors: [Color.black.opacity(0.36), Color.black.opacity(0.08), Color.black.opacity(0.48)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                } else {
                    FraxCardArtworkView(assetId: resolvedAsset)
                }

                // Realistic physical card diagonal light reflection across PVC/metal face
                LinearGradient(
                    colors: [Color.white.opacity(0.16), Color.clear, Color.black.opacity(0.18)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            // Physical 3D beveled metallic rim (bright top catch-light so tightly stacked cards visibly separate!)
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.72), FraxTheme.goldLight.opacity(0.55), Color.white.opacity(0.14)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1.25
                )
        )
        .shadow(color: FraxTheme.obsidian.opacity(0.36), radius: 14, x: 0, y: 8)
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
                    .foregroundStyle(FraxTheme.goldLight)
                    .frame(width: 28, height: 28)
                    .background(.black.opacity(0.28), in: Circle())
            } else if lower.contains("gopay") {
                Image(systemName: "wallet.bifold.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(.white.opacity(0.24), in: Circle())
            } else if lower.contains("shopee") {
                Text("S")
                    .font(FraxFont.extraBold(14))
                    .foregroundStyle(Color(hex: "EE4D2D"))
                    .frame(width: 28, height: 28)
                    .background(.white, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else if lower.contains("bri") {
                Text("BRI")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(Color(hex: "003B8E"))
                    .frame(width: 28, height: 28)
                    .background(.white, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else if lower.contains("bni") {
                Text("BNI")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(Color(hex: "EA580C"))
                    .frame(width: 28, height: 28)
                    .background(.white, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else if lower.contains("btn") {
                Text("BTN")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(Color(hex: "00296B"))
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "FACC15"), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            } else if lower.contains("ntt") {
                Text("NTT")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(Color(hex: "082F49"))
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "FACC15"), in: Circle())
            } else if lower.contains("ovo") {
                Text("OVO")
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "5B21B6"), in: Circle())
            } else if lower.contains("dana") {
                Image(systemName: "creditcard.and.123")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Color(hex: "0284C7"), in: Circle())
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
                    .shadow(color: .black.opacity(0.45), radius: 2, y: 1)
                Text(label)
                    .font(FraxFont.medium(10))
                    .foregroundStyle(.white.opacity(0.76))
                    .lineLimit(1)
            }
        }
    }
}
