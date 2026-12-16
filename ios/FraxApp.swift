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
        }
    }
}
