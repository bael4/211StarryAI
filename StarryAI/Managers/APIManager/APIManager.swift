//
//  APIManager.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Moya
import UIKit

// MARK: - APIManager
class APIManager {
    
    static let shared = APIManager()
    
    let videoGenerationProvider = MoyaProvider<VideoGenerationService>()
    let imageGenerationProvider = MoyaProvider<ImageGenerationService>()
    
    // MARK: -- Video Generation Provider
    
    func fetchVideoTemplates() async throws -> [VideoCategory] {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(.fetchVideoTemplates) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(VideoTemplateResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse.data)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func generationByTemplate(templateId: Int, imageData: Data) async throws -> VideoResponse {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(.generate(templateId: templateId, imageData: imageData)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(VideoResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func generateFromImageAndPrompt(imageData: Data, promptText: String) async throws -> VideoResponse {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(.generateFromImageAndPrompt(imageData: imageData, promptText: promptText)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(VideoResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func generateFromImageAndPrompt1080(imageData: Data, promptText: String) async throws -> VideoResponse {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(.generateFromImageAndPrompt1080(imageData: imageData, promptText: promptText)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(VideoResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func generateVideoWithPrompt(promptText: String) async throws -> VideoResponse {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(.textToVideo(text: promptText)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(VideoResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func generateVideoWithPrompt1080(promptText: String) async throws -> VideoResponse {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(.textToVideo1080(text: promptText)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(VideoResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func fetchStatusAIVideo<T: Decodable>(generationId: String) async throws -> T {
        return try await withCheckedThrowingContinuation { continuation in
            videoGenerationProvider.request(.fetchStatusVideo(generationId: generationId)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(T.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    // MARK: -- Image Generation Provider
    
    func fetchImageTemplates() async throws -> [ImageTemplateCategory] {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.fetchImageTemplates) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageTemplatesResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse.data.list)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func generateImageWithTemplate(templateId: Int, imageData: Data) async throws -> ImageGenerationStatusResponse {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.generateWithTemplate(templateId: templateId, imageData: imageData)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageGenerationStatusResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func generateImageWithPrompt(prompt: String) async throws -> ImageGenerationStatusResponse {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.generateWithPrompt(prompt: prompt)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageGenerationStatusResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func fetchImageGenerationStatus(jobId: String) async throws -> ImageGenerationStatusResponse {
        return try await withCheckedThrowingContinuation { continuation in
            imageGenerationProvider.request(.fetchGenerationStatus(jobId: jobId)) { result in
                switch result {
                case .success(let response):
                    do {
                        let decodedResponse = try JSONDecoder().decode(ImageGenerationStatusResponse.self, from: response.data)
                        continuation.resume(returning: decodedResponse)
                    } catch {
                        continuation.resume(throwing: error)
                    }
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}
