//
//  BackgroundType.swift
//  Magic Drawing Pad
//
//  Canvas background options.
//

import SwiftUI

enum BackgroundType: String, CaseIterable, Identifiable {
    case white
    case black
    case starryNight
    case rainbowGradient

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .white: return "White"
        case .black: return "Black"
        case .starryNight: return "Starry"
        case .rainbowGradient: return "Rainbow"
        }
    }

    var sfSymbolName: String {
        switch self {
        case .white: return "square.fill"
        case .black: return "square"
        case .starryNight: return "moon.stars.fill"
        case .rainbowGradient: return "cloud.rainbow.half.fill"
        }
    }
}
