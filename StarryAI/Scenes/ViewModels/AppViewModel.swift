//
//  AppViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import Combine

@MainActor
class AppViewModel: ObservableObject {
    
    @Published var flow: AppFlow = .splash
}

