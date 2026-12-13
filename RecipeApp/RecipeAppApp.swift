import SwiftUI

@main
struct RecipeAppApp: App {
    init() {
        // The UI tests launch the app with -resetFavorites so every test starts from the
        // default favorites; otherwise the favorites saved by one test would carry over.
        if CommandLine.arguments.contains("-resetFavorites") {
            UserDefaults.standard.removeObject(forKey: FavoriteStorage.key)
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
