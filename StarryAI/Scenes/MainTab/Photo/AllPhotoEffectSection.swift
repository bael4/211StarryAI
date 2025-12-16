//
//  AllPhotoEffectSection.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//


import SwiftUI

struct AllPhotoEffectSection: View {

    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var photoGenerationViewModel: AIPhotoGenerationViewModel

    @State private var columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {

        VStack(spacing: 16) {
            
            headerView
                .padding(.horizontal, 16)
            
            HorizontalScrollableButtons(
                items: photoGenerationViewModel.imageTemplateCategories,
                selectedItem: photoGenerationViewModel.selectedImageCategory,
                onItemSelected: { categoryId in
                    photoGenerationViewModel.selectedImageCategory = categoryId
                }
            ) { category, isSelected in
                VStack(spacing: 8) {
                    Text(category.title)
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
                    ForEach(photoGenerationViewModel.selectedImageTemplates) { effect in
                        Button {
                            photoGenerationViewModel.selectedImageTemplateForGenerate = effect
                            photoGenerationViewModel.selectedImageTemplate = effect
                            navigationManager.showPhotoEffectDetail = true
                        } label: {
                            PhotoEffectCell(effect: effect)
                                .frame(height: 309, alignment: .center)
                        }
                    }
                }
            }
            .contentMargins(.horizontal, 16, for: .automatic)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.background_primary)
        .onAppear(perform: {
            if let category = photoGenerationViewModel.imageTemplateCategories.first(where: { $0.id == photoGenerationViewModel.selectedImageCategory }) {
                photoGenerationViewModel.selectedImageTemplates = category.effects
            }
        })
        .onChange(of: photoGenerationViewModel.selectedImageCategory) { oldValue, newValue in
            if let category = photoGenerationViewModel.imageTemplateCategories.first(where: { $0.id == newValue }) {
                photoGenerationViewModel.selectedImageTemplates = category.effects
            }
        }

    }

    var headerView: some View {
        VStack(alignment: .leading, spacing: .zero) {
            HStack(spacing: 8) {
                BackButton {
                    navigationManager.showAllPhotoEffect = false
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
    
}
