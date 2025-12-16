//
//  ImageGenerationService.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation
import Moya
import ApphudSDK
import Alamofire

enum ImageGenerationService {
    case login(userId: String, source: String)
    case fetchImageTemplates
    case generateWithTemplate(templateId: Int, imageData: Data)
    case generateWithPrompt(prompt: String)
    case fetchGenerationStatus(jobId: String)
}

extension ImageGenerationService: TargetType {
    
    var baseURL: URL { URL(string: "https://nextgenwebapps.shop/api/v1")! }
    
    var userId: String {
        UserDefaults.standard.string(forKey: "userId") ?? ""
    }
    
    var setUserId: String {
        UserDefaults.standard.string(forKey: "setUserId") ?? ""
    }
    
    var path: String {
        switch self {
        case .login:
            return "/user/login"
        case .fetchImageTemplates:
            return "/effects/list"
        case .generateWithTemplate:
            return "/effects/generate"
        case .generateWithPrompt:
            return "/photo/generate/txt2imgBasic"
        case .fetchGenerationStatus:
            return "/services/status"
        }
    }
    
    var method: Moya.Method {
        switch self {
        case .login:
            return .post
        case .fetchImageTemplates:
            return .get
        case .generateWithTemplate:
            return .post
        case .generateWithPrompt:
            return .post
        case .fetchGenerationStatus:
            return .get
        }
    }
    
    var task: Task {
        switch self {
        case .login(let userId, let source):
            let params: [String: String] = [
                "userId": userId,
                "gender": "m",
                "source": source
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        
        case .fetchImageTemplates:
            let params: [String: String] = [
                "userId": userId,
                "lang": "en",
                "source": "ios",
                "reels": "1"
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .generateWithTemplate(let templateId, let imageData):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data("\(templateId)".data(using: .utf8)!), name: "templateId"),
                MultipartFormData(provider: .data(imageData), name: "photo", fileName: "image.jpg", mimeType: "image/jpeg"),
                MultipartFormData(provider: .data(AppConstants.bundleId.data(using: .utf8)!), name: "source"),
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId")
            ]
            return .uploadMultipart(formData)
            
        case .generateWithPrompt(let prompt):
            let formData: [Moya.MultipartFormData] = [
                MultipartFormData(provider: .data(userId.data(using: .utf8)!), name: "userId"),
                MultipartFormData(provider: .data(prompt.data(using: .utf8)!), name: "prompt"),
                MultipartFormData(provider: .data("1968".data(using: .utf8)!), name: "templateId"),
            ]
            return .uploadMultipart(formData)
            
        case .fetchGenerationStatus(let jobId):
            let params: [String: Any] = [
                "userId": userId,
                "jobId": jobId
            ]
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        }
    }
    
    var headers: [String: String]? {
        return ["Authorization": "Bearer \(AppConstants.imageToken)"]
    }
}
