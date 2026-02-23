import Foundation

struct ChordDefinition: Codable, Identifiable, Hashable {
    let key: String
    let name: String
    let type: String
    let difficulty: String
    let tip: String
    let frets: [Int]
    let fingers: [String]
    let barFret: Int
    let startFret: Int

    var id: String { key }

    var chordType: ChordType {
        ChordType(rawValue: type) ?? .other
    }
}
