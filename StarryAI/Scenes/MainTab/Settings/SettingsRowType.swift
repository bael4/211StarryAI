//
//  SettingsRowType.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

enum SettingsRowType {

    case button(icon: String, text: String, action: () -> Void)
    case toggle(icon: String, text: String, isOn: Binding<Bool>)
    case withText(icon: String, text: String, detailText: String, action: () -> Void)

    @ViewBuilder
    var view: some View {
        switch self {
        case .button(let icon, let text, let action):
            SettingsRow(icon: icon, text: text, action: action)
        case .toggle(let icon, let text, let isOn):
            Button(action: {}) {
                HStack {
                    Image(systemName: icon)
                        .renderingMode(.template)
                        .frame(width: 24, height: 24)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Colors.accent_primary)
                    Text(text)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Colors.label_primary)
                    Toggle("", isOn: isOn)
                        .toggleStyle(SwitchToggleStyle(tint: Color.init(hex: "#6E49D8").opacity(0.28)))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 11)
            }
            .background(Colors.accent_secondary, in: RoundedRectangle(cornerRadius: 40))

        case .withText(let icon, let text, let detailText, let action):
            Button(action: action) {
                HStack {
                    Image(systemName: icon)
                        .renderingMode(.template)
                        .frame(width: 24, height: 24)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Colors.accent_primary)
                    Text(text)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundColor(Colors.label_primary)
                    Spacer()
                    HStack(spacing: 16) {
                        Text(detailText)
                            .font(.system(size: 17, weight: .regular))
                            .foregroundColor(Colors.label_primary.opacity(0.4))
                        Image(systemName: "chevron.right")
                            .renderingMode(.template)
                            .foregroundColor(Colors.accent_primary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 11)
            }
            .background(Colors.accent_secondary, in: RoundedRectangle(cornerRadius: 40))
        }
    }
}

