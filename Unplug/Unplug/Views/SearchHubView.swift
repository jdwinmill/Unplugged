import SwiftUI

struct SearchHubView: View {
    @Bindable var playerVM: PlayerViewModel
    @State private var searchVM = SearchViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Search bar + Done
            HStack(spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppColors.textMuted)

                    TextField(
                        searchVM.searchMode == .songs ? "Search songs or artists..." : "Search chords...",
                        text: $searchVM.searchQuery
                    )
                    .font(AppFonts.outfit(16))
                    .foregroundStyle(.white)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .onChange(of: searchVM.searchQuery) { _, _ in
                        searchVM.performSearch()
                    }

                    if !searchVM.searchQuery.isEmpty {
                        Button {
                            searchVM.searchQuery = ""
                            searchVM.performSearch()
                        } label: {
                            Text("×")
                                .font(.system(size: 12))
                                .foregroundStyle(AppColors.textSecondary)
                                .frame(width: 20, height: 20)
                                .background(AppColors.surfaceBorder)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
                .background(AppColors.surface)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColors.surfaceBorder, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 14))

                Button {
                    playerVM.showSearch = false
                    searchVM.clear()
                } label: {
                    Text("Done")
                        .font(AppFonts.outfit(15, weight: .semibold))
                        .foregroundStyle(searchVM.modeColor)
                }
            }
            .padding(.bottom, 12)

            // Mode tabs
            HStack(spacing: 4) {
                ForEach(SearchViewModel.SearchMode.allCases, id: \.self) { mode in
                    Button {
                        searchVM.searchMode = mode
                        searchVM.searchQuery = ""
                        searchVM.performSearch()
                    } label: {
                        Text(mode.rawValue)
                            .font(AppFonts.outfit(14, weight: searchVM.searchMode == mode ? .bold : .medium))
                            .foregroundStyle(searchVM.searchMode == mode ? .black : AppColors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(searchVM.searchMode == mode ? searchVM.modeColor : .clear)
                            .clipShape(RoundedRectangle(cornerRadius: 11))
                    }
                }
            }
            .padding(4)
            .background(AppColors.surface)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppColors.surfaceBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .padding(.bottom, 14)

            // Content
            if searchVM.searchMode == .songs {
                songsContent
            } else {
                chordsContent
            }
        }
        .padding(.top, 54)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .background(Color.black.opacity(0.96))
        .onAppear {
            searchVM.performSearch()
        }
    }

    // MARK: - Songs

    private var songsContent: some View {
        ScrollView {
            if searchVM.songResults.isEmpty {
                VStack(spacing: 8) {
                    Text("No songs found")
                        .font(AppFonts.outfit(18, weight: .light))
                        .foregroundStyle(AppColors.textTertiary)
                    Text("Try a different search")
                        .font(AppFonts.outfit(13))
                        .foregroundStyle(AppColors.textDim)
                }
                .padding(.top, 60)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(searchVM.songResults) { song in
                        songCard(song)
                    }
                }
            }
        }
    }

    private func songCard(_ song: Song) -> some View {
        Button {
            playerVM.loadSong(song)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(song.title)
                            .font(AppFonts.outfit(16, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(song.artist)
                            .font(AppFonts.outfit(12))
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text(song.genre.uppercased())
                        .font(AppFonts.mono(9, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(AppColors.textSecondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(AppColors.surfaceHighlight)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(AppColors.surfaceBorder, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                // Chord chips
                let uniqueChords = uniqueChordsForSong(song)
                if !uniqueChords.isEmpty {
                    FlowLayout(spacing: 4) {
                        ForEach(uniqueChords, id: \.self) { chord in
                            MiniChordChip(chordKey: chord, chordCache: playerVM.chordCache)
                        }
                    }
                }

                // Metadata
                HStack(spacing: 8) {
                    Text("TAP TO LOAD")
                        .font(AppFonts.mono(10, weight: .regular))
                        .tracking(0.5)
                        .foregroundStyle(AppColors.textTertiary)
                    if !song.songStructure.isEmpty {
                        Text("· \(song.songStructure.count) SECTIONS")
                            .font(AppFonts.mono(10, weight: .regular))
                            .tracking(0.5)
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    if song.bpm > 0 {
                        Text("· \(Int(song.bpm)) BPM")
                            .font(AppFonts.mono(10, weight: .regular))
                            .tracking(0.5)
                            .foregroundStyle(AppColors.textTertiary)
                    }
                }
            }
            .padding(16)
            .background(AppColors.surface)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.surfaceBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private func uniqueChordsForSong(_ song: Song) -> [String] {
        let allChords: [String]
        if !song.sections.isEmpty {
            allChords = song.sections.values.flatMap { $0 }
        } else {
            allChords = song.fullProgression
        }
        var seen = Set<String>()
        return allChords.filter { seen.insert($0).inserted }
    }

    // MARK: - Chords

    private var chordsContent: some View {
        VStack(spacing: 12) {
            // Filter pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(SearchViewModel.ChordFilter.allCases, id: \.self) { filter in
                        Button {
                            searchVM.chordFilter = filter
                            searchVM.performSearch()
                        } label: {
                            Text(filter.rawValue)
                                .font(AppFonts.outfit(12, weight: .semibold))
                                .foregroundStyle(searchVM.chordFilter == filter ? .black : AppColors.textSecondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(searchVM.chordFilter == filter ? filter.color : AppColors.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(searchVM.chordFilter == filter ? filter.color : AppColors.surfaceBorder, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                        }
                    }
                }
            }

            // Chord grid
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                    ForEach(searchVM.chordResults) { chord in
                        chordCard(chord)
                    }
                }
                .padding(.bottom, 20)
            }
        }
    }

    private func chordCard(_ chord: ChordDefinition) -> some View {
        let inPlaylist = playerVM.playlist.contains(chord.key)
        let tc = TypeColors.colors(for: chord.chordType)

        return Button {
            if inPlaylist {
                playerVM.removeFromPlaylist(chord.key)
            } else {
                playerVM.addToPlaylist(chord.key)
            }
        } label: {
            VStack(spacing: 2) {
                Text(chord.key)
                    .font(AppFonts.outfit(24, weight: .light))
                    .foregroundStyle(inPlaylist ? tc.accent : .white)
                Text(chord.type.uppercased())
                    .font(AppFonts.mono(9, weight: .semibold))
                    .tracking(0.5)
                    .foregroundStyle(AppColors.textMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .padding(.horizontal, 10)
            .background(inPlaylist ? tc.bg : AppColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(inPlaylist ? tc.glowMed : AppColors.surfaceBorder, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(alignment: .topTrailing) {
                if inPlaylist {
                    Circle()
                        .fill(tc.accent)
                        .frame(width: 6, height: 6)
                        .shadow(color: tc.glowMed, radius: 3)
                        .padding(7)
                }
            }
            .overlay(alignment: .topLeading) {
                Circle()
                    .fill(difficultyColor(chord.difficulty))
                    .frame(width: 6, height: 6)
                    .opacity(0.7)
                    .padding(7)
            }
        }
    }

    private func difficultyColor(_ difficulty: String) -> Color {
        switch difficulty {
        case "beginner": return AppColors.difficultyBeginner
        case "intermediate": return AppColors.difficultyIntermediate
        case "advanced": return AppColors.difficultyAdvanced
        default: return AppColors.textSecondary
        }
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 4

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
