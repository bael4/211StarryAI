//
//  TabViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import Combine

class TabViewModel: ObservableObject {
    @Published var selectedTab: TabBar = .video
}

