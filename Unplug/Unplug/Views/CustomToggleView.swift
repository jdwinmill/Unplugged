import SwiftUI

struct CustomToggleView: View {
    @Binding var isOn: Bool
    var color: Color = Color(hex: 0x4EE1C0)

    var body: some View {
        Button {
            withAnimation(.easeOut(duration: 0.2)) {
                isOn.toggle()
            }
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? color : AppColors.surfaceBorder)
                    .frame(width: 50, height: 30)

                Circle()
                    .fill(.white)
                    .frame(width: 24, height: 24)
                    .shadow(color: .black.opacity(0.5), radius: 2, y: 1)
                    .padding(3)
            }
        }
    }
}
