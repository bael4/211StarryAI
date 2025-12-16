//
//  AIPhotoGenerationViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import AVFoundation
internal import Photos
import Combine

@MainActor
final class AIPhotoGenerationViewModel: ObservableObject, ImageSelectionViewModel {
    
    @Published var selectedImageCategory: Int = 7
    @Published var imageTemplateCategories: [ImageTemplateCategory] = []
    @Published var selectedImageTemplates: [ImageTemplateEffect] = []
    @Published var favoriteImageTemplates: [ImageTemplateEffect] = []
    @Published var temlplateDictionary: [Int: [ImageTemplateEffect]] = [:]
    
    @Published var selectedGalleryImage: UIImage?
    @Published var selectedCameraImage: UIImage?
    @Published var selectedGalleryImageForPrompt: UIImage?
    @Published var selectedCameraImageForPrompt: UIImage?
    
    @Published var activeImagePicker: ImagePickerTarget?
    @Published var activeCameraTarget: CameraTarget?
    
    @Published var selectedGeneratorMode: GeneratorMode = .templates
    @Published var selectedImageTemplate: ImageTemplateEffect?
    @Published var selectedImageTemplateForGenerate: ImageTemplateEffect?
    @Published var generatedModel: GenerationModel?
    
    @Published var showingConfirmation: Bool = false
    @Published var showCamera: Bool = false
    @Published var isImagePickerPresented: Bool = false
    @Published var showCameraAccessAlert: Bool = false
    @Published var showPhotoAccessAlert: Bool = false
    @Published var showErrorGeneration: Bool = false
    @Published var showRecommendationsView: Bool = false
    @Published var showGenerationWaitView: Bool = false
    @Published var showConfirmation: Bool = false
    
    @Published var errorMessage: String?
    
    @Published var isPromptPresented: Bool = false
    @Published var promptOffset: CGFloat = UIScreen.screenHeight
    @Published var prompt: String = ""
    
    private let apiManager = APIManager.shared
    private let permissionManager = PermissionManager.shared
    private let coreDataManager: GenerationCoreDataManager = .shared
    private let favaoriteTemplateManager: FavoriteTemplateCoreDataManager = .shared
    
    var allTemplates: [ImageTemplateEffect] {
        imageTemplateCategories.flatMap { $0.effects }
    }
    
    func fetchImageTemplates() async {
        Task {
            do {
                let mapped = try await apiManager.fetchImageTemplates().filter { !$0.effects.isEmpty }
                
                await MainActor.run {
                    self.selectedImageCategory = mapped.first(where: { !$0.effects.isEmpty })?.id ?? 0
                    self.imageTemplateCategories = mapped
                    self.selectedImageTemplates = mapped.first(where: { !$0.effects.isEmpty })?.effects ?? []
                    self.temlplateDictionary = mapped.reduce(into: [:]) { result, item in
                        result[item.id] = item.effects
                    }
                }
                
                Task.detached {
                    for category in mapped {
                        for item in category.effects {
                            guard let url = URL(string: item.preview) else { continue }
                            _ = await MediaCacheManager.shared.fetchMedia(from: url)
                        }
                    }
                }
            } catch {
                print("не удалось загрузить шаблоны фото: \(error)")
            }
        }
    }
    
    func generationWithTemplate() async {
        guard let image = selectedGalleryImage ?? selectedCameraImage else {
            showError("Не выбрано изображение")
            return
        }
        
        let targetSize = CGSize(width: 1024, height: 1024)
        guard let resizedImage = CommonManager.shared.resizeImage(image: image, targetSize: targetSize) else {
            showErrorGeneration = true
            return
        }
        
        guard let imageData = resizedImage.jpegData(compressionQuality: 1) else {
            showError("Ошибка при обработке изображения")
            return
        }
        
        guard let templateId = selectedImageTemplateForGenerate?.id else {
            showError("Не выбран шаблон")
            return
        }
        
        showGenerationWaitView = true
        defer { showGenerationWaitView = false }
        
        do {
            let response = try await apiManager.generateImageWithTemplate(templateId: templateId, imageData: imageData)
            let id = response.data.jobId
            
            CommonManager.shared.createPreviewImage(imageData: imageData, id: id)
            
            generatedModel = coreDataManager.addNewEntity(item: GenerationModel(
                id: id,
                title: selectedImageTemplateForGenerate?.title ?? "",
                url: "",
                createType: .photo,
                generatorMode: .templates,
                effectId: templateId
            ))
            
            var resultURL: String? = nil
            
            while resultURL == nil {
                let statusResponse = try await apiManager.fetchImageGenerationStatus(jobId: id)
                
                if statusResponse.error {
                    showErrorGeneration = true
                    return
                }
                
                resultURL = statusResponse.data.resultUrl
                
                if resultURL == nil {
                    try await Task.sleep(nanoseconds: 3_000_000_000)
                }
            }
            
            guard let finalURL = resultURL, let url = URL(string: finalURL) else {
                showErrorGeneration = true
                return
            }
            
            await downloadImageAndSave(url: url, id: id) {
                self.coreDataManager.update(id: id, url: finalURL)
                NavigationManager.shared.showResultView = true
                self.generatedModel = self.coreDataManager.savedEntities.first(where: { $0.id == id })
            }
        } catch {
            showErrorGeneration = true
        }
    }
    
    func generationWithPrompt() async {
        guard let image = UIImage(named: "paywallImage") else {
            showError("Не выбрано изображение")
            return
        }
        
        let targetSize = CGSize(width: 1024, height: 1024)
        guard let resizedImage = CommonManager.shared.resizeImage(image: image, targetSize: targetSize) else {
            showErrorGeneration = true
            return
        }
        
        guard let imageData = resizedImage.jpegData(compressionQuality: 1) else {
            showError("Ошибка при обработке изображения")
            return
        }
        
        showGenerationWaitView = true
        defer { showGenerationWaitView = false }
        
        do {
            let response = try await apiManager.generateImageWithPrompt(prompt: prompt)
            let id = response.data.jobId
            
            CommonManager.shared.createPreviewImage(imageData: imageData, id: id)
            
            generatedModel = coreDataManager.addNewEntity(item: GenerationModel(
                id: id,
                title: prompt,
                url: "",
                createType: .photo,
                generatorMode: .prompt,
                effectId: 000
            ))
            
            var resultURL: String? = nil
            
            while resultURL == nil {
                let statusResponse = try await apiManager.fetchImageGenerationStatus(jobId: id)
                
                if statusResponse.error {
                    showErrorGeneration = true
                    return
                }
                
                resultURL = statusResponse.data.resultUrl
                
                if resultURL == nil {
                    try await Task.sleep(nanoseconds: 2_000_000_000)
                }
            }
            
            guard let finalURL = resultURL, let url = URL(string: finalURL) else {
                showErrorGeneration = true
                return
            }
            
            await downloadImageAndSave(url: url, id: id) {
                self.coreDataManager.update(id: id, url: finalURL)
                NavigationManager.shared.showResultView = true
                self.generatedModel = self.coreDataManager.savedEntities.first(where: { $0.id == id })
            }
        } catch {
            showErrorGeneration = true
        }
    }
    
    func downloadImageAndSave(url: URL, id: String, completion: @escaping () -> Void) async {
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                showErrorGeneration = true
                return
            }
            
            guard !data.isEmpty else {
                showErrorGeneration = true
                return
            }
            
            guard let photoFileURL = CommonManager.shared.createDirectoryAndGetURL(for: AppConstants.aiImages, fileName: id + ".jpeg") else {
                showErrorGeneration = true
                return
            }
            
            try data.write(to: photoFileURL)
            completion()
        } catch {
            showErrorGeneration = true
        }
    }
    
    private func showError(_ message: String) {
        showErrorGeneration = true
        print(message)
    }
    
    @MainActor
    func choosePhotoLibrary(type: ImagePickerTarget) {
        if permissionManager.photoPermissionGranted {
            activeImagePicker = type
        } else {
            if permissionManager.photoLibraryPermissionStatus == .notDetermined {
                permissionManager.requestPhotoLibraryPermission()
            } else {
                showPhotoAccessAlert = true
            }
        }
    }
    
    @MainActor
    func takePhoto(type: CameraTarget) {
        if permissionManager.cameraPermissionGranted {
            activeCameraTarget = type
        } else {
            if permissionManager.cameraPermissionStatus == .notDetermined {
                permissionManager.requestCameraPermission()
            } else {
                showCameraAccessAlert = true
            }
        }
    }
}
