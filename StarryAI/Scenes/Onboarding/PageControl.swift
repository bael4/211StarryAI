//
//  PageControl.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct PageControl: View {

    let numberOfPages: Int
    let currentPage: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<numberOfPages, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Colors.black : Colors.black.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
    }

}

