//
//  VideoTemplateResponse.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

struct VideoTemplateResponse: Decodable {
    let error: Bool
    let messages: [String]
    let data: [VideoCategory]
}

struct VideoCategory: Decodable, Identifiable {
    let id: Int
    let categoryTitleRu: String
    let categoryTitleEn: String
    let templates: [VideoTemplate]
    
    enum CodingKeys: String, CodingKey {
        case id = "categoryId"
        case categoryTitleRu = "categoryTitleRu"
        case categoryTitleEn = "categoryTitleEn"
        case templates = "templates"
    }
}

struct VideoTemplate: Decodable, Identifiable, Hashable {
    let id: Int
    let ai: String
    let pos: Int?
    let title: String
    let categoryId: Int
    let categoryTitleRu: String
    let categoryTitleEn: String
    let effect: String
    let preview: String
    let previewSmall: String
    let preview2: String?
    let preview2Small: String?
    let preview3: String?
    let preview3Small: String?
}

