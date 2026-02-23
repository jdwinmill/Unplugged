import SwiftUI
import SwiftData

struct SettingsView: View {
    @Bindable var vm: PlayerViewModel
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("Settings")
                    .font(AppFonts.outfit(32, weight: .ultraLight))
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    vm.saveSettings(to: modelContext)
                    vm.showSettings = false
                } label: {
                    Text("Done")
                        .font(AppFonts.outfit(15, weight: .semibold))
                        .foregroundStyle(vm.typeColor.accent)
                }
            }
            .padding(.bottom, 32)

            // Auto-advance
            VStack(spacing: 0) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Auto-advance")
                            .font(AppFonts.outfit(15, weight: .medium))
                            .foregroundStyle(.white)
                        Text("Timer between chords")
                            .font(AppFonts.outfit(12))
                            .foregroundStyle(AppColors.textMuted)
                    }
                    Spacer()
                    CustomToggleView(isOn: $vm.timerEnabled, color: AppColors.timerRed)
                        .onChange(of: vm.timerEnabled) { _, newValue in
                            if !newValue {
                                vm.isTimerRunning = false
                            }
                        }
                }

                if vm.timerEnabled {
                    HStack(spacing: 12) {
                        Text("SEC")
                            .font(AppFonts.mono(10, weight: .bold))
                            .tracking(1)
                            .foregroundStyle(AppColors.textMuted)

                        HStack(spacing: 6) {
                            ForEach([2, 4, 6, 8, 10], id: \.self) { sec in
                                Button {
                                    vm.timerDuration = sec
                                    vm.timerRemaining = sec
                                } label: {
                                    Text("\(sec)")
                                        .font(AppFonts.mono(15, weight: .semibold))
                                        .foregroundStyle(vm.timerDuration == sec ? .white : AppColors.textMuted)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 40)
                                        .background(vm.timerDuration == sec ? AppColors.timerRed : .black)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(vm.timerDuration == sec ? AppColors.timerRed : AppColors.surfaceBorder, lineWidth: 1)
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                        .shadow(color: vm.timerDuration == sec ? AppColors.timerRed.opacity(0.125) : .clear, radius: 6)
                                }
                            }
                        }
                    }
                    .padding(.top, 16)
                    .overlay(alignment: .top) {
                        Rectangle()
                            .fill(AppColors.surfaceBorder)
                            .frame(height: 1)
                    }
                }
            }
            .padding(16)
            .background(AppColors.surface)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.surfaceBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.bottom, 10)

            // Left-handed
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Left-handed")
                        .font(AppFonts.outfit(15, weight: .medium))
                        .foregroundStyle(.white)
                    Text("Mirror diagrams")
                        .font(AppFonts.outfit(12))
                        .foregroundStyle(AppColors.textMuted)
                }
                Spacer()
                CustomToggleView(isOn: $vm.leftHanded)
            }
            .padding(16)
            .background(AppColors.surface)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.surfaceBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.bottom, 10)

            // Playlist
            VStack(alignment: .leading, spacing: 12) {
                Text("PLAYLIST")
                    .font(AppFonts.mono(10, weight: .bold))
                    .tracking(2)
                    .foregroundStyle(AppColors.textMuted)

                FlowLayout(spacing: 6) {
                    ForEach(Array(vm.playlist.enumerated()), id: \.offset) { index, key in
                        let tc = TypeColors.colors(for: vm.chordCache[key]?.chordType ?? .major)
                        HStack(spacing: 8) {
                            Text(key)
                                .font(AppFonts.outfit(15, weight: .semibold))
                                .foregroundStyle(tc.accent)
                            if vm.playlist.count > 1 {
                                Button {
                                    vm.removeFromPlaylist(key)
                                } label: {
                                    Text("×")
                                        .font(.system(size: 11))
                                        .foregroundStyle(AppColors.textSecondary)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(AppColors.surfaceBorder)
                                        .clipShape(RoundedRectangle(cornerRadius: 6))
                                }
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.black)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppColors.surfaceBorder, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(16)
            .background(AppColors.surface)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppColors.surfaceBorder, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Spacer()

            // Footer
            Text("SWIPE · TAP · PLAY")
                .font(AppFonts.mono(9, weight: .regular))
                .tracking(2)
                .foregroundStyle(AppColors.textDim)
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
        }
        .padding(.top, 54)
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .background(Color.black.opacity(0.96))
    }
}
