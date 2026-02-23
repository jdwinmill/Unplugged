import SwiftUI

struct SpeedDialogView: View {
    @Bindable var vm: PlayerViewModel
    let speeds = [1, 2, 3, 4, 5, 6, 8, 10]

    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
                .onTapGesture { vm.showSpeedDialog = false }

            VStack(spacing: 0) {
                Text("Playback Speed")
                    .font(AppFonts.outfit(16, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.bottom, 4)

                Text("Seconds per chord change")
                    .font(AppFonts.outfit(12))
                    .foregroundStyle(AppColors.textMuted)
                    .padding(.bottom, 20)

                // Speed buttons
                HStack(spacing: 6) {
                    ForEach(speeds, id: \.self) { speed in
                        Button {
                            vm.playSpeed = speed
                            if vm.isPlaying { vm.restartPlayback() }
                        } label: {
                            Text("\(speed)")
                                .font(AppFonts.mono(15, weight: .bold))
                                .foregroundStyle(vm.playSpeed == speed ? .black : AppColors.textSecondary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(vm.playSpeed == speed ? vm.typeColor.accent : AppColors.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(vm.playSpeed == speed ? vm.typeColor.accent : AppColors.surfaceBorder, lineWidth: 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .shadow(color: vm.playSpeed == speed ? vm.typeColor.glowMed : .clear, radius: 6)
                        }
                    }
                }
                .padding(.bottom, 20)

                // BPM display
                if let bpm = vm.activeSong?.bpm, bpm > 0 {
                    Text("Original BPM: \(Int(bpm))")
                        .font(AppFonts.mono(11))
                        .foregroundStyle(AppColors.textTertiary)
                        .padding(.bottom, 16)
                }

                // Done button
                Button {
                    vm.showSpeedDialog = false
                } label: {
                    Text("Done")
                        .font(AppFonts.outfit(15, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(vm.typeColor.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(24)
            .background(AppColors.surfaceHighlight)
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color(hex: 0x2A2A2A), lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.8), radius: 30)
            .padding(.horizontal, 40)
        }
    }
}
