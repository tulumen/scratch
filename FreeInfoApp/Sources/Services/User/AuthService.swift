import Foundation
import Combine

// MARK: - Authentication & User Service

@MainActor
final class AuthService: ObservableObject {
    @Published private(set) var currentUser: User?
    @Published private(set) var isAuthenticated = false
    @Published private(set) var isLoading = false

    private let userRepository: UserRepositoryProtocol

    init(userRepository: UserRepositoryProtocol) {
        self.userRepository = userRepository
    }

    func loadCurrentUser() async {
        isLoading = true
        do {
            currentUser = try await userRepository.getCurrentUser()
            isAuthenticated = currentUser != nil && currentUser?.isAnonymous == false
        } catch {
            currentUser = nil
            isAuthenticated = false
        }
        isLoading = false
    }

    func signInWithApple(identityToken: String, authorizationCode: String) async throws {
        isLoading = true
        defer { isLoading = false }

        currentUser = try await userRepository.signIn(
            method: .appleSignIn,
            credentials: [
                "identity_token": identityToken,
                "authorization_code": authorizationCode
            ]
        )
        isAuthenticated = true
    }

    func signInWithEmail(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }

        currentUser = try await userRepository.signIn(
            method: .email,
            credentials: ["email": email, "password": password]
        )
        isAuthenticated = true
    }

    func continueAnonymously() async throws {
        isLoading = true
        defer { isLoading = false }

        currentUser = try await userRepository.signIn(method: .anonymous, credentials: [:])
        isAuthenticated = false
    }

    func signOut() async throws {
        try await userRepository.signOut()
        currentUser = nil
        isAuthenticated = false
    }

    func updateLanguagePreference(_ language: Language) async throws {
        try await userRepository.updatePreferences(language: language, topics: nil)
        await loadCurrentUser()
    }

    func updateTopicPreferences(_ topics: [ContentCategory]) async throws {
        try await userRepository.updatePreferences(language: nil, topics: topics)
        await loadCurrentUser()
    }
}
