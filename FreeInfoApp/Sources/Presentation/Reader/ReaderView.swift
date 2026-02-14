import SwiftUI

// MARK: - Reader View (article reading experience with accessibility)

struct ReaderView: View {
    let articleId: UUID

    @EnvironmentObject private var contentService: ContentService
    @EnvironmentObject private var translationService: TranslationService
    @EnvironmentObject private var authService: AuthService

    @State private var article: Article?
    @State private var isBookmarked = false
    @State private var readingProgress: Double = 0
    @State private var showSettings = false
    @State private var showTranslations = false
    @State private var isLoading = true
    @State private var error: AppError?

    @AppStorage("readerFontSize") private var fontSize: Double = 17
    @AppStorage("readerNightMode") private var nightMode = false
    @AppStorage("readerSerifFont") private var serifFont = true

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Loading article...")
            } else if let article {
                articleContent(article)
            } else if let error {
                ErrorView(error: error) {
                    Task { await loadArticle() }
                }
            }
        }
        .task { await loadArticle() }
    }

    // MARK: - Article Content

    private func articleContent(_ article: Article) -> some View {
        ScrollView {
            ScrollViewReader { proxy in
                VStack(alignment: .leading, spacing: 16) {
                    // Header
                    articleHeader(article)

                    Divider()

                    // Body
                    Text(article.body)
                        .font(readerFont)
                        .lineSpacing(6)
                        .id("body")

                    Divider()

                    // Media attachments
                    if !article.mediaAttachments.isEmpty {
                        mediaSection(article.mediaAttachments)
                    }

                    // Article metadata footer
                    articleFooter(article)
                }
                .padding()
            }
        }
        .background(nightMode ? Color.black : Color(.systemBackground))
        .foregroundColor(nightMode ? .white : .primary)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button(action: { showTranslations = true }) {
                    Image(systemName: "globe")
                }

                Button(action: { toggleBookmark() }) {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                }

                Button(action: { showSettings = true }) {
                    Image(systemName: "textformat.size")
                }

                ShareLink(item: "Check out: \(article.title)") {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            ReaderSettingsSheet(fontSize: $fontSize, nightMode: $nightMode, serifFont: $serifFont)
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showTranslations) {
            TranslationPickerSheet(articleId: articleId)
                .presentationDetents([.medium])
        }
    }

    // MARK: - Header

    private func articleHeader(_ article: Article) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(article.category.displayName, systemImage: article.category.systemImageName)
                    .font(.caption)
                    .foregroundColor(.accentColor)

                Spacer()

                LicenseBadge(license: article.license)
            }

            Text(article.title)
                .font(.title)
                .fontWeight(.bold)

            Text(article.summary)
                .font(.subheadline)
                .foregroundColor(.secondary)

            HStack {
                Label(article.author.displayName, systemImage: "person.circle")
                    .font(.subheadline)

                Spacer()

                Label("\(article.readingTimeMinutes) min", systemImage: "clock")
                    .font(.caption)
                    .foregroundColor(.secondary)

                Label(article.language.nativeName, systemImage: "globe")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }

    // MARK: - Media Section

    private func mediaSection(_ attachments: [MediaAttachment]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Media")
                .font(.headline)

            ForEach(attachments) { media in
                HStack {
                    Image(systemName: mediaIcon(for: media.type))
                        .foregroundColor(.accentColor)
                    VStack(alignment: .leading) {
                        Text(media.caption ?? media.url.lastPathComponent)
                            .font(.subheadline)
                        if let alt = media.altText {
                            Text(alt)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    Spacer()
                    Text(ByteCountFormatter.string(fromByteCount: media.sizeBytes, countStyle: .file))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
        }
    }

    // MARK: - Footer

    private func articleFooter(_ article: Article) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !article.tags.isEmpty {
                FlowLayout(spacing: 6) {
                    ForEach(article.tags, id: \.self) { tag in
                        Text("#\(tag)")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.accentColor.opacity(0.1))
                            .cornerRadius(8)
                    }
                }
            }

            HStack {
                Text("Version \(article.version)")
                Spacer()
                Text("Updated \(article.updatedAt.formatted(.relative(presentation: .named)))")
            }
            .font(.caption2)
            .foregroundColor(.secondary)
        }
    }

    // MARK: - Helpers

    private var readerFont: Font {
        let fontFamily: Font = serifFont ? .system(.body, design: .serif) : .system(.body)
        return fontFamily
    }

    private func mediaIcon(for type: MediaAttachment.MediaType) -> String {
        switch type {
        case .image: return "photo"
        case .audio: return "waveform"
        case .video: return "play.rectangle"
        case .pdf: return "doc.richtext"
        case .document: return "doc.text"
        }
    }

    private func loadArticle() async {
        isLoading = true
        do {
            let result = try await contentService.fetchArticleDetail(id: articleId)
            article = result.article
            isBookmarked = result.isBookmarked
            readingProgress = result.readingProgress
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error)
        }
        isLoading = false
    }

    private func toggleBookmark() {
        Task {
            try? await contentService.toggleBookmark(articleId: articleId, isCurrentlyBookmarked: isBookmarked)
            isBookmarked.toggle()
        }
    }
}

// MARK: - Reader Settings Sheet

struct ReaderSettingsSheet: View {
    @Binding var fontSize: Double
    @Binding var nightMode: Bool
    @Binding var serifFont: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section("Typography") {
                    VStack(alignment: .leading) {
                        Text("Font Size: \(Int(fontSize))")
                        Slider(value: $fontSize, in: 12...28, step: 1)
                    }

                    Toggle("Serif Font", isOn: $serifFont)
                }

                Section("Display") {
                    Toggle("Night Mode", isOn: $nightMode)
                }
            }
            .navigationTitle("Reader Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Translation Picker Sheet

struct TranslationPickerSheet: View {
    let articleId: UUID
    @EnvironmentObject private var translationService: TranslationService

    var body: some View {
        NavigationStack {
            List {
                ForEach(translationService.availableLanguages) { language in
                    Button {
                        Task {
                            _ = try? await translationService.translateArticle(articleId: articleId, to: language)
                        }
                    } label: {
                        HStack {
                            Text(language.nativeName)
                            Spacer()
                            Text(language.name)
                                .foregroundColor(.secondary)
                            if language.isRTL {
                                Image(systemName: "text.alignright")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Translations")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await translationService.loadAvailableLanguages(for: articleId)
            }
        }
    }
}

// MARK: - Error View

struct ErrorView: View {
    let error: AppError
    let retryAction: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.secondary)

            Text(error.localizedDescription)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            if error.isRetryable {
                Button("Try Again", action: retryAction)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}
