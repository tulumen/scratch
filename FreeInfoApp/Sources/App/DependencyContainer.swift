import Foundation

// MARK: - Dependency Injection Container

@MainActor
final class DependencyContainer: ObservableObject {
    // MARK: - Configuration
    private let apiBaseURL: URL

    // MARK: - Infrastructure (singletons)
    private(set) lazy var apiClient = APIClient(baseURL: apiBaseURL)
    private(set) lazy var coreDataStack = CoreDataStack.shared
    private(set) lazy var fileStorage = FileStorageManager.shared
    private(set) lazy var imageCache = ImageCache.shared
    private(set) lazy var networkMonitor = NetworkMonitor.shared

    // MARK: - Repositories
    private(set) lazy var contentRepository: ContentRepositoryProtocol = ContentRepositoryImpl(
        apiClient: apiClient,
        coreDataStack: coreDataStack,
        networkMonitor: networkMonitor
    )

    private(set) lazy var userRepository: UserRepositoryProtocol = UserRepositoryImpl(
        apiClient: apiClient,
        keychain: KeychainManager()
    )

    private(set) lazy var syncRepository: SyncRepositoryProtocol = SyncRepositoryImpl(
        apiClient: apiClient,
        coreDataStack: coreDataStack,
        fileStorage: fileStorage,
        networkMonitor: networkMonitor
    )

    // Search, Translation, Community repositories would follow same pattern.
    // Using protocol-based stubs for now until backend is deployed.

    // MARK: - Use Cases
    private(set) lazy var fetchArticlesUseCase = FetchArticlesUseCase(contentRepository: contentRepository)
    private(set) lazy var fetchTrendingUseCase = FetchTrendingUseCase(contentRepository: contentRepository)
    private(set) lazy var fetchDetailUseCase = FetchArticleDetailUseCase(contentRepository: contentRepository, userRepository: userRepository)
    private(set) lazy var toggleBookmarkUseCase = ToggleBookmarkUseCase(contentRepository: contentRepository, userRepository: userRepository)
    private(set) lazy var syncUseCase = SyncOfflineContentUseCase(syncRepository: syncRepository)
    private(set) lazy var downloadUseCase = DownloadForOfflineUseCase(syncRepository: syncRepository, contentRepository: contentRepository)

    // MARK: - Services (ObservableObjects for SwiftUI)
    private(set) lazy var contentService = ContentService(
        fetchArticlesUseCase: fetchArticlesUseCase,
        fetchTrendingUseCase: fetchTrendingUseCase,
        fetchDetailUseCase: fetchDetailUseCase,
        toggleBookmarkUseCase: toggleBookmarkUseCase,
        contentRepository: contentRepository
    )

    private(set) lazy var authService = AuthService(userRepository: userRepository)

    private(set) lazy var offlineSyncService = OfflineSyncService(
        syncUseCase: syncUseCase,
        downloadUseCase: downloadUseCase,
        networkMonitor: networkMonitor
    )

    // MARK: - Initialization

    init(apiBaseURL: URL = URL(string: "https://api.freeinfo.app")!) {
        self.apiBaseURL = apiBaseURL
    }

    /// Restore auth token from keychain on app launch
    func bootstrap() async {
        let keychain = KeychainManager()
        if let token = keychain.getAuthToken() {
            apiClient.setAuthToken(token)
        }
        await authService.loadCurrentUser()
    }
}
