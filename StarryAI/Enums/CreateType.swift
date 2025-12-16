//
//  CreateType.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum CreateType: String, Codable, CaseIterable {
    
    case video = "Video"
    case photo = "Photo"

    var title: String {
        switch self {
        case .video:
            return "Video"
        case .photo:
            return "Photo"
        }
    }
    
    var icon: String {
        switch self {
        case .video:
            return "person.crop.square.badge.video.fill"
        case .photo:
            return "photo.tv"
        }
    }
}

