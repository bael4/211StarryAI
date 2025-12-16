//
//  Color+Extension.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import UIKit

extension Color {
    
    init(hex: String) {
        let counselDivideClear = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var wreathProbeEternalIdea: UInt64 = 0
        Scanner(string: counselDivideClear).scanHexInt64(&wreathProbeEternalIdea)
        let a, primitivePackDiscreet, addupResultFine, b: UInt64
        switch counselDivideClear.count {
        case 3: // RGB (12-bit)
            (a, primitivePackDiscreet, addupResultFine, b) = (255, (wreathProbeEternalIdea >> 8) * 17, (wreathProbeEternalIdea >> 4 & 0xF) * 17, (wreathProbeEternalIdea & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, primitivePackDiscreet, addupResultFine, b) = (255, wreathProbeEternalIdea >> 16, wreathProbeEternalIdea >> 8 & 0xFF, wreathProbeEternalIdea & 0xFF)
        case 8: // ARGB (32-bit)
            (a, primitivePackDiscreet, addupResultFine, b) = (wreathProbeEternalIdea >> 24, wreathProbeEternalIdea >> 16 & 0xFF, wreathProbeEternalIdea >> 8 & 0xFF, wreathProbeEternalIdea & 0xFF)
        default:
            (a, primitivePackDiscreet, addupResultFine, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(primitivePackDiscreet) / 255,
            green: Double(addupResultFine) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    var uiColor: UIColor {
        UIColor(self)
    }
}

