import SwiftUI
import UIKit

enum AppFonts {
    static func outfit(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let weightName: String
        switch weight {
        case .ultraLight: weightName = "Outfit-ExtraLight"
        case .thin: weightName = "Outfit-Thin"
        case .light: weightName = "Outfit-Light"
        case .regular: weightName = "Outfit-Regular"
        case .medium: weightName = "Outfit-Medium"
        case .semibold: weightName = "Outfit-SemiBold"
        case .bold: weightName = "Outfit-Bold"
        case .heavy: weightName = "Outfit-ExtraBold"
        case .black: weightName = "Outfit-Black"
        default: weightName = "Outfit-Regular"
        }
        // Try custom font, fall back to system
        if let _ = UIFont(name: weightName, size: size) {
            return .custom(weightName, size: size)
        }
        return .system(size: size, weight: weight)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let weightName: String
        switch weight {
        case .regular: weightName = "JetBrainsMono-Regular"
        case .medium: weightName = "JetBrainsMono-Medium"
        case .semibold: weightName = "JetBrainsMono-SemiBold"
        case .bold: weightName = "JetBrainsMono-Bold"
        case .heavy, .black: weightName = "JetBrainsMono-ExtraBold"
        default: weightName = "JetBrainsMono-Regular"
        }
        if let _ = UIFont(name: weightName, size: size) {
            return .custom(weightName, size: size)
        }
        return .system(size: size, weight: weight, design: .monospaced)
    }
}
