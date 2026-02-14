import SwiftUI

// MARK: - Home View (main feed, trending, curated collections)

struct HomeView: View {
    @EnvironmentObject private var contentService: ContentService
    @EnvironmentObject private var authService: AuthService
    @State private var selectedCategory: ContentCategory?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Category filter chips
                    categoryFilterSection

                    // Trending section
                    if !contentService.trendingArticles.isEmpty {
                        trendingSection
                    }

                    // Featured collections
                    if !contentService.featuredCollections.isEmpty {
                        collectionsSection
                    }

                    // Main feed
                    feedSection
                }
                .padding(.vertical)
            }
            .navigationTitle("Discover")
            .refreshable {
                await loadAll()
            }
            .task {
                await loadAll()
            }
        }
    }

    // MARK: - Sections

    private var categoryFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(title: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                    Task { await contentService.loadFeed() }
                }

                ForEach(ContentCategory.allCases, id: \.self) { category in
                    CategoryChip(title: category.displayName, isSelected: selectedCategory == category) {
                        selectedCategory = category
                        Task { await contentService.loadFeed(category: category) }
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Trending", systemImage: "flame")

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 16) {
                    ForEach(contentService.trendingArticles) { article in
                        NavigationLink(value: article) {
                            TrendingArticleCard(article: article)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var collectionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Collections", systemImage: "rectangle.stack")

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 16) {
                    ForEach(contentService.featuredCollections) { collection in
                        CollectionCard(collection: collection)
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    private var feedSection: some View {
        LazyVStack(spacing: 16) {
            ForEach(contentService.articles) { article in
                NavigationLink(value: article) {
                    ArticleRowView(article: article)
                }
                .buttonStyle(.plain)
            }

            if contentService.isLoading {
                ProgressView()
                    .padding()
            }
        }
        .padding(.horizontal)
        .navigationDestination(for: Article.self) { article in
            ReaderView(articleId: article.id)
        }
    }

    // MARK: - Actions

    private func loadAll() async {
        async let feed: () = contentService.loadFeed(category: selectedCategory)
        async let trending: () = contentService.loadTrending()
        async let collections: () = contentService.loadFeaturedCollections()
        _ = await (feed, trending, collections)
    }
}

// MARK: - Supporting Views

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.systemGray6))
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

struct SectionHeader: View {
    let title: String
    let systemImage: String

    var body: some View {
        HStack {
            Label(title, systemImage: systemImage)
                .font(.title2)
                .fontWeight(.bold)
            Spacer()
        }
        .padding(.horizontal)
    }
}
