import SwiftUI

struct AmbientGlowView: View {
    let color: TypeColorSet
    @State private var pulse = false

    var body: some View {
        ZStack {
            // Circle 1: upper, blur 60
            Circle()
                .fill(
                    RadialGradient(
                        colors: [color.glow, .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 160
                    )
                )
                .frame(width: 320, height: 320)
                .blur(radius: 60)
                .position(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height * 0.25)

            // Circle 2: center, blur 80, pulsing
            Circle()
                .fill(
                    RadialGradient(
                        colors: [color.glow, .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 100
                    )
                )
                .frame(width: 200, height: 200)
                .blur(radius: 80)
                .opacity(pulse ? 0.7 : 0.4)
                .position(x: UIScreen.main.bounds.width / 2, y: UIScreen.main.bounds.height * 0.5)
        }
        .allowsHitTesting(false)
        .animation(.easeInOut(duration: 0.6), value: color.accent)
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }
}
