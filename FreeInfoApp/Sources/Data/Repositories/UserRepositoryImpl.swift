import Foundation

// MARK: - User Repository Implementation

final class UserRepositoryImpl: UserRepositoryProtocol {
    private let apiClient: APIClient
    private let keychain: KeychainManager

    init(apiClient: APIClient, keychain: KeychainManager) {
        self.apiClient = apiClient
        self.keychain = keychain
    }

    func getCurrentUser() async throws -> User? {
        guard keychain.getAuthToken() != nil else { return nil }
        return try await apiClient.request(APIEndpoint(path: "/api/v1/me"))
    }

    func signIn(method: AuthMethod, credentials: [String: String]) async throws -> User {
        var body = credentials
        body["method"] = method.rawValue

        let response: AuthResponse = try await apiClient.request(
            APIEndpoint(path: "/api/v1/auth/signin", method: .post, body: body)
        )

        keychain.saveAuthToken(response.token)
        apiClient.setAuthToken(response.token)

        return response.user
    }

    func signOut() async throws {
        let _: EmptyResponse = try await apiClient.request(
            APIEndpoint(path: "/api/v1/auth/signout", method: .post)
        )
        keychain.deleteAuthToken()
        apiClient.setAuthToken(nil)
    }

    func updateProfile(_ user: User) async throws -> User {
        try await apiClient.request(
            APIEndpoint(path: "/api/v1/me", method: .put, body: user)
        )
    }

    func updatePreferences(language: Language?, topics: [ContentCategory]?) async throws {
        var body: [String: Any] = [:]
        if let language { body["preferred_language"] = language.code }
        if let topics { body["topic_preferences"] = topics.map(\.rawValue) }

        let _: EmptyResponse = try await apiClient.request(
            APIEndpoint(path: "/api/v1/me/preferences", method: .patch, body: body)
        )
    }

    func fetchContributorProfile(id: UUID) async throws -> Contributor {
        try await apiClient.request(APIEndpoint(path: "/api/v1/contributors/\(id.uuidString)"))
    }

    func fetchTopContributors(limit: Int) async throws -> [Contributor] {
        try await apiClient.request(APIEndpoint(
            path: "/api/v1/contributors/top",
            queryItems: [URLQueryItem(name: "limit", value: "\(limit)")]
        ))
    }
}

// MARK: - Auth Response

private struct AuthResponse: Decodable {
    let user: User
    let token: String
}

// MARK: - Keychain Manager

final class KeychainManager {
    private let service = "com.freeinfo.app"
    private let tokenKey = "auth_token"

    func saveAuthToken(_ token: String) {
        guard let data = token.data(using: .utf8) else { return }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: tokenKey,
            kSecValueData as String: data
        ]

        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }

    func getAuthToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: tokenKey,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess,
              let data = item as? Data,
              let token = String(data: data, encoding: .utf8)
        else {
            return nil
        }
        return token
    }

    func deleteAuthToken() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: tokenKey
        ]
        SecItemDelete(query as CFDictionary)
    }
}
