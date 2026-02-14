import Foundation

// MARK: - Community Models

struct Discussion: Identifiable, Codable {
    let id: UUID
    var articleId: UUID
    var author: Contributor
    var title: String
    var body: String
    var replies: [DiscussionReply]
    var upvotes: Int
    var isPinned: Bool
    var createdAt: Date
    var updatedAt: Date
}

struct DiscussionReply: Identifiable, Codable {
    let id: UUID
    var author: Contributor
    var body: String
    var upvotes: Int
    var createdAt: Date
}

struct ContentSubmission: Identifiable, Codable {
    let id: UUID
    var contributor: Contributor
    var title: String
    var body: String
    var category: ContentCategory
    var tags: [String]
    var license: CreativeCommonsLicense
    var language: Language
    var attachments: [MediaAttachment]
    var moderationStatus: ModerationStatus
    var reviewNotes: [ReviewNote]
    var communityVotes: CommunityVote
    var submittedAt: Date
}

enum ModerationStatus: String, Codable {
    case pending
    case underReview = "under_review"
    case approved
    case rejected
    case needsRevision = "needs_revision"
}

struct ReviewNote: Identifiable, Codable {
    let id: UUID
    var reviewerId: UUID
    var note: String
    var createdAt: Date
}

struct CommunityVote: Codable {
    var upvotes: Int
    var downvotes: Int

    var score: Int { upvotes - downvotes }
    var ratio: Double {
        guard upvotes + downvotes > 0 else { return 0 }
        return Double(upvotes) / Double(upvotes + downvotes)
    }
}

struct CulturalEvent: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var category: EventCategory
    var location: EventLocation?
    var isVirtual: Bool
    var virtualMeetingURL: URL?
    var startDate: Date
    var endDate: Date
    var organizer: Contributor
    var attendeeCount: Int
    var relatedArticleIds: [UUID]
    var language: Language
}

enum EventCategory: String, Codable, CaseIterable {
    case workshop
    case lecture
    case exhibition
    case performance
    case festival
    case discussion
    case bookClub = "book_club"
    case languageExchange = "language_exchange"
}

struct EventLocation: Codable {
    var name: String
    var address: String
    var latitude: Double
    var longitude: Double
    var city: String
    var country: String
}
