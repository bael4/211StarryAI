//
//  QualityButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct QualityButton: View {

    // MARK: - Dependencies
    let quality: Quality
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(quality.title)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(isSelected ? Colors.label_primaryInverted : Colors.label_primary.opacity(0.6))
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(buttonBackground)
                .cornerRadius(100)
        }
    }

    var buttonBackground: some View {
        Group {
            if isSelected {
                Colors.accent_primary.opacity(0.8)
            } else {
                Colors.accent_secondary
            }
        }
    }

    var buttonBorder: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .stroke(isSelected ? AnyShapeStyle(Color.clear) : AnyShapeStyle(Colors.white.opacity(0.16)), lineWidth: 2)
            .animation(.easeInOut(duration: 0.3), value: isSelected)
    }
    
}

