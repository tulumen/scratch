import SwiftUI

// MARK: - Community View (discussions, events, moderation)

struct CommunityView: View {
    @EnvironmentObject private var communityService: CommunityService

    @State private var selectedTab: CommunityTab = .events
    @State private var showNewEvent = false

    enum CommunityTab: String, CaseIterable {
        case events = "Events"
        case submissions = "Submissions"

        var icon: String {
            switch self {
            case .events: return "calendar"
            case .submissions: return "doc.badge.plus"
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab selector
                Picker("Section", selection: $selectedTab) {
                    ForEach(CommunityTab.allCases, id: \.self) { tab in
                        Label(tab.rawValue, systemImage: tab.icon)
                            .tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                // Content
                switch selectedTab {
                case .events:
                    eventsSection
                case .submissions:
                    submissionsSection
                }
            }
            .navigationTitle("Community")
            .toolbar {
                if selectedTab == .events {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showNewEvent = true }) {
                            Image(systemName: "plus")
                        }
                    }
                }
            }
        }
    }

    // MARK: - Events

    private var eventsSection: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if communityService.events.isEmpty && !communityService.isLoading {
                    emptyState(icon: "calendar", message: "No upcoming events")
                } else {
                    ForEach(communityService.events) { event in
                        EventCard(event: event)
                    }
                }
            }
            .padding()
        }
        .task {
            await communityService.loadEvents()
        }
    }

    // MARK: - Submissions

    private var submissionsSection: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                if communityService.pendingSubmissions.isEmpty && !communityService.isLoading {
                    emptyState(icon: "doc.badge.plus", message: "No pending submissions")
                } else {
                    ForEach(communityService.pendingSubmissions) { submission in
                        SubmissionCard(submission: submission)
                    }
                }
            }
            .padding()
        }
        .task {
            await communityService.loadPendingSubmissions()
        }
    }

    // MARK: - Empty State

    private func emptyState(icon: String, message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

// MARK: - Event Card

struct EventCard: View {
    let event: CulturalEvent

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(event.category.rawValue.replacingOccurrences(of: "_", with: " ").capitalized, systemImage: eventIcon)
                    .font(.caption)
                    .foregroundColor(.accentColor)

                Spacer()

                if event.isVirtual {
                    Label("Virtual", systemImage: "video")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }

            Text(event.title)
                .font(.headline)

            Text(event.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(3)

            HStack {
                Label(event.startDate.formatted(.dateTime.month().day().hour().minute()), systemImage: "clock")
                    .font(.caption)

                Spacer()

                if let location = event.location {
                    Label(location.city, systemImage: "mappin")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Label("\(event.attendeeCount)", systemImage: "person.2")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private var eventIcon: String {
        switch event.category {
        case .workshop: return "wrench.and.screwdriver"
        case .lecture: return "person.wave.2"
        case .exhibition: return "paintpalette"
        case .performance: return "music.mic"
        case .festival: return "star"
        case .discussion: return "bubble.left.and.bubble.right"
        case .bookClub: return "book"
        case .languageExchange: return "character.book.closed"
        }
    }
}

// MARK: - Submission Card

struct SubmissionCard: View {
    let submission: ContentSubmission
    @EnvironmentObject private var communityService: CommunityService

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label(submission.category.displayName, systemImage: submission.category.systemImageName)
                    .font(.caption)
                    .foregroundColor(.accentColor)

                Spacer()

                statusBadge
            }

            Text(submission.title)
                .font(.headline)

            Text(submission.body)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(4)

            HStack {
                Label(submission.contributor.displayName, systemImage: "person.circle")
                    .font(.caption)

                Spacer()

                // Community votes
                HStack(spacing: 12) {
                    Button {
                        Task { await communityService.voteOnSubmission(submissionId: submission.id, isUpvote: true) }
                    } label: {
                        Label("\(submission.communityVotes.upvotes)", systemImage: "arrow.up")
                            .font(.caption)
                    }

                    Button {
                        Task { await communityService.voteOnSubmission(submissionId: submission.id, isUpvote: false) }
                    } label: {
                        Label("\(submission.communityVotes.downvotes)", systemImage: "arrow.down")
                            .font(.caption)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private var statusBadge: some View {
        Text(submission.moderationStatus.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(statusColor.opacity(0.15))
            .foregroundColor(statusColor)
            .cornerRadius(6)
    }

    private var statusColor: Color {
        switch submission.moderationStatus {
        case .pending: return .orange
        case .underReview: return .blue
        case .approved: return .green
        case .rejected: return .red
        case .needsRevision: return .yellow
        }
    }
}
