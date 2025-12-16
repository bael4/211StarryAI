//
//  SubView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import ApphudSDK
internal import StoreKit

struct SubView: View {

    // MARK: - Environment
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var iapViewModel: IAPViewModel
    // MARK: - State
    @State private var showX = false
    
    // MARK: - Properties
    let action: (() -> Void)
    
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
        .overlay {
            if iapViewModel.isPurchasing {
                ProgressView()
                    .tint(Colors.background_secondary)
                    .controlSize(.extraLarge)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onAppear {
            // Устанавливаем первый продукт как выбранный, если еще не выбран
            if iapViewModel.selectedProduct == nil && !iapViewModel.productsApphud.isEmpty {
                iapViewModel.selectedProduct = iapViewModel.productsApphud.first
            }
            
            Task {
                try? await Task.sleep(nanoseconds: UInt64(2 * 1_000_000_000))
                withAnimation {
                    showX = true
                }
            }
        }
        .onChange(of: iapViewModel.subscriptionEndDate) { _, newValue in
            if newValue > .now {
                dismiss()
            }
        }
    }
}

// MARK: - View Components
private extension SubView {
    
    var backgroundImage: some View {
        VStack(spacing: .zero) {
            Image("paywallImage")
                .resizable()
                .scaledToFit()
                .ignoresSafeArea()
        }
    }
    
    var closeButton: some View {
        Button {
            dismiss()
            action()
        } label: {
            Image(systemName: "xmark")
                .renderingMode(.template)
                .foregroundColor(Colors.label_tertiary)
                .opacity(!showX ? 0 : 1)
        }
        .padding()
    }
    
    var mainContent: some View {
        VStack {
            Spacer()
            VStack(spacing: 24) {
                headerSection
                subscriptionPlansSection
                footerSection
            }
            .padding(.horizontal, 16)
        }
    }
    
    var headerSection: some View {
        VStack(spacing: 8) {
            Text("Unreal videos with PRO")
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 28, weight: .semibold))
            
            featuresList
        }
    }
    
    var featuresList: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(["Access to all effects", "Unlimited generation", "Access to all functions"], id: \.self) { item in
                HStack(spacing: 2) {
                    Image(systemName: "sparkles")
                        .renderingMode(.template)
                        .foregroundColor(Colors.label_primary)
                        .frame(width: 24, height: 24)
                    Text(item)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Colors.label_primary.opacity(0.8))
                }
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
            }
        }
    }
    
    var subscriptionPlansSection: some View {
        VStack(spacing: 12) {
            if iapViewModel.productsApphud.isEmpty {
                ProgressView()
                    .tint(Colors.accent_primary)
                    .padding()
            } else {
                ForEach(iapViewModel.productsApphud.reversed(), id: \.productId) { product in
                    Button {
                        withAnimation {
                            iapViewModel.selectedProduct = product
                        }
                    } label: {
                        SubscriptionPlanRow(product: product, isSelected: product.productId == iapViewModel.selectedProduct?.productId)
                    }
                }
            }
        }
    }
    
    var footerSection: some View {
        VStack(spacing: 8) {
            cancelAnytimeInfo
            continueButton
            InfoLinksRow()
                .padding(.vertical, 13)
        }
    }
    
    var cancelAnytimeInfo: some View {
        HStack(spacing: .zero) {
            Image(systemName: "clock.arrow.circlepath")
                .renderingMode(.template)
                .padding(5)
            Text("Cancel Anytime")
                .font(.system(size: 12, weight: .regular))
        }
        .foregroundColor(Colors.label_primary.opacity(0.4))
    }
    
    var continueButton: some View {
        AppButton(title: "Continue") {
            withAnimation(.easeInOut) {
                if let selectedProduct = iapViewModel.selectedProduct {
                    iapViewModel.purchaseProduct(product: selectedProduct)
                } else if let firstProduct = iapViewModel.productsApphud.first {
                    iapViewModel.selectedProduct = firstProduct
                    iapViewModel.purchaseProduct(product: firstProduct)
                }
            }
        }
        .disabled(iapViewModel.productsApphud.isEmpty || iapViewModel.isPurchasing)
    }
}

// MARK: - Subscription Plan Row
struct SubscriptionPlanRow: View {
    
    @EnvironmentObject private var iapViewModel: IAPViewModel
    
    let product: ApphudProduct
    let isSelected: Bool
    
    var body: some View {
        HStack {
            selectionIcon
            planDetails
            Spacer()
        }
        .padding(12)
        .background(backgroundStyle, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(borderStyle, lineWidth: 3)
                .animation(.easeInOut(duration: 0.3), value: isSelected)
        )
        .overlay(alignment: .topTrailing) {
            if shouldShowSaveBadge {
                saveBadge
            }
        }
        .cornerRadius(16)
    }
}

// MARK: - Subscription Plan Components
private extension SubscriptionPlanRow {
    
    var selectionIcon: some View {
        Group {
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(Colors.label_primaryInverted)
                    .font(.system(size: 20))
            } else {
                Image(systemName: "circle")
                    .foregroundColor(Colors.label_primaryInverted)
                    .font(.system(size: 20))
            }
        }
        .padding(.horizontal, 10)
        .animation(.easeInOut(duration: 0.3), value: isSelected)
    }
    
    var planDetails: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text("Just \(iapViewModel.priceOfProduct(product))")
                    .font(.system(size: 17, weight: .semibold))
                Text("/ \(iapViewModel.getSubscriptionPeriodName(product))")
                    .font(.system(size: 17, weight: .regular))
            }
            .foregroundColor(Colors.label_primaryInverted)
            
            Text("Auto renewable. Cancel anytime.")
                .foregroundColor(Colors.label_primaryInverted)
                .font(.system(size: 12, weight: .regular))
        }
    }
    
    var backgroundStyle: AnyShapeStyle {
        isSelected ?
        AnyShapeStyle(Colors.paywallBackgroundPurchaseOption) :
        AnyShapeStyle(Colors.accent_primary)
    }

    var borderStyle: AnyShapeStyle {
        isSelected ? AnyShapeStyle(Colors.primaryGradientHorizontal) :
        AnyShapeStyle(Color.clear)
    }

    var shouldShowSaveBadge: Bool {
        // Показываем бейдж если это годовая подписка и она выбрана
        // Определяем по subscriptionPeriod
        if let subscriptionPeriod = product.skProduct?.subscriptionPeriod,
           subscriptionPeriod.unit == .year && isSelected {
            return true
        }
        return false
    }
    
    var saveBadge: some View {
        Text("SAVE 40%")
            .foregroundColor(Colors.label_primaryInverted)
            .font(.system(size: 11, weight: .semibold))
            .padding(.vertical, 4)
            .padding(.horizontal, 12)
            .background(AnyShapeStyle(LinearGradient(
                colors: [
                    Color.init(hex: "#F3F4F6"),
                    Colors.accent_primary
                ],
                startPoint: .leading,
                endPoint: .trailing
            )))
            .roundedCorner(16, corners: [.topRight, .bottomLeft])
    }
}

// MARK: - Info Links Row
struct InfoLinksRow: View {
    
    @EnvironmentObject private var iapViewModel: IAPViewModel

    var body: some View {
        HStack(spacing: 0) {
            ForEach(FooterLinkType.allCases, id: \.self) { action in
                Button {
                    handleAction(action)
                } label: {
                    Text(action.title)
                        .font(.system(size: action == .restore ? 12 : 11, weight: .regular))
                        .foregroundColor(action == .restore ? Colors.label_primary.opacity(0.6) : Colors.label_primary.opacity(0.4))
                }
                
                if action != .terms {
                    Spacer()
                }
            }
        }
    }
}

// MARK: - Info Links Actions
private extension InfoLinksRow {
    
    func handleAction(_ action: FooterLinkType) {
        switch action {
        case .terms:
            openURL(AppConstants.termsOfUseLink)
        case .restore:
            Task {
                await iapViewModel.restore()
            }
        case .privacy:
            openURL(AppConstants.privacyPolicyLink)
        }
    }
    
    func openURL(_ string: String) {
        if let url = URL(string: string) {
            UIApplication.shared.open(url)
        }
    }
}

