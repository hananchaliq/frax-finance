import SwiftUI

struct CardTemplateView: View {
    let institution: String
    let label: String
    let last4: String
    let type: AccountType
    let finish: CardFinish
    let balance: Double
    let startHex: String
    let endHex: String
    let customImageData: Data?
    let masked: Bool
    var onCustomize: (() -> Void)? = nil

    private var isPearlFinish: Bool { finish == .pearl || (finish == .brand && institution.lowercased() == "tunai") }
    private var isGoldFinish: Bool { finish == .gold }
    private var isObsidianFinish: Bool { finish == .obsidian }

    private var gradientColors: [Color] {
        switch finish {
        case .obsidian: return [Color(hex: "121316"), Color(hex: "272A33")]
        case .gold: return [Color(hex: "9A7222"), Color(hex: "E6C775")]
        case .pearl: return [Color(hex: "F8F7F4"), Color(hex: "E4DFD3")]
        case .brand: return [Color(hex: startHex), Color(hex: endHex)]
        }
    }

    private var textColor: Color {
        isPearlFinish ? FraxTheme.obsidian : (isGoldFinish ? FraxTheme.obsidian : .white)
    }

    var body: some View {
        ZStack {
            if let data = customImageData, let uiImage = UIImage(data: data) {
                Image(uiImage: uiImage).resizable().scaledToFill()
                Color.black.opacity(0.24)
            } else {
                LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
                patternLayer
            }

            if type == .emoney && customImageData == nil {
                Text(emoneyCenterTitle)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(textColor.opacity(0.85))
            }

            VStack(alignment: .leading) {
                HStack(alignment: .center) {
                    brandHeader
                    Spacer()
                    Text(formatIDR(balance, masked: masked))
                        .font(.headline.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(textColor)
                }

                Spacer()

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(label)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(textColor.opacity(0.8))
                        if last4 != "0000" && type != .cash {
                            Text("•••• \(last4)")
                                .font(.caption2.weight(.semibold))
                                .monospacedDigit()
                                .foregroundStyle(textColor.opacity(0.75))
                        }
                    }

                    Spacer()

                    if let onCustomize {
                        Button(action: onCustomize) {
                            Image(systemName: "paintbrush.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(textColor)
                                .padding(8)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                    }
                }
            }
            .padding(18)
        }
        .frame(height: 178)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    isObsidianFinish ? FraxTheme.gold.opacity(0.6) : Color.white.opacity(0.25),
                    lineWidth: isObsidianFinish ? 1.5 : 1
                )
        )
        .shadow(color: FraxTheme.obsidian.opacity(0.22), radius: 14, x: 0, y: 8)
    }

    @ViewBuilder
    private var brandHeader: some View {
        let lower = institution.lowercased()
        if lower.contains("bca") && !lower.contains("blu") {
            HStack(spacing: 8) {
                Image(systemName: "leaf.circle.fill").font(.title2)
                Text("BCA").font(.title2.weight(.black)).italic()
            }.foregroundStyle(textColor)
        } else if lower == "gopay" {
            HStack(spacing: 8) {
                Image(systemName: "wallet.bifold.fill").font(.subheadline).padding(6).background(.white.opacity(0.22), in: Circle())
                Text("gopay").font(.title2.weight(.bold))
            }.foregroundStyle(textColor)
        } else if lower == "tunai" {
            HStack(spacing: 8) {
                Image(systemName: "banknote.fill").font(.subheadline)
                Text("Tunai").font(.title2.weight(.bold))
            }.foregroundStyle(Color(hex: "0F5B48"))
        } else if lower == "bri" {
            HStack(spacing: 8) {
                Text("B").font(.headline.weight(.black)).foregroundStyle(Color(hex: "003B8E")).frame(width: 28, height: 28).background(.white, in: RoundedRectangle(cornerRadius: 6))
                Text("BRI").font(.title2.weight(.bold)).foregroundStyle(textColor)
            }
        } else if lower.contains("mandiri") {
            VStack(alignment: .leading, spacing: -2) {
                Image(systemName: "water.waves").font(.caption.weight(.bold)).padding(.leading, 22)
                Text("mandırı").font(.title3.weight(.bold))
            }.foregroundStyle(textColor)
        } else if lower.contains("shopee") {
            HStack(spacing: 8) {
                Text("S").font(.headline.weight(.black)).foregroundStyle(Color(hex: "EE4D2D")).frame(width: 28, height: 28).background(.white, in: RoundedRectangle(cornerRadius: 7))
                VStack(alignment: .leading, spacing: -2) {
                    Text("Shopee").font(.caption2.weight(.semibold))
                    Text("Pay").font(.headline.weight(.bold))
                }.foregroundStyle(textColor)
            }
        } else {
            HStack(spacing: 8) {
                Text(institution.prefix(3).uppercased())
                    .font(.caption2.weight(.black))
                    .foregroundStyle(textColor)
                    .frame(width: 28, height: 28)
                    .background(textColor.opacity(0.18), in: Circle())
                Text(institution).font(.headline.weight(.bold)).foregroundStyle(textColor)
            }
        }
    }

    @ViewBuilder
    private var patternLayer: some View {
        let lower = institution.lowercased()
        if isObsidianFinish || isGoldFinish {
            Circle().stroke(FraxTheme.gold.opacity(0.28), lineWidth: 1.5).frame(width: 220, height: 220).offset(x: 115, y: 35)
            Circle().stroke(FraxTheme.gold.opacity(0.18), lineWidth: 1).frame(width: 150, height: 150).offset(x: 115, y: 35)
        } else if lower == "bri" {
            HStack(spacing: 28) {
                ForEach(0..<8, id: \.self) { _ in
                    Rectangle().fill(.white.opacity(0.08)).frame(width: 2, height: 260).rotationEffect(.degrees(32))
                }
            }.offset(x: 40)
        } else if lower.contains("shopee") {
            Image(systemName: "bag.fill").font(.system(size: 135)).foregroundStyle(.white.opacity(0.12)).offset(x: 110, y: 24)
        } else {
            Circle().fill(textColor.opacity(0.09)).frame(width: 220, height: 220).offset(x: 115, y: 35)
        }
    }

    private var emoneyCenterTitle: String {
        let l = institution.lowercased()
        if l.contains("e-money") { return "e-money" }
        if l.contains("flazz") { return "Flazz" }
        if l.contains("brizzi") { return "BRIZZI" }
        if l.contains("tapcash") { return "TapCash" }
        return institution
    }
}
