import Foundation
import SwiftData

@Model
final class FavoriteSong {
    var songId: String = ""

    init(songId: String) {
        self.songId = songId
    }
}
