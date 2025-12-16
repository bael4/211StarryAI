//
//  AIVideoGenerationViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import AVFoundation
import Combine
internal import Photos

@MainActor
final class AIVideoGenerationViewModel: ObservableObject, ImageSelectionViewModel {
    
    private let apiManager = APIManager.shared
    private let permissionManager = PermissionManager.shared
    private let coreDataManager = GenerationCoreDataManager.shared
    private let appRateViewModel = AppRateViewModel.shared
    private let favaoriteTemplateManager: FavoriteTemplateCoreDataManager = .shared
    
    @Published var selectedGalleryImage: UIImage?
    @Published var selectedCameraImage: UIImage?
    @Published var selectedGalleryImageForPrompt: UIImage?
    @Published var selectedCameraImageForPrompt: UIImage?
    
    @Published var activeImagePicker: ImagePickerTarget?
    @Published var activeCameraTarget: CameraTarget?
    
    @Published var selectedVideoCategory: Int = 0
    @Published var selectedGeneratorMode: GeneratorMode = .templates
    @Published var videoCategories: [VideoCategory] = []
    @Published var selectedVideoTemplates: [VideoTemplate] = []
    @Published var favoriteVideoTemplates: [VideoTemplate] = []
    @Published var selectedVideoTemplate: VideoTemplate?
    @Published var selectedVideoTemplateForGenerate: VideoTemplate?
    @Published var generatedModel: GenerationModel?
    
    @Published var showCamera: Bool = false
    @Published var isImagePickerPresented: Bool = false
    
    @Published var showCameraAccessAlert: Bool = false
    @Published var showPhotoAccessAlert: Bool = false
    @Published var showRecommendationsView: Bool = false
    @Published var showErrorGeneration: Bool = false
    @Published var showGenerationWaitView: Bool = false
    @Published var showConfirmation: Bool = false
    @Published var showAllTemplates = false
    @Published var showResultView: Bool = false
    
    @Published var showTokenPaywall: Bool = false
    @Published var showSubview: Bool = false
    
    @Published var copied: Bool = false
    @Published var isPromptPresented: Bool = false
    @Published var promptOffset: CGFloat = UIScreen.screenHeight
    @Published var prompt: String = ""
    
    var templatesCache: [Int: VideoTemplate] {
        var cache: [Int: VideoTemplate] = [:]
        for category in videoCategories {
            for template in category.templates {
                if cache[template.id] == nil {
                    cache[template.id] = template
                }
            }
        }
        return cache
    }
    
//    func loadFavoriteTemplates() {
//        let cache = templatesCache
//        favoriteVideoTemplates = favaoriteTemplateManager.savedEntities
//            .filter({ $0.createType == .video })
//            .compactMap { cache[$0.id] }.reversed()
//    }
//    
//    func updateSelectedTemplates() {
//        guard let category = videoCategories.first(where: { $0.id == selectedVideoCategory }) else {
//            return
//        }
//        
//        if category.id == AppConstants.videoFavoritesId {
//            let cache = templatesCache
//            selectedVideoTemplates = favaoriteTemplateManager.savedEntities
//                .filter({ $0.createType == .video })
//                .compactMap { cache[$0.id] }.reversed()
//        } else {
//            selectedVideoTemplates = category.templates
//        }
//    }
    
    func loadVideoTemplates() async {
        do {
            let mapped = try await apiManager.fetchVideoTemplates().filter { !$0.templates.isEmpty }
            
            await MainActor.run {
                self.selectedVideoCategory = mapped.first(where: { !$0.templates.isEmpty })?.id ?? 0
                self.videoCategories = mapped
                self.selectedVideoTemplates = mapped.first(where: { !$0.templates.isEmpty })?.templates ?? []
            }
            
            Task.detached {
                for category in mapped {
                    for item in category.templates {
                        guard let url = URL(string: item.preview), !item.preview.isEmpty else { continue }
                        if let fileURL = await MediaCacheManager.shared.fetchMedia(from: url) {
                            _ = await MediaCacheManager.shared.generateVideoPreview(from: fileURL)
                        }
                    }
                }
            }
        } catch {
            print("не удалось загрузить шаблоны видео: \(error)")
        }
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
    
    func generationByTemplate() async {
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
        
        guard let templateId = selectedVideoTemplateForGenerate?.id else {
            showError("Не выбран шаблон")
            return
        }
        
        showGenerationWaitView = true
        defer { showGenerationWaitView = false }
        
        do {
            let response = try await apiManager.generationByTemplate(templateId: templateId, imageData: imageData)
            
            if let id = response.data?.generationId {
                CommonManager.shared.createPreviewImage(imageData: imageData, id: id)
                
                generatedModel = coreDataManager.addNewEntity(item: GenerationModel(
                    id: id,
                    title: selectedVideoTemplateForGenerate?.title ?? "",
                    url: "",
                    createType: .video,
                    generatorMode: .templates,
                    effectId: templateId
                ))
                
                await waitForGenerationToFinish(id: id) {}
                selectedGalleryImage = nil
                selectedCameraImage = nil
            } else {
                showError("no generation id")
            }
        } catch {
            showError("Ошибка генерации видео: \(error.localizedDescription)")
        }
    }
    
    func generateFromPromptAndImage(selectedImage: UIImage?, quality: Quality) async {
        guard let image = selectedImage else {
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
        defer {
            showGenerationWaitView = false
            selectedGalleryImageForPrompt = nil
            selectedCameraImageForPrompt = nil
        }
        
        do {
            let response: VideoResponse
            if quality == .high {
                response = try await apiManager.generateFromImageAndPrompt1080(imageData: imageData, promptText: prompt)
            } else {
                response = try await apiManager.generateFromImageAndPrompt(imageData: imageData, promptText: prompt)
            }
            
            if let id = response.data?.generationId {
                CommonManager.shared.createPreviewImage(imageData: imageData, id: id)
                
                generatedModel = coreDataManager.addNewEntity(item: GenerationModel(
                    id: id,
                    title: prompt,
                    url: "",
                    createType: .video,
                    generatorMode: .prompt,
                    effectId: 000
                ))
                await waitForGenerationToFinish(id: id) {}
            } else {
                showError("no generation id")
            }
        } catch {
            showError("Ошибка генерации видео: \(error.localizedDescription)")
        }
    }
    
    func generateWithPrompt(quality: Quality) async {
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
            let response: VideoResponse
            if quality == .high {
                response = try await apiManager.generateVideoWithPrompt1080(promptText: prompt)
            } else {
                response = try await apiManager.generateVideoWithPrompt(promptText: prompt)
            }
            
            if let id = response.data?.generationId {
                CommonManager.shared.createPreviewImage(imageData: imageData, id: id)
                
                generatedModel = coreDataManager.addNewEntity(item: GenerationModel(
                    id: id,
                    title: prompt,
                    url: "",
                    createType: .video,
                    generatorMode: .prompt,
                    effectId: 000
                ))
                await waitForGenerationToFinish(id: id) { }
            } else {
                showError("no generation id")
            }
        } catch {
            showError("Ошибка генерации видео: \(error.localizedDescription)")
        }
    }
    
    private func waitForGenerationToFinish(id: String, completion: @escaping () -> Void) async {
        for _ in 0..<50 {
            do {
                let statusResponse: VideoResponseStatus = try await apiManager.fetchStatusAIVideo(generationId: id)
                
                if let status = statusResponse.data.status {
                    if status == "finished" {
                        if let resultUrl = statusResponse.data.resultUrl, let url = URL(string: resultUrl) {
                            await downloadAndSaveVideo(from: url, urlString: resultUrl, id: id, completion: completion)
                            return
                        } else {
                            showError("Не удалось получить ссылку на видео")
                            return
                        }
                    } else if status == "error" || status == "failed" {
                        showError("Ошибка генерации видео")
                        return
                    }
                } else {
                    if let resultUrl = statusResponse.data.resultUrl, let url = URL(string: resultUrl) {
                        await downloadAndSaveVideo(from: url, urlString: resultUrl, id: id, completion: completion)
                        return
                    }
                }
                
                try await Task.sleep(nanoseconds: 15_000_000_000)
            } catch {
                showError("Ошибка при проверке статуса генерации: \(error.localizedDescription)")
                return
            }
        }
        
        showError("Время ожидания истекло")
        completion()
    }
    
    private func downloadAndSaveVideo(from url: URL, urlString: String, id: String, completion: @escaping () -> Void) async {
        guard let fileURL = CommonManager.shared.createDirectoryAndGetURL(for: AppConstants.aiVideos, fileName: id + ".mov") else {
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                showError("Ошибка при скачивании видео: статус \(response)")
                return
            }
            
            guard !data.isEmpty else {
                showError("Ошибка при скачивании видео: пустые данные")
                return
            }
            
            let tempURL = fileURL.appendingPathExtension("tmp")
            try data.write(to: tempURL, options: .atomic)
            
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
            }
            try FileManager.default.moveItem(at: tempURL, to: fileURL)
            
            let asset = AVAsset(url: fileURL)
            let isPlayable = try await asset.load(.isPlayable)
            
            if isPlayable {
                if let previewImage = await MediaCacheManager.shared.generateVideoPreview(from: fileURL, storeTo: false) {
                    if let previewData = previewImage.jpegData(compressionQuality: 0.9),
                       let previewFileURL = CommonManager.shared.createDirectoryAndGetURL(for: AppConstants.aiPreviewImages, fileName: id + ".jpeg") {
                        
                        if FileManager.default.fileExists(atPath: previewFileURL.path) {
                            try? FileManager.default.removeItem(at: previewFileURL)
                        }
                        
                        do {
                            try previewData.write(to: previewFileURL, options: .atomic)
                            await MainActor.run {
                                NotificationCenter.default.post(name: NSNotification.Name("VideoPreviewUpdated"), object: nil, userInfo: ["id": id])
                            }
                        } catch {
                            print("Ошибка при сохранении превью: \(error)")
                        }
                    }
                }
            }
            
            coreDataManager.update(id: id, url: urlString)
            coreDataManager.fetchSavedEntities()
            NavigationManager.shared.showResultView = true
            generatedModel = self.coreDataManager.savedEntities.first(where: { $0.id == id })
            completion()
        } catch {
            showError("Ошибка при скачивании видео: \(error.localizedDescription)")
        }
    }
    
    private func showError(_ message: String) {
        print(message)
        showErrorGeneration = true
    }
}
