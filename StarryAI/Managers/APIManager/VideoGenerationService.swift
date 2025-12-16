//
//  VideoGenerationService.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation
import Moya
import ApphudSDK
import Alamofire

enum VideoGenerationService {
    case login(userId: String, bundleId: String)
    case fetchVideoTemplates
    case generateFromImageAndPrompt(imageData: Data, promptText: String)
    case generateFromImageAndPrompt1080(imageData: Data, promptText: String)
    case generate(templateId: Int, imageData: Data)
    case textToVideo(text: String)
    case textToVideo1080(text: String)
    case fetchStatusVideo(generationId: String)
}

extension VideoGenerationService: TargetType {
    
    var baseURL: URL { URL(string: "https://vewapnew.online/api/v2")! }
    
    var userId: String {
        UserDefaults.standard.string(forKey: "userId") ?? ""
    }
    
    var path: String {
        switch self {
        case .login:
            return "/user"
        case .fetchVideoTemplates:
            return "/templatesByCategories"
        case .generateFromImageAndPrompt:
            return "/generate/img2video"
        case .generateFromImageAndPrompt1080:
            return "/generate/img2videoExt"
        case .fetchStatusVideo:
            return "/generationStatus"
        case .generate:
            return "/generate"
        case .textToVideo:
            return "/generate/txt2video"
        case .textToVideo1080:
            return "/generate/txt2videoExt"
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .login:
            return .get
        case .fetchVideoTemplates:
            return .get
        case .generateFromImageAndPrompt:
            return .post
        case .generateFromImageAndPrompt1080:
            return .post
        case .fetchStatusVideo:
            return .get
        case .generate:
            return .post
        case .textToVideo:
            return .post
        case .textToVideo1080:
            return .post
        }
    }
    
    var task: Task {
        switch self {
        case .login(let userId, let bundleId):
            let params: [String: String] = [
                "userId": userId,
                "bundleId": bundleId
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .fetchVideoTemplates:
            let params: [String: Any] = [
                "isNew": true,
                "bundleId": AppConstants.bundleId,
                "ai": ["pika", "pv"]
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .generateFromImageAndPrompt(let imageData, let promptText):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data(imageData), name: "image", fileName: "image.jpg", mimeType: "image/jpeg"),
                MultipartFormData(provider: .data(promptText.data(using: .utf8)!), name: "promptText"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "bundleId")
            ]
            return .uploadMultipart(formData)
            
        case .generateFromImageAndPrompt1080(let imageData, let promptText):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data(imageData), name: "image", fileName: "image.jpg", mimeType: "image/jpeg"),
                MultipartFormData(provider: .data(promptText.data(using: .utf8)!), name: "promptText"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "bundleId")
            ]
            return .uploadMultipart(formData)
            
        case .fetchStatusVideo(let generationId):
            return .requestParameters(parameters: [
                "generationId": generationId,
                "bundleId": AppConstants.bundleId
            ], encoding: URLEncoding.queryString)
            
        case .generate(let templateId, let imageData):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data("\(templateId)".data(using: .utf8)!), name: "templateId"),
                MultipartFormData(provider: .data(imageData), name: "image", fileName: "image.jpg", mimeType: "image/jpeg"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "bundleId"),
            ]
            return .uploadMultipart(formData)
            
        case .textToVideo(let text):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data(text.data(using: .utf8)!), name: "promptText"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "bundleId"),
            ]
            return .uploadMultipart(formData)
            
        case .textToVideo1080(let text):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data(text.data(using: .utf8)!), name: "promptText"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "bundleId"),
            ]
            return .uploadMultipart(formData)
        }
    }
    
    var headers: [String: String]? {
        return ["Authorization": "Bearer \(AppConstants.videoToken)"]
    }
}
