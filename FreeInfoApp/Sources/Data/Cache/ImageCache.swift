import Foundation
import SwiftUI

// MARK: - Two-tier image cache: NSCache (memory) + disk

final class ImageCache {
    static let shared = ImageCache()

    private let memoryCache = NSCache<NSString, CacheEntry>()
    private let fileManager = FileManager.default
    private let diskCacheURL: URL
    private let maxDiskCacheSize: Int64 = 200 * 1024 * 1024 // 200 MB
    private let maxMemoryCacheCount = 100

    private init() {
        let caches = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        diskCacheURL = caches.appendingPathComponent("ImageCache", isDirectory: true)
        try? fileManager.createDirectory(at: diskCacheURL, withIntermediateDirectories: true)

        memoryCache.countLimit = maxMemoryCacheCount
    }

    // MARK: - Cache Entry

    private class CacheEntry {
        let data: Data
        let timestamp: Date

        init(data: Data, timestamp: Date = Date()) {
            self.data = data
            self.timestamp = timestamp
        }
    }

    // MARK: - Public Interface

    func image(for url: URL) async -> Data? {
        let key = cacheKey(for: url)

        // Check memory cache
        if let entry = memoryCache.object(forKey: key as NSString) {
            return entry.data
        }

        // Check disk cache
        let diskPath = diskCacheURL.appendingPathComponent(key)
        if let data = try? Data(contentsOf: diskPath) {
            // Promote to memory cache
            memoryCache.setObject(CacheEntry(data: data), forKey: key as NSString)
            return data
        }

        return nil
    }

    func store(_ data: Data, for url: URL) {
        let key = cacheKey(for: url)

        // Store in memory
        memoryCache.setObject(CacheEntry(data: data), forKey: key as NSString)

        // Store on disk
        let diskPath = diskCacheURL.appendingPathComponent(key)
        try? data.write(to: diskPath)
    }

    func remove(for url: URL) {
        let key = cacheKey(for: url)
        memoryCache.removeObject(forKey: key as NSString)
        let diskPath = diskCacheURL.appendingPathComponent(key)
        try? fileManager.removeItem(at: diskPath)
    }

    func clearMemoryCache() {
        memoryCache.removeAllObjects()
    }

    func clearDiskCache() throws {
        try fileManager.removeItem(at: diskCacheURL)
        try fileManager.createDirectory(at: diskCacheURL, withIntermediateDirectories: true)
    }

    func diskCacheSize() -> Int64 {
        guard let enumerator = fileManager.enumerator(at: diskCacheURL, includingPropertiesForKeys: [.fileSizeKey]) else {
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

    // MARK: - Helpers

    private func cacheKey(for url: URL) -> String {
        url.absoluteString
            .data(using: .utf8)
            .map { data in
                data.map { String(format: "%02hhx", $0) }.joined()
            } ?? url.lastPathComponent
    }
}

// MARK: - Async Image Loader for SwiftUI

final class RemoteImageLoader: ObservableObject {
    @Published var imageData: Data?
    @Published var isLoading = false

    private let cache = ImageCache.shared
    private var currentURL: URL?

    func load(from url: URL) async {
        currentURL = url

        if let cached = await cache.image(for: url) {
            await MainActor.run {
                guard self.currentURL == url else { return }
                self.imageData = cached
            }
            return
        }

        await MainActor.run { self.isLoading = true }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            cache.store(data, for: url)

            await MainActor.run {
                guard self.currentURL == url else { return }
                self.imageData = data
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.isLoading = false
            }
        }
    }

    func cancel() {
        currentURL = nil
    }
}
