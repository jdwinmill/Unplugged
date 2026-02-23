import Foundation

struct Song: Codable, Identifiable, Hashable {
    let id: String
    let title: String
    let artist: String
    let year: Int
    let genre: String
    let subgenre: String
    let difficulty: String
    let tags: [String]
    let capo: Int
    let key: String
    let bpm: Double
    let timeSignature: String
    let sections: [String: [String]]
    let fullProgression: [String]
    let songStructure: [String]
}
