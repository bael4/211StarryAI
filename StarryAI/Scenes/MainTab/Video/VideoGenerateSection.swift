//
//  VideoGenerateSection.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import AVFoundation
internal import Photos

struct VideoGenerateSection: View {
    
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var permissionManager: PermissionManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    
    private let banners: [Banner] = [
         Banner(id: 1, string: "firstVideoBanner"),
         Banner(id: 2, string: "secondVideoBanner"),
         Banner(id: 3, string: "thirdVideoBanner")
    ]
    
    @State private var currentBannerIndex: Int = 0
    @State private var autoScrollTimer: Timer?
    @State private var isPaused: Bool = false
    @State private var isProgrammaticScroll: Bool = false
    
    
    var body: some View {
        ZStack(alignment: .top) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    bannerSection
                    LazyVStack(spacing: 16) {
                        ForEach(videoGenerationViewModel.videoCategories) { category in
                            Section(header: headerView(for: category).padding(.horizontal, 16)) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    LazyHStack(spacing: 12) {
                                        ForEach(category.templates) { effect in
                                            Button {
                                                videoGenerationViewModel.selectedVideoTemplateForGenerate = effect
                                                videoGenerationViewModel.selectedVideoCategory = category.id
                                                videoGenerationViewModel.selectedVideoTemplate = effect
                                                navigationManager.showVideoEffectDetail = true
                                            } label: {
                                                VideoPreviewCell(effect: effect)
                                                    .frame(width: 140, height: 249, alignment: .center)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .contentMargins(.horizontal, 16, for: .automatic)
                }
            }
            .ignoresSafeArea(.all, edges: .top)
            HeaderView()
                .padding(.horizontal, 16)
        }
        .onAppear {
            startAutoScroll()
        }
        .onDisappear {
            stopAutoScroll()
        }
        .onChange(of: currentBannerIndex) { oldValue, newValue in
            // Если изменение произошло не программно (пользователь свайпнул)
            if !isPaused && !isProgrammaticScroll {
                // Перезапускаем таймер при ручном свайпе
                restartAutoScroll()
            }
            // Сбрасываем флаг после обработки
            isProgrammaticScroll = false
        }
        .alert(isPresented: $videoGenerationViewModel.showErrorGeneration) {
            Alert(
                title: Text("Oops! Something went wrong"),
                message: Text("We couldn't generate your video this time. Don't worry — try again or close this message."),
                dismissButton: .default(Text("OK"))
            )
        }
        .sheet(isPresented: $navigationManager.showPhotoRecommendationForVideo, content: {
            PhotoAddRecommendation(action: {
                videoGenerationViewModel.showConfirmation = true
            })
            .presentationDragIndicator(.visible)
            .presentationDetents([.fraction(0.7)])
        })
        .imageSelection(viewModel: videoGenerationViewModel, target: .general)
        .onChange(of: videoGenerationViewModel.showGenerationWaitView) { _, newValue in
            navigationManager.showGenerateWaitView = newValue
        }
    }

    // MARK: - View Components
    
    private var bannerSection: some View {
        bannerTabView
    }
    
    private var bannerTabView: some View {
        TabView(selection: $currentBannerIndex) {
            ForEach(Array(banners.enumerated()), id: \.element.id) { index, banner in
                BannerView(banner: banner, index: index, totalPages: banners.count) {
                    handleBannerTap()
                }
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: 320)
        .animation(.easeInOut(duration: 0.4), value: currentBannerIndex)
    }
    
    // MARK: - Auto Scroll Logic
    
    private func startAutoScroll() {
        stopAutoScroll()
        autoScrollTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            if !isPaused {
                scrollToNextBanner()
            }
        }
    }
    
    private func stopAutoScroll() {
        autoScrollTimer?.invalidate()
        autoScrollTimer = nil
    }
    
    private func scrollToNextBanner() {
        isProgrammaticScroll = true
        withAnimation(.easeInOut(duration: 0.4)) {
            currentBannerIndex = (currentBannerIndex + 1) % banners.count
        }
    }
    
    private func restartAutoScroll() {
        stopAutoScroll()
        startAutoScroll()
    }
    
    private func handleBannerTap() {
        // Приостанавливаем скролл на 2 секунды
        isPaused = true
        stopAutoScroll()
        
        // Выполняем действие
        navigationManager.showAllVideoEffect = true
        
        // Возобновляем скролл через 2 секунды
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            isPaused = false
            startAutoScroll()
        }
    }
    
    @ViewBuilder
    private func headerView(for category: VideoCategory) -> some View {
        HStack {
            Text(category.categoryTitleEn)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Colors.label_primary)
            Spacer()
            Button {
                videoGenerationViewModel.selectedVideoCategory = category.id
                navigationManager.showAllVideoEffect = true
            } label: {
                HStack(spacing: .zero) {
                    Text("See all")
                        .font(.system(size: 13, weight: .regular))
                    Image(systemName: "chevron.right")
                        .frame(width: 24, height: 24)
                        .font(.system(size: 12, weight: .regular))
                }
                .foregroundColor(Colors.label_primary)
            }
        }
    }
    
    
}

