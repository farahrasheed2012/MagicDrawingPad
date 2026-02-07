//
//  ContentView.swift
//  Magic Drawing Pad
//
//  Main layout: toolbar at top, drawing canvas below. Handles save and clear animation.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var state = DrawingState()

    var body: some View {
        VStack(spacing: 0) {
            ToolbarView(state: state, onSave: saveDrawing)

            DrawingCanvasView(
                strokes: state.strokes,
                currentPoints: $state.currentPoints,
                backgroundType: state.backgroundType,
                brushSize: state.brushSize,
                color: state.selectedUIColor,
                brushType: state.brushType,
                onStrokeEnded: { state.addStroke($0) }
            )
            .overlay(clearOverlay)
            .animation(.easeOut(duration: 0.35), value: state.isClearing)
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }

    @ViewBuilder
    private var clearOverlay: some View {
        if state.isClearing {
            Color.white.opacity(0.92)
                .transition(.opacity.combined(with: .scale(scale: 1.02)))
        }
    }

    private func saveDrawing() {
        let image = renderCanvasImage()
        guard let img = image else { return }
        UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
    }

    private func renderCanvasImage() -> UIImage? {
        let size = UIScreen.main.bounds.size
        let scale = UIScreen.main.scale
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)

        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: size)
            drawBackground(backgroundType: state.backgroundType, in: rect, context: ctx.cgContext)
            for stroke in state.strokes {
                drawStroke(stroke, in: rect, context: ctx.cgContext)
            }
        }
    }

    private func drawBackground(backgroundType: BackgroundType, in rect: CGRect, context: CGContext) {
        switch backgroundType {
        case .white:
            context.setFillColor(UIColor.white.cgColor)
            context.fill(rect)
        case .black:
            context.setFillColor(UIColor.black.cgColor)
            context.fill(rect)
        case .starryNight:
            context.setFillColor(UIColor(red: 0.05, green: 0.05, blue: 0.2, alpha: 1).cgColor)
            context.fill(rect)
            context.setFillColor(UIColor.white.cgColor)
            for _ in 0..<80 {
                let x = CGFloat.random(in: 0..<rect.width)
                let y = CGFloat.random(in: 0..<rect.height)
                let r = CGFloat.random(in: 0.5...2)
                context.fillEllipse(in: CGRect(x: x, y: y, width: r * 2, height: r * 2))
            }
        case .rainbowGradient:
            let colors = [
                UIColor(red: 1, green: 0.3, blue: 0.3, alpha: 1).cgColor,
                UIColor(red: 1, green: 0.8, blue: 0.2, alpha: 1).cgColor,
                UIColor(red: 0.3, green: 0.9, blue: 0.4, alpha: 1).cgColor,
                UIColor(red: 0.2, green: 0.5, blue: 1, alpha: 1).cgColor,
                UIColor(red: 0.6, green: 0.2, blue: 1, alpha: 1).cgColor
            ]
            let space = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 0.25, 0.5, 0.75, 1])!
            context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 0), end: CGPoint(x: rect.width, y: rect.height), options: [])
        }
    }

    private func drawStroke(_ stroke: Stroke, in rect: CGRect, context: CGContext) {
        let points = stroke.points
        guard points.count >= 2 else { return }
        context.setLineCap(.round)
        context.setLineJoin(.round)

        switch stroke.brushType {
        case .rainbow:
            let n = points.count - 1
            for i in 0..<n {
                let t = CGFloat(i) / CGFloat(n)
                let hue = t.truncatingRemainder(dividingBy: 1)
                let color = UIColor(hue: hue, saturation: 1, brightness: 1, alpha: 1)
                context.setStrokeColor(color.cgColor)
                context.setLineWidth(stroke.brushSize)
                context.move(to: points[i])
                context.addLine(to: points[i + 1])
                context.strokePath()
            }
        case .neonGlow:
            let layers: [(CGFloat, CGFloat)] = [(stroke.brushSize * 2.5, 0.15), (stroke.brushSize * 1.5, 0.35), (stroke.brushSize, 0.7)]
            for (width, alpha) in layers {
                var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
                stroke.color.getRed(&r, green: &g, blue: &b, alpha: &a)
                context.setStrokeColor(UIColor(red: r, green: g, blue: b, alpha: alpha).cgColor)
                context.setLineWidth(width)
                context.move(to: points[0])
                for i in 1..<points.count { context.addLine(to: points[i]) }
                context.strokePath()
            }
            context.setStrokeColor(stroke.color.cgColor)
            context.setLineWidth(stroke.brushSize * 0.6)
            context.move(to: points[0])
            for i in 1..<points.count { context.addLine(to: points[i]) }
            context.strokePath()
        case .sparkle, .fireworks:
            context.setStrokeColor(stroke.color.cgColor)
            context.setLineWidth(stroke.brushSize)
            context.move(to: points[0])
            for i in 1..<points.count { context.addLine(to: points[i]) }
            context.strokePath()
        }
    }
}
