//
//  PhotoEffectDetail.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//


import SwiftUI

struct PhotoEffectDetail: View {
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel
    @EnvironmentObject private var navigationManager: NavigationManager
    
    @State private var isShowScrollAnimation: Bool = true
    
    @State private var focusedTemplateId: Int? = nil
    @State private var isFavorite: Bool = false
    
    @State var effect: ImageTemplateEffect
    
    private var selectedImage: UIImage? {
        photoGenerationViewModel.selectedCameraImage ?? photoGenerationViewModel.selectedGalleryImage
    }
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 16) {

            headerView

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 50) {
                    ForEach(Array(photoGenerationViewModel.selectedImageTemplates.enumerated()), id: \.element.id) { index, template in
                        if let url = URL(string: template.preview), let cached = MediaCacheManager.shared.cachedImage(for: url) {
                            GeometryReader { geometry in
                                VStack(spacing: 0) {
                                    Image(uiImage: cached)
                                        .resizable()
                                        .scaledToFill()
                                }
                                .frame(width: geometry.size.width, height: geometry.size.height)
                                .clipped()
                            }
                            .frame(width: UIScreen.main.bounds.width - 100)
                            .frame(maxHeight: .infinity)
                            .cornerRadius(16)
                            
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .contentMargins(.horizontal, 50, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $focusedTemplateId)
            .onChange(of: focusedTemplateId) { _, newValue in
                photoGenerationViewModel.selectedImageTemplateForGenerate = photoGenerationViewModel.selectedImageTemplates.first(where: { $0.id == newValue })
                if let template = photoGenerationViewModel.selectedImageTemplateForGenerate {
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
                                photoGenerationViewModel.selectedCameraImage = nil
                                photoGenerationViewModel.selectedGalleryImage = nil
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
                        navigationManager.showPhotoRecommendationForPhoto = true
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
                .padding(.horizontal)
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
            if let category = photoGenerationViewModel.imageTemplateCategories.first(where: { $0.id == photoGenerationViewModel.selectedImageCategory }) {
                photoGenerationViewModel.selectedImageTemplates = category.effects
            }
        })
        .onChange(of: photoGenerationViewModel.selectedImageCategory) { oldValue, newValue in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                if let category = photoGenerationViewModel.imageTemplateCategories.first(where: { $0.id == newValue }) {
                    photoGenerationViewModel.selectedImageTemplates = category.effects
                    focusedTemplateId = category.effects.first?.id
                }
            }
        }
        .onDisappear {
            photoGenerationViewModel.selectedImageTemplateForGenerate = nil
        }

    }
    
    private var headerView: some View {
        HStack(spacing: 8) {
            BackButton {
                navigationManager.showPhotoEffectDetail = false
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

            guard tokenManager.imageTokens > 2 else {
                navigationManager.showTokenView = true
                return
            }
            
            guard selectedImage != nil else {
                return
            }

            Task {
                await photoGenerationViewModel.generationWithTemplate()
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
    
    struct PhotoDetailCell: View {
        let template: ImageTemplateEffect
        var isActive: Bool = false
        
        @State private var image: UIImage?
        @State private var isLoading = true
        
        var body: some View {
            GeometryReader { geo in
                ZStack {
                    if let img = image {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                            .clipped()
                    } else if isLoading {
                        Colors.black
                        ProgressView()
                            .tint(Colors.accent_primary)
                    } else {
                        Colors.black
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
            }
            .onAppear {
                loadImage()
            }
        }
        
        private func loadImage() {
            guard let url = URL(string: template.preview) else {
                isLoading = false
                return
            }
            
            if let cached = MediaCacheManager.shared.cachedImage(for: url) {
                image = cached
                isLoading = false
            } else {
                Task {
                    _ = await MediaCacheManager.shared.fetchMedia(from: url)
                    if let cached = MediaCacheManager.shared.cachedImage(for: url) {
                        await MainActor.run {
                            image = cached
                            isLoading = false
                        }
                    } else {
                        await MainActor.run {
                            isLoading = false
                        }
                    }
                }
            }
        }
    }
}
