//
//  ImageSelectionViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//

import SwiftUI
import UIKit

/// Протокол для ViewModels, которые поддерживают выбор изображения
protocol ImageSelectionViewModel: ObservableObject {
    var selectedGalleryImage: UIImage? { get set }
    var selectedCameraImage: UIImage? { get set }
    var selectedGalleryImageForPrompt: UIImage? { get set }
    var selectedCameraImageForPrompt: UIImage? { get set }
    var activeImagePicker: ImagePickerTarget? { get set }
    var activeCameraTarget: CameraTarget? { get set }
    var showCameraAccessAlert: Bool { get set }
    var showPhotoAccessAlert: Bool { get set }
    var showConfirmation: Bool { get set }
    
    func choosePhotoLibrary(type: ImagePickerTarget)
    func takePhoto(type: CameraTarget)
}

