import SwiftUI

@main
struct FraxApp: App {
    @StateObject private var store = FraxStore.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
