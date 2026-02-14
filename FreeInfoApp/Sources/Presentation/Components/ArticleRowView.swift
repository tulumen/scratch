import SwiftUI

// MARK: - Article Row (for list feeds)

struct ArticleRowView: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(article.category.displayName, systemImage: article.category.systemImageName)
                    .font(.caption)
                    .foregroundColor(.accentColor)

                Spacer()

                Text("\(article.readingTimeMinutes) min read")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(article.title)
                .font(.headline)
                .lineLimit(2)

            Text(article.summary)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)

            HStack {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.accentColor.opacity(0.3))
                        .frame(width: 20, height: 20)
                        .overlay(
                            Text(String(article.author.displayName.prefix(1)))
                                .font(.caption2)
                                .fontWeight(.bold)
                        )
                    Text(article.author.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "globe")
                        .font(.caption2)
                    Text(article.language.code.uppercased())
                        .font(.caption)
                }
                .foregroundColor(.secondary)

                if article.availableTranslations.count > 1 {
                    Text("+\(article.availableTranslations.count - 1) languages")
                        .font(.caption2)
                        .foregroundColor(.accentColor)
                }

                LicenseBadge(license: article.license)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

// MARK: - Trending Article Card (horizontal scroll)

struct TrendingArticleCard: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.accentColor.opacity(0.1))
                .frame(width: 220, height: 120)
                .overlay(
                    Image(systemName: article.category.systemImageName)
                        .font(.largeTitle)
                        .foregroundColor(.accentColor.opacity(0.5))
                )

            Text(article.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(2)

            Text(article.author.displayName)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 220)
    }
}

// MARK: - Collection Card

struct CollectionCard: View {
    let collection: CuratedCollection

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 12)
                .fill(
                    LinearGradient(
                        colors: [.accentColor, .accentColor.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 200, height: 100)
                .overlay(
                    VStack {
                        Image(systemName: "rectangle.stack")
                            .font(.title)
                        Text("\(collection.articleIds.count) articles")
                            .font(.caption)
                    }
                    .foregroundColor(.white)
                )

            Text(collection.title)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(1)

            Text(collection.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .frame(width: 200)
    }
}

// MARK: - License Badge

struct LicenseBadge: View {
    let license: CreativeCommonsLicense

    var body: some View {
        Text(license.displayName)
            .font(.system(size: 9))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color(.systemGray5))
            .cornerRadius(4)
    }
}
