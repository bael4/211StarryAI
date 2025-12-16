//
//  CommonManager.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import UIKit
internal import Photos
internal import StoreKit
import UniformTypeIdentifiers

class CommonManager {

    static let shared = CommonManager()
   
    func getFilePath(fileName: String, folder: String) -> URL? {
        let fileManager = FileManager.default
        if let docsDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first {
            return docsDir.appendingPathComponent(folder).appendingPathComponent(fileName)
        }
        return nil
    }

    func getDirectorySize(for directory: String) -> Double {
        let fileManager = FileManager.default
        var totalSize: UInt64 = 0

        do {
            let directoryURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent(directory)

            // Получаем все файлы и папки в указанной директории
            let files = try fileManager.contentsOfDirectory(at: directoryURL, includingPropertiesForKeys: [.fileSizeKey], options: [])

            for file in files {
                let resources = try file.resourceValues(forKeys: [.fileSizeKey])
                if let fileSize = resources.fileSize {
                    totalSize += UInt64(fileSize)
                }
            }

            // Преобразуем байты в мегабайты (MB) и округляем до 1 знака
            let sizeInMB = Double(totalSize) / (1024 * 1024)
            let roundedSize = round(sizeInMB * 10) / 10 // Округление до 1 знака

            print("Размер файлов в папке: \(roundedSize) MB")
            
            return roundedSize
            
        } catch {
            print("Ошибка при получении размера файлов: \(error.localizedDescription)")
            return 0
        }
    }

    func deleteFile(fileName: String, folder: String) {
        guard let fileURL = getFilePath(fileName: fileName, folder: folder) else { return }
        
        do {
            if FileManager.default.fileExists(atPath: fileURL.path) {
                try FileManager.default.removeItem(at: fileURL)
                print("✅ Файл успешно удалён: \(fileURL.path)")
            } else {
                print("❌ Файл не найден: \(fileURL.path)")
            }
        } catch {
            print("⚠️ Ошибка удаления файла: \(error)")
        }
    }

    func share(items: [Any], completion: @escaping (Bool, Error?) -> Void) {
        let viewController = UIActivityViewController(activityItems: items, applicationActivities: nil)

        let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        let window = windowScene?.windows.first

        window?.rootViewController?.present(viewController, animated: true)
        
        viewController.completionWithItemsHandler = { activityType, completed, returnedItems, error in

            if let error = error {
                print("⚠️ Ошибка: \(error.localizedDescription)")
                completion(false, error)
            } else if completed {
                print("✅ Успешно поделились через \(activityType?.rawValue ?? "неизвестный сервис")")
                completion(true, nil)
            } else {
                print("❌ Пользователь отменил отправку")
            }

        }

        if UIDevice.current.userInterfaceIdiom == .pad {
            viewController.popoverPresentationController?.sourceView = window
            viewController.popoverPresentationController?.sourceRect = CGRect(x: UIScreen.main.bounds.width / 2.1 , y: UIScreen.main.bounds.height / 1.3, width: 200, height: 200)
        }
    }

    func createPreviewImage(imageData: Data, id: String) {
        guard let previewFileURL = createDirectoryAndGetURL(for: AppConstants.aiPreviewImages, fileName: id + ".jpeg") else {
            print("❌ Ошибка: Не удалось получить URL для сохранения фото.")
            return
        }
        do {
            try imageData.write(to: previewFileURL)
            print("✅ Фото сохранено по пути: \(previewFileURL.path)")
        } catch {
            print("❌ Ошибка при сохранении фото: \(error.localizedDescription)")
        }
    }
    
    func createDirectoryAndGetURL(for directory: String, fileName: String) -> URL? {
        let fileManager = FileManager.default
        
        // Получаем путь к директории Documents без использования Application ID
        guard let docsDir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            print("❌ Ошибка: Не удалось получить `documents` директорию.")
            return nil
        }
        
        // Формируем путь к целевой директории
        let directoryURL = docsDir.appendingPathComponent(directory)

        // Если папка не существует, создаем её
        if !fileManager.fileExists(atPath: directoryURL.path) {
            do {
                try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true, attributes: nil)
                print("📂 Папка создана: \(directoryURL.path)")
            } catch {
                print("❌ Ошибка при создании папки: \(error.localizedDescription)")
                return nil
            }
        }

        // Формируем полный путь к файлу
        let fileURL = directoryURL.appendingPathComponent(fileName)
        print("📍 Полный путь к файлу: \(fileURL.path)")
        return fileURL
    }

    func saveVideoToGallery(videoURL: URL, completion: @escaping (Bool, Error?) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            switch status {
            case .authorized, .limited:
                DispatchQueue.global(qos: .userInitiated).async {
                    PHPhotoLibrary.shared().performChanges({
                        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: videoURL)
                    }) { success, error in
                        DispatchQueue.main.async {
                            if success {
                                print("✅ Видео успешно сохранено в галерею.")
                                completion(true, nil)
                            } else {
                                print("❌ Ошибка при сохранении видео: \(String(describing: error))")
                                completion(false, error)
                            }
                        }
                    }
                }
            case .denied, .restricted:
                print("⚠️ Нет разрешения на сохранение видео в галерею.")
                DispatchQueue.main.async {
                    completion(false, NSError(domain: "PhotoLibrary", code: 1, userInfo: [NSLocalizedDescriptionKey: "Нет доступа к фото"]))
                }
            case .notDetermined:
                print("🔄 Ожидание разрешения...")
            @unknown default:
                print("🚨 Неизвестный статус авторизации.")
                DispatchQueue.main.async {
                    completion(false, NSError(domain: "PhotoLibrary", code: 2, userInfo: [NSLocalizedDescriptionKey: "Неизвестный статус авторизации"]))
                }
            }
        }
    }

    func saveImageToGallery(imageURL: URL, completion: @escaping (Bool, Error?) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                print("⚠️ Нет разрешения на сохранение изображений.")
                DispatchQueue.main.async {
                    completion(false, NSError(domain: "PhotoLibrary", code: 1, userInfo: [NSLocalizedDescriptionKey: "Нет доступа к фото"]))
                }
                return
            }

            DispatchQueue.global(qos: .userInitiated).async {
                guard let image = UIImage(contentsOfFile: imageURL.path) else {
                    print("❌ Ошибка: не удалось загрузить изображение из файла.")
                    DispatchQueue.main.async {
                        completion(false, NSError(domain: "FileError", code: 2, userInfo: [NSLocalizedDescriptionKey: "Не удалось загрузить изображение"]))
                    }
                    return
                }

                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                }) { success, error in
                    DispatchQueue.main.async {
                        if success {
                            print("✅ Изображение успешно сохранено в галерею.")
                            completion(true, nil)
                        } else {
                            print("❌ Ошибка при сохранении изображения: \(String(describing: error))")
                            completion(false, error)
                        }
                    }
                }
            }
        }
    }

    func resizeImage(image: UIImage, targetSize: CGSize) -> UIImage? {
        let aspectRatio = image.size.width / image.size.height
        var newSize: CGSize

        if aspectRatio > 1 {
            newSize = CGSize(width: targetSize.width, height: targetSize.width / aspectRatio)
        } else {
            newSize = CGSize(width: targetSize.height * aspectRatio, height: targetSize.height)
        }

        // Создаём изображение с новым размером
        UIGraphicsBeginImageContextWithOptions(newSize, false, image.scale)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return resizedImage
    }
    
    func loadImage(from url: URL) -> UIImage? {
        if url.isFileURL {
            do {
                let data = try Data(contentsOf: url) // Асинхронно получаем данные
                return UIImage(data: data)
            } catch {
                print("Ошибка при загрузке изображения: \(error.localizedDescription)")
            }
        }
        return nil
    }
    
    func showRateUs() {
        DispatchQueue.main.async {
            if let scene = UIApplication.shared.connectedScenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                SKStoreReviewController.requestReview(in: scene)
            }
        }
    }
    
    func shareApp(url: URL) {
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true, completion: nil)
        }
    }
    
    func saveToFiles(sourceURL: URL, completion: @escaping (Bool, Error?) -> Void) {
        // Создаем UIDocumentPickerViewController для сохранения файла в файловую систему
        let documentPicker = UIDocumentPickerViewController(forExporting: [sourceURL], asCopy: true)
        documentPicker.allowsMultipleSelection = false
        
        // Находим root view controller для презентации
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            completion(false, NSError(domain: "CommonManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Не удалось найти root view controller"]))
            return
        }
        
        // Показываем документ пикер для выбора места сохранения
        rootViewController.present(documentPicker, animated: true) {
            // После показа пикера считаем операцию успешной
            // Пользователь может выбрать место сохранения или отменить
            completion(true, nil)
        }
    }
    
    func getVideoURL(from fileName: String, withExtension fileExtension: String) -> URL? {
        return Bundle.main.url(forResource: fileName, withExtension: fileExtension)
    }

}
