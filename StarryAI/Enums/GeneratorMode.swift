//
//  GeneratorMode.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum GeneratorMode: String, CaseIterable, Codable {
    
    case templates = "Effects"
    case prompt = "Prompt"
    
    var icon: String {
        switch self {
        case .templates: return "sparkles"
        case .prompt: return "applepencil.and.scribble"
        }
    }
    
    var generatorMode: String {
        switch self {
        case .templates:
            return "templates"
        case .prompt:
            return "prompt"
        }
    }
    
    var title: String {
        switch self {
        case .templates: return "Effects"
        case .prompt: return "Prompt"
        }
    }
}

