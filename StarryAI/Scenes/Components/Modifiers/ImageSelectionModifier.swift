//
//  ImageSelectionModifier.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 16/12/25.
//

import SwiftUI
import AVFoundation
internal import Photos

/// Модификатор для добавления логики выбора изображения к View
struct ImageSelectionModifier<ViewModel: ImageSelectionViewModel>: ViewModifier {
    @EnvironmentObject private var permissionManager: PermissionManager
    
    @ObservedObject var viewModel: ViewModel
    let imageTarget: ImageSelectionTarget
    
    enum ImageSelectionTarget {
        case general
        case prompt
    }
    
    func body(content: Content) -> some View {
        content
            .confirmationDialog(
                "Select action",
                isPresented: confirmationBinding,
                titleVisibility: .visible,
                actions: {
                    photoActionButtons
                },
                message: {
                    Text("Add a photo so we can do a cool effect with it")
                }
            )
            .alert("Camera access required", isPresented: cameraAlertBinding) {
                Button("Cancel", role: .cancel) { }
                Button("Open Settings") {
                    permissionManager.openSettings()
                }
            } message: {
                Text("This app needs access to your camera to take image")
            }
            .alert("Photo Library Access Required", isPresented: photoAlertBinding) {
                Button("Cancel", role: .cancel) { }
                Button("Open Settings") {
                    permissionManager.openSettings()
                }
            } message: {
                Text("The app needs access to your photo library to select images. Go to Settings and choose 'Allow' to grant access.")
            }
            .sheet(item: imagePickerBinding) { pickerType in
                imagePickerView(for: pickerType)
            }
            .fullScreenCover(item: cameraBinding) { pickerType in
                cameraView(for: pickerType)
            }
            .onChange(of: permissionManager.cameraPermissionStatus) { _, newValue in
                handleCameraPermissionChange(newValue)
            }
            .onChange(of: permissionManager.photoLibraryPermissionStatus) { _, newValue in
                handlePhotoLibraryPermissionChange(newValue)
            }
    }
    
    // MARK: - Bindings
    
    private var confirmationBinding: Binding<Bool> {
        Binding(
            get: { viewModel.showConfirmation },
            set: { viewModel.showConfirmation = $0 }
        )
    }
    
    private var cameraAlertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.showCameraAccessAlert },
            set: { viewModel.showCameraAccessAlert = $0 }
        )
    }
    
    private var photoAlertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.showPhotoAccessAlert },
            set: { viewModel.showPhotoAccessAlert = $0 }
        )
    }
    
    private var imagePickerBinding: Binding<ImagePickerTarget?> {
        Binding(
            get: { viewModel.activeImagePicker },
            set: { viewModel.activeImagePicker = $0 }
        )
    }
    
    private var cameraBinding: Binding<CameraTarget?> {
        Binding(
            get: { viewModel.activeCameraTarget },
            set: { viewModel.activeCameraTarget = $0 }
        )
    }
    
    // MARK: - View Builders
    
    private var photoActionButtons: some View {
        Group {
            Button {
                handlePhotoAction(.camera)
            } label: {
                Text("Take a Photo")
                    .font(.system(size: 17, weight: .regular))
            }
            Button {
                handlePhotoAction(.gallery)
            } label: {
                Text("Select from gallery")
                    .font(.system(size: 17, weight: .regular))
            }
        }
    }
    
    private func imagePickerView(for pickerType: ImagePickerTarget) -> some View {
        ImagePicker(
            isImagePickerPresented: imagePickerPresentedBinding,
            selectedImage: imageBinding(for: pickerType)
        )
    }
    
    private func cameraView(for pickerType: CameraTarget) -> some View {
        CameraView(
            showCameraView: cameraPresentedBinding,
            pickedImage: cameraImageBinding(for: pickerType)
        )
        .ignoresSafeArea()
    }
    
    private var imagePickerPresentedBinding: Binding<Bool> {
        Binding(
            get: { viewModel.activeImagePicker != nil },
            set: { if !$0 { viewModel.activeImagePicker = nil } }
        )
    }
    
    private var cameraPresentedBinding: Binding<Bool> {
        Binding(
            get: { viewModel.activeCameraTarget != nil },
            set: { if !$0 { viewModel.activeCameraTarget = nil } }
        )
    }
    
    private func imageBinding(for pickerType: ImagePickerTarget) -> Binding<UIImage?> {
        switch (pickerType, imageTarget) {
        case (.general, .general):
            return Binding(
                get: { viewModel.selectedGalleryImage },
                set: { viewModel.selectedGalleryImage = $0 }
            )
        case (.prompt, .prompt):
            return Binding(
                get: { viewModel.selectedGalleryImageForPrompt },
                set: { viewModel.selectedGalleryImageForPrompt = $0 }
            )
        default:
            return Binding(get: { nil }, set: { _ in })
        }
    }
    
    private func cameraImageBinding(for pickerType: CameraTarget) -> Binding<UIImage?> {
        switch (pickerType, imageTarget) {
        case (.general, .general):
            return Binding(
                get: { viewModel.selectedCameraImage },
                set: { viewModel.selectedCameraImage = $0 }
            )
        case (.prompt, .prompt):
            return Binding(
                get: { viewModel.selectedCameraImageForPrompt },
                set: { viewModel.selectedCameraImageForPrompt = $0 }
            )
        default:
            return Binding(get: { nil }, set: { _ in })
        }
    }
    
    // MARK: - Handlers
    
    private func handlePhotoAction(_ action: PhotoAction) {
        withAnimation(.easeInOut) {
            clearImages()
            let target: ImageSelectionTarget = imageTarget
            switch action {
            case .camera:
                let cameraTarget: CameraTarget = target == .prompt ? .prompt : .general
                viewModel.takePhoto(type: cameraTarget)
            case .gallery:
                let pickerTarget: ImagePickerTarget = target == .prompt ? .prompt : .general
                viewModel.choosePhotoLibrary(type: pickerTarget)
            }
        }
    }
    
    private func clearImages() {
        if imageTarget == .prompt {
            viewModel.selectedCameraImageForPrompt = nil
            viewModel.selectedGalleryImageForPrompt = nil
        } else {
            viewModel.selectedCameraImage = nil
            viewModel.selectedGalleryImage = nil
        }
    }
    
    private func handleCameraPermissionChange(_ status: AVAuthorizationStatus) {
        guard status == .authorized else {
            viewModel.showCameraAccessAlert = true
            return
        }
        let target: CameraTarget = imageTarget == .prompt ? .prompt : .general
        viewModel.activeCameraTarget = target
    }
    
    private func handlePhotoLibraryPermissionChange(_ status: PHAuthorizationStatus) {
        guard status == .authorized || status == .limited else {
            viewModel.showPhotoAccessAlert = true
            return
        }
        let target: ImagePickerTarget = imageTarget == .prompt ? .prompt : .general
        viewModel.activeImagePicker = target
    }
}

// MARK: - View Extension

extension View {
    func imageSelection<ViewModel: ImageSelectionViewModel>(
        viewModel: ViewModel,
        target: ImageSelectionModifier<ViewModel>.ImageSelectionTarget
    ) -> some View {
        modifier(ImageSelectionModifier(viewModel: viewModel, imageTarget: target))
    }
}

