import SwiftUI

struct ChordDisplayView: View {
    let chordKey: String
    let chord: ChordDefinition?
    let typeColor: TypeColorSet
    let animationKey: Int

    var body: some View {
        VStack(spacing: 0) {
            Text(chordKey)
                .font(AppFonts.outfit(80, weight: .ultraLight))
                .tracking(-4)
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            if let chord {
                Text(chord.name.uppercased())
                    .font(AppFonts.mono(10, weight: .bold))
                    .tracking(4)
                    .foregroundStyle(typeColor.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(typeColor.bg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(typeColor.glow, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.top, 6)
                    .padding(.bottom, 8)
            } else {
                Text(chordKey.uppercased())
                    .font(AppFonts.mono(10, weight: .bold))
                    .tracking(4)
                    .foregroundStyle(AppColors.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(AppColors.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.top, 6)
                    .padding(.bottom, 8)
            }
        }
        .id(chordKey + String(animationKey))
        .transition(.asymmetric(
            insertion: .opacity.combined(with: .offset(y: 8)),
            removal: .opacity
        ))
    }
}
