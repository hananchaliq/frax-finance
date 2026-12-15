import SwiftUI
import UIKit

@main
struct FraxApp: App {
    @StateObject private var store = FraxStore.shared

    init() {
        // High-contrast native iOS Liquid Glass TabBar (Obsidian icons + Luxury Gold active)
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()

        let activeGold = UIColor(red: 176/255, green: 132/255, blue: 38/255, alpha: 1.0)
        let obsidianInk = UIColor(red: 18/255, green: 19/255, blue: 22/255, alpha: 0.85)

        appearance.stackedLayoutAppearance.selected.iconColor = activeGold
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: activeGold]
        appearance.stackedLayoutAppearance.normal.iconColor = obsidianInk
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: obsidianInk]

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
