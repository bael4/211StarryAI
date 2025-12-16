//
//  HorizontalScrollableButtons.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 15/12/25.
//


import SwiftUI

struct HorizontalScrollableButtons<Item: Identifiable, Content: View>: View {
    let items: [Item]
    let selectedItem: Item.ID?
    let onItemSelected: (Item.ID) -> Void
    let content: (Item, Bool) -> Content
    
    // Настройки
    let spacing: CGFloat
    let animation: Animation
    
    init(
        items: [Item],
        selectedItem: Item.ID?,
        onItemSelected: @escaping (Item.ID) -> Void,
        spacing: CGFloat = 8,
        animation: Animation = .easeInOut,
        @ViewBuilder content: @escaping (Item, Bool) -> Content
    ) {
        self.items = items
        self.selectedItem = selectedItem
        self.onItemSelected = onItemSelected
        self.content = content
        self.spacing = spacing
        self.animation = animation
    }
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: .zero) {
                    ForEach(items) { item in
                        let isSelected = selectedItem == item.id
                        
                        Button {
                            withAnimation(animation) {
                                onItemSelected(item.id)
                            }
                        } label: {
                            content(item, isSelected)
                        }
                        .id(item.id)
                    }
                }
            }
            .onAppear {
                if let selectedId = selectedItem {
                    withAnimation(animation) {
                        proxy.scrollTo(selectedId, anchor: .center)
                    }
                }
            }
            .onChange(of: selectedItem) { _, newId in
                if let newId = newId {
                    withAnimation(animation) {
                        proxy.scrollTo(newId, anchor: .center)
                    }
                }
            }
        }
    }
}
