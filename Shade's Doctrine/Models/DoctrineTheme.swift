//
//  DoctrineTheme.swift
//  Shade's Doctrine
//
//  Created by Tufan Cakir on 30.12.26.
//

import SwiftUI

// MARK: - Hex Color Extension
extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)

        let r: UInt64
        let g: UInt64
        let b: UInt64
        let a: UInt64
        switch cleaned.count {
        case 6:  // RRGGBB
            (r, g, b, a) = (int >> 16, int >> 8 & 0xFF, int & 0xFF, 255)
        case 8:  // RRGGBBAA
            (r, g, b, a) = (
                int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF
            )
        default:
            (r, g, b, a) = (0, 0, 0, 255)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Farbpaletten
enum DoctrineTheme: String, CaseIterable, Identifiable {
    case classicEdgy = "Klassisch-Edgy"
    case coolMystic = "Kühl-Mystisch"
    case historicNoble = "Historisch-Edel"

    var id: String { rawValue }

    var background: Color {
        switch self {
        case .classicEdgy: Color(hex: "#0B0B0D")  // Tiefes Kohlschwarz
        case .coolMystic: Color(hex: "#080C14")  // Nachtblau-Schwarz
        case .historicNoble: Color(hex: "#121212")  // Mattes Anthrazit
        }
    }

    var primaryText: Color {
        switch self {
        case .classicEdgy: Color(hex: "#F4F4F5")  // Kühles Weiß
        case .coolMystic: Color(hex: "#E2E8F0")  // Kühles Silber
        case .historicNoble: Color(hex: "#EAE6DF")  // Warmes Pergament-Weiß
        }
    }

    var accent: Color {
        switch self {
        case .classicEdgy: Color(hex: "#D90429")  // Blutrot
        case .coolMystic: Color(hex: "#38BDF8")  // Klares Blau
        case .historicNoble: Color(hex: "#C69C4E")  // Gedecktes Gold
        }
    }

    var surface: Color {
        primaryText.opacity(0.06)
    }

    var border: Color {
        primaryText.opacity(0.14)
    }
}
