//
//  VideoPlayerView.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import SwiftUI
import AVFoundation
import Combine
import AVKit

struct VideoPlayerView: UIViewControllerRepresentable {
    let player: AVPlayer
    var resize: Bool
    var muted: Bool = true

    func makeUIViewController(context: Context) -> AVPlayerViewController {
        let controller = AVPlayerViewController()
        controller.player = player
        controller.videoGravity = resize ? .resize : .resizeAspectFill
        controller.showsPlaybackControls = false
        player.isMuted = muted
        player.volume = muted ? 0 : 1
        return controller
    }

    func updateUIViewController(_ uiViewController: AVPlayerViewController, context: Context) {
        uiViewController.player = player
        player.isMuted = muted
        player.volume = muted ? 0 : 1
    }
}

struct CustomVideoPlayer: View {
    let player: AVPlayer
    var resize: Bool = true
    var autoplay: Bool = false

    @State private var showPlayControls: Bool = false
    @State private var isPlaying: Bool = false
    @State private var timeoutTask: DispatchWorkItem?
    @State private var isLoading: Bool = true
    @State private var playerStatusCancellable: AnyCancellable?
    @State private var endObserver: NSObjectProtocol?

    var body: some View {
        ZStack {
            VideoPlayerView(player: player, resize: resize)
                .opacity(isLoading ? 0 : 1)

            Button {
                togglePlayPause()
            } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.title)
                    .foregroundColor(Colors.white)
                    .padding()
                    .background(
                        Circle().fill(Colors.black.opacity(0.35))
                    )
            }
            .opacity(showPlayControls ? 1 : 0)
        }
        .onAppear {
            observeStatus()

            if autoplay {
                play()
            }
        }
        .onDisappear {
            cleanup()
        }
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                showPlayControls.toggle()
            }
            if isPlaying {
                timeOutControls()
            }
        }
    }

    private func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    private func play() {
        player.play()
        isPlaying = true
        timeOutControls()
    }

    private func pause() {
        player.pause()
        timeoutTask?.cancel()
        isPlaying = false
    }

    private func observeStatus() {
        // Отслеживание готовности
        playerStatusCancellable = player.currentItem?.publisher(for: \.status)
            .receive(on: DispatchQueue.main)
            .sink { status in
                if status == .readyToPlay {
                    self.isLoading = false
                }
            }

        // Отслеживание конца воспроизведения
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { _ in
            player.seek(to: .zero)

            if autoplay {
                play()
            } else {
                isPlaying = false
                showPlayControls = true
            }
        }
    }

    private func cleanup() {
        if let endObserver = endObserver {
            NotificationCenter.default.removeObserver(endObserver)
            self.endObserver = nil
        }
        playerStatusCancellable?.cancel()
        playerStatusCancellable = nil

        timeoutTask?.cancel()
        timeoutTask = nil

        pause()
    }

    private func timeOutControls() {
        timeoutTask?.cancel()
        timeoutTask = .init {
            withAnimation(.easeInOut(duration: 0.35)) {
                showPlayControls = false
            }
        }
        if let timeoutTask = timeoutTask {
            DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: timeoutTask)
        }
    }

}

