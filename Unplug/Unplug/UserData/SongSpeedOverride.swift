import Foundation
import SwiftData

@Model
final class SongSpeedOverride {
    @Attribute(.unique) var songId: String = ""
    var speed: Int = 3

    init(songId: String, speed: Int) {
        self.songId = songId
        self.speed = speed
    }
}
