import SwiftUI

struct TypeColorSet {
    let accent: Color
    let glow: Color
    let glowMed: Color
    let bg: Color
}

enum TypeColors {
    static let major = TypeColorSet(
        accent: Color(hex: 0x4EE1C0),
        glow: Color(hex: 0x4EE1C0).opacity(0.125),
        glowMed: Color(hex: 0x4EE1C0).opacity(0.31),
        bg: Color(hex: 0x4EE1C0).opacity(0.063)
    )

    static let minor = TypeColorSet(
        accent: Color(hex: 0xA78BFA),
        glow: Color(hex: 0xA78BFA).opacity(0.125),
        glowMed: Color(hex: 0xA78BFA).opacity(0.31),
        bg: Color(hex: 0xA78BFA).opacity(0.063)
    )

    static let seventh = TypeColorSet(
        accent: Color(hex: 0xFBBF24),
        glow: Color(hex: 0xFBBF24).opacity(0.125),
        glowMed: Color(hex: 0xFBBF24).opacity(0.31),
        bg: Color(hex: 0xFBBF24).opacity(0.063)
    )

    static let other = TypeColorSet(
        accent: Color(hex: 0xF472B6),
        glow: Color(hex: 0xF472B6).opacity(0.125),
        glowMed: Color(hex: 0xF472B6).opacity(0.31),
        bg: Color(hex: 0xF472B6).opacity(0.063)
    )

    static func colors(for type: ChordType) -> TypeColorSet {
        switch type {
        case .major: return major
        case .minor: return minor
        case .seventh: return seventh
        case .other: return other
        }
    }

    static func colors(forTypeName name: String) -> TypeColorSet {
        switch name {
        case "major": return major
        case "minor": return minor
        case "7th": return seventh
        default: return other
        }
    }
}
