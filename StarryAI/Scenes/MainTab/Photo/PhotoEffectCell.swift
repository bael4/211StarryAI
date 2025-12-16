//
//  PhotoEffectCell.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//


import SwiftUI

struct PhotoEffectCell: View {
    
    let effect: ImageTemplateEffect

    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var isFavorite: Bool = false
    
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let img = image {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                } else if isLoading {
                    ProgressView()
                } else {
                    Color.gray.opacity(0.2)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomTrailing, content: {
            Text(effect.title)
                .foregroundColor(Colors.label_primaryInverted)
                .font(.system(size: 15, weight: .semibold))
                .shadow(color: Colors.black, radius: 10)
                .lineLimit(1)
                .fixedSize()
                .padding(8)
        })
        .cornerRadius(16)
        .clipped()
        .onAppear {
            guard let url = URL(string: effect.preview) else {
                isLoading = false
                return
            }
            
            Task {
                if let cached = MediaCacheManager.shared.cachedImage(for: url) {
                    image = cached
                    isLoading = false
                } else {
                    _ = await MediaCacheManager.shared.fetchMedia(from: url)
                    image = MediaCacheManager.shared.cachedImage(for: url)
                    isLoading = false
                }
            }
        }
    }
    
}
