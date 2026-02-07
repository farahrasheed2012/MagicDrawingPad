//
//  DrawingState.swift
//  Magic Drawing Pad
//
//  Observable state for strokes, undo/redo, and tool settings.
//

import SwiftUI
import UIKit

final class DrawingState: ObservableObject {
    @Published var strokes: [Stroke] = []
    @Published var redoStack: [Stroke] = []
    @Published var currentPoints: [CGPoint] = []
    @Published var brushSize: CGFloat = 24
    @Published var selectedColor: Color = .blue
    @Published var brushType: BrushType = .rainbow
    @Published var backgroundType: BackgroundType = .white
    @Published var isClearing = false

    var canUndo: Bool { !strokes.isEmpty }
    var canRedo: Bool { !redoStack.isEmpty }

    var selectedUIColor: UIColor { UIColor(selectedColor) }

    func addStroke(_ stroke: Stroke) {
        strokes.append(stroke)
        redoStack.removeAll()
    }

    func undo() {
        guard let last = strokes.popLast() else { return }
        redoStack.append(last)
    }

    func redo() {
        guard let stroke = redoStack.popLast() else { return }
        strokes.append(stroke)
    }

    func clear() {
        isClearing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.strokes.removeAll()
            self?.redoStack.removeAll()
            self?.currentPoints.removeAll()
            self?.isClearing = false
        }
    }
}
