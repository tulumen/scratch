import Foundation

// MARK: - App Configuration

enum AppConfiguration {
    enum Environment {
        case development
        case staging
        case production
    }

    #if DEBUG
    static let current: Environment = .development
    #else
    static let current: Environment = .production
    #endif

    static var apiBaseURL: URL {
        switch current {
        case .development:
            return URL(string: "http://localhost:8080")!
        case .staging:
            return URL(string: "https://staging-api.freeinfo.app")!
        case .production:
            return URL(string: "https://api.freeinfo.app")!
        }
    }

    static var cdnBaseURL: URL {
        URL(string: "https://cdn.freeinfo.app")!
    }

    // MARK: - Feature Flags

    static let offlineEnabled = true
    static let communityTranslationsEnabled = true
    static let aiTranslationEnabled = true
    static let maxOfflineStorageMB: Int64 = 500
    static let maxUploadSizeMB: Int64 = 50

    // MARK: - Pagination

    static let defaultPageSize = 20
    static let maxSearchResults = 100

    // MARK: - Cache

    static let imageCacheMaxMB: Int64 = 200
    static let articleCacheTTLHours = 24
    static let syncIntervalMinutes = 15
}
