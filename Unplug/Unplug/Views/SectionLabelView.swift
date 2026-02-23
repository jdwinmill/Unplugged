import SwiftUI

struct SectionLabelView: View {
    let name: String

    var body: some View {
        Text(name.uppercased())
            .font(AppFonts.mono(10, weight: .bold))
            .tracking(3)
            .foregroundStyle(AppColors.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 4)
            .background(AppColors.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(AppColors.surfaceBorder, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .transition(.opacity)
    }
}
