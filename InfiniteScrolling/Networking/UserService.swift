//
//  UserServiceProtocol.swift
//  InfiniteScrolling
//

import Foundation

protocol UserServiceProtocol {
    func fetchUsers(page: Int, pageSize: Int) async throws -> [User]
}

enum UserServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case invalidStatusCode(Int)
    case decoding
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The users endpoint is invalid."
        case .invalidResponse:
            return "The server returned an unreadable response."
        case .invalidStatusCode(let statusCode):
            return "The server responded with status code \(statusCode)."
        case .decoding:
            return "Unable to parse the users returned by the server."
        }
    }
}

struct UserService: UserServiceProtocol {
    private let seed = "swiftui-infinite-scroll"
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }
    
    func fetchUsers(page: Int, pageSize: Int) async throws -> [User] {
        let request = try makeRequest(page: page, pageSize: pageSize)
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw UserServiceError.invalidResponse
        }
        
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw UserServiceError.invalidStatusCode(httpResponse.statusCode)
        }
        
        do {
            let decodedResponse = try decoder.decode(UserResponse.self, from: data)
            return decodedResponse.results
        } catch {
            throw UserServiceError.decoding
        }
    }
    
    private func makeRequest(page: Int, pageSize: Int) throws -> URLRequest {
        var components = URLComponents(string: "https://randomuser.me/api")
        components?.queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "results", value: String(pageSize)),
            URLQueryItem(name: "seed", value: seed)
        ]
        
        guard let url = components?.url else {
            throw UserServiceError.invalidURL
        }
        
        return URLRequest(url: url)
    }
}
