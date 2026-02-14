import Foundation
import Combine

// MARK: - Translation & Localization Service

@MainActor
final class TranslationService: ObservableObject {
    @Published private(set) var availableLanguages: [Language] = []
    @Published private(set) var pendingTranslations: [TranslationRequest] = []
    @Published private(set) var isTranslating = false
    @Published var selectedLanguage: Language = .english

    private let translateUseCase: TranslateContentUseCase
    private let volunteerUseCase: VolunteerTranslationUseCase

    init(translateUseCase: TranslateContentUseCase, volunteerUseCase: VolunteerTranslationUseCase) {
        self.translateUseCase = translateUseCase
        self.volunteerUseCase = volunteerUseCase
    }

    func loadAvailableLanguages(for articleId: UUID) async {
        do {
            availableLanguages = try await translateUseCase.fetchAvailableLanguages(articleId: articleId)
        } catch {
            availableLanguages = []
        }
    }

    func translateArticle(articleId: UUID, to language: Language) async throws -> Article {
        isTranslating = true
        defer { isTranslating = false }
        return try await translateUseCase.fetchTranslatedArticle(articleId: articleId, language: language)
    }

    func requestTranslation(articleId: UUID, targetLanguage: Language) async throws -> TranslationRequest {
        try await translateUseCase.requestTranslation(articleId: articleId, targetLanguage: targetLanguage)
    }

    func loadPendingTranslations(for language: Language) async {
        do {
            pendingTranslations = try await volunteerUseCase.fetchPendingTranslations(language: language)
        } catch {
            pendingTranslations = []
        }
    }

    func submitTranslationReview(requestId: UUID, translation: String) async throws {
        try await volunteerUseCase.submitReview(requestId: requestId, translation: translation)
        // Refresh pending list
        await loadPendingTranslations(for: selectedLanguage)
    }
}
