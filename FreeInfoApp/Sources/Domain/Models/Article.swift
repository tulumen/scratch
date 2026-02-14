import Foundation

// MARK: - Content Models

struct Article: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var body: String
    var summary: String
    var author: Contributor
    var category: ContentCategory
    var tags: [String]
    var license: CreativeCommonsLicense
    var language: Language
    var availableTranslations: [Language]
    var mediaAttachments: [MediaAttachment]
    var status: EditorialStatus
    var readingTimeMinutes: Int
    var createdAt: Date
    var updatedAt: Date
    var version: Int
}

struct MediaAttachment: Identifiable, Codable, Hashable {
    let id: UUID
    var type: MediaType
    var url: URL
    var localPath: String?
    var caption: String?
    var altText: String?
    var sizeBytes: Int64

    enum MediaType: String, Codable {
        case image
        case audio
        case video
        case pdf
        case document
    }
}

enum ContentCategory: String, Codable, CaseIterable {
    case history
    case science
    case art
    case language
    case localCulture = "local_culture"
    case philosophy
    case literature
    case music
    case technology
    case education

    var displayName: String {
        switch self {
        case .localCulture: return "Local Culture"
        default: return rawValue.capitalized
        }
    }

    var systemImageName: String {
        switch self {
        case .history: return "clock.arrow.circlepath"
        case .science: return "atom"
        case .art: return "paintpalette"
        case .language: return "character.book.closed"
        case .localCulture: return "globe.americas"
        case .philosophy: return "brain.head.profile"
        case .literature: return "book"
        case .music: return "music.note"
        case .technology: return "cpu"
        case .education: return "graduationcap"
        }
    }
}

enum EditorialStatus: String, Codable {
    case draft
    case inReview = "in_review"
    case published
    case archived
}

enum CreativeCommonsLicense: String, Codable {
    case ccBy = "CC-BY-4.0"
    case ccBySa = "CC-BY-SA-4.0"
    case ccByNc = "CC-BY-NC-4.0"
    case ccByNcSa = "CC-BY-NC-SA-4.0"
    case cc0 = "CC0-1.0"
    case publicDomain = "Public Domain"

    var displayName: String {
        switch self {
        case .ccBy: return "CC BY 4.0"
        case .ccBySa: return "CC BY-SA 4.0"
        case .ccByNc: return "CC BY-NC 4.0"
        case .ccByNcSa: return "CC BY-NC-SA 4.0"
        case .cc0: return "CC0 1.0 Universal"
        case .publicDomain: return "Public Domain"
        }
    }
}
