//
//  TabBar.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum TabBar: CaseIterable {
    case video
    case photo
    case prompt
    case history
    case settings
    
    var title: String {
        switch self {
        case .video:
            return "Video"
        case .photo:
            return "Photo"
        case .prompt:
            return "Prompt"
        case .history:
            return "History"
        case .settings:
            return "Settings"
        }
    }
    
    var iconName: String {
        switch self {
        case .video:
            return "video.fill"
        case .photo:
            return "camera.fill"
        case .prompt:
            return "pencil.circle.fill"
        case .history:
            return "magazine.fill"
        case .settings:
            return "gearshape.fill"
        }
    }
}

