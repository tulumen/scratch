import Foundation
import Combine

// MARK: - Offline & Sync Service

@MainActor
final class OfflineSyncService: ObservableObject {
    @Published private(set) var syncState = SyncState.initial
    @Published private(set) var offlineBundles: [OfflineBundle] = []
    @Published private(set) var totalOfflineSize: Int64 = 0

    private let syncUseCase: SyncOfflineContentUseCase
    private let downloadUseCase: DownloadForOfflineUseCase
    private let networkMonitor: NetworkMonitor

    init(syncUseCase: SyncOfflineContentUseCase, downloadUseCase: DownloadForOfflineUseCase, networkMonitor: NetworkMonitor) {
        self.syncUseCase = syncUseCase
        self.downloadUseCase = downloadUseCase
        self.networkMonitor = networkMonitor
    }

    func performSync() async {
        guard networkMonitor.isConnected else {
            syncState.lastError = "No internet connection"
            return
        }

        do {
            syncState = try await syncUseCase.performSync()
        } catch let error as AppError {
            syncState.isSyncing = false
            syncState.lastError = error.localizedDescription
        } catch {
            syncState.isSyncing = false
            syncState.lastError = error.localizedDescription
        }
    }

    func downloadForOffline(articleIds: [UUID]) async throws -> OfflineBundle {
        let bundle = try await downloadUseCase.downloadArticles(ids: articleIds)
        await refreshBundles()
        return bundle
    }

    func downloadCollection(collectionId: UUID) async throws -> OfflineBundle {
        let bundle = try await downloadUseCase.downloadCollection(collectionId: collectionId)
        await refreshBundles()
        return bundle
    }

    func cancelDownload(bundleId: UUID) async throws {
        try await downloadUseCase.cancelDownload(bundleId: bundleId)
        await refreshBundles()
    }

    func deleteOfflineContent(bundleId: UUID) async throws {
        try await downloadUseCase.deleteOfflineContent(bundleId: bundleId)
        await refreshBundles()
    }

    func refreshBundles() async {
        do {
            offlineBundles = try await downloadUseCase.fetchOfflineBundles()
            totalOfflineSize = offlineBundles.reduce(0) { $0 + $1.downloadedSizeBytes }
        } catch {}
    }

    var formattedTotalSize: String {
        ByteCountFormatter.string(fromByteCount: totalOfflineSize, countStyle: .file)
    }
}
