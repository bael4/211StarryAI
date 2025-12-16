//
//  CacheManager.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

@MainActor
final class CacheManager {
    static let shared = CacheManager()
    private init() {}
    
    func clearCache(coreDataManager: GenerationCoreDataManager) {
        coreDataManager.savedEntities.forEach { entity in
            coreDataManager.deleteEntities(id: entity.id)
            
            switch entity.createType {
            case .video:
                CommonManager.shared.deleteFile(fileName: "\(entity.id).mov", folder: AppConstants.aiVideos)
            case .photo:
                CommonManager.shared.deleteFile(fileName: "\(entity.id).jpeg", folder: AppConstants.aiImages)
            }
            CommonManager.shared.deleteFile(fileName: "\(entity.id).jpeg", folder: AppConstants.aiPreviewImages)
        }
    }
    
    func calculateCacheSize() -> Double {
        CommonManager.shared.getDirectorySize(for: AppConstants.aiVideos) +
        CommonManager.shared.getDirectorySize(for: AppConstants.aiImages) +
        CommonManager.shared.getDirectorySize(for: AppConstants.aiPreviewImages)
    }
}
