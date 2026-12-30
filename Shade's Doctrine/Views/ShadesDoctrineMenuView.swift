//
//  ShadesDoctrineMenuView.swift
//  Shade's Doctrine
//
//  Created by Tufan Cakir on 30.12.26.
//

import SwiftUI

struct ShadesDoctrineMenuView: View {
    @State private var selectedTheme: DoctrineTheme = .classicEdgy
    @State private var activeItem: String = "FORTSETZEN"
    @State private var showLore = false
    @State private var showGameplay = false

    private let menuItems = [
        "FORTSETZEN",
        "NEUES SPIEL",
        "KODEX & LORE",
        "EINSTELLUNGEN",
    ]

    var body: some View {
        ZStack {
            // Hintergrund
            selectedTheme.background
                .ignoresSafeArea()

            // Dezente Lichtkante oben
            LinearGradient(
                colors: [selectedTheme.accent.opacity(0.18), .clear],
                startPoint: .top,
                endPoint: .center
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()

                // MARK: - Titel / Logo-Bereich
                VStack(spacing: 10) {
                    BladeSigil(theme: selectedTheme)
                        .frame(width: 76, height: 76)

                    HStack(alignment: .firstTextBaseline, spacing: 0) {
                        Text(verbatim: "SHADE")
                        BladeApostrophe()
                            .fill(selectedTheme.accent)
                            .frame(width: 13, height: 21)
                            .alignmentGuide(.firstTextBaseline) { _ in 35 }
                        Text(verbatim: "S")
                    }
                    .font(.system(size: 48, weight: .bold, design: .serif))
                    .tracking(3)
                    .foregroundStyle(selectedTheme.primaryText)
                    .fixedSize()

                    // DOCTRINE mit rahmenden Linien
                    HStack(spacing: 14) {
                        Rectangle()
                            .fill(selectedTheme.accent.opacity(0.8))
                            .frame(width: 28, height: 1)

                        Text(verbatim: "DOCTRINE")
                            .font(
                                .system(
                                    size: 16,
                                    weight: .medium,
                                    design: .default
                                )
                            )
                            .tracking(10)
                            .foregroundColor(
                                selectedTheme.primaryText.opacity(0.85)
                            )

                        Rectangle()
                            .fill(selectedTheme.accent.opacity(0.8))
                            .frame(width: 28, height: 1)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: "Shade’s Doctrine"))
                .environment(\.layoutDirection, .leftToRight)
                .padding(.bottom, 36)

                // MARK: - Menü-Buttons
                VStack(spacing: 14) {
                    ForEach(menuItems, id: \.self) { item in
                        let isSelected = activeItem == item

                        Button {
                            withAnimation(.easeOut(duration: 0.18)) {
                                activeItem = item
                                switch item {
                                case "FORTSETZEN", "NEUES SPIEL":
                                    showGameplay = true
                                case "KODEX & LORE":
                                    showLore = true
                                default:
                                    break
                                }
                            }
                        } label: {
                            HStack(spacing: 12) {
                                // Akzent-Balken links bei aktivem Eintrag
                                Rectangle()
                                    .fill(
                                        isSelected
                                            ? selectedTheme.accent : .clear
                                    )
                                    .frame(width: 3, height: 22)

                                Text(item)
                                    .font(
                                        .system(
                                            size: 15,
                                            weight: isSelected
                                                ? .bold : .regular
                                        )
                                    )
                                    .tracking(4)
                                    .foregroundColor(
                                        isSelected
                                            ? selectedTheme.primaryText
                                            : selectedTheme.primaryText.opacity(
                                                0.6
                                            )
                                    )

                                Spacer()

                                if isSelected {
                                    Image(systemName: "chevron.right")
                                        .font(
                                            .system(size: 12, weight: .semibold)
                                        )
                                        .foregroundColor(selectedTheme.accent)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                isSelected ? selectedTheme.surface : .clear
                            )
                            .overlay(
                                Rectangle()
                                    .stroke(
                                        isSelected
                                            ? selectedTheme.accent.opacity(0.45)
                                            : selectedTheme.border,
                                        lineWidth: 1
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .frame(maxWidth: 340)

                Spacer()

                // MARK: - Live-Paletten-Umschalter
                VStack(spacing: 10) {
                    Text("FARBKONZEPT")
                        .font(.system(size: 10, weight: .semibold))
                        .tracking(3)
                        .foregroundColor(
                            selectedTheme.primaryText.opacity(0.75)
                        )

                    HStack(spacing: 10) {
                        ForEach(DoctrineTheme.allCases) { theme in
                            Button {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    selectedTheme = theme
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Circle()
                                        .fill(theme.accent)
                                        .frame(width: 8, height: 8)
                                    Text(theme.rawValue)
                                        .font(
                                            .system(size: 11, weight: .medium)
                                        )
                                        .foregroundColor(
                                            selectedTheme.primaryText
                                        )
                                }
                                .padding(.horizontal, 6)
                                .padding(.vertical, 8)
                                .background(
                                    selectedTheme == theme
                                        ? selectedTheme.surface
                                        : .clear
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(
                                            selectedTheme == theme
                                                ? theme.accent
                                                : selectedTheme.border,
                                            lineWidth: 1
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.bottom, 32)
            }
            .padding(.horizontal, 24)
        }
        .fullScreenCover(isPresented: $showLore) {
            LoreView(theme: selectedTheme)
        }
        .fullScreenCover(isPresented: $showGameplay) {
            GameView(theme: selectedTheme)
        }
    }
}

struct BladeSigil: View {
    let theme: DoctrineTheme

    var body: some View {
        // Both facets share a 100-point grid. The open center forms the hood.
        GeometryReader { proxy in
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 52, y: 2))
                    path.addLine(to: CGPoint(x: 0, y: 96))
                    path.addLine(to: CGPoint(x: 36, y: 80))
                    path.addLine(to: CGPoint(x: 47, y: 50))
                    path.addLine(to: CGPoint(x: 42, y: 73))
                    path.addLine(to: CGPoint(x: 54, y: 25))
                    path.closeSubpath()
                }
                .fill(theme.primaryText)
                Path { path in
                    path.move(to: CGPoint(x: 58, y: 13))
                    path.addLine(to: CGPoint(x: 100, y: 96))
                    path.addLine(to: CGPoint(x: 62, y: 80))
                    path.addLine(to: CGPoint(x: 54, y: 52))
                    path.addLine(to: CGPoint(x: 70, y: 74))
                    path.addLine(to: CGPoint(x: 84, y: 80))
                    path.addLine(to: CGPoint(x: 56, y: 30))
                    path.closeSubpath()
                }
                .fill(theme.accent)
            }
            .frame(width: 100, height: 100)
            .scaleEffect(min(proxy.size.width, proxy.size.height) / 100)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .accessibilityHidden(true)
    }
}

private struct BladeApostrophe: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.maxX, y: 0))
        path.addQuadCurve(
            to: CGPoint(x: 0, y: rect.maxY),
            control: CGPoint(x: rect.maxX, y: rect.midY)
        )
        path.addLine(to: CGPoint(x: rect.width * 0.3, y: rect.height * 0.18))
        path.closeSubpath()
        return path
    }
}

#Preview {
    ShadesDoctrineMenuView()
}
