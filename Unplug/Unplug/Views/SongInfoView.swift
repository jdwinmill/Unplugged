import SwiftUI

struct SongInfoView: View {
    let song: Song

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 0) {
                Text(song.title)
                    .font(AppFonts.outfit(13, weight: .medium))
                    .foregroundStyle(AppColors.textSecondary)
                Text(" · ")
                    .foregroundStyle(AppColors.textTertiary)
                Text(song.artist)
                    .font(AppFonts.outfit(13, weight: .medium))
                    .foregroundStyle(Color(hex: 0x3A3A3A))
            }
            .lineLimit(1)

            if song.capo > 0 {
                Text("CAPO \(song.capo)")
                    .font(AppFonts.mono(9, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(AppColors.capoGold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AppColors.capoGold.opacity(0.063))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(AppColors.capoGold.opacity(0.125), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}
