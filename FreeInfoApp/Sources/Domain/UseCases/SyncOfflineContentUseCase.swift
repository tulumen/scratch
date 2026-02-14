import Foundation

// MARK: - Offline & Sync Use Cases

struct SyncOfflineContentUseCase {
    private let syncRepository: SyncRepositoryProtocol

    init(syncRepository: SyncRepositoryProtocol) {
        self.syncRepository = syncRepository
    }

    func performSync() async throws -> SyncState {
        try await syncRepository.performSync()
    }

    func getSyncState() async -> SyncState {
        await syncRepository.getSyncState()
    }
}

struct DownloadForOfflineUseCase {
    private let syncRepository: SyncRepositoryProtocol
    private let contentRepository: ContentRepositoryProtocol

    init(syncRepository: SyncRepositoryProtocol, contentRepository: ContentRepositoryProtocol) {
        self.syncRepository = syncRepository
        self.contentRepository = contentRepository
    }

    func downloadArticles(ids: [UUID]) async throws -> OfflineBundle {
        try await syncRepository.downloadArticlesForOffline(ids: ids)
    }

    func downloadCollection(collectionId: UUID) async throws -> OfflineBundle {
        let collections = try await contentRepository.fetchFeaturedCollections()
        guard let collection = collections.first(where: { $0.id == collectionId }) else {
            throw AppError.contentNotFound
        }
        return try await syncRepository.downloadArticlesForOffline(ids: collection.articleIds)
    }

    func cancelDownload(bundleId: UUID) async throws {
        try await syncRepository.cancelDownload(bundleId: bundleId)
    }

    func deleteOfflineContent(bundleId: UUID) async throws {
        try await syncRepository.deleteOfflineContent(bundleId: bundleId)
    }

    func fetchOfflineBundles() async throws -> [OfflineBundle] {
        try await syncRepository.fetchOfflineBundles()
    }
}
