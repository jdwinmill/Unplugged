import SwiftUI

enum AppColors {
    static let background = Color.black
    static let surface = Color(hex: 0x0A0A0A)
    static let surfaceBorder = Color(hex: 0x1A1A1A)
    static let surfaceHighlight = Color(hex: 0x111111)
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: 0x555555)
    static let textTertiary = Color(hex: 0x333333)
    static let textDim = Color(hex: 0x222222)
    static let textMuted = Color(hex: 0x444444)
    static let capoGold = Color(hex: 0xFBBF24)
    static let timerRed = Color(hex: 0xFF5C5C)
    static let timerDim = Color(hex: 0xFF5C5C).opacity(0.125)

    // Difficulty colors
    static let difficultyBeginner = Color(hex: 0x4EE1C0)
    static let difficultyIntermediate = Color(hex: 0xFBBF24)
    static let difficultyAdvanced = Color(hex: 0xFF5C5C)

    // Fretboard
    static let fretboardTop = Color(hex: 0x1A1612)
    static let fretboardBottom = Color(hex: 0x0F0D0A)
    static let fretLine = Color(hex: 0x2A2420)
    static let fretHighlight = Color(hex: 0x3D3530)
    static let inlayDot = Color(hex: 0x1A1714)
    static let nutBone = Color(hex: 0xE8E0D4)
    static let nutHighlight = Color(hex: 0xF5EFE6)
    static let stringPlayed = Color(hex: 0x8A8078)
    static let stringMuted = Color(hex: 0x1A1714)

    // Conveyor
    static let chipPast = Color(hex: 0x2A2A2A)
    static let chipFuture = Color(hex: 0x555555)
    static let chipFar = Color(hex: 0x1A1A1A)
}

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: opacity
        )
    }
}
