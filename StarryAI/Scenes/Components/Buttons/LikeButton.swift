//
//  LikeButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct LikeButton: View {
    
    let isFavorite: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .renderingMode(.template)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(isFavorite ? Colors.label_primaryInverted : Colors.accent_primary.opacity(0.4))
                .frame(width: 36, height: 36)
                .background(
                    isFavorite ? Colors.accent_primary : Colors.background_primary.opacity(0.4)
                )
                .clipShape(.circle)
        }
    }
}

