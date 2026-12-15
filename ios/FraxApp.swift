import SwiftUI
import UIKit

@main
struct FraxApp: App {
    @StateObject private var store = FraxStore.shared

    init() {
        // Dark Obsidian Liquid Glass native TabBar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundEffect = UIBlurEffect(style: .systemChromeMaterialDark)
        appearance.backgroundColor = UIColor(red: 18/255, green: 19/255, blue: 22/255, alpha: 0.90)

        let goldColor = UIColor(red: 230/255, green: 199/255, blue: 117/255, alpha: 1.0)
        let mutedColor = UIColor(red: 156/255, green: 163/255, blue: 175/255, alpha: 1.0)

        appearance.stackedLayoutAppearance.selected.iconColor = goldColor
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: goldColor]
        appearance.stackedLayoutAppearance.normal.iconColor = mutedColor
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: mutedColor]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().overrideUserInterfaceStyle = .dark
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
