//
//  ProButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct ProButton: View {
    
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text("PRO")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Colors.label_primary)
                Image("flame.fill")
            }
            .frame(height: 36)
            .padding(.leading, 12)
            .padding(.trailing, 4)
            .background(Colors.accent_secondary)
            .cornerRadius(40)
        }
    }
}
