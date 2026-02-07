# Magic Drawing Pad

A child-friendly iOS drawing app with brushes, particles, and backgrounds.

## Features

- **Canvas** – Full-screen drawing with smooth touch tracking
- **Brushes** – Rainbow (cycling colors), Sparkle (particle trail), Neon (glow), Fireworks (particle burst)
- **Brush size** – Slider from 10–50 pt
- **Colors** – 12 preset colors
- **Particles** – CAEmitterLayer effects that follow your finger (sparkle & fireworks)
- **Undo / Redo** – Full history
- **Clear** – With brief overlay animation
- **Save** – Export drawing as PNG to the photo library (full resolution)
- **Backgrounds** – White, Black, Starry night, Rainbow gradient

## Requirements

- Xcode 14+
- iOS 15.0+

## Run in Xcode

1. Open `MagicDrawingPad.xcodeproj` in Xcode.
2. Select the **Magic Drawing Pad** scheme and a simulator or device.
3. Set your **Team** under Signing & Capabilities.
4. Press **Run** (⌘R).

## Project Structure

```
MagicDrawingPad/
├── MagicDrawingPadApp.swift
├── ContentView.swift          # Main layout, save/clear
├── Models/
│   ├── BrushType.swift
│   ├── BackgroundType.swift
│   └── Stroke.swift
├── ViewModels/
│   └── DrawingState.swift
├── Views/
│   ├── DrawingCanvasView.swift   # CGContext + CAEmitterLayer
│   └── ToolbarView.swift
├── Utilities/
│   ├── Theme.swift
│   └── PresetColors.swift
├── Assets.xcassets
└── Info.plist
```

## Permissions

The app requests **Photo Library** access when you tap Save so it can store your drawing.
