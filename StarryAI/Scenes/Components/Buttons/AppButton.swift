//
//  AppButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct AppButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.label_primaryInverted)
                .frame(height: 48)
                .frame(maxWidth: .infinity)
                .background(Colors.accent_primary)
                .cornerRadius(40)
        }
    }
}

