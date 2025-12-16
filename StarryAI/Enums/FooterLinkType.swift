//
//  FooterLinkType.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum FooterLinkType: CaseIterable {
    case privacy
    case restore
    case terms
    
    var title: String {
        switch self {
        case .privacy: "Privacy Policy"
        case .restore: "Restore Purchases"
        case .terms: "Terms of Use"
        }
    }
}

