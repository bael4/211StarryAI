//
//  CloseButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct CloseButton: View {
    var color: Color = Colors.accent_secondary
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "multiply")
                .frame(width: 32, height: 32)
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 22, weight: .regular))
                .background(color)
                .clipShape(.circle)
        }
    }
}

