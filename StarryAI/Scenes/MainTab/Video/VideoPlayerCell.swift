//
//  VideoPlayerCell.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 15/12/25.
//


import SwiftUI
import AVKit
import Combine

struct VideoPlayerCell: View {
    let template: VideoTemplate
    var autoplay: Bool
    var resize: Bool = true
    var isActive: Bool = false
    
    @State private var player: AVPlayer?
    @State private var previewImage: UIImage?
    @State private var isLoading = false
    @State private var isReady = false
    @State private var statusObserver: NSKeyValueObservation?
    @State private var endTimeObserver: NSObjectProtocol?
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // 🔹 Превью (всегда есть, мгновенно)
                if let image = previewImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .clipped()
                } else {
                    Colors.black // фон, если нет вообще ничего
                }
                
                // 🔹 Сам плеер
                if let player = player {
                    VideoPlayerView(player: player, resize: resize)
                        .opacity(isReady ? 1 : 0)
                        .animation(.easeInOut(duration: 0.3), value: isReady)
                }
                
                // 🔹 Иконка загрузки — только если файла нет локально
                if isLoading {
                    Colors.black.opacity(0.25)
                    ProgressView()
                        .tint(Colors.accent_primary)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
        }
        .onAppear {
            Task {
               await setup()
            }
        }
        .onDisappear {
            Task {
               await cleanup()
            }
        }
        .onChange(of: template.id) { _, _ in
            // Clean up when template changes
            Task {
               await cleanup()
            }
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                // Становимся активными - начинаем воспроизведение
                player?.play()
            } else {
                // Становимся неактивными - останавливаем воспроизведение
                player?.pause()
            }
        }
        .onChange(of: autoplay) { _, newValue in
            if newValue && isActive {
                player?.play()
            } else if !newValue {
                player?.pause()
            }
        }
    }

    // MARK: - Setup
    
    private func setup() async {
        guard let previewURL = URL(string: template.preview) else { return }

        // 1️⃣ Проверяем, есть ли файл в кеше
        if let cachedURL = await MediaCacheManager.shared.fetchMedia(from: previewURL) {
            // 🔸 Уже есть на диске → сразу готовим плеер
            createPlayer(from: cachedURL, showLoading: false)
        } else {
            // 🔸 Файла нет → показываем загрузку
            isLoading = true
            Task {
                if let localURL = await MediaCacheManager.shared.fetchMedia(from: previewURL) {
                    await MainActor.run {
                        isLoading = false
                        createPlayer(from: localURL, showLoading: false)
                    }
                }
            }
        }

        // 2️⃣ Подгружаем первый кадр (неблокирующе)
        if let frame = MediaCacheManager.shared.cachedVideoFrame(for: previewURL) {
            previewImage = frame
        } else {
            Task {
                if let local = await MediaCacheManager.shared.fetchMedia(from: previewURL),
                   let frame = await MediaCacheManager.shared.generateVideoPreview(from: local) {
                    await MainActor.run { previewImage = frame }
                }
            }
        }
    }
    
    // MARK: - Player
    
    private func createPlayer(from url: URL, showLoading: Bool) {
        // Проверяем, что файл существует и не пустой
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("[VideoPlayerCell] ❌ Видео файл не существует: \(url.path)")
            return
        }
        
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let fileSize = attributes[.size] as? Int64, fileSize == 0 {
                print("[VideoPlayerCell] ❌ Видео файл пустой (0 байт)")
                return
            }
        } catch {
            print("[VideoPlayerCell] ❌ Ошибка проверки файла: \(error)")
            return
        }
        
        let asset = AVAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        let player = AVPlayer(playerItem: item)
        player.isMuted = true
        player.actionAtItemEnd = .none
        
        isLoading = showLoading
        isReady = false
        
        // 🔸 Следим за готовностью
        statusObserver = item.observe(\.status, options: [.new]) { item, _ in
            DispatchQueue.main.async {
                switch item.status {
                case .readyToPlay:
                    print("[VideoPlayerCell] ✅ Видео готово к воспроизведению: \(url.lastPathComponent)")
                    self.isReady = true
                    self.isLoading = false
                    if self.autoplay && self.isActive {
                        player.play()
                    }
                case .failed:
                    print("[VideoPlayerCell] ❌ Ошибка загрузки видео: \(item.error?.localizedDescription ?? "unknown")")
                    self.isLoading = false
                case .unknown:
                    print("[VideoPlayerCell] ⏳ Статус видео неизвестен")
                @unknown default:
                    break
                }
            }
        }
        
        // 🔸 Повтор видео
        endTimeObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { _ in
            player.seek(to: .zero)
            if self.autoplay && self.isActive {
                player.play()
            }
        }
        
        // Обработка ошибок
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemFailedToPlayToEndTime,
            object: item,
            queue: .main
        ) { notification in
            if let error = notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error {
                print("[VideoPlayerCell] ❌ Ошибка воспроизведения: \(error.localizedDescription)")
            }
        }
        
        self.player = player
        print("[VideoPlayerCell] ✅ Плеер создан для: \(url.lastPathComponent)")
    }
    
    // MARK: - Cleanup
    
    private func cleanup() async {
        // Clean up observers immediately on main thread
        statusObserver?.invalidate()
        statusObserver = nil
        
        // Remove specific notification observer
        if let endTimeObserver = endTimeObserver {
            NotificationCenter.default.removeObserver(endTimeObserver)
            self.endTimeObserver = nil
        }
        
        // Pause and clean up player
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
    }
}