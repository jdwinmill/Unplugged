import SwiftUI

struct ProgressBarView: View {
    let progress: Double
    let accentColor: Color

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color(hex: 0x111111))
                    .frame(height: 2)

                Rectangle()
                    .fill(accentColor)
                    .frame(width: geo.size.width * progress, height: 2)
                    .shadow(color: accentColor.opacity(0.31), radius: 4, y: 0)
                    .animation(.easeOut(duration: 0.4), value: progress)
            }
        }
        .frame(width: 260, height: 2)
        .clipShape(RoundedRectangle(cornerRadius: 1))
    }
}
