//
//  BannerView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 15/12/25.
//
  
import SwiftUI

struct BannerView: View {
   let banner: Banner
   let index: Int
   let totalPages: Int
   let action: () -> Void
   
   var body: some View {
       Image(banner.string)
           .resizable()
           .scaledToFill()
           .overlay(alignment: .bottom) {
               ZStack(alignment: .bottom) {
                   Image("img_banner_Bluer")
                       .resizable()
                       .scaledToFit()
                   VStack(spacing: 10) {
                       Button(action: action) {
                           Text("Try")
                               .font(.system(size: 17, weight: .semibold))
                               .foregroundColor(Colors.label_primaryInverted)
                               .frame(width: 120, height: 48)
                               .background(Colors.accent_primary)
                               .cornerRadius(40)
                       }
                       PageControl(numberOfPages: totalPages, currentPage: index)
                           .frame(height: 24)
                   }
                   .padding(.bottom, 18)
               }
           }
   }
}
