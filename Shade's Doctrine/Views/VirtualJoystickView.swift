//
//  VirtualJoystickView.swift
//  Shade's Doctrine
//
//  Created by Tufan Cakir on 30.12.26.
//

import SwiftUI

struct VirtualJoystickView: View {
    let theme: DoctrineTheme
    let radius: CGFloat = 54
    let onVectorChange: (CGPoint) -> Void

    @State private var offset: CGSize = .zero
    @State private var isDragging = false

    var body: some View {
        ZStack {
            // Basis (eigener Sprite mit Fallback)
            if hasAsset("joystick_base") {
                Image("joystick_base")
                    .resizable()
                    .scaledToFit()
                    .frame(width: radius * 2, height: radius * 2)
            } else {
                Circle()
                    .fill(theme.background.opacity(0.84))
                    .frame(width: radius * 2, height: radius * 2)
                    .overlay(Circle().stroke(theme.border, lineWidth: 1.5))
            }

            // Knopf (eigener Sprite mit Fallback)
            Group {
                if hasAsset("joystick_knob") {
                    Image("joystick_knob")
                        .resizable()
                        .scaledToFit()
                        .frame(width: radius * 0.92, height: radius * 0.92)
                } else {
                    Circle()
                        .fill(
                            isDragging
                                ? theme.accent : theme.primaryText.opacity(0.85)
                        )
                        .frame(width: radius * 0.85, height: radius * 0.85)
                        .overlay(Circle().stroke(theme.accent, lineWidth: 1))
                }
            }
            .offset(offset)
        }
        .frame(width: radius * 2, height: radius * 2)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    isDragging = true
                    let dx = value.translation.width
                    let dy = value.translation.height
                    let dist = hypot(dx, dy)
                    let maxDist = radius * 0.68

                    let clampedOffset: CGSize
                    if dist > maxDist, dist > 0 {
                        let scale = maxDist / dist
                        clampedOffset = CGSize(
                            width: dx * scale,
                            height: dy * scale
                        )
                    } else {
                        clampedOffset = CGSize(width: dx, height: dy)
                    }
                    offset = clampedOffset

                    // SwiftUI Y ist nach unten, SpriteKit Y nach oben
                    let normX = clampedOffset.width / maxDist
                    let normY = -clampedOffset.height / maxDist
                    onVectorChange(CGPoint(x: normX, y: normY))
                }
                .onEnded { _ in
                    isDragging = false
                    withAnimation(.easeOut(duration: 0.12)) {
                        offset = .zero
                    }
                    onVectorChange(.zero)
                }
        )
    }

    private func hasAsset(_ name: String) -> Bool {
        #if canImport(UIKit)
            return UIImage(named: name) != nil
        #else
            return false
        #endif
    }
}
