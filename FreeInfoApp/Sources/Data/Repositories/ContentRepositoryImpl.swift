import Foundation
import CoreData

// MARK: - Content Repository (API + CoreData cache)

final class ContentRepositoryImpl: ContentRepositoryProtocol {
    private let apiClient: APIClient
    private let coreDataStack: CoreDataStack
    private let networkMonitor: NetworkMonitor

    init(apiClient: APIClient, coreDataStack: CoreDataStack, networkMonitor: NetworkMonitor) {
        self.apiClient = apiClient
        self.coreDataStack = coreDataStack
        self.networkMonitor = networkMonitor
    }

    func fetchArticle(id: UUID) async throws -> Article {
        if networkMonitor.isConnected {
            let article: Article = try await apiClient.request(ContentEndpoints.article(id: id))
            try await cacheArticle(article)
            return article
        } else {
            guard let cached = try await loadCachedArticle(id: id) else {
                throw AppError.contentNotFound
            }
            return cached
        }
    }

    func fetchArticles(category: ContentCategory?, language: Language?, page: Int, pageSize: Int) async throws -> [Article] {
        if networkMonitor.isConnected {
            let articles: [Article] = try await apiClient.request(
                ContentEndpoints.articles(
                    category: category?.rawValue,
                    language: language?.code,
                    page: page,
                    pageSize: pageSize
                )
            )
            for article in articles {
                try await cacheArticle(article)
            }
            return articles
        } else {
            return try await loadCachedArticles(category: category)
        }
    }

    func fetchTrendingArticles(limit: Int) async throws -> [Article] {
        try await apiClient.request(ContentEndpoints.trending(limit: limit))
    }

    func fetchFeaturedCollections() async throws -> [CuratedCollection] {
        try await apiClient.request(ContentEndpoints.collections())
    }

    func createArticle(_ article: Article) async throws -> Article {
        try await apiClient.request(APIEndpoint(path: "/api/v1/articles", method: .post, body: article))
    }

    func updateArticle(_ article: Article) async throws -> Article {
        try await apiClient.request(APIEndpoint(path: "/api/v1/articles/\(article.id.uuidString)", method: .put, body: article))
    }

    func deleteArticle(id: UUID) async throws {
        let _: EmptyResponse = try await apiClient.request(APIEndpoint(path: "/api/v1/articles/\(id.uuidString)", method: .delete))
    }

    func bookmarkArticle(id: UUID, userId: UUID) async throws {
        let _: EmptyResponse = try await apiClient.request(ContentEndpoints.bookmark(articleId: id))
    }

    func removeBookmark(articleId: UUID, userId: UUID) async throws {
        let _: EmptyResponse = try await apiClient.request(ContentEndpoints.removeBookmark(articleId: articleId))
    }

    func fetchBookmarkedArticles(userId: UUID) async throws -> [Article] {
        try await apiClient.request(APIEndpoint(path: "/api/v1/bookmarks"))
    }

    func fetchReadingHistory(userId: UUID, limit: Int) async throws -> [ReadingHistory] {
        try await apiClient.request(APIEndpoint(
            path: "/api/v1/reading-history",
            queryItems: [URLQueryItem(name: "limit", value: "\(limit)")]
        ))
    }

    func updateReadingProgress(articleId: UUID, userId: UUID, progress: Double) async throws {
        let _: EmptyResponse = try await apiClient.request(APIEndpoint(
            path: "/api/v1/reading-history/\(articleId.uuidString)/progress",
            method: .put,
            body: ["progress": progress]
        ))
    }

    // MARK: - Core Data Cache

    private func cacheArticle(_ article: Article) async throws {
        try await coreDataStack.performBackgroundTask { context in
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CachedArticle")
            fetchRequest.predicate = NSPredicate(format: "id == %@", article.id as CVarArg)

            let existing = try context.fetch(fetchRequest).first
            let entity = existing ?? NSEntityDescription.insertNewObject(forEntityName: "CachedArticle", into: context)

            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601

            entity.setValue(article.id, forKey: "id")
            entity.setValue(article.title, forKey: "title")
            entity.setValue(article.body, forKey: "body")
            entity.setValue(article.summary, forKey: "summary")
            entity.setValue(article.category.rawValue, forKey: "category")
            entity.setValue(article.status.rawValue, forKey: "status")
            entity.setValue(article.license.rawValue, forKey: "license")
            entity.setValue(article.readingTimeMinutes, forKey: "readingTimeMinutes")
            entity.setValue(article.createdAt, forKey: "createdAt")
            entity.setValue(article.updatedAt, forKey: "updatedAt")
            entity.setValue(article.version, forKey: "version")
            entity.setValue(try? encoder.encode(article.author), forKey: "authorData")
            entity.setValue(try? encoder.encode(article.language), forKey: "languageData")
            entity.setValue(try? encoder.encode(article.tags), forKey: "tagsData")
            entity.setValue(try? encoder.encode(article.availableTranslations), forKey: "translationsData")
            entity.setValue(try? encoder.encode(article.mediaAttachments), forKey: "mediaData")

            try context.save()
        }
    }

    private func loadCachedArticle(id: UUID) async throws -> Article? {
        try await coreDataStack.performBackgroundTask { context in
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CachedArticle")
            fetchRequest.predicate = NSPredicate(format: "id == %@", id as CVarArg)

            guard let entity = try context.fetch(fetchRequest).first else { return nil }
            return CoreDataMapper.article(from: entity)
        }
    }

    private func loadCachedArticles(category: ContentCategory?) async throws -> [Article] {
        try await coreDataStack.performBackgroundTask { context in
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CachedArticle")
            if let category {
                fetchRequest.predicate = NSPredicate(format: "category == %@", category.rawValue)
            }
            fetchRequest.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]

            let entities = try context.fetch(fetchRequest)
            return entities.compactMap { CoreDataMapper.article(from: $0) }
        }
    }
}

// MARK: - Helper

struct EmptyResponse: Decodable {}
