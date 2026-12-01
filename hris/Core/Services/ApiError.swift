import Foundation

enum ApiError: LocalizedError {
    case noConnection
    case timedOut
    case unauthorized
    case forbidden
    case notFound
    case serverError
    case server(String)
    case status(Int)
    case generic

    var errorDescription: String? {
        switch self {
        case .noConnection: L10n.Core.errorNoConnection
        case .timedOut: L10n.Core.errorTimeout
        case .unauthorized: L10n.Core.sessionExpired
        case .forbidden: L10n.Core.errorForbidden
        case .notFound: L10n.Core.errorNotFound
        case .serverError: L10n.Core.errorServer
        case .server(let message): message
        case .status(let code): L10n.Core.errorStatus(code)
        case .generic: L10n.Core.errorGeneric
        }
    }
}
