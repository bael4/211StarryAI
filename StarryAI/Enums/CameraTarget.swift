//
//  CameraTarget.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum CameraTarget: Identifiable {
    case general
    case prompt
    var id: String {
        switch self {
        case .general: return "general"
        case .prompt: return "prompt"
        }
    }
}

