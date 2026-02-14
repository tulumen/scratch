import Foundation

// MARK: - App Error Types

enum AppError: Error, LocalizedError {
    case authenticationRequired
    case contentNotFound
    case networkUnavailable
    case serverError(statusCode: Int, message: String)
    case decodingError(Error)
    case storageError(Error)
    case syncConflict(localVersion: Int, serverVersion: Int)
    case downloadFailed(articleId: UUID)
    case translationUnavailable(language: Language)
    case rateLimitExceeded
    case contentTooLarge(maxSizeBytes: Int64)
    case invalidInput(field: String, reason: String)
    case unauthorized
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .authenticationRequired:
            return "Please sign in to continue."
        case .contentNotFound:
            return "The requested content could not be found."
        case .networkUnavailable:
            return "No internet connection. Some features may be limited."
        case .serverError(let code, let message):
            return "Server error (\(code)): \(message)"
        case .decodingError:
            return "Failed to process server response."
        case .storageError:
            return "Failed to save data locally."
        case .syncConflict:
            return "A newer version exists. Please refresh and try again."
        case .downloadFailed:
            return "Download failed. Please try again."
        case .translationUnavailable(let language):
            return "Translation to \(language.name) is not yet available."
        case .rateLimitExceeded:
            return "Too many requests. Please wait a moment."
        case .contentTooLarge(let maxSize):
            return "Content exceeds the maximum size of \(ByteCountFormatter.string(fromByteCount: maxSize, countStyle: .file))."
        case .invalidInput(let field, let reason):
            return "\(field): \(reason)"
        case .unauthorized:
            return "You don't have permission to perform this action."
        case .unknown:
            return "An unexpected error occurred."
        }
    }

    var isRetryable: Bool {
        switch self {
        case .networkUnavailable, .serverError, .downloadFailed, .rateLimitExceeded:
            return true
        default:
            return false
        }
    }
}
