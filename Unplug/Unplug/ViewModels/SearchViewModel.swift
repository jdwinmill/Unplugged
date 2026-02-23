import SwiftUI

@Observable
final class SearchViewModel {
    var searchQuery: String = ""
    var searchMode: SearchMode = .songs
    var chordFilter: ChordFilter = .all

    var songResults: [Song] = []
    var chordResults: [ChordDefinition] = []

    private let songRepo = SongRepository()
    private let chordRepo = ChordRepository()

    enum SearchMode: String, CaseIterable {
        case songs = "Songs"
        case chords = "Chords"
    }

    enum ChordFilter: String, CaseIterable {
        case all = "All"
        case major = "Major"
        case minor = "Minor"
        case seventh = "7th"
        case other = "Other"

        var color: Color {
            switch self {
            case .all: return Color(hex: 0x4EE1C0)
            case .major: return Color(hex: 0x4EE1C0)
            case .minor: return Color(hex: 0xA78BFA)
            case .seventh: return Color(hex: 0xFBBF24)
            case .other: return Color(hex: 0xF472B6)
            }
        }

        var typeString: String? {
            switch self {
            case .all: return nil
            case .major: return "major"
            case .minor: return "minor"
            case .seventh: return "7th"
            case .other: return "other"
            }
        }
    }

    var modeColor: Color {
        searchMode == .songs ? Color(hex: 0xA78BFA) : Color(hex: 0x4EE1C0)
    }

    func performSearch() {
        switch searchMode {
        case .songs:
            songResults = (try? songRepo.search(query: searchQuery)) ?? []
        case .chords:
            if let typeFilter = chordFilter.typeString {
                let all = (try? chordRepo.fetchByType(typeFilter)) ?? []
                if searchQuery.isEmpty {
                    chordResults = all
                } else {
                    let q = searchQuery.lowercased()
                    chordResults = all.filter {
                        $0.key.lowercased().contains(q) || $0.name.lowercased().contains(q)
                    }
                }
            } else {
                if searchQuery.isEmpty {
                    chordResults = (try? chordRepo.fetchAll()) ?? []
                } else {
                    chordResults = (try? chordRepo.search(query: searchQuery)) ?? []
                }
            }
        }
    }

    func clear() {
        searchQuery = ""
        songResults = []
        chordResults = []
    }
}
