//
//  PermissionManager.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import Combine
import UserNotifications
import AVFoundation
internal import Photos

@MainActor
class PermissionManager: ObservableObject {

    static let shared = PermissionManager()

    @Published private(set) var cameraPermissionGranted = false
    @Published private(set) var photoPermissionGranted = false
    @Published private(set) var photoLibraryPermissionStatus: PHAuthorizationStatus = .notDetermined
    @Published private(set) var cameraPermissionStatus: AVAuthorizationStatus = .notDetermined
    @Published private(set) var notificationPermissionStatus: UNAuthorizationStatus = .notDetermined

    func requestLocalNotificationPermission(completion: @escaping () -> Void) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Error requesting notification permissions: \(error.localizedDescription)")
                    self.notificationPermissionStatus = .denied
                } else {
                    self.notificationPermissionStatus = granted ? .authorized : .denied
                    print("✅ Local notifications permission granted: \(granted)")
                }
                completion()
            }
        }
    }
    
    func updateNotificationPermissionStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            Task { @MainActor in
                self?.notificationPermissionStatus = settings.authorizationStatus
            }
        }
    }
    
    func updatePhotoLibraryPermissionStatus() {
        photoLibraryPermissionStatus = PHPhotoLibrary.authorizationStatus(for: .readWrite)
    }
    
    func requestCameraPermission() {
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            Task { @MainActor in
                self?.cameraPermissionGranted = granted
                self?.cameraPermissionStatus = AVCaptureDevice.authorizationStatus(for: .video)
            }
        }
        
    }

    /// Запрос разрешения на доступ к фотографиям
    func requestPhotoLibraryPermission() {
        PHPhotoLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                switch status {
                case .authorized, .limited:
                    print("✅ Доступ к фото разрешён")
                    self.photoPermissionGranted = true
                case .denied, .restricted:
                    print("❌ Доступ к фото запрещён")
                    self.photoPermissionGranted = false
                case .notDetermined:
                    print("⚠️ Доступ ещё не запрошен")
                    self.photoPermissionGranted = false
                @unknown default:
                    print("❓ Неизвестный статус доступа к фото")
                    self.photoPermissionGranted = false
                }
                self.updatePhotoLibraryPermissionStatus()
            }
        }
    }

    func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
        }
    }

}

