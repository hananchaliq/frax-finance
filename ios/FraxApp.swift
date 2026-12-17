import CoreText
import SwiftUI
import UIKit

@main
struct FraxApp: App {
    @StateObject private var store = FraxStore.shared

    init() {
        // Bulletproof runtime font registration for Aurora 3-Font Editorial Combo:
        // Bricolage Grotesque (Display) + Plus Jakarta Sans (UI Body) + JetBrains Mono (Figures/Codes)
        let fontNames = [
            "BricolageGrotesque-SemiBold",
            "BricolageGrotesque-Bold",
            "BricolageGrotesque-ExtraBold",
            "PlusJakartaSans-Regular",
            "PlusJakartaSans-Medium",
            "PlusJakartaSans-SemiBold",
            "PlusJakartaSans-Bold",
            "JetBrainsMono-Medium",
            "JetBrainsMono-SemiBold"
        ]
        for name in fontNames {
            if let url = Bundle.main.url(forResource: name, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .onOpenURL { url in
                    handleIncomingDeepLink(url)
                }
        }
    }

    /// Privacy-First Deep-Link Receiver for iOS Shortcuts Email & Push Notification Automations:
    /// frax://ingest?source=notif&text=BCA+Notifikasi+Transfer+Masuk+Rp+1.500.000,00
    private func handleIncomingDeepLink(_ url: URL) {
        guard url.scheme?.lowercased() == "frax",
              let comps = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return }

        let host = (url.host ?? "").lowercased()
        if host == "ingest" || host == "record" || host == "notif" || host.isEmpty {
            let items = comps.queryItems ?? []
            let paramKeys = ["text", "body", "notif", "message", "msg", "q"]
            let rawText = items.first(where: { paramKeys.contains($0.name.lowercased()) })?.value
                ?? url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/")).removingPercentEncoding
            if let raw = rawText?.trimmingCharacters(in: .whitespacesAndNewlines),
               !raw.isEmpty,
               let parsed = EmailMutasiParser.parse(raw) {
                store.ingestParsedMutasi(parsed, rawText: raw, source: .autoDetect, immediateSave: true)
            }
        }
    }
}
