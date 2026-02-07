//
//  Stroke.swift
//  Magic Drawing Pad
//
//  A single stroke (path) for undo/redo and rendering.
//

import UIKit

struct Stroke: Identifiable {
    let id: UUID
    let points: [CGPoint]
    let color: UIColor
    let brushSize: CGFloat
    let brushType: BrushType

    init(id: UUID = UUID(), points: [CGPoint], color: UIColor, brushSize: CGFloat, brushType: BrushType) {
        self.id = id
        self.points = points
        self.color = color
        self.brushSize = brushSize
        self.brushType = brushType
    }
}
