//
//  HistoryItem.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI

struct HistoryItem: View {

    @EnvironmentObject private var coreDataManager: GenerationCoreDataManager
    @EnvironmentObject private var historyViewModel: HistoryViewModel
    @EnvironmentObject private var appRateViewModel: AppRateViewModel

    let item: GenerationModel

    @State private var image: UIImage?
    @State private var timeRemaining: Int = 300
    @State private var timer: Timer?

    var body: some View {

        GeometryReader { geo in

            ZStack(alignment: .top) {

                Group {
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image("paywallImage")
                            .resizable()
                            .scaledToFill()
                    }

                    
                    if !item.isReady, !item.isTimerValid {
                        ZStack {
                            Color
                                .init(hex: "#252525")
                                .opacity(0.82)
                                .ignoresSafeArea()
                            BackdropView()
                                .blur(radius: 10, opaque: true)
                            VStack(spacing: 2) {
                                ProgressView()
                                    .tint(Colors.white)
                                    .frame(width: 30, height: 30)
                            }
                        }
                    }

                    if !item.isReady, item.isTimerValid {
                        ZStack {
                            Color
                                .init(hex: "#252525")
                                .opacity(0.82)
                                .ignoresSafeArea()
                            BackdropView()
                                .blur(radius: 10, opaque: true)
                            VStack(spacing: 12) {
                                Text("Generation error…")
                                    .font(.system(size: 13, weight: .regular))
                                    .foregroundColor(Colors.white)
                                HStack(spacing: 4) {
                                    Button {
                                        coreDataManager.update(id: item.id, isTimerValid: false)
                                    } label: {
                                        HStack(spacing: .zero) {
                                            Image(systemName: "arrow.triangle.2.circlepath")
                                                .frame(width: 24)
                                            Text("Refresh")
                                        }
                                        .padding(5)
                                        .background(Colors.white.opacity(0.14))
                                        .cornerRadius(40)
                                        .font(.system(size: 13, weight: .regular))
                                    }
                                    Button {
                                        historyViewModel.removeAll(id: item.id, createType: item.createType)
                                    } label: {
                                        HStack(spacing: .zero) {
                                            Image(systemName: "trash")
                                                .frame(width: 24)
                                            Text("Delete")
                                        }
                                        .padding(5)
                                        .background(Colors.white.opacity(0.14))
                                        .cornerRadius(40)
                                        .font(.system(size: 13, weight: .regular))
                                    }
                                }
                                .foregroundColor(Colors.white)
                            }
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            .overlay(alignment: .bottomLeading, content: {
                if item.isReady {
                    Text("Mint in box Mint in box Mint in box")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(Colors.white)
                        .lineLimit(1)
                        .padding(8)
                }
            })
            .cornerRadius(16)
            .onChange(of: item.isReady) { oldValue, newValue in
                if newValue {
                    stopTimer()
                    coreDataManager.update(id: item.id, isTimerValid: true)
                    appRateViewModel.incrementVideoGeneration()
                    switch item.createType {
                    case .photo:
                        loadImage(folder: AppConstants.aiImages)
                    case .video:
                        loadImage(folder: AppConstants.aiPreviewImages)
                    }
                }
            }
            .onChange(of: item.isTimerValid) { oldValue, newValue in
                if !newValue {
                    startTimer()
                }
            }
            .onAppear {
                if !item.isReady, !item.isTimerValid {
                    startTimer()
                }
                switch item.createType {
                case .photo:
                    if item.isReady {
                        loadImage(folder: AppConstants.aiImages)
                    } else {
                        loadImage(folder: AppConstants.aiPreviewImages)
                    }
                case .video:
                    loadImage(folder: AppConstants.aiPreviewImages)
                }
            }
            .onDisappear {
                stopTimer()
            }
        }
    }
    
    // MARK: - Computed Properties

    private var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Timer Methods

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if timeRemaining > 0 {
                timeRemaining -= 1
            } else {
                stopTimer()
                Task { @MainActor in
                    coreDataManager.update(id: item.id, isTimerValid: true)
                }
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func loadImage(folder: String) {
        if let imagePath = CommonManager.shared.getFilePath(
            fileName: "\(item.id).jpeg",
            folder: folder) {
            if let image = CommonManager.shared.loadImage(from: imagePath) {
                self.image = image
            }
        }
    }

}

