//
//  TokenType.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum TokenType: String, CaseIterable, Codable, Identifiable {
    
    case tokens100 = "100_Tokens_9.99"
    case tokens250 = "250_Tokens_19.99"
    case tokens500 = "500_Tokens_34.99"
    case tokens1000 = "1000_Tokens_59.99"
    case tokens2000 = "2000_Tokens_99.99"
    
    var id: String { rawValue }
    
    var amount: Int {
        switch self {
        case .tokens100: return 100
        case .tokens250: return 250
        case .tokens500: return 500
        case .tokens1000: return 1000
        case .tokens2000: return 2000
        }
    }
    
    var discount: String {
        switch self {
        case .tokens100: return ""
        case .tokens250: return "Save 10%"
        case .tokens500: return "Save 45%"
        case .tokens1000: return "Save 30%"
        case .tokens2000: return "Save 45%"
        }
    }
}

