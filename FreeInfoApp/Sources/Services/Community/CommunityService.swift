import Foundation
import Combine

// MARK: - Community Service (discussions, contributions, events)

@MainActor
final class CommunityService: ObservableObject {
    @Published private(set) var discussions: [Discussion] = []
    @Published private(set) var events: [CulturalEvent] = []
    @Published private(set) var pendingSubmissions: [ContentSubmission] = []
    @Published private(set) var isLoading = false

    private let communityRepository: CommunityRepositoryProtocol
    private let submitContributionUseCase: SubmitContributionUseCase
    private let postDiscussionUseCase: PostDiscussionUseCase

    init(
        communityRepository: CommunityRepositoryProtocol,
        submitContributionUseCase: SubmitContributionUseCase,
        postDiscussionUseCase: PostDiscussionUseCase
    ) {
        self.communityRepository = communityRepository
        self.submitContributionUseCase = submitContributionUseCase
        self.postDiscussionUseCase = postDiscussionUseCase
    }

    // MARK: - Discussions

    func loadDiscussions(for articleId: UUID, page: Int = 1) async {
        isLoading = true
        do {
            discussions = try await communityRepository.fetchDiscussions(articleId: articleId, page: page)
        } catch {
            discussions = []
        }
        isLoading = false
    }

    func postDiscussion(articleId: UUID, title: String, body: String) async throws -> Discussion {
        try await postDiscussionUseCase.execute(articleId: articleId, title: title, body: body)
    }

    func replyToDiscussion(discussionId: UUID, body: String) async throws -> DiscussionReply {
        try await communityRepository.replyToDiscussion(discussionId: discussionId, body: body)
    }

    func voteOnDiscussion(discussionId: UUID, isUpvote: Bool) async {
        try? await communityRepository.voteOnDiscussion(discussionId: discussionId, isUpvote: isUpvote)
    }

    // MARK: - Content Contributions

    func submitContribution(
        title: String,
        body: String,
        category: ContentCategory,
        tags: [String],
        license: CreativeCommonsLicense,
        language: Language,
        attachments: [MediaAttachment]
    ) async throws -> ContentSubmission {
        try await submitContributionUseCase.execute(
            title: title,
            body: body,
            category: category,
            tags: tags,
            license: license,
            language: language,
            attachments: attachments
        )
    }

    func loadPendingSubmissions(page: Int = 1) async {
        do {
            pendingSubmissions = try await communityRepository.fetchPendingSubmissions(page: page)
        } catch {
            pendingSubmissions = []
        }
    }

    func voteOnSubmission(submissionId: UUID, isUpvote: Bool) async {
        try? await communityRepository.voteOnSubmission(submissionId: submissionId, isUpvote: isUpvote)
    }

    // MARK: - Events

    func loadEvents(city: String? = nil, language: Language? = nil, page: Int = 1) async {
        isLoading = true
        do {
            events = try await communityRepository.fetchEvents(city: city, language: language, page: page)
        } catch {
            events = []
        }
        isLoading = false
    }

    func createEvent(_ event: CulturalEvent) async throws -> CulturalEvent {
        try await communityRepository.createEvent(event)
    }
}
