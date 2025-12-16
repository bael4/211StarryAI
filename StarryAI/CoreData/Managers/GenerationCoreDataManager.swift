//
//  GenerationCoreDataManager.swift
//  StarryAI
//
//  Created by Баэль Рыспеков on 13/12/25.
//

import Foundation
import CoreData
import Combine

@MainActor
class GenerationCoreDataManager: ObservableObject {
    
    static let shared = GenerationCoreDataManager()
    
    @Published var savedEntities: [GenerationModel] = []

    let container: NSPersistentContainer

    private init() {
        container = NSPersistentContainer(name: "Generation")
        container.loadPersistentStores { description, error in
            if let error {
                debugPrint("Error loading core data. \(error)")
            } else {
                debugPrint("Successfully loaded core data.")
            }
        }
        fetchSavedEntities()
    }

    func fetchSavedEntities() {

        let request = NSFetchRequest<GenerationEntity>(entityName: "GenerationEntity")
        let sortDescriptor = NSSortDescriptor(key: "createdAt", ascending: false)
        request.sortDescriptors = [sortDescriptor]

        do {
            let entities = try container.viewContext.fetch(request)
            print(entities)
            savedEntities = entities.map { GenerationModel(from: $0) }
        } catch {
            debugPrint("Error fetching. \(error)")
        }

    }

    func addNewEntity(item: GenerationModel) -> GenerationModel {
        let newEntity = GenerationEntity(context: container.viewContext)
        newEntity.id = item.id
        newEntity.title = item.title
        newEntity.createdAt = item.createdAt
        newEntity.generatorMode = item.generatorMode.rawValue
        newEntity.createType = item.createType.rawValue
        newEntity.isTimerValid = item.isTimerValid
        saveEntities()
        return item
    }

    func update(id: String, url: String) {
        guard let entity = findEntityById(id: id) else { return }
        entity.isReady = true
        entity.url = url
        saveEntities()
        debugPrint("Updated BestEntity with id: \(id)")
    }

    func update(id: String, isTimerValid: Bool) {
        guard let entity = findEntityById(id: id) else { return }
        entity.isTimerValid = isTimerValid
        saveEntities()
        debugPrint("Updated BestEntity with id: \(id)")
    }

    func findEntityById(id: String) -> GenerationEntity? {
        let request = NSFetchRequest<GenerationEntity>(entityName: "GenerationEntity")
        request.predicate = NSPredicate(format: "id == %@", id)
        do {
            let entities = try container.viewContext.fetch(request)
            return entities.first
        } catch {
            debugPrint("Error fetching entity by id: \(error)")
            return nil
        }
    }

    func saveEntities() {
        do {
            try container.viewContext.save()
            fetchSavedEntities()
        } catch let error {
            debugPrint("Error saving data: \(error)")
        }
    }

    func deleteEntities(id: String? = nil, entity: GenerationModel? = nil) {
        if let id = id {
            if let entityToDelete = findEntityById(id: id) {
                container.viewContext.delete(entityToDelete)
                debugPrint("Deletedby id: \(id)")
            } else {
                debugPrint("No found with id: \(id)")
            }
        } else if let entity = entity {
            if let entityToDelete = findEntityById(id: entity.id) {
                container.viewContext.delete(entityToDelete)
                debugPrint("Deleted by entity: \(entity.id)")
            }
        }
        saveEntities()
    }

}

