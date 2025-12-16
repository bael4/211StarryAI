//
//  PhotoAddRecommendation.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//


import SwiftUI

struct PhotoAddRecommendation: View {
    
    @Environment(\.dismiss) private var dismiss
    
    let action: () -> Void
    
    var body: some View {
        
        VStack(spacing: 12) {
            
            headerView
                .padding(.top)
            
            Image("badContent")
            
            Image("goodContent")
            
            AppButton(title: "Okay", action: action)
            
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.background_primary)

    }
    
    var headerView: some View {
        HStack(spacing: 8) {
            BackButton {
                dismiss()
            }.opacity(0)
            Spacer()
            Text("Photo requirements")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.label_primary)
            Spacer()
            CloseButton {
                dismiss()
            }
        }
    }

}
