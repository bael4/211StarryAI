//
//  GenerationModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

struct GenerationModel: Identifiable, Codable, Hashable, Equatable {
    var id: String
    var title: String
    var createdAt: Date = .now
    var isReady: Bool = false
    var url: String
    var createType: CreateType
    var generatorMode: GeneratorMode
    var isTimerValid: Bool = false
    var effectId: Int
}

extension GenerationModel {
    init(from item: GenerationEntity) {
        self.id = item.id ?? ""
        self.title = item.title ?? ""
        self.createdAt = item.createdAt ?? .now
        self.isReady = item.isReady
        self.url = item.url ?? ""
        self.createType = CreateType.init(rawValue: item.createType ?? "photo") ?? .photo
        self.generatorMode = GeneratorMode(rawValue: item.generatorMode ?? "templates") ?? .templates
        self.isTimerValid = item.isTimerValid
        self.effectId = Int(item.effectId)
    }
}

