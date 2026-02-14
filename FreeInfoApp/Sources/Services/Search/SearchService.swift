import Foundation
import Combine

// MARK: - Search & Discovery Service

@MainActor
final class SearchService: ObservableObject {
    @Published var searchText = ""
    @Published private(set) var searchResults: SearchResults?
    @Published private(set) var suggestions: [String] = []
    @Published private(set) var trendingTopics: [TrendingTopic] = []
    @Published private(set) var recommendations: [ContentRecommendation] = []
    @Published private(set) var isSearching = false

    private let searchUseCase: SearchContentUseCase
    private let recommendationsUseCase: FetchRecommendationsUseCase
    private let autocompleteUseCase: FetchAutocompleteSuggestionsUseCase
    private let searchRepository: SearchRepositoryProtocol

    private var searchTask: Task<Void, Never>?

    init(
        searchUseCase: SearchContentUseCase,
        recommendationsUseCase: FetchRecommendationsUseCase,
        autocompleteUseCase: FetchAutocompleteSuggestionsUseCase,
        searchRepository: SearchRepositoryProtocol
    ) {
        self.searchUseCase = searchUseCase
        self.recommendationsUseCase = recommendationsUseCase
        self.autocompleteUseCase = autocompleteUseCase
        self.searchRepository = searchRepository
    }

    func search(category: ContentCategory? = nil, language: Language? = nil, sortBy: SortOption = .relevance) async {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            searchResults = nil
            return
        }

        isSearching = true
        var query = SearchQuery(text: searchText, sortBy: sortBy)
        query.category = category
        query.language = language

        do {
            searchResults = try await searchUseCase.execute(query: query)
        } catch {
            searchResults = nil
        }
        isSearching = false
    }

    func loadMore() async {
        guard let current = searchResults, current.hasMore else { return }

        do {
            var query = current.query
            let nextPage = current.page + 1
            let more = try await searchUseCase.execute(query: query, page: nextPage)

            searchResults = SearchResults(
                results: current.results + more.results,
                totalCount: more.totalCount,
                page: nextPage,
                pageSize: more.pageSize,
                query: more.query
            )
        } catch {}
    }

    func updateSuggestions() async {
        do {
            suggestions = try await autocompleteUseCase.execute(prefix: searchText)
        } catch {
            suggestions = []
        }
    }

    func loadTrendingTopics() async {
        do {
            trendingTopics = try await searchRepository.fetchTrendingTopics(limit: 10)
        } catch {}
    }

    func loadRecommendations() async {
        do {
            recommendations = try await recommendationsUseCase.execute(limit: 10)
        } catch {}
    }

    func clearSearch() {
        searchText = ""
        searchResults = nil
        suggestions = []
        searchTask?.cancel()
    }
}
