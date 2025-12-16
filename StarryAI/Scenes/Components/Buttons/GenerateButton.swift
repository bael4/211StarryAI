//
//  GenerateButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct GenerateButton: View {
    
    // MARK: - Dependencies
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject private var tokenManager: TokenManager
    
    // MARK: - Dependencies
    let isEnabled: Bool
    let action: () -> Void
    var tokenCost: Int? = nil // Опциональная стоимость токенов для отображения
    
    // MARK: - Constants
    private enum Constants {
        static let cornerRadius: CGFloat = 16
        static let fontSize: CGFloat = 17
        static let iconName = "sparkles"
    }
    
    private var buttonText: String {
        if let cost = tokenCost {
            return "Generate (\(cost) tokens)"
        }
        return "Generate"
    }
    
    var body: some View {
        Button(action: action) {
            Group {
                if iapViewModel.isSubscribed {
                    HStack {
//                        Image(systemName: Constants.iconName)
//                            .renderingMode(.template)
//                            .frame(width: 32, height: 32)
//                            .font(.system(size: 17, weight: .regular))
                        Text(buttonText)
                            .font(.system(size: 17, weight: .semibold))
                    }
                } else {
                    Text(buttonText)
                        .font(.system(size: Constants.fontSize, weight: .regular))
                }
            }
            .font(.system(size: 17, weight: .semibold))
            .frame(height: 48)
            .frame(maxWidth: .infinity)
            .foregroundColor(buttonForegroundColor)
            .background(buttonBackground)
            .cornerRadius(40)
        }
    }
}

// MARK: - Computed Properties
private extension GenerateButton {
    
    var buttonForegroundColor: Color {
        isEnabled ? Colors.label_primaryInverted : Colors.white.opacity(0.28)
    }
    
    var buttonBackground: some View {
        Group {
            if isEnabled {
                Colors.accent_primary
            } else {
                Colors.accent_primary.opacity(0.28)
            }
        }
    }
}

