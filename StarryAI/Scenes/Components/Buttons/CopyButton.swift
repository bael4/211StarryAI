//
//  CopyButton.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct CopyButton: View {
    
    let isEnable: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "document.on.document")
                .frame(width: 26, height: 26)
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 12, weight: .regular))
                .background(Colors.accent_secondary)
                .clipShape(.circle)
        }
    }
}

