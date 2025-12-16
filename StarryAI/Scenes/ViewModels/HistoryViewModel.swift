//
//  HistoryViewModel.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import AVFoundation
import Combine

@MainActor
class HistoryViewModel: ObservableObject {
    
    private let coreDataManager: GenerationCoreDataManager = .shared
    private let apiManager = APIManager.shared
    
    @Published var selectedItemForAcrtion: GenerationModel?
    @Published var selectedItem: GenerationModel?
    @Published var selectedCreationType: CreateType = .photo
    
    @Published var showSubview: Bool = false
    @Published var showConfirmationAlert: Bool = false
    
    var filteredItems: [GenerationModel] {
        coreDataManager.savedEntities.filter { item in
            item.createType == selectedCreationType
        }
    }
    
    func removeAll(id: String, createType: CreateType) {
        switch createType {
        case .video:
            coreDataManager.deleteEntities(id: id)
            CommonManager.shared.deleteFile(fileName: "\(id).mov", folder: AppConstants.aiVideos)
        case .photo:
            coreDataManager.deleteEntities(id: id)
            CommonManager.shared.deleteFile(fileName: "\(id).jpeg", folder: AppConstants.aiImages)
        }
        CommonManager.shared.deleteFile(fileName: "\(id).jpeg", folder: AppConstants.aiPreviewImages)
    }
    
    // Проверка статуса для всех незавершенных генераций
    func checkUnfinishedGenerations() {
        let unfinishedItems = coreDataManager.savedEntities.filter { !$0.isReady }
        print("[HistoryViewModel] 🔍 Проверяем статус \(unfinishedItems.count) незавершенных генераций")
        
        for item in unfinishedItems {
            Task {
                await checkGenerationStatus(item: item)
            }
        }
    }
    
    // Проверка статуса конкретной генерации
    func checkGenerationStatus(item: GenerationModel) async {
        print("[HistoryViewModel] 🔍 Проверяем статус генерации: ID=\(item.id), Type=\(item.createType)")
        
        do {
            switch item.createType {
            case .video:
                let statusResponse: VideoResponseStatus = try await apiManager.fetchStatusAIVideo(generationId: item.id)
                
                // Проверяем статус, если он есть
                if let status = statusResponse.data.status {
                    if status == "finished" {
                        if let resultUrl = statusResponse.data.resultUrl, let url = URL(string: resultUrl) {
                            print("[HistoryViewModel] ✅ Видео готово: \(resultUrl)")
                            await downloadAndSaveVideo(from: url, urlString: resultUrl, id: item.id)
                            return
                        }
                    } else if status == "error" || status == "failed" {
                        print("[HistoryViewModel] ❌ Ошибка генерации видео")
                        return
                    }
                } else {
                    // Если статуса нет, но есть resultUrl - значит видео готово
                    if let resultUrl = statusResponse.data.resultUrl, let url = URL(string: resultUrl) {
                        print("[HistoryViewModel] ✅ Видео готово (статус отсутствует, но есть URL): \(resultUrl)")
                        await downloadAndSaveVideo(from: url, urlString: resultUrl, id: item.id)
                        return
                    }
                }
                
            case .photo:
                print("[HistoryViewModel] 🔍 Проверяем статус через nextgen API (jobId: \(item.id))")
                let statusResponse = try await apiManager.fetchImageGenerationStatus(jobId: item.id)
                
                if statusResponse.error {
                    print("[HistoryViewModel] ❌ Ошибка генерации изображения")
                    return
                }
                
                print("[HistoryViewModel] 📊 Статус: \(statusResponse.data.status), resultUrl: \(statusResponse.data.resultUrl ?? "nil")")
                
                // Проверяем статус: может быть "finished", "COMPLETED" или другие варианты
                let status = statusResponse.data.status.lowercased()
                let isCompleted = status == "finished" || status == "completed" || status == "done"
                
                if let resultUrl = statusResponse.data.resultUrl, isCompleted {
                    print("[HistoryViewModel] ✅ Изображение готово: \(resultUrl)")
                    if let url = URL(string: resultUrl) {
                        await downloadAndSaveImage(from: url, urlString: resultUrl, id: item.id, createType: item.createType)
                    }
                    return
                }
            }
        } catch {
            print("[HistoryViewModel] ❌ Ошибка при проверке статуса: \(error.localizedDescription)")
        }
    }
    
    // Скачивание и сохранение видео
    private func downloadAndSaveVideo(from url: URL, urlString: String, id: String) async {
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                print("[HistoryViewModel] ❌ Ошибка: сервер вернул статус \(response)")
                return
            }
            
            guard !data.isEmpty else {
                print("[HistoryViewModel] ❌ Ошибка: пустые данные")
                return
            }
            
            let destination = CommonManager.shared.getFilePath(fileName: "\(id).mov", folder: AppConstants.aiVideos)!
            
            try data.write(to: destination)
            print("[HistoryViewModel] ✅ Видео сохранено: \(destination.path)")
            
            // Проверяем, что файл можно воспроизвести
            let asset = AVAsset(url: destination)
            let isPlayable = try await asset.load(.isPlayable)
            
            if isPlayable {
                // Создаем превью из готового видео
                print("[HistoryViewModel] 🎬 Создаем превью из готового видео: \(destination.path)")
                
                if let previewImage = await MediaCacheManager.shared.generateVideoPreview(from: destination, storeTo: false) {
                    print("[HistoryViewModel] ✅ Превью создано из видео, размер: \(previewImage.size)")
                    
                    // Сохраняем превью в aiPreviewImages (перезаписываем старое превью)
                    if let previewData = previewImage.jpegData(compressionQuality: 0.9),
                       let previewFileURL = CommonManager.shared.createDirectoryAndGetURL(for: AppConstants.aiPreviewImages, fileName: id + ".jpeg") {
                        
                        print("[HistoryViewModel] 📝 Сохраняем превью в: \(previewFileURL.path)")
                        
                        // Удаляем старое превью, если оно есть
                        if FileManager.default.fileExists(atPath: previewFileURL.path) {
                            try? FileManager.default.removeItem(at: previewFileURL)
                            print("[HistoryViewModel] 🗑️ Старое превью удалено")
                        }
                        
                        // Сохраняем новое превью
                        do {
                            try previewData.write(to: previewFileURL, options: .atomic)
                            print("[HistoryViewModel] ✅ Превью видео сохранено: \(previewFileURL.path), размер: \(previewData.count) байт")
                            
                            // Уведомляем об обновлении превью
                            await MainActor.run {
                                NotificationCenter.default.post(name: NSNotification.Name("VideoPreviewUpdated"), object: nil, userInfo: ["id": id])
                            }
                        } catch {
                            print("[HistoryViewModel] ❌ Ошибка при сохранении превью: \(error)")
                        }
                    }
                } else {
                    print("[HistoryViewModel] ❌ Не удалось создать превью из видео")
                }
                
                await MainActor.run {
                    coreDataManager.update(id: id, url: urlString)
                    print("[HistoryViewModel] ✅ Видео готово к воспроизведению")
                    // Принудительно обновляем savedEntities, чтобы UI обновился
                    coreDataManager.fetchSavedEntities()
                }
            } else {
                print("[HistoryViewModel] ❌ Видео файл не может быть воспроизведен")
            }
        } catch {
            print("[HistoryViewModel] ❌ Ошибка при скачивании видео: \(error)")
        }
    }
    
    // Скачивание и сохранение изображения
    private func downloadAndSaveImage(from url: URL, urlString: String, id: String, createType: CreateType) async {
        do {
            print("[HistoryViewModel] 📥 Начинаем скачивание изображения: \(url.absoluteString)")
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                print("[HistoryViewModel] ❌ Ошибка: сервер вернул статус \(response)")
                return
            }
            
            guard !data.isEmpty else {
                print("[HistoryViewModel] ❌ Ошибка: пустые данные")
                return
            }
            
            print("[HistoryViewModel] 📦 Получено данных: \(data.count) байт")
            
            // Определяем папку в зависимости от типа
            let folder = AppConstants.aiImages
            guard let destination = CommonManager.shared.getFilePath(fileName: "\(id).jpeg", folder: folder) else {
                print("[HistoryViewModel] ❌ Ошибка: не удалось получить путь для сохранения")
                return
            }
            
            // Создаем директорию, если её нет
            let directory = destination.deletingLastPathComponent()
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: nil)
            
            try data.write(to: destination)
            print("[HistoryViewModel] ✅ Изображение сохранено: \(destination.path)")
            
            // Обновляем базу данных
            await MainActor.run {
                coreDataManager.update(id: id, url: urlString)
                print("[HistoryViewModel] ✅ База данных обновлена, isReady = true для ID: \(id)")
            }
        } catch {
            print("[HistoryViewModel] ❌ Ошибка при скачивании изображения: \(error.localizedDescription)")
        }
    }
}

