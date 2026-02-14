import XCTest
@testable import FreeInfoApp

final class DomainModelTests: XCTestCase {

    // MARK: - Article Tests

    func testArticleCreation() {
        let article = Article(
            id: UUID(),
            title: "Test Article",
            body: "Body content",
            summary: "A test summary",
            author: makeContributor(),
            category: .science,
            tags: ["physics", "quantum"],
            license: .ccBySa,
            language: .english,
            availableTranslations: [.english, .spanish],
            mediaAttachments: [],
            status: .published,
            readingTimeMinutes: 5,
            createdAt: Date(),
            updatedAt: Date(),
            version: 1
        )

        XCTAssertEqual(article.title, "Test Article")
        XCTAssertEqual(article.category, .science)
        XCTAssertEqual(article.tags.count, 2)
        XCTAssertEqual(article.availableTranslations.count, 2)
    }

    // MARK: - Language Tests

    func testLanguageRTL() {
        XCTAssertTrue(Language.arabic.isRTL)
        XCTAssertFalse(Language.english.isRTL)
        XCTAssertFalse(Language.spanish.isRTL)
    }

    func testSupportedLanguages() {
        XCTAssertEqual(Language.supported.count, 10)
        XCTAssertTrue(Language.supported.contains(where: { $0.code == "en" }))
        XCTAssertTrue(Language.supported.contains(where: { $0.code == "ar" }))
    }

    // MARK: - Community Vote Tests

    func testCommunityVoteScore() {
        let vote = CommunityVote(upvotes: 10, downvotes: 3)
        XCTAssertEqual(vote.score, 7)
    }

    func testCommunityVoteRatio() {
        let vote = CommunityVote(upvotes: 8, downvotes: 2)
        XCTAssertEqual(vote.ratio, 0.8, accuracy: 0.001)
    }

    func testCommunityVoteRatioZero() {
        let vote = CommunityVote(upvotes: 0, downvotes: 0)
        XCTAssertEqual(vote.ratio, 0)
    }

    // MARK: - Search Tests

    func testSearchResultsHasMore() {
        let results = SearchResults(
            results: [],
            totalCount: 100,
            page: 1,
            pageSize: 20,
            query: SearchQuery(text: "test")
        )
        XCTAssertTrue(results.hasMore)

        let lastPage = SearchResults(
            results: [],
            totalCount: 20,
            page: 1,
            pageSize: 20,
            query: SearchQuery(text: "test")
        )
        XCTAssertFalse(lastPage.hasMore)
    }

    // MARK: - Offline Bundle Tests

    func testOfflineBundleProgress() {
        let bundle = OfflineBundle(
            id: UUID(),
            articleIds: [],
            totalSizeBytes: 1000,
            downloadedSizeBytes: 500,
            status: .downloading,
            createdAt: Date(),
            lastSyncedAt: nil
        )
        XCTAssertEqual(bundle.downloadProgress, 0.5, accuracy: 0.001)
    }

    func testOfflineBundleProgressZeroSize() {
        let bundle = OfflineBundle(
            id: UUID(),
            articleIds: [],
            totalSizeBytes: 0,
            downloadedSizeBytes: 0,
            status: .completed,
            createdAt: Date(),
            lastSyncedAt: nil
        )
        XCTAssertEqual(bundle.downloadProgress, 0)
    }

    // MARK: - Error Tests

    func testAppErrorRetryable() {
        XCTAssertTrue(AppError.networkUnavailable.isRetryable)
        XCTAssertTrue(AppError.rateLimitExceeded.isRetryable)
        XCTAssertFalse(AppError.authenticationRequired.isRetryable)
        XCTAssertFalse(AppError.contentNotFound.isRetryable)
    }

    func testContentCategoryDisplayName() {
        XCTAssertEqual(ContentCategory.localCulture.displayName, "Local Culture")
        XCTAssertEqual(ContentCategory.science.displayName, "Science")
    }

    // MARK: - Helpers

    private func makeContributor() -> Contributor {
        Contributor(
            id: UUID(),
            displayName: "Test Author",
            avatarURL: nil,
            bio: "A test author",
            reputation: 100,
            articlesPublished: 5,
            translationsCompleted: 2,
            languages: [.english],
            joinedAt: Date()
        )
    }
}
