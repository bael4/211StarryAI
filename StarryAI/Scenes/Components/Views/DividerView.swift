//
//  DividerView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct DividerView: View {
    var body: some View {
        Rectangle()
            .fill(
                Colors.accent_secondary.opacity(0.24)
            )
            .frame(height: 0.333)
    }
}

