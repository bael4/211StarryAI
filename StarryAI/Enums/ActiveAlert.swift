//
//  ActiveAlert.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation

enum ActiveAlert: Identifiable {
    case savedToGallery, errorSavingToGallery, savedToFile, errorSavingToFiles, deleteConfirmation
    var id: Int {
        switch self {
        case .savedToGallery: return 0
        case .savedToFile: return 1
        case .errorSavingToGallery: return 2
        case .errorSavingToFiles: return 3
        case .deleteConfirmation: return 4
        }
    }
}

