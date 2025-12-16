//
//  TokenManager.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import ApphudSDK
import Combine
import Foundation
internal import StoreKit
import SwiftUI

class TokenManager: ObservableObject {
    
    public static let shared = TokenManager()
    
    // Отдельные токены для видео (vewap) и других экранов (nextgen)
    @AppStorage("videoTokens") var videoTokens: Int = 0
    @AppStorage("imageTokens") var imageTokens: Int = 0
    
    // Computed properties для получения правильных токенов
    var videoAvailableGenerations: Int {
        return videoTokens
    }
    
    var imageAvailableGenerations: Int {
        return imageTokens
    }
    
    let paywallID = "tokens"
    var productsApphud: [ApphudProduct] = []
    var isPurchaseInProgress: Bool = false
    
    @Published var selectedProduct: TokenType = .tokens100
    
    private var updateTimer: Timer?
    private let updateInterval: TimeInterval = 30.0
    
    // MARK: - Token Check
    var hasUnlockedPro: Bool {
        return Apphud.hasPremiumAccess()
    }
    
    func isAvailableGenerations(createType: CreateType, quality: Quality = .high) -> Bool {
        switch createType {
        case .photo:
            return imageAvailableGenerations >= 1
        case .video:
            switch quality {
            case .medium:
                return videoTokens >= 15
            case .high:
                return videoTokens >= 30
            }
        }
    }
    
    // MARK: - Token Purchase
    @MainActor func startPurchase(produst: TokenType, escaping: @escaping (Bool) -> Void) {
        isPurchaseInProgress = true
        let selectedProduct = produst
        print("[TokenManager] Покупка токенов: productId=\(selectedProduct.id)")
        Apphud.purchase(selectedProduct.rawValue) { result in
            if let error = result.error {
                print("[TokenManager] Ошибка покупки: \(error.localizedDescription)")
                self.isPurchaseInProgress = false
                escaping(false)
            }
            if let purchase = result.nonRenewingPurchase, purchase.isActive() {
                escaping(true)
                self.isPurchaseInProgress = false
            }
        }
        self.isPurchaseInProgress = false
    }
    
    // MARK: - Restore Purchase
    @MainActor func restorePurchase(escaping: @escaping (Bool) -> Void) {
        Apphud.restorePurchases { result in
            if let error = result.error {
                escaping(false)
                self.isPurchaseInProgress = false
                return
            }
            
            if result.subscription?.isActive() ?? false {
                escaping(true)
                self.isPurchaseInProgress = false
                return
            }
            
            if Apphud.hasActiveSubscription() {
                escaping(true)
                self.isPurchaseInProgress = false
            } else {
                escaping(false)
                self.isPurchaseInProgress = false
            }
        }
        isPurchaseInProgress = false
    }
    
    // MARK: - Load Tokens
    @MainActor
    func loadPaywalls(completion: @escaping () -> Void) {
        print("[TokenManager] 🔄 Загрузка продуктов из paywall '\(paywallID)'")
        
        Apphud.fetchPlacements { placements, error in
            if let error = error {
                Apphud.loadFallbackPaywalls { paywalls, _ in
                    if let paywalls = paywalls,
                       let paywall = paywalls.first(where: { $0.identifier == self.paywallID }) {
                        Apphud.paywallShown(paywall)
                        DispatchQueue.main.async {
                            self.productsApphud = paywall.products
                            self.logProducts()
                        }
                    }
                    completion()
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
                            self.logProducts()
                        }
                    }
                    completion()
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
                    self.logProducts()
                }
            }
            completion()
        }
    }
    
    private func logProducts() {
        print("[TokenManager] 📦 Загруженные продукты:")
        for (index, product) in productsApphud.enumerated() {
            print("[TokenManager]   Product #\(index + 1):")
            print("[TokenManager]     - productId: '\(product.productId)'")
            if let skProduct = product.skProduct {
                print("[TokenManager]     - price: \(skProduct.price)")
            }
        }
    }
    
    func priceOfProduct(productType: TokenType) -> String {
        if let product = Apphud.product(productIdentifier: productType.id) {
            guard let currencySymbol = product.priceLocale.currencySymbol else {
                return "$\(String(format: "%.2f", product.price.doubleValue))"
            }
            
            if product.price.doubleValue > 0 {
                return currencySymbol + String(format: "%.2f", product.price.doubleValue)
            } else {
                return "$0.0"
            }
        }
        return "$0.0"
    }
    
    // MARK: - Update Tokens from API
    @MainActor
    func updateTokensFromAPI() {
        print("[TokenManager] Запрос обновления токенов из API")
        Task {
            await UserManager.shared.videoGenerationLogin()
            await UserManager.shared.imageGenerationLogin()
        }
    }
    
    // MARK: - Initialize Tokens
    @MainActor
    func initializeTokens() {
        print("[TokenManager] 📊 Инициализация токенов: videoTokens=\(videoTokens), imageTokens=\(imageTokens)")
    }
    
    // MARK: - Periodic Update
    func startPeriodicUpdate() {
        stopPeriodicUpdate()
        updateTimer = Timer.scheduledTimer(withTimeInterval: updateInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateTokensFromAPI()
            }
        }
    }
    
    func stopPeriodicUpdate() {
        if let timer = updateTimer {
            timer.invalidate()
            updateTimer = nil
        }
    }
    
    private init() {}
}
