import SwiftUI

// MARK: - Explore View (search, categories, trending topics)

struct ExploreView: View {
    @EnvironmentObject private var searchService: SearchService
    @State private var selectedCategory: ContentCategory?
    @State private var selectedSort: SortOption = .relevance

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                searchBar

                ScrollView {
                    if searchService.searchText.isEmpty {
                        // Browse mode
                        browseContent
                    } else if searchService.isSearching {
                        ProgressView("Searching...")
                            .padding(.top, 60)
                    } else if let results = searchService.searchResults {
                        searchResultsView(results)
                    }
                }
            }
            .navigationTitle("Explore")
        }
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)

            TextField("Search articles, topics, authors...", text: $searchService.searchText)
                .textFieldStyle(.plain)
                .autocorrectionDisabled()
                .onChange(of: searchService.searchText) { _, newValue in
                    Task { await searchService.updateSuggestions() }
                }
                .onSubmit {
                    Task { await searchService.search(category: selectedCategory, sortBy: selectedSort) }
                }

            if !searchService.searchText.isEmpty {
                Button(action: { searchService.clearSearch() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    // MARK: - Browse Content

    private var browseContent: some View {
        VStack(spacing: 24) {
            // Categories grid
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(title: "Categories", systemImage: "square.grid.2x2")

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 12) {
                    ForEach(ContentCategory.allCases, id: \.self) { category in
                        CategoryCard(category: category) {
                            selectedCategory = category
                            searchService.searchText = category.displayName
                            Task { await searchService.search(category: category) }
                        }
                    }
                }
                .padding(.horizontal)
            }

            // Trending topics
            if !searchService.trendingTopics.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Trending Topics", systemImage: "chart.line.uptrend.xyaxis")

                    FlowLayout(spacing: 8) {
                        ForEach(searchService.trendingTopics) { topic in
                            Button {
                                searchService.searchText = topic.name
                                Task { await searchService.search() }
                            } label: {
                                HStack(spacing: 4) {
                                    Text(topic.name)
                                    Text("\(topic.articleCount)")
                                        .foregroundColor(.secondary)
                                }
                                .font(.subheadline)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(.systemGray6))
                                .cornerRadius(16)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
            }

            // Recommendations
            if !searchService.recommendations.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(title: "Recommended for You", systemImage: "sparkles")

                    ForEach(searchService.recommendations) { rec in
                        NavigationLink(value: rec.article) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(rec.reason.displayText)
                                    .font(.caption)
                                    .foregroundColor(.accentColor)
                                ArticleRowView(article: rec.article)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding(.vertical)
        .task {
            await searchService.loadTrendingTopics()
            await searchService.loadRecommendations()
        }
    }

    // MARK: - Search Results

    private func searchResultsView(_ results: SearchResults) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("\(results.totalCount) results")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                Spacer()

                Menu {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Button {
                            selectedSort = option
                            Task { await searchService.search(sortBy: option) }
                        } label: {
                            Label(option.displayName, systemImage: selectedSort == option ? "checkmark" : "")
                        }
                    }
                } label: {
                    Label("Sort", systemImage: "arrow.up.arrow.down")
                        .font(.subheadline)
                }
            }
            .padding(.horizontal)

            LazyVStack(spacing: 12) {
                ForEach(results.results) { result in
                    NavigationLink(value: result.article) {
                        ArticleRowView(article: result.article)
                    }
                    .buttonStyle(.plain)
                }

                if results.hasMore {
                    Button("Load more") {
                        Task { await searchService.loadMore() }
                    }
                    .padding()
                }
            }
            .padding(.horizontal)
        }
        .navigationDestination(for: Article.self) { article in
            ReaderView(articleId: article.id)
        }
    }
}

// MARK: - Category Card

struct CategoryCard: View {
    let category: ContentCategory
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: category.systemImageName)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(Color.accentColor.opacity(0.1))
                    .clipShape(Circle())

                Text(category.displayName)
                    .font(.caption)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.03), radius: 2, y: 1)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flow Layout (for tags/topics)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }
            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: currentY + lineHeight), positions)
    }
}
