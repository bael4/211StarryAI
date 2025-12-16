//
//  HeaderView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct HeaderView: View {
    
    @EnvironmentObject private var tabViewModel: TabViewModel
    @EnvironmentObject private var iapViewModel: IAPViewModel
    @EnvironmentObject var navigationManager: NavigationManager

    var body: some View {
        HStack(spacing: .zero) {
            Text(tabViewModel.selectedTab.title)
                .font(.system(size: 34, weight: .semibold))
                .foregroundColor(Colors.label_primary)
                .multilineTextAlignment(.center)
            Spacer()
            if iapViewModel.isSubscribed {
                TokenProButton() {
                    navigationManager.showTokenView = true
                }
            } else {
                ProButton {
                    navigationManager.showSubView = true
                }
            }
        }
    }
}

