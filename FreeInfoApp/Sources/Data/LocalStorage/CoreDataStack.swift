import Foundation
import CoreData

// MARK: - Core Data Stack

final class CoreDataStack {
    static let shared = CoreDataStack()

    let persistentContainer: NSPersistentContainer

    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    private init() {
        persistentContainer = NSPersistentContainer(name: "FreeInfoApp")

        let description = persistentContainer.persistentStoreDescriptions.first
        description?.shouldMigrateStoreAutomatically = true
        description?.shouldInferMappingModelAutomatically = true

        persistentContainer.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }

        persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
        persistentContainer.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func newBackgroundContext() -> NSManagedObjectContext {
        let context = persistentContainer.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }

    func save(context: NSManagedObjectContext) throws {
        guard context.hasChanges else { return }
        try context.save()
    }

    func performBackgroundTask<T>(_ block: @escaping (NSManagedObjectContext) throws -> T) async throws -> T {
        let context = newBackgroundContext()
        return try await context.perform {
            try block(context)
        }
    }
}

// MARK: - Core Data Entity Helpers

/// Converts between domain Article and Core Data cached representation.
/// The actual NSManagedObject subclasses would be generated from the .xcdatamodeld file.
/// These helpers bridge the gap.
enum CoreDataMapper {
    static func article(from entity: NSManagedObject) -> Article? {
        guard let id = entity.value(forKey: "id") as? UUID,
              let title = entity.value(forKey: "title") as? String,
              let body = entity.value(forKey: "body") as? String,
              let summary = entity.value(forKey: "summary") as? String,
              let categoryRaw = entity.value(forKey: "category") as? String,
              let category = ContentCategory(rawValue: categoryRaw),
              let statusRaw = entity.value(forKey: "status") as? String,
              let status = EditorialStatus(rawValue: statusRaw),
              let createdAt = entity.value(forKey: "createdAt") as? Date,
              let updatedAt = entity.value(forKey: "updatedAt") as? Date,
              let authorData = entity.value(forKey: "authorData") as? Data,
              let languageData = entity.value(forKey: "languageData") as? Data
        else {
            return nil
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        guard let author = try? decoder.decode(Contributor.self, from: authorData),
              let language = try? decoder.decode(Language.self, from: languageData)
        else {
            return nil
        }

        let tagsData = entity.value(forKey: "tagsData") as? Data
        let tags = tagsData.flatMap { try? decoder.decode([String].self, from: $0) } ?? []

        let translationsData = entity.value(forKey: "translationsData") as? Data
        let translations = translationsData.flatMap { try? decoder.decode([Language].self, from: $0) } ?? []

        let mediaData = entity.value(forKey: "mediaData") as? Data
        let media = mediaData.flatMap { try? decoder.decode([MediaAttachment].self, from: $0) } ?? []

        let licenseRaw = entity.value(forKey: "license") as? String
        let license = licenseRaw.flatMap { CreativeCommonsLicense(rawValue: $0) } ?? .ccBySa

        return Article(
            id: id,
            title: title,
            body: body,
            summary: summary,
            author: author,
            category: category,
            tags: tags,
            license: license,
            language: language,
            availableTranslations: translations,
            mediaAttachments: media,
            status: status,
            readingTimeMinutes: entity.value(forKey: "readingTimeMinutes") as? Int ?? 0,
            createdAt: createdAt,
            updatedAt: updatedAt,
            version: entity.value(forKey: "version") as? Int ?? 1
        )
    }
}
