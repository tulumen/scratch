import Foundation
import Combine

// MARK: - API Client

final class APIClient {
    private let session: URLSession
    private let baseURL: URL
    private let decoder: JSONDecoder
    private var authToken: String?

    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    func setAuthToken(_ token: String?) {
        self.authToken = token
    }

    // MARK: - Generic Request

    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        let urlRequest = try buildRequest(for: endpoint)
        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AppError.unknown(URLError(.badServerResponse))
        }

        switch httpResponse.statusCode {
        case 200...299:
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw AppError.decodingError(error)
            }
        case 401:
            throw AppError.unauthorized
        case 404:
            throw AppError.contentNotFound
        case 429:
            throw AppError.rateLimitExceeded
        case 500...599:
            let message = String(data: data, encoding: .utf8) ?? "Unknown server error"
            throw AppError.serverError(statusCode: httpResponse.statusCode, message: message)
        default:
            let message = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw AppError.serverError(statusCode: httpResponse.statusCode, message: message)
        }
    }

    func requestData(_ endpoint: APIEndpoint) async throws -> Data {
        let urlRequest = try buildRequest(for: endpoint)
        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw AppError.networkUnavailable
        }

        return data
    }

    // MARK: - Request Building

    private func buildRequest(for endpoint: APIEndpoint) throws -> URLRequest {
        var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.path), resolvingAgainstBaseURL: true)
        components?.queryItems = endpoint.queryItems

        guard let url = components?.url else {
            throw AppError.invalidInput(field: "URL", reason: "Could not construct request URL")
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body = endpoint.body {
            let encoder = JSONEncoder()
            encoder.keyEncodingStrategy = .convertToSnakeCase
            encoder.dateEncodingStrategy = .iso8601
            request.httpBody = try encoder.encode(body)
        }

        return request
    }
}

// MARK: - API Endpoint Definition

struct APIEndpoint {
    let path: String
    let method: HTTPMethod
    let queryItems: [URLQueryItem]?
    let body: AnyEncodable?

    init(path: String, method: HTTPMethod = .get, queryItems: [URLQueryItem]? = nil, body: (any Encodable)? = nil) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.body = body.map { AnyEncodable($0) }
    }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

// MARK: - Type-erased Encodable

struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init<T: Encodable>(_ wrapped: T) {
        _encode = wrapped.encode
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}

// MARK: - API Endpoints Catalog

enum ContentEndpoints {
    static func articles(category: String? = nil, language: String? = nil, page: Int, pageSize: Int) -> APIEndpoint {
        var queryItems = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "page_size", value: "\(pageSize)")
        ]
        if let category { queryItems.append(URLQueryItem(name: "category", value: category)) }
        if let language { queryItems.append(URLQueryItem(name: "language", value: language)) }
        return APIEndpoint(path: "/api/v1/articles", queryItems: queryItems)
    }

    static func article(id: UUID) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/articles/\(id.uuidString)")
    }

    static func trending(limit: Int) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/articles/trending", queryItems: [URLQueryItem(name: "limit", value: "\(limit)")])
    }

    static func collections() -> APIEndpoint {
        APIEndpoint(path: "/api/v1/collections/featured")
    }

    static func bookmark(articleId: UUID) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/bookmarks", method: .post, body: ["article_id": articleId.uuidString])
    }

    static func removeBookmark(articleId: UUID) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/bookmarks/\(articleId.uuidString)", method: .delete)
    }
}

enum SearchEndpoints {
    static func search(text: String, category: String? = nil, language: String? = nil, page: Int, pageSize: Int) -> APIEndpoint {
        var queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "page_size", value: "\(pageSize)")
        ]
        if let category { queryItems.append(URLQueryItem(name: "category", value: category)) }
        if let language { queryItems.append(URLQueryItem(name: "language", value: language)) }
        return APIEndpoint(path: "/api/v1/search", queryItems: queryItems)
    }

    static func suggestions(prefix: String) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/search/suggest", queryItems: [URLQueryItem(name: "q", value: prefix)])
    }

    static func recommendations(userId: UUID, limit: Int) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/recommendations", queryItems: [
            URLQueryItem(name: "user_id", value: userId.uuidString),
            URLQueryItem(name: "limit", value: "\(limit)")
        ])
    }
}

enum TranslationEndpoints {
    static func request(articleId: UUID, targetLanguage: String) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/translations/request", method: .post, body: [
            "article_id": articleId.uuidString,
            "target_language": targetLanguage
        ])
    }

    static func fetch(articleId: UUID, language: String) -> APIEndpoint {
        APIEndpoint(path: "/api/v1/articles/\(articleId.uuidString)/translations/\(language)")
    }
}
