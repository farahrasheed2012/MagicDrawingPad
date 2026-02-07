//
//  ToolbarView.swift
//  Magic Drawing Pad
//
//  Top toolbar: brush type, size slider, colors, undo/redo, clear, save, background.
//

import SwiftUI

struct ToolbarView: View {
    @ObservedObject var state: DrawingState
    var onSave: () -> Void

    var body: some View {
        VStack(spacing: Theme.toolbarPadding) {
            // Row 1: Brush types, undo, redo, clear, save, background
            HStack(spacing: 8) {
                ForEach(BrushType.allCases) { type in
                    Button(action: {
                        haptic()
                        state.brushType = type
                    }) {
                        Image(systemName: type.sfSymbolName)
                            .font(.system(size: 20))
                            .frame(width: Theme.toolbarButtonSize, height: Theme.toolbarButtonSize)
                            .background(state.brushType == type ? Color.accentColor.opacity(0.3) : Color.gray.opacity(0.2))
                            .foregroundColor(state.brushType == type ? .accentColor : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                Button(action: {
                    haptic()
                    state.undo()
                }) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 20))
                        .frame(width: Theme.toolbarButtonSize, height: Theme.toolbarButtonSize)
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(state.canUndo ? .primary : .gray)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .disabled(!state.canUndo)
                .buttonStyle(.plain)

                Button(action: {
                    haptic()
                    state.redo()
                }) {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 20))
                        .frame(width: Theme.toolbarButtonSize, height: Theme.toolbarButtonSize)
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(state.canRedo ? .primary : .gray)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .disabled(!state.canRedo)
                .buttonStyle(.plain)

                Button(action: {
                    haptic()
                    state.clear()
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 20))
                        .frame(width: Theme.toolbarButtonSize, height: Theme.toolbarButtonSize)
                        .background(Color.orange.opacity(0.3))
                        .foregroundColor(.orange)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)

                Button(action: {
                    haptic()
                    onSave()
                }) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 20))
                        .frame(width: Theme.toolbarButtonSize, height: Theme.toolbarButtonSize)
                        .background(Color.green.opacity(0.3))
                        .foregroundColor(.green)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)

                Menu {
                    ForEach(BackgroundType.allCases) { type in
                        Button(action: {
                            haptic()
                            state.backgroundType = type
                        }) {
                            Label(type.displayName, systemImage: type.sfSymbolName)
                        }
                    }
                } label: {
                    Image(systemName: state.backgroundType.sfSymbolName)
                        .font(.system(size: 20))
                        .frame(width: Theme.toolbarButtonSize, height: Theme.toolbarButtonSize)
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(.horizontal, 4)

            // Row 2: Brush size slider
            HStack(spacing: 12) {
                Image(systemName: "circle.fill")
                    .font(.system(size: 10))
                    .foregroundColor(state.selectedColor)
                Slider(value: $state.brushSize, in: 10...50, step: 2)
                    .tint(state.selectedColor)
                Image(systemName: "circle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(state.selectedColor)
            }
            .padding(.horizontal, 8)

            // Row 3: Color picker (12 presets)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(PresetColors.all.enumerated()), id: \.offset) { _, color in
                        Button(action: {
                            haptic()
                            state.selectedColor = color
                        }) {
                            Circle()
                                .fill(color)
                                .frame(width: Theme.toolbarButtonSize, height: Theme.toolbarButtonSize)
                                .overlay(
                                    Circle()
                                        .stroke(state.selectedColor == color ? Color.primary : Color.clear, lineWidth: 3)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 4)
            }
            .frame(height: Theme.toolbarButtonSize + 4)
        }
        .padding(.vertical, Theme.toolbarPadding)
        .background(Color(UIColor.systemBackground))
    }

    private func haptic() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }
}
