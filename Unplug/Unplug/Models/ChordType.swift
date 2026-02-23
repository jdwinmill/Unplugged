import Foundation

enum ChordType: String, Codable, CaseIterable {
    case major
    case minor
    case seventh = "7th"
    case other
}
