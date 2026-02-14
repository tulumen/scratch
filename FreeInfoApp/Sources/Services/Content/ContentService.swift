import Foundation
import Combine

// MARK: - Content Service (coordinates content operations for the UI layer)

@MainActor
final class ContentService: ObservableObject {
    @Published private(set) var articles: [Article] = []
    @Published private(set) var trendingArticles: [Article] = []
    @Published private(set) var featuredCollections: [CuratedCollection] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: AppError?

    private let fetchArticlesUseCase: FetchArticlesUseCase
    private let fetchTrendingUseCase: FetchTrendingUseCase
    private let fetchDetailUseCase: FetchArticleDetailUseCase
    private let toggleBookmarkUseCase: ToggleBookmarkUseCase
    private let contentRepository: ContentRepositoryProtocol

    private var currentPage = 1
    private let pageSize = 20

    init(
        fetchArticlesUseCase: FetchArticlesUseCase,
        fetchTrendingUseCase: FetchTrendingUseCase,
        fetchDetailUseCase: FetchArticleDetailUseCase,
        toggleBookmarkUseCase: ToggleBookmarkUseCase,
        contentRepository: ContentRepositoryProtocol
    ) {
        self.fetchArticlesUseCase = fetchArticlesUseCase
        self.fetchTrendingUseCase = fetchTrendingUseCase
        self.fetchDetailUseCase = fetchDetailUseCase
        self.toggleBookmarkUseCase = toggleBookmarkUseCase
        self.contentRepository = contentRepository
    }

    func loadFeed(category: ContentCategory? = nil, language: Language? = nil) async {
        isLoading = true
        error = nil
        currentPage = 1

        do {
            articles = try await fetchArticlesUseCase.execute(category: category, language: language, page: currentPage, pageSize: pageSize)
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error)
        }

        isLoading = false
    }

    func loadMore(category: ContentCategory? = nil, language: Language? = nil) async {
        currentPage += 1
        do {
            let more = try await fetchArticlesUseCase.execute(category: category, language: language, page: currentPage, pageSize: pageSize)
            articles.append(contentsOf: more)
        } catch {
            currentPage -= 1
        }
    }

    func loadTrending() async {
        do {
            trendingArticles = try await fetchTrendingUseCase.execute(limit: 10)
        } catch {}
    }

    func loadFeaturedCollections() async {
        do {
            featuredCollections = try await contentRepository.fetchFeaturedCollections()
        } catch {}
    }

    func fetchArticleDetail(id: UUID) async throws -> (article: Article, isBookmarked: Bool, readingProgress: Double) {
        try await fetchDetailUseCase.execute(articleId: id)
    }

    func toggleBookmark(articleId: UUID, isCurrentlyBookmarked: Bool) async throws {
        try await toggleBookmarkUseCase.execute(articleId: articleId, isCurrentlyBookmarked: isCurrentlyBookmarked)
    }

    func updateReadingProgress(articleId: UUID, userId: UUID, progress: Double) async {
        try? await contentRepository.updateReadingProgress(articleId: articleId, userId: userId, progress: progress)
    }
}
