//
//  RemoveButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct RemoveButton: View {
    
    let isEnable: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "trash")
                .frame(width: 26, height: 26)
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 12, weight: .regular))
                .background(Colors.accent_secondary)
                .clipShape(.circle)
        }
    }
}

