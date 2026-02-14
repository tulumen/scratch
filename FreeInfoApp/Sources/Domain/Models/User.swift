import Foundation

// MARK: - User & Contributor Models

struct User: Identifiable, Codable {
    let id: UUID
    var displayName: String
    var email: String?
    var avatarURL: URL?
    var preferredLanguage: Language
    var topicPreferences: [ContentCategory]
    var accessibilityPreferences: AccessibilityPreferences
    var role: UserRole
    var createdAt: Date

    var isAnonymous: Bool {
        role == .anonymous
    }
}

struct Contributor: Identifiable, Codable, Hashable {
    let id: UUID
    var displayName: String
    var avatarURL: URL?
    var bio: String?
    var reputation: Int
    var articlesPublished: Int
    var translationsCompleted: Int
    var languages: [Language]
    var joinedAt: Date
}

enum UserRole: String, Codable {
    case anonymous
    case reader
    case contributor
    case translator
    case editor
    case moderator
    case admin
}

struct AccessibilityPreferences: Codable {
    var preferredFontSize: FontSizePreference
    var highContrastEnabled: Bool
    var reduceMotionEnabled: Bool
    var voiceOverOptimized: Bool

    static let `default` = AccessibilityPreferences(
        preferredFontSize: .medium,
        highContrastEnabled: false,
        reduceMotionEnabled: false,
        voiceOverOptimized: false
    )
}

enum FontSizePreference: String, Codable, CaseIterable {
    case small
    case medium
    case large
    case extraLarge

    var scaleFactor: CGFloat {
        switch self {
        case .small: return 0.85
        case .medium: return 1.0
        case .large: return 1.25
        case .extraLarge: return 1.5
        }
    }
}

struct ReadingHistory: Identifiable, Codable {
    let id: UUID
    var articleId: UUID
    var userId: UUID
    var lastReadAt: Date
    var progressPercentage: Double
    var isBookmarked: Bool
}

struct Bookmark: Identifiable, Codable {
    let id: UUID
    var articleId: UUID
    var userId: UUID
    var note: String?
    var createdAt: Date
}

enum AuthMethod: String, Codable {
    case appleSignIn = "apple"
    case email
    case anonymous
}
