//
//  HistoryScreen.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import Lottie

struct HistoryScreen: View {
    
    @EnvironmentObject private var coreDataManager: GenerationCoreDataManager
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var historyViewModel: HistoryViewModel
    @EnvironmentObject private var tabBarViewModel: TabViewModel

    @State private var columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {

        VStack(spacing: 20) {
            
            HeaderView()

            HStack(spacing: .zero) {
                ForEach(CreateType.allCases, id: \.self) { type in
                    let isSelected = type == historyViewModel.selectedCreationType
                    Button {
                        historyViewModel.selectedCreationType = type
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

            if historyViewModel.filteredItems.isEmpty {
                emptySection
            } else {
                contentSection
            }

        }
        .padding(.horizontal, 16)
        .confirmationDialog(
            "Select action", isPresented: $historyViewModel.showConfirmationAlert,
            titleVisibility: .visible,
            actions: {
                Button("Refresh") {
                    guard let item = historyViewModel.selectedItemForAcrtion else { return }
                    coreDataManager.update(id: item.id, isTimerValid: false)
                }
                Button("Delete", role: .destructive) {
                    guard let item = historyViewModel.selectedItemForAcrtion else { return }
                    historyViewModel.removeAll(id: item.id, createType: item.createType)
                }
                Button("Cancel", role: .cancel) { }
        }, message: {
            Text("Add a photo so we can do a cool effect with it")
        })
    }
    
    
    private var contentSection: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(historyViewModel.filteredItems) { item in
                    Button {
                        historyViewModel.selectedItem = item
                        navigationManager.showResultView = true
                    } label: {
                        HistoryItem(item: item)
                            .frame(height: 304)
                    }
                }
            }
        }
        .contentMargins(.bottom, 100, for: .scrollContent)
    }
    
    private var emptySection: some View {
        VStack(alignment: .center, spacing: 20) {
            Spacer()
            LottieView(animation: .named("Search"))
                .playing(loopMode: .loop)
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
            VStack(alignment: .center, spacing: 6) {
                Text("Nothing Here Yet")
                    .foregroundColor(Colors.label_primary)
                    .font(.system(size: 20, weight: .semibold))
                Text("Start generating your first video or image")
                    .foregroundColor(Colors.label_primary.opacity(0.8))
                    .font(.system(size: 13, weight: .regular))
            }
            Spacer()
        }
    }

}

