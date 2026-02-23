import Foundation
import GRDB

struct DBSong: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "songs"

    let id: String
    let title: String
    let artist: String
    let year: Int
    let genre: String
    let subgenre: String
    let difficulty: String
    let capo: Int
    let key: String
    let bpm: Double
    let timeSignature: String
    let sectionsJson: String
    let fullProgressionJson: String
    let songStructureJson: String
    let tagsJson: String

    init(from song: Song) {
        self.id = song.id
        self.title = song.title
        self.artist = song.artist
        self.year = song.year
        self.genre = song.genre
        self.subgenre = song.subgenre
        self.difficulty = song.difficulty
        self.capo = song.capo
        self.key = song.key
        self.bpm = song.bpm
        self.timeSignature = song.timeSignature
        self.sectionsJson = (try? String(data: JSONEncoder().encode(song.sections), encoding: .utf8)) ?? "{}"
        self.fullProgressionJson = (try? String(data: JSONEncoder().encode(song.fullProgression), encoding: .utf8)) ?? "[]"
        self.songStructureJson = (try? String(data: JSONEncoder().encode(song.songStructure), encoding: .utf8)) ?? "[]"
        self.tagsJson = (try? String(data: JSONEncoder().encode(song.tags), encoding: .utf8)) ?? "[]"
    }

    func toSong() -> Song {
        let sections = (try? JSONDecoder().decode([String: [String]].self, from: Data(sectionsJson.utf8))) ?? [:]
        let fullProgression = (try? JSONDecoder().decode([String].self, from: Data(fullProgressionJson.utf8))) ?? []
        let songStructure = (try? JSONDecoder().decode([String].self, from: Data(songStructureJson.utf8))) ?? []
        let tags = (try? JSONDecoder().decode([String].self, from: Data(tagsJson.utf8))) ?? []

        return Song(
            id: id, title: title, artist: artist, year: year,
            genre: genre, subgenre: subgenre, difficulty: difficulty,
            tags: tags, capo: capo, key: key, bpm: bpm,
            timeSignature: timeSignature, sections: sections,
            fullProgression: fullProgression, songStructure: songStructure
        )
    }
}
