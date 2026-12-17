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

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Compact Top Row — engineered specifically to stay 100% legible & unclipped in a tight 42pt wallet slit!
            HStack(alignment: .center, spacing: 8) {
                brandHeader
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 0.5) {
                    Text(formatIDR(balance, masked: masked))
                        .font(FraxFont.bold(13.5))
                        .monospacedDigit()
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .shadow(color: .black.opacity(0.50), radius: 1.5, y: 0.8)
                    Text(last4 == "0000" ? type.rawValue.uppercased() : "\(type.rawValue.uppercased()) • \(last4)")
                        .font(FraxFont.medium(8.5))
                        .monospacedDigit()
                        .tracking(0.4)
                        .foregroundStyle(.white.opacity(0.78))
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
                        .font(FraxFont.semiBold(9.5))
                        .tracking(1.6)
                        .foregroundStyle(FraxTheme.goldLight)
                }
                Spacer()
                officialNetworkSeal
            }

            Spacer(minLength: 10)

            // Bottom Row: Cardholder Label + Masked PAN + Discreet Tiny Edit Icon (Popup Only!)
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label.uppercased())
                        .font(FraxFont.medium(10))
                        .tracking(0.7)
                        .foregroundStyle(.white.opacity(0.90))
                        .shadow(color: .black.opacity(0.45), radius: 1.5, y: 0.8)
                    Text(last4 == "0000" ? type.rawValue.uppercased() : "••••  ••••  ••••  \(last4)")
                        .font(FraxFont.semiBold(12))
                        .monospacedDigit()
                        .tracking(0.9)
                        .foregroundStyle(.white.opacity(0.88))
                        .shadow(color: .black.opacity(0.45), radius: 1.5, y: 0.8)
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
                        colors: [Color.black.opacity(0.36), Color.black.opacity(0.06), Color.black.opacity(0.44)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                } else {
                    FraxCardArtworkView(assetId: resolvedAsset)
                }

                LinearGradient(
                    colors: [Color.black.opacity(0.24), Color.clear, Color.black.opacity(0.32)],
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
                .font(FraxFont.bold(9.5))
                .tracking(0.9)
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 3.5)
                .background(.black.opacity(0.36), in: RoundedRectangle(cornerRadius: 5.5, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 5.5, style: .continuous).stroke(.white.opacity(0.24), lineWidth: 0.55))
        }
    }

    private var brandHeader: some View {
        let lower = institution.lowercased()
        return HStack(spacing: 7) {
            if lower.contains("bca") && !lower.contains("blu") {
                Image(systemName: "leaf.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.white)
            } else if lower.contains("mandiri") {
                Image(systemName: "water.waves")
                    .font(.system(size: 10, weight: .black))
                    .foregroundStyle(Color(hex: "FFB81C"))
                    .frame(width: 22, height: 22)
                    .background(Color(hex: "003D79"), in: Circle())
                    .overlay(Circle().stroke(Color(hex: "FFB81C").opacity(0.6), lineWidth: 0.7))
            } else if lower.contains("gopay") {
                Image(systemName: "wallet.bifold.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Color(hex: "00AA13"), in: Circle())
            } else if lower.contains("shopee") {
                Text("S")
                    .font(FraxFont.bold(11.5))
                    .foregroundStyle(Color(hex: "EE4D2D"))
                    .frame(width: 22, height: 22)
                    .background(.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            } else if lower.contains("bri") {
                Text("BRI")
                    .font(FraxFont.bold(7.5))
                    .foregroundStyle(Color(hex: "00529C"))
                    .frame(width: 22, height: 22)
                    .background(.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            } else if lower.contains("bni") {
                Text("BNI")
                    .font(FraxFont.bold(7.5))
                    .foregroundStyle(Color(hex: "F15A22"))
                    .frame(width: 22, height: 22)
                    .background(.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            } else if lower.contains("bsi") {
                Text("BSI")
                    .font(FraxFont.bold(7.5))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Color(hex: "00A39D"), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Color(hex: "F8AD3C"), lineWidth: 0.7))
            } else if lower.contains("ntt") {
                Text("NTT")
                    .font(FraxFont.bold(7.5))
                    .foregroundStyle(Color(hex: "00264D"))
                    .frame(width: 22, height: 22)
                    .background(Color(hex: "FFD100"), in: Circle())
            } else if lower.contains("ovo") {
                Text("OVO")
                    .font(FraxFont.bold(7.5))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Color(hex: "4C3494"), in: Circle())
            } else if lower.contains("dana") {
                Image(systemName: "creditcard.and.123")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(Color(hex: "118EEA"), in: Circle())
            } else {
                Text(institution.prefix(3).uppercased())
                    .font(FraxFont.bold(7.5))
                    .foregroundStyle(FraxTheme.obsidian)
                    .frame(width: 22, height: 22)
                    .background(FraxTheme.goldLight, in: Circle())
            }

            VStack(alignment: .leading, spacing: 0.5) {
                Text(institution)
                    .font(FraxFont.semiBold(12.5))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .shadow(color: .black.opacity(0.45), radius: 1.5, y: 0.8)
                Text(label)
                    .font(FraxFont.regular(9))
                    .foregroundStyle(.white.opacity(0.76))
                    .lineLimit(1)
            }
        }
    }
}
