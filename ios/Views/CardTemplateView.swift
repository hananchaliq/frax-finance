import SwiftUI

/// Realistic 3D EMV Gold Chip with metallic bevel and clipped contact grid
struct EMVGoldChipView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "F9E69E"), Color(hex: "C9A24D"), Color(hex: "8F6A1A")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Contact pin lines strictly inside chip bounds
            VStack(spacing: 7) {
                Rectangle().fill(Color(hex: "5E4211").opacity(0.55)).frame(height: 0.9)
                Rectangle().fill(Color(hex: "5E4211").opacity(0.55)).frame(height: 0.9)
            }
            HStack(spacing: 12) {
                Rectangle().fill(Color(hex: "5E4211").opacity(0.55)).frame(width: 0.9)
                Rectangle().fill(Color(hex: "5E4211").opacity(0.55)).frame(width: 0.9)
            }
        }
        .frame(width: 38, height: 28)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(Color.white.opacity(0.55), lineWidth: 0.8)
        )
        .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 1)
    }
}

struct CardTemplateView: View {
    let institution: String
    let label: String
    let last4: String
    let type: AccountType
    let finish: CardFinish
    let balance: Double
    let startHex: String
    let endHex: String
    let networkBadge: String
    let pattern: CardPattern
    let hasEmvChip: Bool
    let customImageData: Data?
    let masked: Bool
    var onCustomize: (() -> Void)? = nil

    private var gradientColors: [Color] {
        switch finish {
        case .obsidian: return [Color(hex: "101114"), Color(hex: "252831")]
        case .gold: return [Color(hex: "785515"), Color(hex: "D9B25F")]
        case .pearl: return [Color(hex: "2A2D34"), Color(hex: "4B515E")] // Slate pearl so white text stays crisp!
        case .brand: return [Color(hex: startHex), Color(hex: endHex)]
        }
    }

    var body: some View {
        ZStack {
            if let data = customImageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage).resizable().scaledToFill()
            } else {
                LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                    .overlay(patternLayer)
                    .clipped()
            }

            // Guaranteed contrast scrim so white/gold typography ALWAYS pops cleanly
            LinearGradient(
                colors: [Color.black.opacity(0.32), Color.black.opacity(0.06), Color.black.opacity(0.42)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 0) {
                // Top Row: Brand Name + Balance
                HStack(alignment: .center) {
                    brandHeader
                    Spacer()
                    Text(formatIDR(balance, masked: masked))
                        .font(FraxFont.bold(17))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                }

                Spacer()

                // Middle Row: Realistic EMV Gold Chip + NFC Contactless + Network Badge
                HStack(alignment: .center) {
                    if hasEmvChip {
                        EMVGoldChipView()
                        Image(systemName: "wave.3.right")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(.leading, 6)
                    } else {
                        Text("VAULT CASH")
                            .font(.caption2.weight(.black))
                            .tracking(1.4)
                            .foregroundStyle(FraxTheme.goldLight)
                    }
                    Spacer()
                    Text(networkBadge)
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .tracking(1.0)
                        .foregroundStyle(.white.opacity(0.92))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                }

                Spacer()

                // Bottom Row: Label + Masked Card Digits + Style Button
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.9))
                        Text(last4 == "0000" ? type.rawValue.uppercased() : "•••• •••• •••• \(last4)")
                            .font(.caption2.weight(.semibold))
                            .monospacedDigit()
                            .foregroundStyle(.white.opacity(0.78))
                    }

                    Spacer()

                    if let onCustomize {
                        Button(action: onCustomize) {
                            HStack(spacing: 4) {
                                Image(systemName: "paintbrush.fill")
                                Text("Style")
                            }
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(FraxTheme.obsidian)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(FraxTheme.goldLight, in: Capsule())
                        }
                    }
                }
            }
            .padding(18)
        }
        .frame(height: 186)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [FraxTheme.goldLight.opacity(0.65), Color.white.opacity(0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: FraxTheme.obsidian.opacity(0.28), radius: 14, x: 0, y: 8)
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
                    .background(.white.opacity(0.16), in: Circle())
            } else if lower.contains("gopay") {
                Image(systemName: "wallet.bifold.fill")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(.white.opacity(0.22), in: Circle())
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
        }
    }

    @ViewBuilder
    private var patternLayer: some View {
        switch pattern {
        case .stripes:
            HStack(spacing: 24) {
                ForEach(0..<10, id: \.self) { _ in
                    Rectangle().fill(.white.opacity(0.08)).frame(width: 2, height: 260).rotationEffect(.degrees(30))
                }
            }.offset(x: 36)
        case .guilloche:
            ZStack {
                Circle().stroke(FraxTheme.goldLight.opacity(0.26), lineWidth: 1.5).frame(width: 230, height: 230).offset(x: 110, y: 35)
                Circle().stroke(FraxTheme.goldLight.opacity(0.18), lineWidth: 1).frame(width: 170, height: 170).offset(x: 110, y: 35)
                Circle().stroke(Color.white.opacity(0.14), lineWidth: 1).frame(width: 110, height: 110).offset(x: 110, y: 35)
            }
        case .bag:
            Image(systemName: "bag.fill").font(.system(size: 140)).foregroundStyle(.white.opacity(0.11)).offset(x: 112, y: 20)
        case .heritage:
            Image(systemName: "seal.fill").font(.system(size: 150)).foregroundStyle(FraxTheme.goldLight.opacity(0.12)).offset(x: 110, y: 18)
        case .rings, .waves:
            ZStack {
                Circle().fill(.white.opacity(0.08)).frame(width: 220, height: 220).offset(x: 115, y: 35)
                Circle().fill(.white.opacity(0.05)).frame(width: 150, height: 150).offset(x: 140, y: -20)
            }
        }
    }
}
