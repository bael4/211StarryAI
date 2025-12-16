//
//  PromtSection.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//

import SwiftUI

struct PromtSection: View {
    
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    
    @State private var createType: CreateType = .video
    
    var body: some View {
        contentView
    }
    
    private var contentView: some View {
        VStack(spacing: 20) {

            HeaderView()
                .padding(.horizontal, 16)
//            
            HStack(spacing: .zero) {
                ForEach(CreateType.allCases, id: \.self) { type in
                    let isSelected = type == createType
                    Button {
                        createType = type
                    } label: {
                        VStack(spacing: 8) {
                            Text(type.title)
                                .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                                .foregroundColor(isSelected ? Colors.accent_primary : Colors.label_primary.opacity(0.6))
                                .padding(.vertical, 7)
                                .padding(.horizontal, 16)
                            Rectangle()
                                .fill(isSelected ? Colors.accent_primary : Colors.accent_secondary.opacity(0.24))
                                .frame(height: 2)
                        }
                    }
                }
            }
            
            // Контент в зависимости от выбранного типа
            if createType == .video {
                GenerateVideoFromPrompt(prompt: $videoGenerationViewModel.prompt)
                    .imageSelection(viewModel: videoGenerationViewModel, target: .prompt)
            } else {
                GeneratePhotoFromPrompt(prompt: $photoGenerationViewModel.prompt)
                    .imageSelection(viewModel: photoGenerationViewModel, target: .prompt)
            }
        }
        .sheet(isPresented: $navigationManager.showPhotoRecommendationForVideo, content: {
            PhotoAddRecommendation(action: {
                if createType == .video {
                    videoGenerationViewModel.showConfirmation = true
                } else {
                    photoGenerationViewModel.showConfirmation = true
                }
            })
            .presentationDragIndicator(.visible)
            .presentationDetents([.fraction(0.7)])
        })
    }
    
}
