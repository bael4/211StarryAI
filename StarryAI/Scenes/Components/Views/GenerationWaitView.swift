//
//  GenerationWaitView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import Lottie

struct GenerationWaitView: View {
    
    @EnvironmentObject private var navigationManager: NavigationManager
    let title: String

    var body: some View {
        VStack(spacing: 20) {

            HStack{
                Spacer()
                CloseButton {
                    navigationManager.showGenerateWaitView = false
                }
            }
            
            Spacer()

            LottieView(animation: .named("PaintBrush"))
                .playing(loopMode: .loop)
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)

            VStack(spacing: 6) {
                Text("\(title) is being created")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(Colors.label_primary)
                Text("This process takes about a minute. You don’t need to wait — the finished \(title.lowercased()) will appear in «History».")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(Colors.label_primary.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            .padding(16)
            
            Spacer()
            
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.background_primary)
    }

}

