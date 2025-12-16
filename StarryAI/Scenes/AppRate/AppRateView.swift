//
//  AppRateView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct AppRateView: View {
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appRateViewModel: AppRateViewModel
    
    var body: some View {
        
        VStack {

            HStack {
                Spacer()
                Button {
                    appRateViewModel.showRateUs = false
                } label: {
                    Image(systemName: "xmark")
                        .renderingMode(.template)
                        .foregroundColor(Colors.accent_primary)
                        .padding(16)
                }
            }

            Spacer()
            
            VStack(spacing: 32) {
                
                Image("rateImg")
                    .resizable()
                    .scaledToFit()
                
                VStack(spacing: 8) {
                    Text("Do you like our app?")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Colors.label_primary)
                    Text("Please rate our app so we can improve it for you and make it even cooler")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(Colors.label_primary.opacity(0.8))
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 12) {
                    Button {
                        appRateViewModel.showRateUs = false
                    } label: {
                        Text("No")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(Colors.label_primary.opacity(0.6))
                            .padding(.vertical, 13)
                            .frame(maxWidth: .infinity)
                            .background(Colors.accent_primary.opacity(0.4), in: RoundedRectangle(cornerRadius: 40, style: .continuous))
                    }
                    Button {
                        appRateViewModel.openAppStore()
                    } label: {
                        Text("Yes")
                            .font(.system(size: 17, weight: .medium))
                            .foregroundColor(Colors.white)
                            .padding(.vertical, 13)
                            .frame(maxWidth: .infinity)
                            .background(AnyShapeStyle(Colors.accent_primary), in: RoundedRectangle(cornerRadius: 40, style: .continuous))
                    }
                }
            }
            .padding(32)
            
            Spacer()
        }
        .background(Colors.background_primary)
        
    }

}

