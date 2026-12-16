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
    var onCustomize: (() -> Void)? = nil

    private var resolvedAsset: String {
        finish.overrideAssetName ?? assetName
    }

    var body: some View {
        ZStack {
            // Real high-res textured card artwork (never flat color!)
            if let data = customImageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                LinearGradient(
                    colors: [Color.black.opacity(0.36), Color.black.opacity(0.08), Color.black.opacity(0.45)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            } else {
                Image(resolvedAsset)
                    .resizable()
                    .scaledToFill()
            }

            VStack(alignment: .leading, spacing: 0) {
                // Top Row: Official-Style Brand Badge + Unified Tabular Balance
                HStack(alignment: .center) {
                    brandHeader
                    Spacer()
                    Text(formatIDR(balance, masked: masked))
                        .font(FraxFont.bold(17))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
                }

                Spacer()

                // Middle Row: Realistic 3D EMV Gold Chip + NFC Contactless + Network Badge
                HStack(alignment: .center) {
                    if hasEmvChip {
                        EMVGoldChipView()
                        Image(systemName: "wave.3.right")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.85))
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
                        .background(.black.opacity(0.34), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(.white.opacity(0.25), lineWidth: 0.6))
                }

                Spacer()

                // Bottom Row: Label + Masked Digits + Style Button
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .font(FraxFont.semiBold(12))
                            .foregroundStyle(.white.opacity(0.95))
                        Text(last4 == "0000" ? type.rawValue.uppercased() : "•••• •••• •••• \(last4)")
                            .font(FraxFont.medium(11))
                            .monospacedDigit()
                            .foregroundStyle(.white.opacity(0.82))
                    }

                    Spacer()

                    if let onCustomize {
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
            .padding(18)
        }
        .frame(height: 188)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [FraxTheme.goldLight.opacity(0.7), Color.white.opacity(0.24)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: FraxTheme.obsidian.opacity(0.3), radius: 14, x: 0, y: 8)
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
                Text("B")
                    .font(FraxFont.extraBold(14))
                    .foregroundStyle(Color(hex: "003B8E"))
                    .frame(width: 28, height: 28)
                    .background(.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            } else {
                Text(institution.prefix(3).uppercased())
                    .font(FraxFont.extraBold(9))
                    .foregroundStyle(FraxTheme.obsidian)
                    .frame(width: 28, height: 28)
                    .background(FraxTheme.goldLight, in: Circle())
            }

            Text(institution)
                .font(FraxFont.bold(16))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
        }
    }
}
