import Foundation

// MARK: - Content Use Cases

struct FetchArticlesUseCase {
    private let contentRepository: ContentRepositoryProtocol

    init(contentRepository: ContentRepositoryProtocol) {
        self.contentRepository = contentRepository
    }

    func execute(category: ContentCategory? = nil, language: Language? = nil, page: Int = 1, pageSize: Int = 20) async throws -> [Article] {
        try await contentRepository.fetchArticles(category: category, language: language, page: page, pageSize: pageSize)
    }
}

struct FetchArticleDetailUseCase {
    private let contentRepository: ContentRepositoryProtocol
    private let userRepository: UserRepositoryProtocol

    init(contentRepository: ContentRepositoryProtocol, userRepository: UserRepositoryProtocol) {
        self.contentRepository = contentRepository
        self.userRepository = userRepository
    }

    func execute(articleId: UUID) async throws -> (article: Article, isBookmarked: Bool, readingProgress: Double) {
        let article = try await contentRepository.fetchArticle(id: articleId)

        guard let user = try await userRepository.getCurrentUser(), !user.isAnonymous else {
            return (article, false, 0)
        }

        let history = try await contentRepository.fetchReadingHistory(userId: user.id, limit: 100)
        let articleHistory = history.first { $0.articleId == articleId }

        return (
            article,
            articleHistory?.isBookmarked ?? false,
            articleHistory?.progressPercentage ?? 0
        )
    }
}

struct FetchTrendingUseCase {
    private let contentRepository: ContentRepositoryProtocol

    init(contentRepository: ContentRepositoryProtocol) {
        self.contentRepository = contentRepository
    }

    func execute(limit: Int = 10) async throws -> [Article] {
        try await contentRepository.fetchTrendingArticles(limit: limit)
    }
}

struct ToggleBookmarkUseCase {
    private let contentRepository: ContentRepositoryProtocol
    private let userRepository: UserRepositoryProtocol

    init(contentRepository: ContentRepositoryProtocol, userRepository: UserRepositoryProtocol) {
        self.contentRepository = contentRepository
        self.userRepository = userRepository
    }

    func execute(articleId: UUID, isCurrentlyBookmarked: Bool) async throws {
        guard let user = try await userRepository.getCurrentUser() else {
            throw AppError.authenticationRequired
        }

        if isCurrentlyBookmarked {
            try await contentRepository.removeBookmark(articleId: articleId, userId: user.id)
        } else {
            try await contentRepository.bookmarkArticle(id: articleId, userId: user.id)
        }
    }
}
