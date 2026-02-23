import Foundation
import GRDB

final class AppDatabase {
    static let shared = AppDatabase()

    let dbQueue: DatabaseQueue

    // Enharmonic equivalents for chord resolution
    private static let enharmonicMap: [String: String] = [
        "G#": "Ab", "G#m": "Abm", "G#7": "Ab7",
        "A#": "Bb", "A#m": "Bbm", "A#7": "Bb7",
        "C#": "Db", "D#": "Eb", "D#m": "Ebm",
    ]

    private init() {
        let path = AppDatabase.databasePath()
        do {
            dbQueue = try DatabaseQueue(path: path)
            try migrator.migrate(dbQueue)
        } catch {
            fatalError("Database setup failed: \(error)")
        }
    }

    private static func databasePath() -> String {
        let url = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Unplug", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url.appendingPathComponent("unplug.sqlite").path
    }

    private var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()

        migrator.registerMigration("v1") { db in
            try db.create(table: "songs") { t in
                t.primaryKey("id", .text).notNull()
                t.column("title", .text).notNull()
                t.column("artist", .text).notNull()
                t.column("year", .integer).notNull()
                t.column("genre", .text).notNull()
                t.column("subgenre", .text).notNull()
                t.column("difficulty", .text).notNull()
                t.column("capo", .integer).notNull()
                t.column("key", .text).notNull()
                t.column("bpm", .double).notNull()
                t.column("timeSignature", .text).notNull()
                t.column("sectionsJson", .text).notNull()
                t.column("fullProgressionJson", .text).notNull()
                t.column("songStructureJson", .text).notNull()
                t.column("tagsJson", .text).notNull()
            }

            try db.create(table: "chords") { t in
                t.primaryKey("key", .text).notNull()
                t.column("fullName", .text).notNull()
                t.column("type", .text).notNull()
                t.column("difficulty", .text).notNull()
                t.column("tip", .text).notNull()
                t.column("fretsJson", .text).notNull()
                t.column("fingersJson", .text).notNull()
                t.column("barFret", .integer).notNull()
                t.column("startFret", .integer).notNull()
            }

            try db.create(table: "song_chords") { t in
                t.column("songId", .text).notNull().references("songs", onDelete: .cascade)
                t.column("chordName", .text).notNull()
                t.primaryKey(["songId", "chordName"])
            }

            // Indexes
            try db.create(index: "idx_songs_genre", on: "songs", columns: ["genre"])
            try db.create(index: "idx_songs_difficulty", on: "songs", columns: ["difficulty"])
            try db.create(index: "idx_songs_artist", on: "songs", columns: ["artist"])
            try db.create(index: "idx_song_chords_chord", on: "song_chords", columns: ["chordName"])

            // FTS5 virtual tables
            try db.execute(sql: """
                CREATE VIRTUAL TABLE songs_fts USING fts5(
                    title, artist, genre,
                    content='songs',
                    content_rowid='rowid'
                )
            """)

            try db.execute(sql: """
                CREATE VIRTUAL TABLE chords_fts USING fts5(
                    key, fullName, type,
                    content='chords',
                    content_rowid='rowid'
                )
            """)
        }

        return migrator
    }

    // MARK: - Import

    var needsImport: Bool {
        // Also re-import if the flag is set but chords table is empty (previous failed import)
        if !UserDefaults.standard.bool(forKey: "database_imported_v1") { return true }
        let count = try? dbQueue.read { db in
            try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM chords")
        }
        return (count ?? 0) == 0
    }

    func importDataIfNeeded() async {
        guard needsImport else { return }

        do {
            let songs = try loadBundledSongs()
            let chords = try loadBundledChords()

            try await dbQueue.write { db in
                // Insert chords
                for chord in chords {
                    try DBChord(from: chord).insert(db)
                }

                // Insert songs and junction records
                for song in songs {
                    try DBSong(from: song).insert(db)

                    // Extract unique chords from fullProgression
                    let uniqueChords = Set(song.fullProgression)
                    for chordName in uniqueChords {
                        let normalized = Self.normalizeChordName(chordName)
                        try DBSongChord(songId: song.id, chordName: normalized).insert(db)
                    }
                }

                // Populate FTS indexes
                try db.execute(sql: "INSERT INTO songs_fts(songs_fts) VALUES('rebuild')")
                try db.execute(sql: "INSERT INTO chords_fts(chords_fts) VALUES('rebuild')")
            }

            UserDefaults.standard.set(true, forKey: "database_imported_v1")
        } catch {
            print("Import failed: \(error)")
        }
    }

    private static func findBundleURL(resource: String, ext: String) -> URL? {
        // Try root, then common subdirectories
        if let url = Bundle.main.url(forResource: resource, withExtension: ext) { return url }
        if let url = Bundle.main.url(forResource: resource, withExtension: ext, subdirectory: "Data") { return url }
        if let url = Bundle.main.url(forResource: resource, withExtension: ext, subdirectory: "Resources/Data") { return url }
        if let url = Bundle.main.url(forResource: resource, withExtension: ext, subdirectory: "Resources") { return url }
        return nil
    }

    private func loadBundledSongs() throws -> [Song] {
        guard let url = Self.findBundleURL(resource: "songs", ext: "json") else {
            throw DatabaseError(message: "songs.json not found in bundle")
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([Song].self, from: data)
    }

    private func loadBundledChords() throws -> [ChordDefinition] {
        guard let url = Self.findBundleURL(resource: "chords", ext: "json") else {
            throw DatabaseError(message: "chords.json not found in bundle")
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([ChordDefinition].self, from: data)
    }

    /// Load chords directly from bundle JSON (bypasses DB, used as fallback)
    static func loadChordsFromBundle() -> [ChordDefinition] {
        guard let url = findBundleURL(resource: "chords", ext: "json"),
              let data = try? Data(contentsOf: url),
              let chords = try? JSONDecoder().decode([ChordDefinition].self, from: data) else {
            return []
        }
        return chords
    }

    static func normalizeChordName(_ name: String) -> String {
        for (sharp, flat) in enharmonicMap {
            if name.hasPrefix(sharp) {
                let suffix = String(name.dropFirst(sharp.count))
                return flat + suffix
            }
        }
        return name
    }
}

struct DatabaseError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
