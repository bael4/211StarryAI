//
//  AllVideoEffectSection.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 15/12/25.
//


import SwiftUI

struct AllVideoEffectSection: View {

    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var videoGenerationViewModel: AIVideoGenerationViewModel

    @State private var columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    private var title: String {
        videoGenerationViewModel.videoCategories.first(where: { $0.id ==  videoGenerationViewModel.selectedVideoCategory})?.categoryTitleEn ?? "Categories"
    }

    var body: some View {

        VStack(spacing: 16) {
            
            headerView
                .padding(.horizontal, 16)
            
            HorizontalScrollableButtons(
                items: videoGenerationViewModel.videoCategories,
                selectedItem: videoGenerationViewModel.selectedVideoCategory,
                onItemSelected: { categoryId in
                    videoGenerationViewModel.selectedVideoCategory = categoryId
                }
            ) { category, isSelected in
                VStack(spacing: 8) {
                    Text(category.categoryTitleEn)
                        .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? Colors.accent_primary : Colors.label_primary.opacity(0.6))
                        .padding(.vertical, 7)
                        .padding(.horizontal, 16)
                    Rectangle()
                        .fill(isSelected ? Colors.accent_primary : Colors.accent_secondary.opacity(0.24))
                        .frame(height: 2)
                }
            }
            .contentMargins(.horizontal, 16, for: .automatic)
            
            ScrollView(.vertical, showsIndicators: false) {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(videoGenerationViewModel.selectedVideoTemplates) { effect in
                        Button {
                            videoGenerationViewModel.selectedVideoTemplate = effect
                            videoGenerationViewModel.selectedVideoTemplateForGenerate = effect
                            navigationManager.showVideoEffectDetail = true
                        } label: {
                            VideoPreviewCell(effect: effect)
                                .frame(height: 304, alignment: .center)
                        }
                    }
                }
            }
            .contentMargins(.horizontal, 16, for: .automatic)
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.background_primary)
        .onAppear(perform: {
            if let category = videoGenerationViewModel.videoCategories.first(where: { $0.id == videoGenerationViewModel.selectedVideoCategory }) {
                videoGenerationViewModel.selectedVideoTemplates = category.templates
            }
        })
        .onChange(of: videoGenerationViewModel.selectedVideoCategory) { oldValue, newValue in
            if let category = videoGenerationViewModel.videoCategories.first(where: { $0.id == newValue }) {
                videoGenerationViewModel.selectedVideoTemplates = category.templates
            }
        }
        
    }

    var headerView: some View {
        HStack(spacing: 8) {
            BackButton {
                navigationManager.showAllVideoEffect = false
            }
            Spacer()
            Text("All templates")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.label_primary)
            Spacer()
            if iapViewModel.isSubscribed {
                TokenProButton {
                    navigationManager.showTokenView = true
                }
            } else {
                Button {
                    navigationManager.showSubView = true
                } label: {
                    Image("flame.fill")
                        .resizable()
                        .frame(width: 32, height: 32)
                }
            }
        }
    }

}
