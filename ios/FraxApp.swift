import CoreText
import SwiftUI
import UIKit

@main
struct FraxApp: App {
    @StateObject private var store = FraxStore.shared

    init() {
        // Bulletproof runtime font registration for Outfit (guaranteed zero default fallback)
        let fontNames = ["Outfit-Regular", "Outfit-Medium", "Outfit-SemiBold", "Outfit-Bold", "Outfit-ExtraBold"]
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

        if url.host?.lowercased() == "ingest" {
            let items = comps.queryItems ?? []
            if let raw = items.first(where: { $0.name == "text" })?.value,
               let parsed = EmailMutasiParser.parse(raw) {
                let srcParam = items.first(where: { $0.name == "source" })?.value?.lowercased()
                let source: TransactionSource = (srcParam == "email" || srcParam == "api") ? .apiSync : .autoDetect
                store.ingestParsedMutasi(parsed, rawText: raw, source: source)
            }
        }
    }
}
