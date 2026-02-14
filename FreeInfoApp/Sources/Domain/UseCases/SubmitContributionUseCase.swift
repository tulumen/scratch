import Foundation

// MARK: - Contribution Use Cases

struct SubmitContributionUseCase {
    private let communityRepository: CommunityRepositoryProtocol
    private let userRepository: UserRepositoryProtocol

    init(communityRepository: CommunityRepositoryProtocol, userRepository: UserRepositoryProtocol) {
        self.communityRepository = communityRepository
        self.userRepository = userRepository
    }

    func execute(title: String, body: String, category: ContentCategory, tags: [String], license: CreativeCommonsLicense, language: Language, attachments: [MediaAttachment]) async throws -> ContentSubmission {
        guard let user = try await userRepository.getCurrentUser(), !user.isAnonymous else {
            throw AppError.authenticationRequired
        }

        let contributor = try await userRepository.fetchContributorProfile(id: user.id)

        let submission = ContentSubmission(
            id: UUID(),
            contributor: contributor,
            title: title,
            body: body,
            category: category,
            tags: tags,
            license: license,
            language: language,
            attachments: attachments,
            moderationStatus: .pending,
            reviewNotes: [],
            communityVotes: CommunityVote(upvotes: 0, downvotes: 0),
            submittedAt: Date()
        )

        return try await communityRepository.submitContent(submission)
    }
}

struct PostDiscussionUseCase {
    private let communityRepository: CommunityRepositoryProtocol
    private let userRepository: UserRepositoryProtocol

    init(communityRepository: CommunityRepositoryProtocol, userRepository: UserRepositoryProtocol) {
        self.communityRepository = communityRepository
        self.userRepository = userRepository
    }

    func execute(articleId: UUID, title: String, body: String) async throws -> Discussion {
        guard let user = try await userRepository.getCurrentUser(), !user.isAnonymous else {
            throw AppError.authenticationRequired
        }
        return try await communityRepository.createDiscussion(articleId: articleId, title: title, body: body)
    }
}
