//
//  OnboardViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import Foundation
import Combine

class OnboardViewModel: ObservableObject {
    
    @Published private(set) var subLogic: OnbLogic
    @Published private(set) var hidePageControl = false
    @Published var showSubview: Bool = false
    
    @AppStorage("isFirstLaunch") var isFirstLaunch = true
    
    var isLastPage: Bool {
        subLogic.isLastPageItem
    }
    
    var currentItem: PageItem {
        subLogic.currentItem
    }
    
    var currentPage: Int {
        subLogic.currentPage
    }
    
    var numberOfPages: Int {
        subLogic.pageItems.count
    }

    init(isLastPage: Bool = false) {
        subLogic = OnbLogic()
        if isLastPage || !isFirstLaunch {
            switchToLastPage()
            hidePageControl = true
        }
    }
    
    func switchToNextPage() {
        if isFirstLaunch {
            isFirstLaunch = false
        }
        if currentPage == 2 {
            CommonManager.shared.showRateUs()
        }
        subLogic.switchToNextPageItem()
    }
    
    func switchToLastPage() {
        subLogic.switchToLastPage()
    }
}

