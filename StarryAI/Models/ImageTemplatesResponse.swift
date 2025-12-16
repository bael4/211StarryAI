//
//  ImageTemplatesResponse.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

struct ImageTemplatesResponse: Codable {
    let error: Bool
    let message: String?
    let data: ImageTemplatesData
}

struct ImageTemplatesData: Codable {
    let list: [ImageTemplateCategory]
    let totalTemplates: Int
    let totalUsed: Int
}

struct ImageTemplateCategory: Codable, Identifiable, Hashable {
    let id: Int
    let title: String
    let preview: String?
    let isNew: Bool
    let totalEffects: Int
    let totalUsed: Int
    var effects: [ImageTemplateEffect]
    
    init(
        id: Int,
        title: String,
        preview: String? = nil,
        isNew: Bool,
        totalEffects: Int,
        totalUsed: Int,
        effects: [ImageTemplateEffect]
    ) {
        self.id = id
        self.title = title
        self.preview = preview
        self.isNew = isNew
        self.totalEffects = totalEffects
        self.totalUsed = totalUsed
        
        var updated = effects
        for i in updated.indices {
            updated[i].categoryId = id
        }
        self.effects = updated
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        preview = try container.decodeIfPresent(String.self, forKey: .preview)
        isNew = try container.decode(Bool.self, forKey: .isNew)
        totalEffects = try container.decode(Int.self, forKey: .totalEffects)
        totalUsed = try container.decode(Int.self, forKey: .totalUsed)
        
        var decodedEffects = try container.decode([ImageTemplateEffect].self, forKey: .effects)
        for i in decodedEffects.indices {
            decodedEffects[i].categoryId = id
        }
        self.effects = decodedEffects
    }
}

struct ImageTemplateEffect: Codable, Identifiable, Hashable {
    let id: Int
    var categoryId: Int?
    let title: String
    let preview: String
    let previewProduction: String
    let previewBefore: String?
    let gender: String?
    let prompt: String?
    let isEnabled: Bool
}

