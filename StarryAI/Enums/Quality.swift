//
//  Quality.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum Quality: String, CaseIterable {
    
    case medium
    case high
    
    var title: String {
        switch self {
        case .medium:
            return "720"
        case .high:
            return "1080"
        }
    }
    
    var tokenCost: Int {
        switch self {
        case .medium:
            return 10
        case .high:
            return 30
        }
    }
    
    var description: String {
        switch self {
        case .medium:
            return "Good quality for mobile devices. Smaller file size."
        case .high:
            return "Sharper image. Larger file size."
        }
    }
}

