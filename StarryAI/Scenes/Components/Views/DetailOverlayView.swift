//
//  DetailOverlayView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 15/12/25.
//


import SwiftUI
import Lottie

struct DetailOverlayView: View {
    
    @Binding var isShowScrollAnimation: Bool

    var body: some View {
        ZStack {
            Colors.black.opacity(0.4)
            Image("swipeContent")
                .resizable()
                .scaledToFit()
        }
        .ignoresSafeArea()
        .gesture(
            DragGesture().onChanged { _ in
                isShowScrollAnimation = false
            }
        )
    }

}
