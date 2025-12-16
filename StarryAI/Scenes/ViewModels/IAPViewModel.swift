//
//  IAPViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import ApphudSDK
internal import StoreKit
import Combine

@MainActor
class IAPViewModel: ObservableObject {
    
    @Published var error = ""
    @Published var isPurchasing = false
    @Published var showAlert = false
    
    @AppStorage("subscriptionEndDate") private(set) var subscriptionEndDate = Date.now

    // MARK: - Dynamic Products
    @Published var productsApphud: [ApphudProduct] = []
    @Published var selectedProduct: ApphudProduct?

    // MARK: - Paywall params
    let paywallID = "main"

    var isSubscribed: Bool {
        subscriptionEndDate < Date()
    }

    init() {
        Task {
            await initialSetup()
        }
    }
    
    private func initialSetup() async {
        await loadProducts()
        await checkStatus()
    }
    
    // MARK: - Load Products
    private func loadProducts() async {
        print("[IAPViewModel] 🔄 Загрузка продуктов из paywall '\(paywallID)'")
        
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            Apphud.fetchPlacements { placements, error in
                if let error = error {
                    Apphud.loadFallbackPaywalls { paywalls, _ in
                        if let paywalls = paywalls,
                           let paywall = paywalls.first(where: { $0.identifier == self.paywallID }) {
                            Apphud.paywallShown(paywall)
                            DispatchQueue.main.async {
                                self.productsApphud = paywall.products
                                if self.selectedProduct == nil {
                                    self.selectedProduct = paywall.products.first
                                }
                            }
                        }
                        continuation.resume()
                    }
                    return
                }
                
                if placements.isEmpty {
                    Apphud.loadFallbackPaywalls { paywalls, _ in
                        if let paywalls = paywalls,
                           let paywall = paywalls.first(where: { $0.identifier == self.paywallID }) {
                            Apphud.paywallShown(paywall)
                            DispatchQueue.main.async {
                                self.productsApphud = paywall.products
                                if self.selectedProduct == nil {
                                    self.selectedProduct = paywall.products.first
                                }
                            }
                        }
                        continuation.resume()
                    }
                    return
                }
                
                var foundPaywall: ApphudPaywall?
                if let placement = placements.first(where: { $0.identifier == self.paywallID }) {
                    foundPaywall = placement.paywall
                } else {
                    for placement in placements {
                        if let paywall = placement.paywall, paywall.identifier == self.paywallID {
                            foundPaywall = paywall
                            break
                        }
                    }
                }
                
                if let paywall = foundPaywall {
                    Apphud.paywallShown(paywall)
                    DispatchQueue.main.async {
                        self.productsApphud = paywall.products
                        if self.selectedProduct == nil {
                            self.selectedProduct = paywall.products.first
                        }
                    }
                }
                continuation.resume()
            }
        }
    }
    
    // MARK: - Purchase Methods
    func purchaseProduct(product: ApphudProduct) {
        guard let selectedProduct = selectedProduct else { return }
        isPurchasing = true
        
        Apphud.purchase(selectedProduct) { result in
            Task {
                if let error = result.error {
                    await MainActor.run {
                        self.error = error.localizedDescription
                        self.showAlert = true
                    }
                } else {
                    if let subscription = result.subscription, subscription.isActive() {
                        await MainActor.run {
                            self.subscriptionEndDate = subscription.expiresDate
                        }
                    } else if let purchase = result.nonRenewingPurchase, purchase.isActive() {
                        await MainActor.run {
                            self.subscriptionEndDate = purchase.purchasedAt.addingTimeInterval(365 * 24 * 60 * 60)
                        }
                    }
                }
                await MainActor.run {
                    self.isPurchasing = false
                }
            }
        }
    }
    
    func checkStatus() async {
        let subscription = Apphud.subscription()
        await updateSubscriptionStatus(subscription)
    }
    
    @MainActor private func updateSubscriptionStatus(_ subscription: ApphudSubscription?) async {
        if let subscription = subscription, subscription.isActive() {
            subscriptionEndDate = subscription.expiresDate
        } else {
            subscriptionEndDate = .now
        }
    }
    
    @MainActor
    @Published var restoreSuccess: Bool = false
    @Published var restoreError: String?
    @Published var showRestoreAlert: Bool = false
    
    func restore() async {
        await MainActor.run {
            restoreSuccess = false
            restoreError = nil
        }
        
        Apphud.restorePurchases { result in
            Task { @MainActor in
                if let error = result.error {
                    self.restoreError = error.localizedDescription
                    self.showRestoreAlert = true
                    self.isPurchasing = false
                    return
                }
                
                var hasActiveSubscription = false
                
                if let subscription = result.subscription {
                    if subscription.isActive() {
                        hasActiveSubscription = true
                        await self.updateSubscriptionStatus(subscription)
                    }
                }
                
                if let nonRenew = result.nonRenewingPurchase {
                    if nonRenew.isActive() {
                        hasActiveSubscription = true
                    }
                }
                
                if hasActiveSubscription {
                    self.restoreSuccess = true
                    self.restoreError = nil
                } else {
                    self.restoreSuccess = false
                    self.restoreError = "No active purchases found"
                }
                
                self.showRestoreAlert = true
                self.isPurchasing = false
            }
        }
    }
    
    // MARK: - Dynamic Price Methods
    func priceOfProduct(_ product: ApphudProduct) -> String {
        guard let currencySymbol = product.skProduct?.priceLocale.currencySymbol else {
            return "$\(String(format: "%.2f", product.skProduct?.price.doubleValue ?? 0))"
        }
        
        if let price = product.skProduct?.price.doubleValue, price > 0 {
            return currencySymbol + String(format: "%.2f", price)
        } else {
            return "$0.0"
        }
    }
    
    func getPriceWithoutCurrencySymbol(_ product: ApphudProduct) -> String {
        if let price = product.skProduct?.price.doubleValue, price > 0 {
            return String(format: "%.2f", price)
        } else {
            return "0.0"
        }
    }
    
    // MARK: - Subscription Period Name
    func getSubscriptionPeriodName(_ product: ApphudProduct) -> String {
        guard let subscriptionPeriod = product.skProduct?.subscriptionPeriod else {
            return ""
        }
        
        switch subscriptionPeriod.unit {
        case .day: return "Weekly"
        case .week: return "Weekly"
        case .month: return "Monthly"
        case .year: return "Annual"
        @unknown default: return "Unknown"
        }
    }
    
    // MARK: - Calculate Discount
    func calculateDiscountPercentage(weeklyProduct: ApphudProduct, yearlyProduct: ApphudProduct) -> Int {
        guard let weeklyPrice = weeklyProduct.skProduct?.price.doubleValue,
              let yearlyPrice = yearlyProduct.skProduct?.price.doubleValue,
              weeklyPrice > 0, yearlyPrice > 0 else { return 0 }
        
        let weeklyYearlyPrice = weeklyPrice * 52
        let discount = ((weeklyYearlyPrice - yearlyPrice) / weeklyYearlyPrice) * 100
        return max(0, Int(discount))
    }
}
