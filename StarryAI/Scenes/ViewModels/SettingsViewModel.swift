//
//  SettingsViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import Combine

@MainActor
class SettingsViewModel: ObservableObject {
    
    @Published var notificationsEnabled: Bool = true
    @Published var isRestorePurchases: Bool = false
    @Published var showDeletion: Bool = false
    @Published var cashMB: Double = 0
    
    private var userId: String {
        UserDefaults.standard.string(forKey: "userId") ?? ""
    }
    
    func contactUs() {
        let email = AppConstants.email
        let subject = "Support Request"
        
        let body = """
        Hello, I need help with...
        
        ----------------------------
        User ID: \(userId)
        App Version: \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")
        Device: \(UIDevice.current.model)
        iOS: \(UIDevice.current.systemVersion)
        ----------------------------
        """
        
        let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encodedBody = body.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "mailto:\(email)?subject=\(encodedSubject)&body=\(encodedBody)") {
            UIApplication.shared.open(url)
        }
    }
}

