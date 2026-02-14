import Foundation
import Combine

// MARK: - Repository Protocols (Domain Layer contracts)

protocol ContentRepositoryProtocol {
    func fetchArticle(id: UUID) async throws -> Article
    func fetchArticles(category: ContentCategory?, language: Language?, page: Int, pageSize: Int) async throws -> [Article]
    func fetchTrendingArticles(limit: Int) async throws -> [Article]
    func fetchFeaturedCollections() async throws -> [CuratedCollection]

    func createArticle(_ article: Article) async throws -> Article
    func updateArticle(_ article: Article) async throws -> Article
    func deleteArticle(id: UUID) async throws

    func bookmarkArticle(id: UUID, userId: UUID) async throws
    func removeBookmark(articleId: UUID, userId: UUID) async throws
    func fetchBookmarkedArticles(userId: UUID) async throws -> [Article]

    func fetchReadingHistory(userId: UUID, limit: Int) async throws -> [ReadingHistory]
    func updateReadingProgress(articleId: UUID, userId: UUID, progress: Double) async throws
}

protocol UserRepositoryProtocol {
    func getCurrentUser() async throws -> User?
    func signIn(method: AuthMethod, credentials: [String: String]) async throws -> User
    func signOut() async throws
    func updateProfile(_ user: User) async throws -> User
    func updatePreferences(language: Language?, topics: [ContentCategory]?) async throws

    func fetchContributorProfile(id: UUID) async throws -> Contributor
    func fetchTopContributors(limit: Int) async throws -> [Contributor]
}

protocol SearchRepositoryProtocol {
    func search(query: SearchQuery, page: Int, pageSize: Int) async throws -> SearchResults
    func fetchRecommendations(userId: UUID, limit: Int) async throws -> [ContentRecommendation]
    func fetchTrendingTopics(limit: Int) async throws -> [TrendingTopic]
    func fetchSuggestions(prefix: String) async throws -> [String]
}

protocol TranslationRepositoryProtocol {
    func requestTranslation(articleId: UUID, targetLanguage: Language) async throws -> TranslationRequest
    func fetchTranslation(articleId: UUID, language: Language) async throws -> Article
    func fetchPendingTranslations(language: Language) async throws -> [TranslationRequest]
    func submitTranslationReview(requestId: UUID, translation: String) async throws
    func fetchAvailableLanguages(articleId: UUID) async throws -> [Language]
}

protocol CommunityRepositoryProtocol {
    func fetchDiscussions(articleId: UUID, page: Int) async throws -> [Discussion]
    func createDiscussion(articleId: UUID, title: String, body: String) async throws -> Discussion
    func replyToDiscussion(discussionId: UUID, body: String) async throws -> DiscussionReply
    func voteOnDiscussion(discussionId: UUID, isUpvote: Bool) async throws

    func submitContent(_ submission: ContentSubmission) async throws -> ContentSubmission
    func fetchPendingSubmissions(page: Int) async throws -> [ContentSubmission]
    func voteOnSubmission(submissionId: UUID, isUpvote: Bool) async throws

    func fetchEvents(city: String?, language: Language?, page: Int) async throws -> [CulturalEvent]
    func createEvent(_ event: CulturalEvent) async throws -> CulturalEvent
}

protocol SyncRepositoryProtocol {
    func fetchSyncManifest(since: Date?) async throws -> SyncManifest
    func downloadArticlesForOffline(ids: [UUID]) async throws -> OfflineBundle
    func cancelDownload(bundleId: UUID) async throws
    func deleteOfflineContent(bundleId: UUID) async throws
    func fetchOfflineBundles() async throws -> [OfflineBundle]
    func getSyncState() async -> SyncState
    func performSync() async throws -> SyncState
}
