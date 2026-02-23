import SwiftUI

struct ConveyorBeltView: View {
    @Bindable var vm: PlayerViewModel
    let typeColor: TypeColorSet

    private let slotWidth: CGFloat = 64
    private let gap: CGFloat = 4
    private var step: CGFloat { slotWidth + gap }
    private let containerWidth: CGFloat = 340
    private let containerHeight: CGFloat = 44

    var body: some View {
        // Where the active chip's leading edge should be (centered in container)
        let activeLeadingX = (containerWidth - slotWidth) / 2

        // Shift the whole strip so chip[currentIndex] starts at activeLeadingX
        // chip[i] leading edge in strip-local coords = i * step
        let stripX = activeLeadingX - CGFloat(vm.currentIndex) * step

        ZStack(alignment: .leading) {
            // Fixed highlight — dead center, never moves
            RoundedRectangle(cornerRadius: 22)
                .fill(typeColor.accent.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(typeColor.accent.opacity(0.25), lineWidth: 1)
                )
                .frame(width: slotWidth, height: containerHeight)
                .offset(x: activeLeadingX)
                .shadow(color: typeColor.accent.opacity(0.15), radius: 8)

            // Sliding strip — leading-aligned, offset positions it
            HStack(spacing: gap) {
                ForEach(Array(vm.playlist.enumerated()), id: \.offset) { index, key in
                    let isActive = index == vm.currentIndex

                    Text(key)
                        .font(AppFonts.outfit(isActive ? 16 : 14, weight: isActive ? .bold : .medium))
                        .foregroundStyle(chipColor(index: index))
                        .frame(width: slotWidth, height: containerHeight)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            vm.jumpTo(index: index)
                        }
                }
            }
            .offset(x: stripX)
            .animation(.timingCurve(0.25, 1, 0.5, 1, duration: 0.5), value: vm.currentIndex)
        }
        .frame(width: containerWidth, height: containerHeight, alignment: .leading)
        .clipped()
    }

    private func chipColor(index: Int) -> Color {
        let distance = abs(index - vm.currentIndex)
        let isPast = index < vm.currentIndex

        if index == vm.currentIndex { return typeColor.accent }
        if distance > 3 { return .clear }
        if distance > 2 { return AppColors.chipFar.opacity(0.3) }
        if isPast { return AppColors.chipPast }
        return AppColors.chipFuture
    }
}
