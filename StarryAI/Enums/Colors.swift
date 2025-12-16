//
//  Colors.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

enum Colors {
    
    static let accent_pink: Color = .init(hex: "#EB34E0")
    static let accent_black: Color = .init(hex: "#1E1222")
    static let accentGrey: Color = .init(hex: "#B4B2B0").opacity(0.12)
    static let accentBlue: Color = .init(hex: "#B4B2B0").opacity(0.12)
    static let separator_primary: Color = .init(hex: "#FFFFFF").opacity(0.24)
    static let background_quaternary: Color = white.opacity(0.14)
    static let background_dim40: Color = .init(hex: "#FAF5FF").opacity(0.4)
    static let background_dim20: Color = .init(hex: "#FAF5FF").opacity(0.2)
    static let label_primary: Color = .init(hex: "#2E2B3F")
    static let label_quaternary: Color = white.opacity(0.4)
    
    static let white: Color = .init(hex: "#FFFFFF")
    static let black: Color = .init(hex: "#000000")
    static let background_primary: Color = .init(hex: "#FBFAFF")
    static let background_primaryAlpha: Color = .init(hex: "#201F1F").opacity(0.94)
    static let systemNeutral: Color = .init(hex:"#6A6A6A")
    static let accent_primary: Color = .init(hex: "#6E49D8")
    static let accent_primaryAlpha: Color = .init(hex: "#00FFB2").opacity(0.18)
    static let accent_secondary: Color = .init(hex: "#E3DDFB")
    static let labelPrimaryAlpha: Color = Colors.white.opacity(0.7)
    static let background_secondary: Color = .init(hex: "#F2EDFF")
    static let accent_red: Color = .init(hex: "#F9213D")
    static let background_tertiary: Color = .init(hex: "#383838")
    static let label_tertiary: Color = .init(hex: "#2E2B3F").opacity(0.6)
    static let label_secondary: Color = white.opacity(0.8)
    static let label_primaryInverted: Color = .init(hex: "#FBFAFF")
    
    static let paywallBackgroundPurchaseOption: LinearGradient = LinearGradient(
        colors: [
            accent_primary.opacity(0.28),
            accent_primary
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let primaryGradientHorizontal: LinearGradient = LinearGradient(
        colors: [
            accent_secondary,
            accent_primary
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
}

