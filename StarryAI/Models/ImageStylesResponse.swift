//
//  ImageStylesResponse.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

struct ImageStylesResponse: Codable {
    let error: Bool
    let code: String?
    let message: String?
    let data: [ImageStyleCategory]
}

struct ImageStyleCategory: Codable, Identifiable, Hashable {
    let id: Int
    let title: String?
    var templates: [ImageStyleEffect]
    
    enum CodingKeys: String, CodingKey {
        case id, title, templates
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decodeIfPresent(String.self, forKey: .title)
        
        var decodedTemplates = try container.decode([ImageStyleEffect].self, forKey: .templates)
        
        for i in decodedTemplates.indices {
            decodedTemplates[i].categoryId = id
        }
        
        templates = decodedTemplates
    }
}

struct ImageStyleEffect: Codable, Identifiable, Hashable {
    let id: Int
    var categoryId: Int?
    let title: String?
    let preview: String
    let gender: String?
}

