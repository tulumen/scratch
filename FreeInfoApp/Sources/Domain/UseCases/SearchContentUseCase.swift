import Foundation

// MARK: - Search & Discovery Use Cases

struct SearchContentUseCase {
    private let searchRepository: SearchRepositoryProtocol

    init(searchRepository: SearchRepositoryProtocol) {
        self.searchRepository = searchRepository
    }

    func execute(query: SearchQuery, page: Int = 1, pageSize: Int = 20) async throws -> SearchResults {
        guard !query.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return SearchResults(results: [], totalCount: 0, page: 1, pageSize: pageSize, query: query)
        }
        return try await searchRepository.search(query: query, page: page, pageSize: pageSize)
    }
}

struct FetchRecommendationsUseCase {
    private let searchRepository: SearchRepositoryProtocol
    private let userRepository: UserRepositoryProtocol

    init(searchRepository: SearchRepositoryProtocol, userRepository: UserRepositoryProtocol) {
        self.searchRepository = searchRepository
        self.userRepository = userRepository
    }

    func execute(limit: Int = 10) async throws -> [ContentRecommendation] {
        guard let user = try await userRepository.getCurrentUser() else {
            return []
        }
        return try await searchRepository.fetchRecommendations(userId: user.id, limit: limit)
    }
}

struct FetchAutocompleteSuggestionsUseCase {
    private let searchRepository: SearchRepositoryProtocol

    init(searchRepository: SearchRepositoryProtocol) {
        self.searchRepository = searchRepository
    }

    func execute(prefix: String) async throws -> [String] {
        guard prefix.count >= 2 else { return [] }
        return try await searchRepository.fetchSuggestions(prefix: prefix)
    }
}
