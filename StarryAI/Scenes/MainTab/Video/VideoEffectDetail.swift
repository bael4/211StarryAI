//
//  VideoEffectDetail.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 15/12/25.
//


import SwiftUI

struct VideoEffectDetail: View {
    
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    @EnvironmentObject private var navigationManager: NavigationManager
    
//    @AppStorage("isShowScrollAnimation")
    @State private var isShowScrollAnimation: Bool = true
    
    @State private var focusedTemplateId: Int? = nil
    @State private var isFavorite: Bool = false
    
    @State var effect: VideoTemplate
    
    private var selectedImage: UIImage? {
        videoGenerationViewModel.selectedCameraImage ?? videoGenerationViewModel.selectedGalleryImage
    }
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 16) {
            headerView
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 50) {
                    ForEach(Array(videoGenerationViewModel.selectedVideoTemplates.enumerated()), id: \.element.id) { index, template in
                        VideoPlayerCell(
                            template: template,
                            autoplay: focusedTemplateId == template.id,
                            isActive: focusedTemplateId == template.id
                        )
                        .frame(width: UIScreen.main.bounds.width - 100)
                        .frame(maxHeight: .infinity)
                        .cornerRadius(16)
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, 50, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $focusedTemplateId)
            .onChange(of: focusedTemplateId) { _, newValue in
                videoGenerationViewModel.selectedVideoTemplateForGenerate = videoGenerationViewModel.selectedVideoTemplates.first(where: { $0.id == newValue })
                if let template = videoGenerationViewModel.selectedVideoTemplateForGenerate {
                    effect = template
                }
            }
            
            VStack(spacing: 4) {
                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .cornerRadius(8)
                        .clipped()
                        .overlay(alignment: .topTrailing) {
                            Button {
                                videoGenerationViewModel.selectedCameraImage = nil
                                videoGenerationViewModel.selectedGalleryImage = nil
                            } label: {
                                Image(systemName: "multiply")
                                    .foregroundColor(Colors.white)
                                    .font(.system(size: 18, weight: .regular))
                                    .frame(width: 24, height: 24)
                                    .padding(2)
                            }
                        }
                } else {
                    Button {
                        navigationManager.showPhotoRecommendationForVideo = true
                    } label: {
                        VStack(spacing: 4) {
                            Image("tray.and.arrow.down.fill")
                            Text("Add Photo")
                                .foregroundColor(Colors.label_primary.opacity(0.8))
                                .font(.system(size: 13, weight: .semibold))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(style: StrokeStyle(
                        lineWidth: 1,
                        dash: [8,8]
                    ))
                    .foregroundColor(Colors.accent_primary.opacity(0.4))
            }
            .padding(.horizontal, 16)

            generateButton
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            
        }
        .background(Colors.background_primary)
        .overlay {
            if isShowScrollAnimation {
                DetailOverlayView(isShowScrollAnimation: $isShowScrollAnimation)
            }
        }
        .onAppear(perform: {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                focusedTemplateId = effect.id
            }
        })
        .onAppear(perform: {
            if let category = videoGenerationViewModel.videoCategories.first(where: { $0.id == videoGenerationViewModel.selectedVideoCategory }) {
                videoGenerationViewModel.selectedVideoTemplates = category.templates
            }
        })
        .onChange(of: videoGenerationViewModel.selectedVideoCategory) { oldValue, newValue in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                if let category = videoGenerationViewModel.videoCategories.first(where: { $0.id == newValue }) {
                    videoGenerationViewModel.selectedVideoTemplates = category.templates
                    focusedTemplateId = category.templates.first?.id
                }
            }
        }
        .onDisappear {
            videoGenerationViewModel.selectedVideoTemplateForGenerate = nil
            videoGenerationViewModel.selectedVideoTemplate = nil
        }
        
    }
    
    var headerView: some View {
        HStack(spacing: 8) {
            BackButton {
                navigationManager.showVideoEffectDetail = false
            }
            Spacer()
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 16)
    }

    private var generateButton: some View {
        Button(action: {
            guard iapViewModel.isSubscribed else {
                navigationManager.showSubView = true
                return
            }

            guard tokenManager.videoTokens > 30 else {
                navigationManager.showTokenView = true
                return
            }

            guard selectedImage != nil else {
                return
            }

            Task {
                await videoGenerationViewModel.generationByTemplate()
            }
        }) {
            HStack {
                Image(systemName: "sparkles")
                    .frame(width: 32, height: 32)
                    .font(.system(size: 17, weight: .regular))
                Text("Use effect")
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundColor(selectedImage == nil ? Colors.label_primary.opacity(0.4) : Colors.white)
            .frame(height: 48)
            .frame(maxWidth: .infinity)
            .background(Colors.accent_primary.opacity(selectedImage == nil ? 0.28 : 1))
            .cornerRadius(40)
        }
    }

}
