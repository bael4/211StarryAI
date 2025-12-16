//
//  PhotoResponse.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

struct PhotoResponse: Codable {
    let error: Bool
    let code: String?
    let message: String?
    let data: PhotoGeneration?
}

struct PhotoGeneration: Codable, Identifiable {
    let id: Int
    let generationId: Int
    let jobId: String
    let templateId: Int
    let preview: String?
    let resultUrl: String?
}

