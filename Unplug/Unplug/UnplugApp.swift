import SwiftUI
import SwiftData

@main
struct UnplugApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [
            UserSettings.self,
            RecentSong.self,
            FavoriteSong.self,
            SongSpeedOverride.self
        ])
    }
}
