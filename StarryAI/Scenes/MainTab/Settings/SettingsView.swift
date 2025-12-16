//
//  SettingsView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct SettingsView: View {

    @Environment(\.dismiss) private var dismiss
    
    // MARK: - View Models & Environment
    @EnvironmentObject private var settingsViewModel: SettingsViewModel
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var permissionManager: PermissionManager
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var coreDataManager: GenerationCoreDataManager
    @EnvironmentObject private var appRateViewModel: AppRateViewModel

    // MARK: - Body
    var body: some View {
        
        VStack(alignment: .leading,spacing: 20) {
            
            HeaderView()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 16) {
                    if !iapViewModel.isSubscribed {
                        subDataView
                    }
                    supportSection
                    purchasesSection
                    contactSection
                    versionInfo
                }
            }
            .contentMargins(.bottom, 100, for: .scrollContent)

        }
        .padding(.horizontal, 16)
        
        .background(Colors.background_primary)
        .onChange(of: permissionManager.notificationPermissionStatus) { _, newValue in
            settingsViewModel.notificationsEnabled = newValue == .authorized
        }
        .onAppear {
            permissionManager.updateNotificationPermissionStatus()
            settingsViewModel.notificationsEnabled = permissionManager.notificationPermissionStatus == .authorized
        }
        .alert("Clear cache?", isPresented: $settingsViewModel.showDeletion) {
            Button("Cancel", role: .cancel) { }
            Button("Clear", role: .destructive) {
                clearCache()
            }
        } message: {
            Text("This will permanently remove all saved videos, images, and previews from your device.")
        }
        
    }

}

// MARK: - View Components
private extension SettingsView {


    private var supportSection: some View {
        SettingsSection(title: "Support us", items: [
            .button(
                icon: "star",
                text: "Rate app",
                action: {
                    appRateViewModel.openAppStore()
                }
            ),
            .button(
                icon: "square.and.arrow.up",
                text: "Share with friends",
                action: {
                    shareApp()
                }
            ),
        ])
    }
    
   private var purchasesSection: some View {
        SettingsSection(title: "Purchases & Actions", items: [
            .button(
                icon: "sparkles",
                text: "Upgrade plan",
                action: {
                    navigationManager.showSubView = true
                }
            ),
            .toggle(
                icon: "bell",
                text: "Notification",
                isOn: notificationBinding
            ),
            .withText(icon: "trash", text: "Clear cache", detailText: "\(settingsViewModel.cashMB) MB", action: {
                settingsViewModel.showDeletion = true
            }),
            .button(
                icon: "arrow.clockwise.icloud",
                text: "Restore Purchases",
                action: {
                    restorePurchases()
                }
            )
        ])
    }

   private var contactSection: some View {
        SettingsSection(title: "Info & legal", items: [
            .button(
                icon: "text.bubble.rtl",
                text: "Contact us",
                action: {
                    settingsViewModel.contactUs()
                }
            ),
            .button(
                icon: "folder.badge.person.crop",
                text: "Privacy Policy",
                action: {
                    openURL(AppConstants.privacyPolicyLink)
                }
            ),
            .button(
                icon: "text.document",
                text: "Usage Policy",
                action: {
                    openURL(AppConstants.termsOfUseLink)
                }
            )
        ])
    }
    
   private var versionInfo: some View {
        Text("Version: \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")")
            .font(.system(size: 12, weight: .regular))
            .foregroundColor(Colors.label_tertiary)
            .padding()
    }
    
    private var subDataView: some View {
        VStack(alignment: .leading, spacing: 8) {
            
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Subscription details")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(Colors.label_primary)
                    Text("Information on subscription\nbenefits and prices")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(Colors.label_primary.opacity(0.4))
                }
                Spacer()
                Image(systemName: "flame.fill")
                    .frame(width: 32, height: 32)
                    .foregroundColor(Colors.label_primaryInverted)
                    .background(Colors.accent_primary)
                    .clipShape(.circle)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack() {
                    Text("Tokens to generate:")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Colors.label_primary)
                    Spacer()
                    HStack(spacing: 8) {
                        HStack(spacing: .zero) {
                            Text("\(tokenManager.videoAvailableGenerations)")
                                .foregroundColor(Colors.label_primary.opacity(0.6))
                                .font(.system(size: 16, weight: .regular))
                            Text(" / ")
                                .foregroundColor(Colors.label_primary)
                                .font(.system(size: 17, weight: .semibold))
                            Text("4000")
                                .foregroundColor(Colors.label_primary)
                                .font(.system(size: 17, weight: .semibold))
                        }
                    }
                }
                
                AppButton(title: "Buy tokens") {
                    navigationManager.showTokenView = true
                }

            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(Colors.background_secondary, in: RoundedRectangle(cornerRadius: 14))
        }
        .padding(16)
        .background(Colors.accent_secondary)
        .cornerRadius(14)
    }

    @ViewBuilder
    private func avatarImage(for url: URL) -> some View {
        if let cached = MediaCacheManager.shared.cachedImage(for: url) {
            Image(uiImage: cached)
                .resizable()
                .scaledToFill()
        }
    }

}

// MARK: - Computed Properties
private extension SettingsView {
    
  private  var notificationBinding: Binding<Bool> {
        Binding(
            get: { settingsViewModel.notificationsEnabled },
            set: { newValue in
                handleNotificationToggle(newValue)
            }
        )
    }
}

// MARK: - Actions
private extension SettingsView {
    
  private  func shareApp() {
        if let url = URL(string: AppConstants.appStoreLink) {
            DispatchQueue.main.async {
                CommonManager.shared.shareApp(url: url)
            }
        }
    }
    
   private func handleNotificationToggle(_ newValue: Bool) {
        if permissionManager.notificationPermissionStatus == .notDetermined {
            permissionManager.requestLocalNotificationPermission {}
        } else if permissionManager.notificationPermissionStatus == .denied {
            permissionManager.openSettings()
        }
        
        if newValue {
            settingsViewModel.notificationsEnabled = newValue
        } else {
            permissionManager.openSettings()
        }
    }
    
   private func restorePurchases() {
        Task {
            await iapViewModel.restore()
        }
    }
    
   private func openURL(_ string: String) {
        if let url = URL(string: string) {
            UIApplication.shared.open(url)
        }
    }
    
    func clearCache() {
        CacheManager.shared.clearCache(coreDataManager: coreDataManager)
        settingsViewModel.cashMB = CacheManager.shared.calculateCacheSize()
    }
}

