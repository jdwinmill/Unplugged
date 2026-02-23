import Foundation
import GRDB

struct DBChord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "chords"

    let key: String
    let fullName: String
    let type: String
    let difficulty: String
    let tip: String
    let fretsJson: String
    let fingersJson: String
    let barFret: Int
    let startFret: Int

    init(from chord: ChordDefinition) {
        self.key = chord.key
        self.fullName = chord.name
        self.type = chord.type
        self.difficulty = chord.difficulty
        self.tip = chord.tip
        self.fretsJson = (try? String(data: JSONEncoder().encode(chord.frets), encoding: .utf8)) ?? "[]"
        self.fingersJson = (try? String(data: JSONEncoder().encode(chord.fingers), encoding: .utf8)) ?? "[]"
        self.barFret = chord.barFret
        self.startFret = chord.startFret
    }

    func toChordDefinition() -> ChordDefinition {
        let frets = (try? JSONDecoder().decode([Int].self, from: Data(fretsJson.utf8))) ?? []
        let fingers = (try? JSONDecoder().decode([String].self, from: Data(fingersJson.utf8))) ?? []
        return ChordDefinition(
            key: key, name: fullName, type: type, difficulty: difficulty,
            tip: tip, frets: frets, fingers: fingers,
            barFret: barFret, startFret: startFret
        )
    }
}
