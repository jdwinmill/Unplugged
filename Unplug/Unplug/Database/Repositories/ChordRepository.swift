import Foundation
import GRDB

struct ChordRepository {
    private let db: DatabaseQueue

    init(db: DatabaseQueue = AppDatabase.shared.dbQueue) {
        self.db = db
    }

    func fetch(byKey key: String) throws -> ChordDefinition? {
        try db.read { db in
            try DBChord
                .filter(Column("key") == key)
                .fetchOne(db)?
                .toChordDefinition()
        }
    }

    func fetchAll() throws -> [ChordDefinition] {
        try db.read { db in
            try DBChord
                .order(Column("key"))
                .fetchAll(db)
                .map { $0.toChordDefinition() }
        }
    }

    func fetchByType(_ type: String) throws -> [ChordDefinition] {
        try db.read { db in
            try DBChord
                .filter(Column("type") == type)
                .order(Column("key"))
                .fetchAll(db)
                .map { $0.toChordDefinition() }
        }
    }

    func search(query: String) throws -> [ChordDefinition] {
        try db.read { db in
            if query.isEmpty {
                return try DBChord
                    .order(Column("key"))
                    .fetchAll(db)
                    .map { $0.toChordDefinition() }
            }

            let pattern = FTS5Pattern(matchingAnyTokenIn: query)
            guard let pattern else { return [] }

            let sql = """
                SELECT chords.*
                FROM chords
                JOIN chords_fts ON chords_fts.rowid = chords.rowid
                WHERE chords_fts MATCH ?
                ORDER BY rank
            """
            return try DBChord
                .fetchAll(db, sql: sql, arguments: [pattern])
                .map { $0.toChordDefinition() }
        }
    }
}
