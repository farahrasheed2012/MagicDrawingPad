//
//  DrawingCanvasView.swift
//  Magic Drawing Pad
//
//  UIKit canvas with CGContext drawing, gesture tracking, and particle layer.
//

import SwiftUI
import UIKit

// MARK: - SwiftUI wrapper

struct DrawingCanvasView: UIViewRepresentable {
    let strokes: [Stroke]
    @Binding var currentPoints: [CGPoint]
    let backgroundType: BackgroundType
    let brushSize: CGFloat
    let color: UIColor
    let brushType: BrushType
    var onStrokeEnded: (Stroke) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            currentPoints: $currentPoints,
            onStrokeEnded: onStrokeEnded
        )
    }

    func makeUIView(context: Context) -> DrawingCanvasUIView {
        let view = DrawingCanvasUIView()
        view.backgroundColor = .clear
        view.isMultipleTouchEnabled = false
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.pan(_:)))
        pan.maximumNumberOfTouches = 1
        view.addGestureRecognizer(pan)
        context.coordinator.canvasView = view
        return view
    }

    func updateUIView(_ view: DrawingCanvasUIView, context: Context) {
        view.strokes = strokes
        view.currentPoints = currentPoints
        view.backgroundType = backgroundType
        view.brushSize = brushSize
        view.drawingColor = color
        view.brushType = brushType
        view.setNeedsDisplay()

        context.coordinator.updateEmitter(
            brushType: brushType,
            color: color,
            brushSize: brushSize,
            isActive: !currentPoints.isEmpty,
            viewBounds: view.bounds
        )
        if !currentPoints.isEmpty, let last = currentPoints.last {
            context.coordinator.moveEmitter(to: last)
        }
    }

    class Coordinator: NSObject {
        @Binding var currentPoints: [CGPoint]
        var onStrokeEnded: (Stroke) -> Void
        weak var canvasView: DrawingCanvasUIView?
        var emitterLayer: CAEmitterLayer?
        var strokeColor: UIColor = .black
        var strokeSize: CGFloat = 20

        init(currentPoints: Binding<[CGPoint]>, onStrokeEnded: @escaping (Stroke) -> Void) {
            _currentPoints = currentPoints
            self.onStrokeEnded = onStrokeEnded
        }

        @objc func pan(_ gesture: UIPanGestureRecognizer) {
            guard let view = canvasView else { return }
            let location = gesture.location(in: view)

            switch gesture.state {
            case .began:
                currentPoints = [location]
            case .changed:
                currentPoints.append(location)
            case .ended, .cancelled:
                if currentPoints.count >= 2 {
                    let stroke = Stroke(
                        points: currentPoints,
                        color: strokeColor,
                        brushSize: strokeSize,
                        brushType: view.brushType
                    )
                    onStrokeEnded(stroke)
                }
                currentPoints = []
            default:
                break
            }
        }

        func updateEmitter(brushType: BrushType, color: UIColor, brushSize: CGFloat, isActive: Bool, viewBounds: CGRect = .zero) {
            strokeColor = color
            strokeSize = brushSize
            guard let view = canvasView else { return }

            let showParticles = isActive && (brushType == .sparkle || brushType == .fireworks)
            if emitterLayer == nil {
                let layer = makeEmitterLayer(brushType: brushType, color: color)
                view.layer.addSublayer(layer)
                emitterLayer = layer
            }
            if !viewBounds.isEmpty {
                emitterLayer?.frame = viewBounds
            }
            emitterLayer?.isHidden = !showParticles
            emitterLayer?.birthRate = showParticles ? 1 : 0
        }

        func moveEmitter(to point: CGPoint) {
            emitterLayer?.position = point
        }

        private func makeEmitterLayer(brushType: BrushType, color: UIColor) -> CAEmitterLayer {
            let layer = CAEmitterLayer()
            layer.emitterPosition = .zero
            layer.emitterShape = .point
            layer.emitterSize = CGSize(width: 1, height: 1)
            layer.renderMode = .additive

            let cell = CAEmitterCell()
            cell.birthRate = 60
            cell.lifetime = 0.5
            cell.velocity = 20
            cell.velocityRange = 10
            cell.emissionRange = .pi * 2
            cell.scale = 0.15
            cell.scaleRange = 0.1
            cell.alphaSpeed = -2

            if brushType == .sparkle {
                cell.color = color.cgColor
                cell.contents = makeSparkleImage()?.cgImage
            } else {
                cell.color = color.cgColor
                cell.redRange = 0.5
                cell.greenRange = 0.5
                cell.blueRange = 0.5
                cell.contents = makeCircleImage()?.cgImage
            }

            layer.emitterCells = [cell]
            return layer
        }

        private func makeSparkleImage() -> UIImage? {
            let size: CGFloat = 20
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
            return renderer.image { ctx in
                ctx.cgContext.setFillColor(UIColor.white.cgColor)
                ctx.cgContext.fillEllipse(in: CGRect(x: 6, y: 6, width: 8, height: 8))
            }
        }

        private func makeCircleImage() -> UIImage? {
            let size: CGFloat = 20
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
            return renderer.image { ctx in
                ctx.cgContext.setFillColor(UIColor.white.cgColor)
                ctx.cgContext.fillEllipse(in: CGRect(x: 4, y: 4, width: 12, height: 12))
            }
        }
    }
}

// MARK: - UIKit drawing view

final class DrawingCanvasUIView: UIView {
    var strokes: [Stroke] = []
    var currentPoints: [CGPoint] = []
    var backgroundType: BackgroundType = .white
    var brushSize: CGFloat = 20
    var drawingColor: UIColor = .black
    var brushType: BrushType = .rainbow

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }

        // 1. Background
        drawBackground(in: rect, context: ctx)

        // 2. Completed strokes
        for stroke in strokes {
            drawStroke(stroke, context: ctx)
        }

        // 3. Current stroke in progress
        if currentPoints.count >= 2 {
            let liveStroke = Stroke(
                points: currentPoints,
                color: drawingColor,
                brushSize: brushSize,
                brushType: brushType
            )
            drawStroke(liveStroke, context: ctx)
        }
    }

    private func drawBackground(in rect: CGRect, context: CGContext) {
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
            drawStars(in: rect, context: context)
        case .rainbowGradient:
            let colors = [
                UIColor(red: 1, green: 0.3, blue: 0.3, alpha: 1).cgColor,
                UIColor(red: 1, green: 0.8, blue: 0.2, alpha: 1).cgColor,
                UIColor(red: 0.3, green: 0.9, blue: 0.4, alpha: 1).cgColor,
                UIColor(red: 0.2, green: 0.5, blue: 1, alpha: 1).cgColor,
                UIColor(red: 0.6, green: 0.2, blue: 1, alpha: 1).cgColor
            ]
            let space = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(
                colorsSpace: space,
                colors: colors as CFArray,
                locations: [0, 0.25, 0.5, 0.75, 1]
            )!
            context.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: rect.width, y: rect.height),
                options: []
            )
        }
    }

    private func drawStars(in rect: CGRect, context: CGContext) {
        context.setFillColor(UIColor.white.cgColor)
        let count = 80
        for _ in 0..<count {
            let x = CGFloat.random(in: 0..<rect.width)
            let y = CGFloat.random(in: 0..<rect.height)
            let r = CGFloat.random(in: 0.5...2)
            context.fillEllipse(in: CGRect(x: x, y: y, width: r * 2, height: r * 2))
        }
    }

    private func drawStroke(_ stroke: Stroke, context: CGContext) {
        let points = stroke.points
        guard points.count >= 2 else { return }

        switch stroke.brushType {
        case .rainbow:
            drawRainbowStroke(points: points, size: stroke.brushSize, context: context)
        case .neonGlow:
            drawNeonStroke(points: points, color: stroke.color, size: stroke.brushSize, context: context)
        case .sparkle, .fireworks:
            drawNormalStroke(points: points, color: stroke.color, size: stroke.brushSize, context: context)
        }
    }

    private func drawNormalStroke(points: [CGPoint], color: UIColor, size: CGFloat, context: CGContext) {
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(size)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.move(to: points[0])
        for i in 1..<points.count {
            context.addLine(to: points[i])
        }
        context.strokePath()
    }

    private func drawRainbowStroke(points: [CGPoint], size: CGFloat, context: CGContext) {
        context.setLineWidth(size)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        let n = points.count - 1
        guard n > 0 else { return }
        for i in 0..<n {
            let t = CGFloat(i) / CGFloat(n)
            let hue = t.truncatingRemainder(dividingBy: 1)
            let color = UIColor(hue: hue, saturation: 1, brightness: 1, alpha: 1)
            context.setStrokeColor(color.cgColor)
            context.move(to: points[i])
            context.addLine(to: points[i + 1])
            context.strokePath()
        }
    }

    private func drawNeonStroke(points: [CGPoint], color: UIColor, size: CGFloat, context: CGContext) {
        context.setLineCap(.round)
        context.setLineJoin(.round)
        let layers: [(CGFloat, CGFloat)] = [(size * 2.5, 0.15), (size * 1.5, 0.35), (size, 0.7)]
        for (width, alpha) in layers {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b, alpha: &a)
            context.setStrokeColor(UIColor(red: r, green: g, blue: b, alpha: alpha).cgColor)
            context.setLineWidth(width)
            context.move(to: points[0])
            for i in 1..<points.count {
                context.addLine(to: points[i])
            }
            context.strokePath()
        }
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(size * 0.6)
        context.move(to: points[0])
        for i in 1..<points.count {
            context.addLine(to: points[i])
        }
        context.strokePath()
    }
}
