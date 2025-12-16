//
//  VideoResponse.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

struct VideoResponse: Codable {
    
    let error: Bool
    let messages: [String]
    let data: VideoResponseData?
    
    struct VideoResponseData: Codable {
        let generationId: String?
        let totalWeekGenerations: Int
        let maxGenerations: Int
    }
}

struct VideoResponseStatus: Codable {
    
    let error: Bool
    let messages: [String]
    let data: VideoResponseStatusData
    
    struct VideoResponseStatusData: Codable {
        let error: String?
        let status: String?
        let resultUrl: String?
        let progress: Double?
        let totalWeekGenerations: Int?
        let maxGenerations: Int?
    }
}

