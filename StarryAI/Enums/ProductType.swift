//
//  ProductType.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum ProductType: String, Codable, CaseIterable {
    
    case featureYearly
    case featureWeekly
    
    var productID: String {
        switch self {
        case .featureWeekly:
            return "week_6.99_nottrial"
        case .featureYearly:
            return "yearly_39.99_nottrial"
        }
    }
    
    var title: String {
        switch self {
        case .featureWeekly:
            return "Week"
        case .featureYearly:
            return "Annual"
        }
    }
}

