import SwiftUI

/// Fixed ISO-7810 Physical Card Height so Front & Back are ALWAYS 100% Identical Dimensions (Zero Resize Jump!)
let FRAX_CARD_HEIGHT: CGFloat = 208

/// Realistic Metallic EMV Gold Chip
struct EMVGoldChipView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "FFF5C2"), Color(hex: "D8B152"), Color(hex: "8A6414")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 6) {
                Rectangle().fill(Color(hex: "5E4211").opacity(0.58)).frame(height: 0.85)
                Rectangle().fill(Color(hex: "5E4211").opacity(0.58)).frame(height: 0.85)
            }
            HStack(spacing: 11) {
                Rectangle().fill(Color(hex: "5E4211").opacity(0.58)).frame(width: 0.85)
                Rectangle().fill(Color(hex: "5E4211").opacity(0.58)).frame(width: 0.85)
            }
            RoundedRectangle(cornerRadius: 2.5)
                .stroke(Color(hex: "5E4211").opacity(0.54), lineWidth: 0.85)
                .frame(width: 12, height: 12)
        }
        .frame(width: 38, height: 27)
        .clipShape(RoundedRectangle(cornerRadius: 5.5, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                .stroke(Color.white.opacity(0.68), lineWidth: 0.75)
        )
        .shadow(color: .black.opacity(0.32), radius: 2, x: 0, y: 1)
    }
}

/// Subtle, Lightweight Card Elevation & Specular Catch-Light (Zero Heavy 3D Bloat)
struct FraxCard3DThicknessModifier: ViewModifier {
    var thickness: CGFloat = 1.0
    var coreColor: Color = Color(hex: "D5B567")
    var sheenOffset: CGFloat = 0

    func body(content: Content) -> some View {
        if thickness <= 0 {
            content
        } else {
            content
                .overlay {
                    LinearGradient(
                        colors: [Color.clear, Color.white.opacity(0.10), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .offset(x: sheenOffset)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .allowsHitTesting(false)
                }
                .shadow(color: Color.black.opacity(0.24), radius: 14, x: 0, y: 7)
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
    var onEditCard: (() -> Void)? = nil
    var onCustomize: (() -> Void)? = nil

    private var resolvedAsset: String {
        finish.overrideAssetName ?? assetName
    }

    private var presetMeta: BankBrandPreset? {
        ALL_ACCOUNT_PRESETS.first(where: { $0.name.localizedCaseInsensitiveContains(institution) })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Compact Top Row — engineered specifically to stay 100% legible & unclipped in a tight 34pt wallet slit!
            HStack(alignment: .center, spacing: 8) {
                brandHeader
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 0.5) {
                    Text(formatIDR(balance, masked: masked))
                        .font(FraxFont.displaySemi(14))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .shadow(color: .black.opacity(0.55), radius: 1.5, y: 0.8)
                    Text(last4 == "0000" ? type.rawValue.uppercased() : "\(type.rawValue.uppercased()) • \(last4)")
                        .font(FraxFont.mono(8.5))
                        .tracking(0.3)
                        .foregroundStyle(.white.opacity(0.80))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 10)

            // Middle Row: EMV Gold Chip + Contactless + Network Seal
            HStack(alignment: .center) {
                if hasEmvChip {
                    EMVGoldChipView()
                    Image(systemName: "wave.3.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.84))
                        .padding(.leading, 5)
                } else {
                    Text("FRAX")
                        .font(FraxFont.monoBold(9.5))
                        .tracking(1.6)
                        .foregroundStyle(FraxTheme.goldLight)
                }
                Spacer()
                officialNetworkSeal
            }

            Spacer(minLength: 10)

            // Bottom Row: Cardholder Label + Masked PAN (JetBrains Mono!) + Discreet Edit Icon
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label.uppercased())
                        .font(FraxFont.medium(9.5))
                        .tracking(0.8)
                        .foregroundStyle(.white.opacity(0.88))
                        .shadow(color: .black.opacity(0.50), radius: 1.5, y: 0.8)
                    Text(last4 == "0000" ? type.rawValue.uppercased() : "••••  ••••  ••••  \(last4)")
                        .font(FraxFont.monoBold(12))
                        .tracking(0.8)
                        .foregroundStyle(.white.opacity(0.90))
                        .shadow(color: .black.opacity(0.50), radius: 1.5, y: 0.8)
                }

                Spacer()

                if let onEditCard {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        onEditCard()
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.92))
                            .frame(width: 28, height: 28)
                            .background(.black.opacity(0.42), in: Circle())
                            .overlay(Circle().stroke(.white.opacity(0.28), lineWidth: 0.7))
                    }
                    .buttonStyle(FraxTactileButtonStyle())
                    .accessibilityLabel("Edit Kartu")
                } else if let onCustomize {
                    Button(action: onCustomize) {
                        Image(systemName: "paintbrush.fill")
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundStyle(FraxTheme.obsidian)
                            .frame(width: 26, height: 26)
                            .background(FraxTheme.goldLight, in: Circle())
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 9)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight)
        .background {
            ZStack {
                if let data = customImageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                    LinearGradient(
                        colors: [Color.black.opacity(0.38), Color.black.opacity(0.08), Color.black.opacity(0.46)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                } else {
                    FraxCardArtworkView(assetId: resolvedAsset, showWatermark: true)
                }

                // Ensures crisp white text contrast even on bright pastel/lime studio artworks!
                LinearGradient(
                    colors: [Color.black.opacity(0.32), Color.black.opacity(0.06), Color.black.opacity(0.38)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.58), Color.white.opacity(0.18), Color.white.opacity(0.08)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.9
                )
        )
        .modifier(FraxCard3DThicknessModifier(thickness: includeThickness ? 1.0 : 0, coreColor: FraxTheme.goldLight, sheenOffset: sheenOffset))
    }

    @ViewBuilder
    private var officialNetworkSeal: some View {
        let net = networkBadge.uppercased()
        if net == "MASTERCARD" {
            HStack(spacing: -5) {
                Circle().fill(Color(hex: "EB001B").opacity(0.92)).frame(width: 16, height: 16)
                Circle().fill(Color(hex: "F79E1B").opacity(0.88)).frame(width: 16, height: 16)
            }
            .padding(.horizontal, 5)
            .padding(.vertical, 2.5)
            .background(.black.opacity(0.28), in: Capsule())
        } else {
            Text(networkBadge)
                .font(FraxFont.monoBold(9))
                .tracking(0.8)
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3.5)
                .background(.black.opacity(0.38), in: RoundedRectangle(cornerRadius: 5.5, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 5.5, style: .continuous).stroke(.white.opacity(0.24), lineWidth: 0.55))
        }
    }

    private var brandHeader: some View {
        HStack(spacing: 7) {
            FraxOfficialBankLogoView(
                institution: institution,
                shortCode: presetMeta?.shortCode ?? String(institution.prefix(3)).uppercased(),
                tintHex: presetMeta?.badgeHex ?? "12141A",
                size: 22,
                cornerRadius: 6,
                isCircular: true
            )

            VStack(alignment: .leading, spacing: 0.5) {
                Text(institution)
                    .font(FraxFont.semiBold(12.5))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .shadow(color: .black.opacity(0.50), radius: 1.5, y: 0.8)
                Text(label)
                    .font(FraxFont.regular(9))
                    .foregroundStyle(.white.opacity(0.78))
                    .lineLimit(1)
            }
        }
    }
}
