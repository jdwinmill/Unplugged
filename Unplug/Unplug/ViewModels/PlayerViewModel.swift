import SwiftUI
import SwiftData
import Combine

@Observable
final class PlayerViewModel {
    // MARK: - Playlist State
    var playlist: [String] = ["C", "G", "Am", "F"]
    var currentIndex: Int = 0
    var sectionMap: [SectionEntry] = []
    var activeSong: Song?

    // MARK: - Playback
    var isPlaying: Bool = false
    var playSpeed: Int = 3

    // MARK: - UI Overlays
    var showSearch: Bool = false
    var showSettings: Bool = false
    var showSpeedDialog: Bool = false

    // MARK: - Animation
    var animationKey: Int = 0

    // MARK: - Timer
    var timerEnabled: Bool = false
    var timerDuration: Int = 4
    var timerRemaining: Int = 4
    var isTimerRunning: Bool = false

    // MARK: - Display
    var leftHanded: Bool = false
    var swipeOffset: CGFloat = 0

    // MARK: - Chord Lookup Cache
    private(set) var chordCache: [String: ChordDefinition] = [:]

    // MARK: - Timers
    private var playbackTimer: Timer?
    private var countdownTimer: Timer?

    // MARK: - Computed Properties

    var currentChordKey: String {
        guard currentIndex >= 0 && currentIndex < playlist.count else { return "C" }
        return playlist[currentIndex]
    }

    var currentChord: ChordDefinition? {
        chordCache[currentChordKey]
    }

    var currentChordType: ChordType {
        currentChord?.chordType ?? .major
    }

    var typeColor: TypeColorSet {
        TypeColors.colors(for: currentChordType)
    }

    var currentSection: String? {
        sectionMap.first { currentIndex >= $0.start && currentIndex <= $0.end }?.name
    }

    var progress: Double {
        guard playlist.count > 0 else { return 0 }
        return Double(currentIndex + 1) / Double(playlist.count)
    }

    // MARK: - Initialization

    func loadChordCache() {
        do {
            let repo = ChordRepository()
            let allChords = try repo.fetchAll()
            if !allChords.isEmpty {
                chordCache = Dictionary(uniqueKeysWithValues: allChords.map { ($0.key, $0) })
                return
            }
        } catch {
            print("Failed to load chord cache from DB: \(error)")
        }

        // Fallback: load directly from bundled JSON
        let bundled = AppDatabase.loadChordsFromBundle()
        if !bundled.isEmpty {
            chordCache = Dictionary(uniqueKeysWithValues: bundled.map { ($0.key, $0) })
        }
    }

    // MARK: - Navigation

    func goNext() {
        guard currentIndex < playlist.count - 1 else {
            if timerEnabled { isTimerRunning = false }
            return
        }
        currentIndex += 1
        animationKey += 1
        if timerEnabled { timerRemaining = timerDuration }
    }

    func goPrev() {
        guard currentIndex > 0 else { return }
        currentIndex -= 1
        animationKey += 1
        if timerEnabled { timerRemaining = timerDuration }
    }

    func jumpTo(index: Int) {
        guard index >= 0 && index < playlist.count else { return }
        currentIndex = index
        animationKey += 1
        stopPlayback()
    }

    // MARK: - Playback

    func togglePlayback() {
        if isPlaying {
            stopPlayback()
        } else {
            if currentIndex >= playlist.count - 1 {
                currentIndex = 0
                animationKey += 1
            }
            startPlayback()
        }
    }

    private func startPlayback() {
        isPlaying = true
        playbackTimer?.invalidate()
        playbackTimer = Timer.scheduledTimer(withTimeInterval: TimeInterval(playSpeed), repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.currentIndex < self.playlist.count - 1 {
                    self.currentIndex += 1
                    self.animationKey += 1
                } else {
                    self.stopPlayback()
                }
            }
        }
    }

    func stopPlayback() {
        isPlaying = false
        playbackTimer?.invalidate()
        playbackTimer = nil
    }

    func restartPlayback() {
        stopPlayback()
        startPlayback()
    }

    // MARK: - Auto-advance Timer

    func toggleTimer() {
        if isTimerRunning {
            stopCountdown()
        } else {
            timerRemaining = timerDuration
            startCountdown()
        }
    }

    private func startCountdown() {
        isTimerRunning = true
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                if self.timerRemaining <= 1 {
                    self.goNext()
                    self.timerRemaining = self.timerDuration
                } else {
                    self.timerRemaining -= 1
                }
            }
        }
    }

    private func stopCountdown() {
        isTimerRunning = false
        countdownTimer?.invalidate()
        countdownTimer = nil
    }

    // MARK: - Song Loading

    func loadSong(_ song: Song) {
        var flatChords: [String] = []
        var newSectionMap: [SectionEntry] = []

        if !song.sections.isEmpty && !song.songStructure.isEmpty {
            for sectionName in song.songStructure {
                guard let sectionChords = song.sections[sectionName] else { continue }
                let startIdx = flatChords.count
                for chord in sectionChords {
                    flatChords.append(chord)
                }
                if flatChords.count > startIdx {
                    newSectionMap.append(SectionEntry(
                        name: Self.normalizeSectionName(sectionName),
                        start: startIdx,
                        end: flatChords.count - 1
                    ))
                }
            }
        } else if !song.fullProgression.isEmpty {
            flatChords = song.fullProgression
        }

        guard !flatChords.isEmpty else { return }

        playlist = flatChords
        sectionMap = newSectionMap
        currentIndex = 0
        animationKey += 1
        showSearch = false
        activeSong = song
        stopPlayback()

        // Speed from BPM
        if song.bpm > 0 {
            playSpeed = max(1, min(10, Int(round(240.0 / song.bpm))))
        }

        if timerEnabled {
            timerRemaining = timerDuration
        }
    }

    // MARK: - Playlist Editing

    func addToPlaylist(_ key: String) {
        guard !playlist.contains(key) else { return }
        playlist.append(key)
        activeSong = nil
        sectionMap = []
    }

    func removeFromPlaylist(_ key: String) {
        guard let idx = playlist.firstIndex(of: key), playlist.count > 1 else { return }
        playlist.remove(at: idx)
        if currentIndex >= playlist.count {
            currentIndex = playlist.count - 1
        } else if idx < currentIndex {
            currentIndex -= 1
        }
    }

    // MARK: - Settings Persistence

    func loadSettings(from context: ModelContext) {
        let descriptor = FetchDescriptor<UserSettings>()
        if let settings = try? context.fetch(descriptor).first {
            leftHanded = settings.leftHanded
            playSpeed = settings.defaultSpeed
            timerEnabled = settings.timerEnabled
            timerDuration = settings.timerDuration
            timerRemaining = settings.timerDuration
        }
    }

    func saveSettings(to context: ModelContext) {
        let descriptor = FetchDescriptor<UserSettings>()
        let settings: UserSettings
        if let existing = try? context.fetch(descriptor).first {
            settings = existing
        } else {
            settings = UserSettings()
            context.insert(settings)
        }
        settings.leftHanded = leftHanded
        settings.defaultSpeed = playSpeed
        settings.timerEnabled = timerEnabled
        settings.timerDuration = timerDuration
        try? context.save()
    }

    // MARK: - Helpers

    private static func normalizeSectionName(_ name: String) -> String {
        // Fix single-char artifacts from data
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count <= 1 { return "Section" }
        return trimmed
    }

    deinit {
        playbackTimer?.invalidate()
        countdownTimer?.invalidate()
    }
}
