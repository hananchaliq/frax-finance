import CoreText
import SwiftUI
import UIKit

@main
struct FraxApp: App {
    @StateObject private var store = FraxStore.shared

    init() {
        // Bulletproof runtime font registration for Space Grotesk (Savvr signature fintech typeface)
        let fontNames = ["SpaceGrotesk-Light", "SpaceGrotesk-Regular", "SpaceGrotesk-Medium", "SpaceGrotesk-SemiBold", "SpaceGrotesk-Bold"]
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

    /// Deep-link receiver for iOS Shortcuts Email & Bank Notification Automations:
    /// frax://ingest?source=email&text=BCA+Notifikasi+Transfer+Masuk+Rp+1.500.000,00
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
                let srcParam = items.first(where: { $0.name.lowercased() == "source" })?.value?.lowercased()
                let source: TransactionSource = (srcParam == "email" || srcParam == "api") ? .apiSync : .autoDetect
                store.ingestParsedMutasi(parsed, rawText: raw, source: source)
            }
        }
    }
}
