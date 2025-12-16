//
//  AppRateViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import Combine

@MainActor
class AppRateViewModel: ObservableObject {
    
    static let shared = AppRateViewModel()
    
    @AppStorage("videoGenerationCount") private(set) var videoGenerationCount: Int = 0
    @AppStorage("videoShareCount") private(set) var videoShareCount: Int = 0 {
        didSet {
            if videoShareCount == 1 || videoShareCount == 5 {
                CommonManager.shared.showRateUs()
            }
        }
    }
    @AppStorage("appLaunchCount") private(set) var appLaunchCount: Int = 0
    @AppStorage("hasRatedApp") private(set) var hasRatedApp: Bool = false
    @Published var showRateUs: Bool = false
    
    func incrementVideoGeneration() {
        guard !hasRatedApp else { return }
        videoGenerationCount += 1
    }
    
    func incrementShare() {
        guard !hasRatedApp else { return }
        videoShareCount += 1
    }
    
    func incrementAppLaunch() {
        guard !hasRatedApp else { return }
        appLaunchCount += 1
        shouldShowRateAlert()
    }
    
    func shouldShowRateAlert() {
        guard !hasRatedApp else { return }
        showRateUs = videoGenerationCount == 3 || videoGenerationCount == 6 || appLaunchCount == 3 || appLaunchCount == 9
    }
    
    func setAppRated() {
        hasRatedApp = true
    }
    
    func openAppStore() {
        if let url = URL(string: "itms-apps://apps.apple.com/app/id\(AppConstants.appId)?action=write-review") {
            UIApplication.shared.open(url)
            setAppRated()
        }
    }

}

