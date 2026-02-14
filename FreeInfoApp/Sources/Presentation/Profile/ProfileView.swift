import SwiftUI

// MARK: - Profile View (bookmarks, history, settings, offline)

struct ProfileView: View {
    @EnvironmentObject private var authService: AuthService
    @EnvironmentObject private var contentService: ContentService
    @EnvironmentObject private var offlineSyncService: OfflineSyncService

    @State private var bookmarkedArticles: [Article] = []
    @State private var readingHistory: [ReadingHistory] = []
    @State private var showLanguagePicker = false
    @State private var showSignOutAlert = false

    var body: some View {
        NavigationStack {
            List {
                if let user = authService.currentUser, !user.isAnonymous {
                    // Profile header
                    profileHeader(user)

                    // Bookmarks
                    Section("Bookmarks") {
                        if bookmarkedArticles.isEmpty {
                            Label("No bookmarks yet", systemImage: "bookmark")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(bookmarkedArticles) { article in
                                NavigationLink(value: article) {
                                    ArticleRowCompact(article: article)
                                }
                            }
                        }
                    }

                    // Offline content
                    Section("Offline Content") {
                        HStack {
                            Label("Downloaded", systemImage: "arrow.down.circle")
                            Spacer()
                            Text("\(offlineSyncService.offlineBundles.count) bundles")
                                .foregroundColor(.secondary)
                        }

                        HStack {
                            Label("Storage Used", systemImage: "internaldrive")
                            Spacer()
                            Text(offlineSyncService.formattedTotalSize)
                                .foregroundColor(.secondary)
                        }

                        Button("Sync Now") {
                            Task { await offlineSyncService.performSync() }
                        }
                        .disabled(offlineSyncService.syncState.isSyncing)
                    }

                    // Preferences
                    Section("Preferences") {
                        Button {
                            showLanguagePicker = true
                        } label: {
                            HStack {
                                Label("Language", systemImage: "globe")
                                Spacer()
                                Text(user.preferredLanguage.nativeName)
                                    .foregroundColor(.secondary)
                            }
                        }

                        NavigationLink {
                            TopicPreferencesView()
                        } label: {
                            Label("Topic Interests", systemImage: "heart")
                        }

                        NavigationLink {
                            AccessibilitySettingsView()
                        } label: {
                            Label("Accessibility", systemImage: "accessibility")
                        }
                    }

                    // Account
                    Section {
                        Button("Sign Out", role: .destructive) {
                            showSignOutAlert = true
                        }
                    }
                } else {
                    // Not signed in
                    Section {
                        SignInPromptView()
                    }
                }
            }
            .navigationTitle("Profile")
            .navigationDestination(for: Article.self) { article in
                ReaderView(articleId: article.id)
            }
            .sheet(isPresented: $showLanguagePicker) {
                LanguagePickerSheet()
            }
            .alert("Sign Out", isPresented: $showSignOutAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Sign Out", role: .destructive) {
                    Task { try? await authService.signOut() }
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
            .task {
                await loadUserData()
            }
        }
    }

    // MARK: - Profile Header

    private func profileHeader(_ user: User) -> some View {
        Section {
            HStack(spacing: 16) {
                Circle()
                    .fill(Color.accentColor.opacity(0.2))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Text(String(user.displayName.prefix(1)).uppercased())
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.accentColor)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(user.displayName)
                        .font(.title3)
                        .fontWeight(.semibold)
                    Text(user.role.rawValue.capitalized)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Data Loading

    private func loadUserData() async {
        guard let user = authService.currentUser, !user.isAnonymous else { return }
        // Load bookmarks and history in parallel
        async let bookmarks: () = loadBookmarks(userId: user.id)
        async let sync: () = offlineSyncService.refreshBundles()
        _ = await (bookmarks, sync)
    }

    private func loadBookmarks(userId: UUID) async {
        // In production, fetched via content repository
    }
}

// MARK: - Compact Article Row

struct ArticleRowCompact: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(article.title)
                .font(.subheadline)
                .fontWeight(.medium)
                .lineLimit(1)

            HStack {
                Text(article.category.displayName)
                    .font(.caption)
                    .foregroundColor(.accentColor)
                Spacer()
                Text("\(article.readingTimeMinutes) min")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Sign In Prompt

struct SignInPromptView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.crop.circle")
                .font(.system(size: 48))
                .foregroundColor(.accentColor)

            Text("Sign in to access your profile")
                .font(.headline)

            Text("Track your reading history, save bookmarks, download content for offline reading, and contribute to the community.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button(action: {}) {
                Label("Sign in with Apple", systemImage: "apple.logo")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.black)

            Button(action: {}) {
                Label("Sign in with Email", systemImage: "envelope")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)

            Button("Continue without signing in") {}
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

// MARK: - Placeholder Settings Views

struct TopicPreferencesView: View {
    var body: some View {
        List {
            ForEach(ContentCategory.allCases, id: \.self) { category in
                Toggle(isOn: .constant(false)) {
                    Label(category.displayName, systemImage: category.systemImageName)
                }
            }
        }
        .navigationTitle("Topic Interests")
    }
}

struct AccessibilitySettingsView: View {
    @AppStorage("highContrast") private var highContrast = false
    @AppStorage("reduceMotion") private var reduceMotion = false

    var body: some View {
        Form {
            Section("Display") {
                Toggle("High Contrast", isOn: $highContrast)
                Toggle("Reduce Motion", isOn: $reduceMotion)
            }

            Section("Text") {
                Text("Font size can be adjusted in the reader view settings.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Accessibility")
    }
}

struct LanguagePickerSheet: View {
    @EnvironmentObject private var authService: AuthService
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(Language.supported) { language in
                Button {
                    Task {
                        try? await authService.updateLanguagePreference(language)
                        dismiss()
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
            .navigationTitle("Choose Language")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
