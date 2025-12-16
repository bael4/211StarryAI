//
//  MediaCacheStorage.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation
import Combine
import UIKit
import AVFoundation

enum MediaCacheStorage {
    case temporary
    case persistent
}

final class MediaCacheManager {
    static let shared = MediaCacheManager()
    
    private init() {}
    
    private let imageCache = NSCache<NSURL, UIImage>()
    private let videoFrameCache = NSCache<NSURL, UIImage>()
    private var ongoingTasks: [URL: Task<URL?, Never>] = [:]
    private let syncQueue = DispatchQueue(label: "MediaCacheManager.SyncQueue")
    
    func cachedImage(for url: URL) -> UIImage? {
        imageCache.object(forKey: url.normalized)
    }
    
    func cachedVideoFrame(for url: URL) -> UIImage? {
        videoFrameCache.object(forKey: url.normalized)
    }
    
    func storeImage(_ image: UIImage, for url: URL) {
        imageCache.setObject(image, forKey: url.normalized)
    }
    
    func storeFrame(_ image: UIImage, for url: URL) {
        videoFrameCache.setObject(image, forKey: url.normalized)
    }
    
    @discardableResult
    func fetchMedia(from url: URL,
                    storeTo disk: Bool = true,
                    storage: MediaCacheStorage = .temporary) async -> URL? {
        let destination = localURL(for: url, storage: storage)
        
        if FileManager.default.fileExists(atPath: destination.path) {
            if let data = try? Data(contentsOf: destination),
               let image = UIImage(data: data) {
                self.storeImage(image, for: url)
            }
            return destination
        }
        
        var shouldStart = false
        syncQueue.sync {
            shouldStart = ongoingTasks[url] == nil
        }
        
        if !shouldStart {
            return await ongoingTasks[url]?.value
        }
        
        let task = Task { () -> URL? in
            defer {
                syncQueue.sync {
                    ongoingTasks[url] = nil
                }
            }
            
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                if disk {
                    try data.write(to: destination, options: .atomic)
                }
                
                if let image = UIImage(data: data) {
                    self.storeImage(image, for: url)
                }
                
                return destination
            } catch {
                print("Download failed: \(error.localizedDescription)")
                return nil
            }
        }
        
        syncQueue.sync {
            ongoingTasks[url] = task
        }
        
        return await task.value
    }
    
    func generateVideoPreview(from localURL: URL, storeTo cache: Bool = true) async -> UIImage? {
        if let cached = cachedVideoFrame(for: localURL) {
            return cached
        }
        
        let asset = AVAsset(url: localURL)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        generator.maximumSize = CGSize(width: 400, height: 400)
        
        let time = CMTime(seconds: 0.0, preferredTimescale: 600)
        do {
            let cgImage = try generator.copyCGImage(at: time, actualTime: nil)
            let frame = UIImage(cgImage: cgImage)
            if cache {
                storeFrame(frame, for: localURL)
            }
            return frame
        } catch {
            print("Failed to generate frame: \(error.localizedDescription)")
            return nil
        }
    }
    
    func localURL(for url: URL, storage: MediaCacheStorage) -> URL {
        let filename = url.deletingQuery().lastPathComponent
        let base: URL
        
        switch storage {
        case .temporary:
            base = FileManager.default.temporaryDirectory
        case .persistent:
            let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("MediaCache", isDirectory: true)
            if !FileManager.default.fileExists(atPath: dir.path) {
                try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            }
            base = dir
        }
        
        return base.appendingPathComponent(filename)
    }
}
