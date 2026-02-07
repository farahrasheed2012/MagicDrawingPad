//
//  PresetColors.swift
//  Magic Drawing Pad
//
//  12 vibrant preset colors for the color picker.
//

import SwiftUI
import UIKit

enum PresetColors {
    static let all: [Color] = [
        Color(red: 1, green: 0.2, blue: 0.2),    // red
        Color(red: 1, green: 0.5, blue: 0),      // orange
        Color(red: 1, green: 0.9, blue: 0.2),     // yellow
        Color(red: 0.2, green: 0.9, blue: 0.3),   // green
        Color(red: 0.2, green: 0.8, blue: 0.9), // cyan
        Color(red: 0.2, green: 0.4, blue: 1),    // blue
        Color(red: 0.6, green: 0.2, blue: 1),    // purple
        Color(red: 1, green: 0.3, blue: 0.6),     // pink
        Color(red: 0.4, green: 0.2, blue: 0.1),  // brown
        Color.white,
        Color(red: 0.3, green: 0.3, blue: 0.3),  // dark gray
        Color.black
    ]

    static var uiColors: [UIColor] {
        all.map { UIColor($0) }
    }
}
