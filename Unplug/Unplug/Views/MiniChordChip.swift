import SwiftUI

struct MiniChordChip: View {
    let chordKey: String
    let chordCache: [String: ChordDefinition]

    var body: some View {
        let tc = TypeColors.colors(for: chordCache[chordKey]?.chordType ?? .major)

        Text(chordKey)
            .font(AppFonts.outfit(11, weight: .semibold))
            .foregroundStyle(tc.accent)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(tc.bg)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(tc.glow, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
