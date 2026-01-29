//
//  AppColors.swift
//  ScratchTracker
//
//  App color theme
//

import SwiftUI

extension Color {
    static let primaryBlue = Color(hex: "137fec")
    static let backgroundLight = Color(hex: "f6f7f8")
    static let backgroundDark = Color(hex: "101922")
    static let cardBackground = Color(hex: "ffffff")
    static let cardBackgroundDark = Color(hex: "111418")
    static let borderLight = Color(hex: "e2e8f0")
    static let borderDark = Color(hex: "3b4754")
    static let textPrimary = Color(hex: "0f172a")
    static let textSecondary = Color(hex: "64748b")
    static let textTertiary = Color(hex: "9dabb9")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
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




