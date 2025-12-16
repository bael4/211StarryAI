//
//  StarryAIApp.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import AppTrackingTransparency
import AdSupport
import ApphudSDK

@main
struct StarryAIApp: App {

    @StateObject private var appViewModel = AppViewModel()
    @StateObject private var onboardViewModel = OnboardViewModel()
    @StateObject private var iapViewModel = IAPViewModel()
    @StateObject private var tokenManager: TokenManager = .shared
    @StateObject private var userManager: UserManager = .shared
    @StateObject private var permissionManager = PermissionManager.shared
    @StateObject private var videoGenerationViewModel = AIVideoGenerationViewModel()
    @StateObject private var photoGenerationViewModel = AIPhotoGenerationViewModel()

    @Environment(\.scenePhase) private var scenePhase
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                VStack {
                    switch appViewModel.flow {
                    case .splash:
                        SplashView()
                    case .onboarding:
                        OnboardView()
                    case .tab:
                        MainTabView()
                    }
                }
                .environmentObject(appViewModel)
                .environmentObject(onboardViewModel)
                .environmentObject(iapViewModel)
                .environmentObject(tokenManager)
                .environmentObject(userManager)
                .environmentObject(permissionManager)
                .environmentObject(videoGenerationViewModel)
                .environmentObject(photoGenerationViewModel)
            }
            .task {
                print("[App] 🚀 Начало инициализации приложения")
                
                // Увеличиваем счетчик запусков приложения
                AppRateViewModel.shared.incrementAppLaunch()
                
                // Сначала инициализируем Apphud и ждем его готовности
                await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                Apphud.start(apiKey: AppConstants.apphudKey) { _ in
                        print("[App] ✅ Apphud инициализирован, продолжаем загрузку")
                        continuation.resume()
                    }
                }
                
                Apphud.setDeviceIdentifiers(idfa: nil, idfv: UIDevice.current.identifierForVendor?.uuidString)
                fetchIDFA()
//            
//                // Ждем немного, чтобы Apphud полностью загрузился
                try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 секунда
//                
                Task {
                    await UserManager.shared.videoGenerationLogin()
                    await UserManager.shared.imageGenerationLogin()
                    // Инициализируем токены после загрузки
                    tokenManager.initializeTokens()
                }
//                
                await videoGenerationViewModel.loadVideoTemplates()
                await photoGenerationViewModel.fetchImageTemplates()
//
//                print("[App] Загрузка paywalls для токенов и аватаров")
//                tokenManager.loadPaywalls {}
            }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            switch newPhase {
            case .active:
                print("[App] Приложение стало активным, обновляем токены из API")
                permissionManager.updateNotificationPermissionStatus()
                tokenManager.updateTokensFromAPI()
            default:
                break
            }
        }
    }
    
    func fetchIDFA() {
        if #available(iOS 14.5, *) {
            DispatchQueue.main.asyncAfter(deadline: .now()+2.0) {
                ATTrackingManager.requestTrackingAuthorization { status in
                    guard status == .authorized else {return}
                    let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
                    Apphud.setDeviceIdentifiers(idfa: idfa, idfv: UIDevice.current.identifierForVendor?.uuidString)
                }
            }
        }
    }
    
}

