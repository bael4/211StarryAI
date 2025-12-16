//
//  MainTabView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct MainTabView: View, KeyboardReadable {
    
    @StateObject private var tabViewModel = TabViewModel()
    @StateObject private var historyViewModel = HistoryViewModel()
    @StateObject private var settingsViewModel = SettingsViewModel()
    @StateObject private var appRateViewModel = AppRateViewModel()
    @StateObject private var navigationManager: NavigationManager = .shared
    @StateObject private var generationCoreDataManager: GenerationCoreDataManager = .shared
    
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    
    @State private var isKeyboardVisible = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            mainContent
            if !isKeyboardVisible {
                VStack(spacing: .zero) {
                    DividerView()
                    TabBarComponent()
                }
            }
            OverlayViews()
        }
        .background(Colors.background_primary)
        .environmentObject(navigationManager)
        .environmentObject(tabViewModel)
        .environmentObject(historyViewModel)
        .environmentObject(settingsViewModel)
        .environmentObject(appRateViewModel)
        .environmentObject(generationCoreDataManager)
        .fullScreenCover(isPresented: $navigationManager.showSubView) {
            SubView {}
        }
        .fullScreenCover(isPresented: $navigationManager.showTokenView) {
            TokenView()
        }
        .onReceive(keyboardPublisher) { newIsKeyboardVisible in
            print("Is keyboard visible? ", newIsKeyboardVisible)
            isKeyboardVisible = newIsKeyboardVisible
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        VStack {
            switch tabViewModel.selectedTab {
            case .video:
                VideoGenerateSection()
            case .photo:
                PhotoGenerateSection()
            case .prompt:
                PromtSection()
            case .history:
                HistoryScreen()
            case .settings:
                SettingsView()
            }
        }
        .contentMargins(.bottom, 50, for: .scrollContent)
    }

    private var header: some View {
        HStack(spacing: .zero) {
            Text(tabViewModel.selectedTab.title)
                .font(.system(size: 34, weight: .semibold))
                .foregroundColor(Colors.label_primary)
                .multilineTextAlignment(.center)
            Spacer()
            if iapViewModel.isSubscribed {
                TokenProButton() {
                    navigationManager.showTokenView = true
                }
            } else {
                ProButton {
                    navigationManager.showSubView = true
                }
            }
        }
    }

}

