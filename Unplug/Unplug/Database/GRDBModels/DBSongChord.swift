import Foundation
import GRDB

struct DBSongChord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "song_chords"

    let songId: String
    let chordName: String
}
