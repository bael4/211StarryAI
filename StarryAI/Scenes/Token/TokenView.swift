//
//  TokenView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct TokenView: View {
    
    // MARK: - Environment
    @EnvironmentObject private var tokenManager: TokenManager
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State
    @State private var showX = false
    
    // MARK: - Body
    var body: some View {
        ZStack(alignment: .top) {
            backgroundImage
            ZStack {
                Image("backgroundShadow")
                    .resizable()
                    .scaledToFit()
                mainContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Colors.background_primary)
        .overlay(alignment: .topTrailing) {
            closeButton
        }
        .onAppear {
            print("[TokenView] Экран токенов появился, запускаем обновление")
            tokenManager.loadPaywalls {}
            // Обновляем токены из API при появлении экрана
            tokenManager.updateTokensFromAPI()
            // Запускаем периодическое обновление
            tokenManager.startPeriodicUpdate()
            
            Task {
                try? await Task.sleep(nanoseconds: UInt64(2 * 1_000_000_000))
                withAnimation {
                    showX = true
                }
            }
        }
    }
}

// MARK: - View Components
private extension TokenView {
    
    private var backgroundImage: some View {
        Image("paywallImage")
            .resizable()
            .scaledToFit()
            .ignoresSafeArea()
    }
    
    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .renderingMode(.template)
                .foregroundColor(Colors.label_tertiary)
                .opacity(!showX ? 0 : 1)
        }
        .padding()
    }
    
    private var mainContent: some View {
        VStack {
            Spacer()
            VStack(spacing: 24) {
                headerSection
                tokenPlansSection
                footerLinks
            }
            .padding(16)
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .center, spacing: 10) {
            Text("Need More Generations?")
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 28, weight: .bold))
            Text("Buy additional tokens")
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 16, weight: .regular))
            
            currentTokensInfo
        }
    }
    
    private var currentTokensInfo: some View {
        HStack(spacing: 4) {
            Text("My tokens:")
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 17, weight: .regular))
            Text("\(tokenManager.videoTokens)")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.accent_primary)
        }
    }
    
    private var tokenPlansSection: some View {
        VStack(spacing: 12) {
            ForEach(TokenType.allCases, id: \.self) { plan in
                Button {
                    tokenManager.selectedProduct = plan
                    handleTokenPurchase(plan)
                } label: {
                    TokenItem(tokenType: plan)
                }
            }
        }
    }
    
    private var continueButton: some View {
        AppButton(title: "Continue") {
            handleTokenPurchase(tokenManager.selectedProduct)
        }
    }
    
    private var footerLinks: some View {
        HStack {
            Button {
                openURL(AppConstants.privacyPolicyLink)
            } label: {
                Text("Privacy Policy")
            }
            Spacer()
            Button {
                openURL(AppConstants.termsOfUseLink)
            } label: {
                Text("Terms of use")
            }
        }
        .foregroundColor(Colors.label_primary.opacity(0.4))
        .font(.system(size: 12, weight: .regular))
    }
}

// MARK: - Actions
private extension TokenView {
    
    func handleTokenPurchase(_ plan: TokenType) {
        tokenManager.startPurchase(produst: plan) { success in
            if success {
                dismiss()
                Task {
                     await UserManager.shared.imageGenerationLogin()
                     await UserManager.shared.videoGenerationLogin()
                }
            }
        }
    }

    func openURL(_ string: String) {
        if let url = URL(string: string) {
            UIApplication.shared.open(url)
        }
    }

}

// MARK: - Token Item
struct TokenItem: View {
    
    // MARK: - Environment
    @EnvironmentObject private var tokenManager: TokenManager
    
    // MARK: - Properties
    let tokenType: TokenType

    private var isSelected: Bool { tokenManager.selectedProduct.id == tokenType.id }
    
    // MARK: - Body
    var body: some View {
        HStack {
            tokenAmountSection
            Spacer()
            priceSection
        }
        .padding(.vertical, 18)
        .padding(.horizontal, 16)
        .background(Colors.accent_secondary, in: RoundedRectangle(cornerRadius: 16))
        .cornerRadius(16)
//        .overlay(
//            RoundedRectangle(cornerRadius: 16)
//                .stroke(borderStyle, lineWidth: 2)
//                .animation(.easeInOut(duration: 0.3), value: isSelected)
//        )
    }

    var backgroundStyle: AnyShapeStyle {
        isSelected ?
        AnyShapeStyle(Colors.accent_primary.opacity(0.2)) :
        AnyShapeStyle(Colors.white.opacity(0.08))
    }
    
    var borderStyle: AnyShapeStyle {
        isSelected ?
            AnyShapeStyle(Colors.primaryGradientHorizontal) :
            AnyShapeStyle(Color.clear)
    }
    
}

// MARK: - Token Item Components
private extension TokenItem {
    
    var tokenAmountSection: some View {
        HStack(spacing: 5) {
            Text("\(tokenType.amount)")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Colors.label_primary)
            Text("tokens")
                .font(.system(size: 15, weight: .regular))
                .foregroundColor(Colors.label_primary.opacity(0.8))
        }
    }
    
    var priceSection: some View {
        HStack(spacing: 24) {
            priceInfo
        }
    }
    
    var discountBadge: some View {
        Text(tokenType.discount.uppercased())
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(Colors.white)
            .padding(.vertical, 4)
            .padding(.horizontal, 12)
            .background(Colors.accent_primary)
            .cornerRadius(8)
            .opacity(tokenType == .tokens100 ? 0 : 1)
    }
    
    var priceInfo: some View {
        HStack(spacing: 10) {
            Text("\(tokenManager.priceOfProduct(productType: tokenType))")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.label_primary)
            
            Image(systemName: "chevron.right")
                .renderingMode(.template)
                .foregroundColor(Colors.accent_primary)
        }
    }

}

