//
//  UserManager.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import ApphudSDK
import Moya
import Combine

@MainActor
class UserManager: ObservableObject {
    
    static let shared = UserManager()
    
    private let videoGenerationProvider = MoyaProvider<VideoGenerationService>()
    private let imageGenerationProvider = MoyaProvider<ImageGenerationService>()
    
    @AppStorage("userId") var userId: String = ""
    @AppStorage("setUserId") var setUserId: String = ""
    
    private var apphudId: String {
        Apphud.userID()
    }
    
    func videoGenerationLogin() async {
        print("[UserManager] Начало videoGenerationLogin, apphudId: \(apphudId)")
//        userId = apphudId
        userId = "F452345B-BEEC-43EA-AF96-000000000"
        
        videoGenerationProvider.request(.login(userId: apphudId, bundleId: AppConstants.bundleId)) { result in
            switch result {
            case .success(let response):
                do {
                    let loginResponse = try JSONDecoder().decode(LoginResponse.self, from: response.data)
                    print("[UserManager] 🎉 Ответ videoGenerationLogin: \(loginResponse)")
                    let incoming = loginResponse.data.availableGenerations
                    DispatchQueue.main.async {
                        TokenManager.shared.videoTokens = 100000
//                        incoming
                        print("[UserManager] ✅ Токены для видео (vewap) установлены: \(incoming)")
                    }
                } catch {
                    print("[UserManager] ❌ Ошибка декодирования videoGenerationLogin: \(error)")
                }
            case .failure(let error):
                print("[UserManager] ❌ Ошибка запроса videoGenerationLogin: \(error)")
            }
        }
    }
    
    func imageGenerationLogin() async {
        print("[UserManager] Начало imageGenerationLogin, apphudId: \(apphudId)")
        
        imageGenerationProvider.request(.login(userId: apphudId, source: AppConstants.bundleId)) { result in
            switch result {
            case .success(let response):
                do {
                    let loginResponse = try JSONDecoder().decode(UserResponse.self, from: response.data)
                    print("[UserManager] 🎉 Ответ imageGenerationLogin: \(loginResponse)")
                    let incoming = loginResponse.data.stat.availableGenerations
                    DispatchQueue.main.async {
                        TokenManager.shared.imageTokens = 100000
//                        incoming
                        print("[UserManager] ✅ Токены для других экранов (nextgen) установлены: \(incoming)")
                    }
//                    self.userId = loginResponse.data.userId
                } catch {
                    print("[UserManager] ❌ Ошибка декодирования imageGenerationLogin: \(error)")
                }
            case .failure(let error):
                print("[UserManager] ❌ Ошибка запроса imageGenerationLogin: \(error)")
            }
        }
    }
    
    private init() {}
}

struct LoginResponse: Codable {
    let error: Bool
    let messages: [String]
    let data: LoginData
}

struct LoginData: Codable {
    let availableGenerations: Int
}

struct UserResponse: Codable {
    let error: Bool
    let message: String?
    let data: UserData
}

struct UserData: Codable {
    let id: Int
    let userId: String
    let gender: String
    let source: String
    let isNewRegistered: Bool
    let stat: UserStats
    let avatars: [String]
}

struct UserStats: Codable {
    let id: Int
    let name: String?
    let login: String?
    let gender: String?
    let isGodModeEnabled: Bool
    let startAt: String?
    let maxPhotos: Int
    let maxStyles: Int
    let maxModels: Int
    let isActiveTariff: Bool
    let tariffId: Int?
    let maxUploadPhotos: Int
    let minUploadPhotos: Int
    let totalGenerations: Int
    let totalGenerationsTemplate: Int
    let totalGenerationsGod: Int
    let totalModels: Int
    let availableModels: Int
    let availableGenerations: Int
    let totalTrialGenerations: Int
    let createdAt: String
}
