import Foundation

// MARK: - Search & Discovery Models

struct SearchQuery {
    var text: String
    var category: ContentCategory?
    var language: Language?
    var tags: [String]
    var dateRange: DateRange?
    var sortBy: SortOption

    init(text: String, sortBy: SortOption = .relevance) {
        self.text = text
        self.tags = []
        self.sortBy = sortBy
    }
}

enum SortOption: String, CaseIterable {
    case relevance
    case newest
    case oldest
    case mostRead = "most_read"
    case topRated = "top_rated"

    var displayName: String {
        switch self {
        case .relevance: return "Most Relevant"
        case .newest: return "Newest First"
        case .oldest: return "Oldest First"
        case .mostRead: return "Most Read"
        case .topRated: return "Top Rated"
        }
    }
}

struct DateRange {
    var start: Date
    var end: Date
}

struct SearchResult: Identifiable {
    let id: UUID
    var article: Article
    var relevanceScore: Double
    var highlightedSnippet: String
}

struct SearchResults {
    var results: [SearchResult]
    var totalCount: Int
    var page: Int
    var pageSize: Int
    var query: SearchQuery

    var hasMore: Bool {
        page * pageSize < totalCount
    }
}

struct CuratedCollection: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var coverImageURL: URL?
    var articleIds: [UUID]
    var curatorId: UUID
    var language: Language
    var createdAt: Date
    var isFeatured: Bool
}

struct TrendingTopic: Identifiable, Codable {
    let id: UUID
    var name: String
    var articleCount: Int
    var trendScore: Double
    var category: ContentCategory
}

struct ContentRecommendation: Identifiable {
    let id: UUID
    var article: Article
    var reason: RecommendationReason
    var score: Double
}

enum RecommendationReason: String, Codable {
    case basedOnHistory = "based_on_history"
    case basedOnPreferences = "based_on_preferences"
    case trending
    case editorPick = "editor_pick"
    case similarContent = "similar_content"

    var displayText: String {
        switch self {
        case .basedOnHistory: return "Based on your reading"
        case .basedOnPreferences: return "Matches your interests"
        case .trending: return "Trending now"
        case .editorPick: return "Editor's pick"
        case .similarContent: return "Similar to what you like"
        }
    }
}
