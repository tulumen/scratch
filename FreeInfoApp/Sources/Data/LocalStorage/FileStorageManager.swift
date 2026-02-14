import Foundation

// MARK: - File Storage Manager (PDFs, media, offline bundles)

final class FileStorageManager {
    static let shared = FileStorageManager()

    private let fileManager = FileManager.default

    private lazy var documentsDirectory: URL = {
        fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }()

    private lazy var offlineContentDirectory: URL = {
        let url = documentsDirectory.appendingPathComponent("OfflineContent", isDirectory: true)
        try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    private lazy var mediaDirectory: URL = {
        let url = documentsDirectory.appendingPathComponent("Media", isDirectory: true)
        try? fileManager.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    // MARK: - Save & Retrieve

    func saveData(_ data: Data, filename: String, subdirectory: String? = nil) throws -> URL {
        var directory = offlineContentDirectory
        if let subdirectory {
            directory = directory.appendingPathComponent(subdirectory, isDirectory: true)
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        let fileURL = directory.appendingPathComponent(filename)
        try data.write(to: fileURL)
        return fileURL
    }

    func loadData(filename: String, subdirectory: String? = nil) throws -> Data {
        var directory = offlineContentDirectory
        if let subdirectory {
            directory = directory.appendingPathComponent(subdirectory, isDirectory: true)
        }
        let fileURL = directory.appendingPathComponent(filename)
        return try Data(contentsOf: fileURL)
    }

    func deleteFile(filename: String, subdirectory: String? = nil) throws {
        var directory = offlineContentDirectory
        if let subdirectory {
            directory = directory.appendingPathComponent(subdirectory, isDirectory: true)
        }
        let fileURL = directory.appendingPathComponent(filename)
        if fileManager.fileExists(atPath: fileURL.path) {
            try fileManager.removeItem(at: fileURL)
        }
    }

    func deleteDirectory(subdirectory: String) throws {
        let directory = offlineContentDirectory.appendingPathComponent(subdirectory, isDirectory: true)
        if fileManager.fileExists(atPath: directory.path) {
            try fileManager.removeItem(at: directory)
        }
    }

    // MARK: - Media

    func saveMedia(_ data: Data, articleId: UUID, mediaId: UUID, extension ext: String) throws -> URL {
        let subdir = "articles/\(articleId.uuidString)"
        return try saveData(data, filename: "\(mediaId.uuidString).\(ext)", subdirectory: subdir)
    }

    func localMediaURL(articleId: UUID, mediaId: UUID, extension ext: String) -> URL? {
        let path = offlineContentDirectory
            .appendingPathComponent("articles/\(articleId.uuidString)")
            .appendingPathComponent("\(mediaId.uuidString).\(ext)")
        return fileManager.fileExists(atPath: path.path) ? path : nil
    }

    // MARK: - Storage Info

    func totalOfflineStorageUsed() -> Int64 {
        directorySize(at: offlineContentDirectory)
    }

    func totalMediaStorageUsed() -> Int64 {
        directorySize(at: mediaDirectory)
    }

    private func directorySize(at url: URL) -> Int64 {
        guard let enumerator = fileManager.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        var total: Int64 = 0
        for case let fileURL as URL in enumerator {
            if let size = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                total += Int64(size)
            }
        }
        return total
    }

    func clearAllOfflineContent() throws {
        try fileManager.removeItem(at: offlineContentDirectory)
        try fileManager.createDirectory(at: offlineContentDirectory, withIntermediateDirectories: true)
    }
}
