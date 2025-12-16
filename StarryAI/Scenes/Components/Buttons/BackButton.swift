//
//  BackButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct BackButton: View {
    
    var color: Color = Colors.accent_secondary
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "chevron.backward")
                .frame(width: 32, height: 32)
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 22, weight: .semibold))
                .background(color)
                .clipShape(.circle)
        }
    }
}

