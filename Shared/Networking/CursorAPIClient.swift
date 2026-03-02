import Foundation

protocol CursorAPIClientProtocol: Sendable {
    func send<T: Decodable>(_ endpoint: CursorEndpoint) async throws -> T
    func sendEmpty(_ endpoint: CursorEndpoint) async throws
}

final class CursorAPIClient: CursorAPIClientProtocol, @unchecked Sendable {
    private let baseURL: URL
    private let session: URLSession
    private let keychainService: KeychainServiceProtocol

    init(
        baseURL: URL = Constants.apiBaseURL,
        session: URLSession = .shared,
        keychainService: KeychainServiceProtocol
    ) {
        self.baseURL = baseURL
        self.session = session
        self.keychainService = keychainService
    }

    func send<T: Decodable>(_ endpoint: CursorEndpoint) async throws -> T {
        let (data, _) = try await performRequest(endpoint)
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    func sendEmpty(_ endpoint: CursorEndpoint) async throws {
        let _ = try await performRequest(endpoint)
    }

    // MARK: - Private

    private func performRequest(_ endpoint: CursorEndpoint) async throws -> (Data, HTTPURLResponse) {
        guard let apiKey = keychainService.retrieveAPIKey() else {
            throw APIError.notAuthenticated
        }

        var components = URLComponents(
            url: baseURL.appendingPathComponent(endpoint.path),
            resolvingAgainstBaseURL: false
        )!
        components.queryItems = endpoint.queryItems

        guard let url = components.url else {
            throw APIError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Basic Auth: base64("apiKey:")
        let credentials = Data("\(apiKey):".utf8).base64EncodedString()
        request.setValue("Basic \(credentials)", forHTTPHeaderField: "Authorization")

        if let body = endpoint.body {
            request.httpBody = try JSONEncoder().encode(body)
        }

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200..<300:
            return (data, httpResponse)
        case 401:
            throw APIError.notAuthenticated
        case 403:
            throw APIError.forbidden
        case 404:
            throw APIError.notFound
        case 429:
            throw APIError.rateLimited
        default:
            throw APIError.httpError(statusCode: httpResponse.statusCode, data: data)
        }
    }
}

// MARK: - Type-erased Encodable wrapper

private extension JSONEncoder {
    func encode(_ value: any Encodable) throws -> Data {
        try encode(AnyEncodable(value))
    }
}

private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init(_ value: any Encodable) {
        _encode = value.encode
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
