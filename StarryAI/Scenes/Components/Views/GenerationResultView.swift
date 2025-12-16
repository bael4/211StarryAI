//
//  GenerationResultView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import AVFoundation

struct GenerationResultView: View {
    
    @EnvironmentObject private var navigationManager: NavigationManager
    @EnvironmentObject private var coreDataManager: GenerationCoreDataManager
    @EnvironmentObject private var historyViewModel: HistoryViewModel
    @EnvironmentObject private var appRateViewModel: AppRateViewModel

    let item: GenerationModel
    let action: () -> Void

    @State private var videoURL: URL?
    @State private var image: UIImage?
    @State private var activeAlert: ActiveAlert?
    @State private var copied: Bool = false
    @State private var showPromptView: Bool = false

    var body: some View {
        VStack(spacing: 24) {
            header
            mediaContent
            shareButton
        }
        .padding(.horizontal, 16)
        .background(Colors.background_primary)
        .alert(item: $activeAlert) { alertType in
            buildAlert(for: alertType)
        }
        .overlay(alignment: .top) {
            if copied {
                if copied { Image("notificationSnack") }
            }
        }
        .onAppear { loadMedia() }
    }

    // MARK: - UI Components
    
    private var header: some View {
        HStack {
            BackButton {
                navigationManager.showResultView = false
                action()
            }
            Spacer()
            Text("Result")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.white)
            Spacer()
            menuButton
        }
    }

    private var menuButton: some View {
        Menu {
            Button(role: .none) {
                saveGallery()
            } label: {
                HStack {
                    Text("Save to gallery")
                    Image(systemName: "arrow.down.to.line")
                }
            }
            Button(role: .none) {
                saveToFiles()
            } label: {
                HStack {
                    Text("Save to files")
                    Image(systemName: "folder.badge.plus")
                }
            }
            Divider()
            
            Button(role: .destructive) {
                activeAlert = .deleteConfirmation
            } label: {
                HStack {
                    Text("Delete")
                    Image(systemName: "trash")
                }
            }
        } label: {
            Image(systemName: "ellipsis")
                .frame(width: 32, height: 32)
                .foregroundColor(Colors.label_primary)
                .font(.system(size: 17, weight: .regular))
                .rotationEffect(Angle(degrees: 90))
                .background(Colors.accent_primary.opacity(0.12))
                .clipShape(.circle)
        }
    }

    private var mediaContent: some View {
        GeometryReader { geo in
            if item.createType == .photo { Spacer() }
            VStack(spacing: .zero) {
                switch item.createType {
                case .video:
                    videoContent
                case .photo:
                    photoContent
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .overlay(alignment: .bottomLeading, content: {
                if item.generatorMode == .prompt {
                    HStack(spacing: 8) {
                        Text(item.title)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(Colors.white)
                            .lineLimit(1)
                        CopyButton(isEnable: true) {
                            handleCopy()
                        }
                    }
                    .padding(16)
                }
            })
            .cornerRadius(16)
            .clipped()
            if item.createType == .photo { Spacer() }
        }
    }

    private var videoContent: some View {
        Group {
            if let url = videoURL {
                CustomVideoPlayer(player: AVPlayer(url: url), resize: false, autoplay: true)
            } else {
                ZStack {
                    Colors.black
                    ProgressView().tint(Colors.accent_primary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var photoContent: some View {
        GeometryReader { geo in
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
                    .clipped()
            } else {
                ZStack {
                    Colors.black
                    ProgressView().tint(Colors.accent_primary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }
    
    private var buttonStack: some View {
        HStack(spacing: 8) {
            if item.generatorMode == .prompt {
                promptButton
                shareButton
            } else {
                shareButton
            }
        }
    }

    private var shareButton: some View {
        Button {
            withAnimation(.spring) {
                saveToFiles()
            }
        } label: {
            HStack(spacing: .zero) {
//                Image(systemName: "square.and.arrow.up")
//                    .frame(width: 32, height: 32)
//                    .font(.system(size: 17, weight: .regular))
                Text("Share")
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundColor(Colors.label_primaryInverted)
            .frame(height: 48)
            .frame(maxWidth: .infinity)
            .background(Colors.accent_primary)
            .cornerRadius(40)
        }
    }
    
    private var promptButton: some View {
        Button {
           showPromptView = true
        } label: {
            Text("View promt")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Colors.accent_primary)
                .frame(height: 48)
                .frame(maxWidth: .infinity)
                .background(Colors.accent_primary.opacity(0.2))
                .cornerRadius(40)
        }
    }

    // MARK: - Methods

    private func loadMedia() {
        switch item.createType {
        case .video: loadVideo()
        case .photo: loadImage()
        }
    }

    private func loadVideo() {
        if let path = CommonManager.shared.getFilePath(fileName: "\(item.id).mov", folder: AppConstants.aiVideos),
           FileManager.default.fileExists(atPath: path.path()) {
            Task { videoURL = path }
        }
    }

    private func loadImage() {
        if let path = CommonManager.shared.getFilePath(
            fileName: "\(item.id).jpeg",
            folder: AppConstants.aiImages
        ) {
            image = CommonManager.shared.loadImage(from: path)
        }
    }

    private func saveGallery() {
        switch item.createType {
        case .video:
            if let path = CommonManager.shared.getFilePath(fileName: "\(item.id).mov", folder: AppConstants.aiVideos) {
                CommonManager.shared.saveVideoToGallery(videoURL: path) { value, _ in
                    activeAlert = value ? .savedToGallery : .errorSavingToGallery
                }
            }
        case .photo:
            if let path = CommonManager.shared.getFilePath(fileName: "\(item.id).jpeg", folder: AppConstants.aiImages) {
                CommonManager.shared.saveImageToGallery(imageURL: path) { value, _ in
                    activeAlert = value ? .savedToGallery : .errorSavingToGallery
                }
            }
        }
    }

    private func saveToFiles() {
        guard let path = CommonManager.shared.getFilePath(
            fileName: item.createType == .photo ? "\(item.id).jpeg" : "\(item.id).mov",
            folder: item.createType == .photo ? AppConstants.aiImages : AppConstants.aiVideos
        ) else { return }
        
        DispatchQueue.main.async {
            CommonManager.shared.share(items: [path]) { value, _ in
                if value {
                    activeAlert = .savedToFile
                    appRateViewModel.incrementShare()
                } else {
                    activeAlert = .errorSavingToFiles
                }
            }
        }
    }
    
    private func buildAlert(for alertType: ActiveAlert) -> Alert {
        switch alertType {
        case .savedToGallery:
            return Alert(title: Text("Saved Successfully"), message: Text("Your media has been saved."), dismissButton: .default(Text("OK")))
        case .savedToFile:
            return Alert(title: Text("Send Successfully"), message: Text("Your media has been send."), dismissButton: .default(Text("OK")))
        case .errorSavingToGallery, .errorSavingToFiles:
            return Alert(
                title: Text("Save Failed"),
                message: Text("Something went wrong while saving your media. Please try again."),
                primaryButton: .default(Text("Try Again")),
                secondaryButton: .cancel(Text("Cancel"))
            )
        case .deleteConfirmation:
            return Alert(
                title: Text("Delete Media?"),
                message: Text("This action cannot be undone."),
                primaryButton: .destructive(Text("Delete")) {
                    historyViewModel.removeAll(id: item.id, createType: item.createType)
                    navigationManager.showResultView = false
                    action()
                },
                secondaryButton: .cancel(Text("Cancel"))
            )
        }
    }

    func handleCopy() {
        guard !item.title.isEmpty else { return }
        UIPasteboard.general.string = item.title
        withAnimation { copied = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation { copied = false }
        }
    }
    
}

