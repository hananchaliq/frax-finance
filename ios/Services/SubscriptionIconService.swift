import Foundation
import SwiftUI

/// Resolves live CDN brand icons for subscriptions based on service name.
/// Uses Google Favicon/Logo CDN (128px PNG) so icons render dynamically in Calendar & Wallet carousel
/// with crisp monogram fallback when offline.
enum SubscriptionIconService {
    private static let domainMap: [String: String] = [
        "chatgpt": "openai.com",
        "openai": "openai.com",
        "claude": "anthropic.com",
        "anthropic": "anthropic.com",
        "gemini": "gemini.google.com",
        "perplexity": "perplexity.ai",
        "midjourney": "midjourney.com",
        "copilot": "github.com",
        "github": "github.com",
        "netflix": "netflix.com",
        "spotify": "spotify.com",
        "youtube": "youtube.com",
        "disney": "disneyplus.com",
        "prime": "primevideo.com",
        "icloud": "icloud.com",
        "apple": "apple.com",
        "google": "google.com",
        "notion": "notion.so",
        "figma": "figma.com",
        "canva": "canva.com",
        "adobe": "adobe.com",
        "zoom": "zoom.us",
        "biznet": "biznetnetworks.com",
        "indihome": "indihome.co.id",
        "firstmedia": "firstmedia.com",
        "telkomsel": "telkomsel.com"
    ]

    static func customUtilitySymbol(for name: String, provider: String = "") -> (symbol: String, bgHex: String)? {
        let lower = "\(name) \(provider)".lowercased()
        if lower.contains("pln") || lower.contains("listrik") {
            return ("bolt.fill", "C9A24D")
        }
        if lower.contains("pdam") || lower.contains("air") {
            return ("drop.fill", "0284C7")
        }
        if lower.contains("wifi") || lower.contains("internet") {
            return ("wifi", "1E293B")
        }
        return nil
    }

    static func iconURL(for name: String, provider: String = "") -> URL? {
        if customUtilitySymbol(for: name, provider: provider) != nil { return nil }
        let combined = "\(name) \(provider)".lowercased()
        for (keyword, domain) in domainMap {
            if combined.contains(keyword) {
                return URL(string: "https://www.google.com/s2/favicons?sz=128&domain=\(domain)")
            }
        }
        let slug = name.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted).joined()
        guard !slug.isEmpty else { return nil }
        return URL(string: "https://www.google.com/s2/favicons?sz=128&domain=\(slug).com")
    }
}

struct SubscriptionBrandIconView: View {
    let name: String
    let provider: String
    let fallbackSymbol: String
    let accentHex: String
    let size: CGFloat

    var body: some View {
        if let custom = SubscriptionIconService.customUtilitySymbol(for: name, provider: provider) {
            Image(systemName: custom.symbol)
                .font(.system(size: size * 0.48, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: size, height: size)
                .background(
                    LinearGradient(colors: [Color(hex: custom.bgHex), Color(hex: custom.bgHex).opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                )
        } else {
            AsyncImage(url: SubscriptionIconService.iconURL(for: name, provider: provider)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .padding(size * 0.14)
                        .frame(width: size, height: size)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous).stroke(Color.black.opacity(0.08), lineWidth: 0.6))
                default:
                    Image(systemName: fallbackSymbol)
                        .font(.system(size: size * 0.44, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: size, height: size)
                        .background(Color(hex: accentHex), in: RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
                }
            }
        }
    }
}
