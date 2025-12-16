//
//  ImageGenerationStatusResponse.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

struct ImageGenerationStatusResponse: Codable {
    let error: Bool
    let message: String?
    let data: ImageGenerationStatusData
}

struct ImageGenerationStatusData: Codable {
    let id: Int
    let generationId: Int
    let jobId: String
    let templateId: Int
    let preview: String?
    let resultUrl: String?
    let status: String
    let generationType: String
    let isGodMode: Bool
    let isCouplePhoto: Bool
    let isPV: Bool
    let isPika: Bool
    let isTxt2Img: Bool
    let isMarked: Bool
    let mark: String?
    let seconds: Int
    let startedAt: String
    let finishedAt: String?
}

