import Foundation

enum NetworkError: Error, Equatable {
    case invalidURL
    case httpError(statusCode: Int)
    case decodingError(String)
    case noData
    case rateLimited
    case unauthorized
}
