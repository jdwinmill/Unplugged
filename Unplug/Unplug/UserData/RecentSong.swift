import Foundation
import SwiftData

@Model
final class RecentSong {
    var songId: String = ""
    var playedAt: Date = Date()

    init(songId: String, playedAt: Date = Date()) {
        self.songId = songId
        self.playedAt = playedAt
    }
}
