//
//  TokenProButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct TokenProButton: View {
    
    @EnvironmentObject private var tokenManager: TokenManager
    @EnvironmentObject private var tabViewModel: TabViewModel
    
    // Определяем, какие токены показывать в зависимости от текущего экрана
    private var currentTokens: Int {
        switch tabViewModel.selectedTab {
        case .video:
            return tokenManager.videoAvailableGenerations
        default:
            return tokenManager.imageAvailableGenerations
        }
    }
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text("\(currentTokens)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Colors.label_primary)
                Image("sparkles")
            }
            .frame(height: 36)
            .padding(.leading, 12)
            .padding(.trailing, 4)
            .background(Colors.accent_secondary)
            .cornerRadius(40)
        }
    }
}

