import Foundation
import GRDB

struct SongRepository {
    private let db: DatabaseQueue

    init(db: DatabaseQueue = AppDatabase.shared.dbQueue) {
        self.db = db
    }

    func search(query: String) throws -> [Song] {
        try db.read { db in
            if query.isEmpty {
                return try DBSong
                    .order(Column("title"))
                    .fetchAll(db)
                    .map { $0.toSong() }
            }

            let pattern = FTS5Pattern(matchingAnyTokenIn: query)
            guard let pattern else { return [] }

            let sql = """
                SELECT songs.*
                FROM songs
                JOIN songs_fts ON songs_fts.rowid = songs.rowid
                WHERE songs_fts MATCH ?
                ORDER BY rank
                LIMIT 50
            """
            return try DBSong
                .fetchAll(db, sql: sql, arguments: [pattern])
                .map { $0.toSong() }
        }
    }

    func fetchAll() throws -> [Song] {
        try db.read { db in
            try DBSong
                .order(Column("title"))
                .fetchAll(db)
                .map { $0.toSong() }
        }
    }

    func songsContaining(chord: String) throws -> [Song] {
        try db.read { db in
            let sql = """
                SELECT songs.*
                FROM songs
                JOIN song_chords ON song_chords.songId = songs.id
                WHERE song_chords.chordName = ?
                ORDER BY songs.title
            """
            return try DBSong
                .fetchAll(db, sql: sql, arguments: [chord])
                .map { $0.toSong() }
        }
    }

    func fetch(byId id: String) throws -> Song? {
        try db.read { db in
            try DBSong
                .filter(Column("id") == id)
                .fetchOne(db)?
                .toSong()
        }
    }
}
