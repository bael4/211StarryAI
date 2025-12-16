//
//  SplashView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct SplashView: View {
    
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var onboardViewModel: OnboardViewModel
    
    @State private var scaleEffect = 1.0
    
    var body: some View {
        ZStack {
            Colors.background_primary.ignoresSafeArea()
            VStack {
                Spacer()
                Image("appicon")
                    .resizable()
                    .frame(width: 160, height: 160)
                    .foregroundColor(Colors.accent_primary)
                    .scaleEffect(CGSize(width: scaleEffect, height: scaleEffect))
                Spacer()
                ProgressView().tint(Colors.accent_primary)
            }
        }
        .onAppear {
            withAnimation(Animation.snappy(duration: 5)) {
                scaleEffect = 1.5
            }
            Task {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                withAnimation(.easeInOut) {
                    if onboardViewModel.isFirstLaunch {
                        appViewModel.flow = .onboarding
                    } else {
                        appViewModel.flow = .tab
                    }
                }
            }
        }
    }
}

