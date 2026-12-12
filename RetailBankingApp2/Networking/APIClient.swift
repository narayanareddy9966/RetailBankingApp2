//
//  APIClient.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import Foundation

@MainActor
protocol APIClientProtocol {
    func request<Response: Decodable>(_ request: URLRequest, as type: Response.Type) async throws -> Response
}

struct APIClient: APIClientProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func request<Response: Decodable>(_ request: URLRequest, as type: Response.Type) async throws -> Response {
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode) else {
            throw BankingError.invalidResponse
        }
        return try JSONDecoder().decode(type, from: data)
    }
}

