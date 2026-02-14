import Foundation

// MARK: - Offline & Sync Models

struct OfflineBundle: Identifiable, Codable {
    let id: UUID
    var articleIds: [UUID]
    var totalSizeBytes: Int64
    var downloadedSizeBytes: Int64
    var status: DownloadStatus
    var createdAt: Date
    var lastSyncedAt: Date?

    var downloadProgress: Double {
        guard totalSizeBytes > 0 else { return 0 }
        return Double(downloadedSizeBytes) / Double(totalSizeBytes)
    }

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: totalSizeBytes, countStyle: .file)
    }
}

enum DownloadStatus: String, Codable {
    case queued
    case downloading
    case paused
    case completed
    case failed
    case needsUpdate = "needs_update"
}

struct SyncState: Codable {
    var lastSyncTimestamp: Date?
    var pendingUploads: Int
    var pendingDownloads: Int
    var isSyncing: Bool
    var lastError: String?

    static let initial = SyncState(
        lastSyncTimestamp: nil,
        pendingUploads: 0,
        pendingDownloads: 0,
        isSyncing: false,
        lastError: nil
    )
}

struct DeltaChange: Codable {
    var articleId: UUID
    var changeType: ChangeType
    var timestamp: Date
    var version: Int

    enum ChangeType: String, Codable {
        case created
        case updated
        case deleted
    }
}

struct SyncManifest: Codable {
    var serverTimestamp: Date
    var changes: [DeltaChange]
    var totalChanges: Int

    var hasChanges: Bool { !changes.isEmpty }
}
