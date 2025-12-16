//
//  OnboardView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct OnboardView: View {

    // MARK: - Environment Objects
    @EnvironmentObject private var appViewModel: AppViewModel
    @EnvironmentObject private var onboardViewModel: OnboardViewModel
    @EnvironmentObject private var permissionManager: PermissionManager

    // MARK: - State
    @State private var showSubView: Bool = false

    // MARK: - Body
    var body: some View {
        ZStack(alignment: .top) {
            backgroundContent
            contentOverlay
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.background_primary.ignoresSafeArea())
        .ignoresSafeArea()
        .fullScreenCover(isPresented: $showSubView) {
            SubView {
                appViewModel.flow = .tab
            }
            .onDisappear {
                appViewModel.flow = .tab
            }
        }
    }
}

// MARK: - View Components
private extension OnboardView {

    var backgroundContent: some View {
        VStack(spacing: .zero) {
            Image(onboardViewModel.currentItem.imageName)
                .resizable()
                .scaledToFit()
                .ignoresSafeArea()
            Spacer()
        }
    }

    var contentOverlay: some View {
        VStack(spacing: 40) {
            Spacer()
            titleSection
            bottomSection
        }
        .padding(16)
    }

    var titleSection: some View {
        VStack(spacing: 7) {
            Text(onboardViewModel.currentItem.title)
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(Colors.label_primary)
                .multilineTextAlignment(.center)
            
            Text(onboardViewModel.currentItem.subTitles)
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(Colors.label_tertiary)
        }
    }

    var bottomSection: some View {
        Group {
            VStack(spacing: 18) {
                if !onboardViewModel.isLastPage {
                    nextButton
                    PageControl(
                        numberOfPages: onboardViewModel.numberOfPages,
                        currentPage: onboardViewModel.currentPage
                    )
                    .frame(height: 24)
                } else {
                    nextButton
                    maybeLaterButton
                        .frame(height: 24)
                }
            }
        }
        .padding(.bottom)
    }

    var nextButton: some View {
        AppButton(title: "Next", action: handleNextButtonTap)
    }

    var maybeLaterButton: some View {
        Button {
            showSubView = true
        } label: {
            Text("Maybe later")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(Colors.label_tertiary)
        }
    }

}

// MARK: - Actions
private extension OnboardView {
    
    func handleNextButtonTap() {
        if !onboardViewModel.isLastPage {
            onboardViewModel.switchToNextPage()
        } else {
            requestNotificationPermission()
        }
    }
    
    func requestNotificationPermission() {
        permissionManager.requestLocalNotificationPermission {
            showSubView = true
        }
    }

}

