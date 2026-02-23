import SwiftUI

struct TopBarView: View {
    @Bindable var vm: PlayerViewModel

    var body: some View {
        HStack(spacing: 4) {
            Spacer()

            if vm.timerEnabled {
                Button {
                    vm.toggleTimer()
                } label: {
                    ZStack {
                        TimerRingView(
                            seconds: vm.timerRemaining,
                            total: vm.timerDuration,
                            isRunning: vm.isTimerRunning
                        )
                        Text(vm.isTimerRunning ? "\(vm.timerRemaining)" : "\(vm.timerDuration)")
                            .font(AppFonts.mono(13, weight: .bold))
                            .foregroundStyle(vm.isTimerRunning ? AppColors.timerRed : Color(hex: 0x444444))
                    }
                    .frame(width: 44, height: 44)
                }
            }

            // Search
            Button {
                vm.showSearch = true
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color(hex: 0x444444))
                    .padding(10)
            }

            // Settings
            Button {
                vm.showSettings = true
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color(hex: 0x444444))
                    .rotationEffect(.degrees(90))
                    .padding(10)
            }
        }
        .padding(.top, 54)
        .padding(.horizontal, 16)
    }
}
