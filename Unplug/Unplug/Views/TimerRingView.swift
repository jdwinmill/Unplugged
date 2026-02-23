import SwiftUI

struct TimerRingView: View {
    let seconds: Int
    let total: Int
    let isRunning: Bool

    private let radius: CGFloat = 19
    private var circumference: CGFloat { 2 * .pi * radius }

    private var progress: CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(total - seconds) / CGFloat(total)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(AppColors.surfaceBorder, lineWidth: 2.5)
                .frame(width: 46, height: 46)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(AppColors.timerRed, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: radius * 2, height: radius * 2)
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.3), value: progress)
        }
        .frame(width: 46, height: 46)
    }
}
