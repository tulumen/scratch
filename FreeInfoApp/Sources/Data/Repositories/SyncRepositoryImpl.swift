import Foundation

// MARK: - Sync Repository Implementation (delta sync + offline bundles)

final class SyncRepositoryImpl: SyncRepositoryProtocol {
    private let apiClient: APIClient
    private let coreDataStack: CoreDataStack
    private let fileStorage: FileStorageManager
    private let networkMonitor: NetworkMonitor

    private var syncState = SyncState.initial

    init(apiClient: APIClient, coreDataStack: CoreDataStack, fileStorage: FileStorageManager, networkMonitor: NetworkMonitor) {
        self.apiClient = apiClient
        self.coreDataStack = coreDataStack
        self.fileStorage = fileStorage
        self.networkMonitor = networkMonitor
    }

    func fetchSyncManifest(since: Date?) async throws -> SyncManifest {
        var queryItems: [URLQueryItem] = []
        if let since {
            let formatter = ISO8601DateFormatter()
            queryItems.append(URLQueryItem(name: "since", value: formatter.string(from: since)))
        }
        return try await apiClient.request(
            APIEndpoint(path: "/api/v1/sync/manifest", queryItems: queryItems)
        )
    }

    func downloadArticlesForOffline(ids: [UUID]) async throws -> OfflineBundle {
        let bundle = OfflineBundle(
            id: UUID(),
            articleIds: ids,
            totalSizeBytes: 0,
            downloadedSizeBytes: 0,
            status: .downloading,
            createdAt: Date(),
            lastSyncedAt: nil
        )

        // Download each article and its media
        for articleId in ids {
            let article: Article = try await apiClient.request(ContentEndpoints.article(id: articleId))

            // Save article JSON
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let articleData = try encoder.encode(article)
            _ = try fileStorage.saveData(articleData, filename: "article.json", subdirectory: "articles/\(articleId.uuidString)")

            // Download media attachments
            for media in article.mediaAttachments {
                let data = try await apiClient.requestData(APIEndpoint(path: media.url.path))
                let ext = media.url.pathExtension
                _ = try fileStorage.saveMedia(data, articleId: articleId, mediaId: media.id, extension: ext)
            }
        }

        return OfflineBundle(
            id: bundle.id,
            articleIds: ids,
            totalSizeBytes: fileStorage.totalOfflineStorageUsed(),
            downloadedSizeBytes: fileStorage.totalOfflineStorageUsed(),
            status: .completed,
            createdAt: bundle.createdAt,
            lastSyncedAt: Date()
        )
    }

    func cancelDownload(bundleId: UUID) async throws {
        // Cancel in-flight downloads — in production would use URLSession task management
    }

    func deleteOfflineContent(bundleId: UUID) async throws {
        try fileStorage.deleteDirectory(subdirectory: "bundles/\(bundleId.uuidString)")
    }

    func fetchOfflineBundles() async throws -> [OfflineBundle] {
        // In production, stored in CoreData; returning empty for now
        return []
    }

    func getSyncState() async -> SyncState {
        syncState
    }

    func performSync() async throws -> SyncState {
        guard networkMonitor.isConnected else {
            throw AppError.networkUnavailable
        }

        syncState.isSyncing = true

        let manifest = try await fetchSyncManifest(since: syncState.lastSyncTimestamp)

        guard manifest.hasChanges else {
            syncState.isSyncing = false
            syncState.lastSyncTimestamp = manifest.serverTimestamp
            return syncState
        }

        // Process delta changes
        for change in manifest.changes {
            switch change.changeType {
            case .created, .updated:
                let article: Article = try await apiClient.request(ContentEndpoints.article(id: change.articleId))
                let encoder = JSONEncoder()
                encoder.dateEncodingStrategy = .iso8601
                let data = try encoder.encode(article)
                _ = try fileStorage.saveData(data, filename: "article.json", subdirectory: "articles/\(change.articleId.uuidString)")

            case .deleted:
                try fileStorage.deleteDirectory(subdirectory: "articles/\(change.articleId.uuidString)")
            }
        }

        syncState.isSyncing = false
        syncState.lastSyncTimestamp = manifest.serverTimestamp
        syncState.lastError = nil
        return syncState
    }
}
