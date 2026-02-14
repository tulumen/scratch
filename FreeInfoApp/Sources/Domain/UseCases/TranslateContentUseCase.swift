import Foundation

// MARK: - Translation Use Cases

struct TranslateContentUseCase {
    private let translationRepository: TranslationRepositoryProtocol

    init(translationRepository: TranslationRepositoryProtocol) {
        self.translationRepository = translationRepository
    }

    func requestTranslation(articleId: UUID, targetLanguage: Language) async throws -> TranslationRequest {
        try await translationRepository.requestTranslation(articleId: articleId, targetLanguage: targetLanguage)
    }

    func fetchTranslatedArticle(articleId: UUID, language: Language) async throws -> Article {
        try await translationRepository.fetchTranslation(articleId: articleId, language: language)
    }

    func fetchAvailableLanguages(articleId: UUID) async throws -> [Language] {
        try await translationRepository.fetchAvailableLanguages(articleId: articleId)
    }
}

struct VolunteerTranslationUseCase {
    private let translationRepository: TranslationRepositoryProtocol
    private let userRepository: UserRepositoryProtocol

    init(translationRepository: TranslationRepositoryProtocol, userRepository: UserRepositoryProtocol) {
        self.translationRepository = translationRepository
        self.userRepository = userRepository
    }

    func fetchPendingTranslations(language: Language) async throws -> [TranslationRequest] {
        guard let user = try await userRepository.getCurrentUser(), !user.isAnonymous else {
            throw AppError.authenticationRequired
        }
        return try await translationRepository.fetchPendingTranslations(language: language)
    }

    func submitReview(requestId: UUID, translation: String) async throws {
        guard let user = try await userRepository.getCurrentUser(), !user.isAnonymous else {
            throw AppError.authenticationRequired
        }
        try await translationRepository.submitTranslationReview(requestId: requestId, translation: translation)
    }
}
