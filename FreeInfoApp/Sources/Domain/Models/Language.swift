import Foundation

// MARK: - Language & Localization Models

struct Language: Codable, Hashable, Identifiable {
    var id: String { code }
    let code: String        // ISO 639-1 (e.g., "en", "ar", "zh")
    let name: String        // English name
    let nativeName: String  // Name in its own script
    let isRTL: Bool
    let script: String      // ISO 15924 script code

    static let english = Language(code: "en", name: "English", nativeName: "English", isRTL: false, script: "Latn")
    static let arabic = Language(code: "ar", name: "Arabic", nativeName: "العربية", isRTL: true, script: "Arab")
    static let spanish = Language(code: "es", name: "Spanish", nativeName: "Español", isRTL: false, script: "Latn")
    static let chinese = Language(code: "zh", name: "Chinese", nativeName: "中文", isRTL: false, script: "Hans")
    static let french = Language(code: "fr", name: "French", nativeName: "Français", isRTL: false, script: "Latn")
    static let hindi = Language(code: "hi", name: "Hindi", nativeName: "हिन्दी", isRTL: false, script: "Deva")
    static let turkish = Language(code: "tr", name: "Turkish", nativeName: "Türkçe", isRTL: false, script: "Latn")
    static let russian = Language(code: "ru", name: "Russian", nativeName: "Русский", isRTL: false, script: "Cyrl")
    static let portuguese = Language(code: "pt", name: "Portuguese", nativeName: "Português", isRTL: false, script: "Latn")
    static let swahili = Language(code: "sw", name: "Swahili", nativeName: "Kiswahili", isRTL: false, script: "Latn")

    static let supported: [Language] = [
        .english, .arabic, .spanish, .chinese, .french,
        .hindi, .turkish, .russian, .portuguese, .swahili
    ]
}

struct TranslationRequest: Identifiable, Codable {
    let id: UUID
    var articleId: UUID
    var sourceLanguage: Language
    var targetLanguage: Language
    var status: TranslationStatus
    var assignedTranslator: Contributor?
    var aiTranslation: String?
    var humanReviewedTranslation: String?
    var createdAt: Date
    var completedAt: Date?
}

enum TranslationStatus: String, Codable {
    case requested
    case aiTranslated = "ai_translated"
    case inHumanReview = "in_human_review"
    case completed
    case rejected
}
