import SwiftUI

struct TransportControlsView: View {
    @Bindable var vm: PlayerViewModel

    var body: some View {
        HStack(spacing: 16) {
            // Speed button
            Button {
                vm.showSpeedDialog = true
            } label: {
                Text("\(vm.playSpeed)s")
                    .font(AppFonts.mono(12, weight: .bold))
                    .foregroundStyle(AppColors.textMuted)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppColors.surfaceHighlight)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(AppColors.surfaceBorder, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            // Play/Pause button
            Button {
                vm.togglePlayback()
            } label: {
                ZStack {
                    Circle()
                        .fill(vm.isPlaying ? vm.typeColor.accent : AppColors.surfaceHighlight)
                        .frame(width: 52, height: 52)
                        .overlay(
                            Circle()
                                .stroke(vm.isPlaying ? vm.typeColor.accent : Color(hex: 0x2A2A2A), lineWidth: 2)
                        )
                        .shadow(color: vm.isPlaying ? vm.typeColor.glowMed : .clear, radius: 12)

                    if vm.isPlaying {
                        // Pause icon
                        HStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 1)
                                .fill(Color.black)
                                .frame(width: 4, height: 16)
                            RoundedRectangle(cornerRadius: 1)
                                .fill(Color.black)
                                .frame(width: 4, height: 16)
                        }
                    } else {
                        // Play icon
                        Image(systemName: "play.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(Color(hex: 0x666666))
                            .offset(x: 1)
                    }
                }
            }
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 0.5)
                    .onEnded { _ in
                        vm.showSpeedDialog = true
                    }
            )

            // Counter
            HStack(spacing: 0) {
                Text("\(vm.currentIndex + 1)")
                    .foregroundStyle(vm.typeColor.accent)
                Text("/\(vm.playlist.count)")
                    .foregroundStyle(Color(hex: 0x222222))
            }
            .font(AppFonts.mono(12, weight: .bold))
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(minWidth: 52)
            .background(AppColors.surfaceHighlight)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(AppColors.surfaceBorder, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}
