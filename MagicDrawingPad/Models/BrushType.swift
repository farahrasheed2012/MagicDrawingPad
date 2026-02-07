//
//  BrushType.swift
//  Magic Drawing Pad
//
//  Brush styles: rainbow, sparkle, neon glow, fireworks.
//

import SwiftUI

enum BrushType: String, CaseIterable, Identifiable {
    case rainbow
    case sparkle
    case neonGlow
    case fireworks

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .rainbow: return "Rainbow"
        case .sparkle: return "Sparkle"
        case .neonGlow: return "Neon"
        case .fireworks: return "Fireworks"
        }
    }

    var sfSymbolName: String {
        switch self {
        case .rainbow: return "paintbrush.pointed.fill"
        case .sparkle: return "sparkles"
        case .neonGlow: return "light.max"
        case .fireworks: return "party.popper.fill"
        }
    }
}
