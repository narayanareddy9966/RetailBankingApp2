//
//  RepositoryImplementations.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import Foundation


struct MockAuthRepository: AuthRepository {
    func login(username: String, password: String) async throws -> AuthSession {
        guard username == "testuser", password == "Password123." else {
            throw BankingError.invalidCredentials
        }
        return AuthSession(username: username)
    }
}

struct RemoteUserRepository: UserRepository {
    let client: any APIClientProtocol

    func fetchCustomer() async throws -> User {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/users") else {
            throw BankingError.invalidResponse
        }
        let users = try await client.request(URLRequest(url: url), as: [UserDTO].self)
        guard let user = users.first else { throw BankingError.noCustomer }
        return user.toDomain()
    }
}

struct MockAccountRepository: AccountRepository {
    func fetchAccounts() async throws -> [BankAccount] {
        [
            BankAccount(id: "current", name: "Current Account", maskedNumber: "**** 1234", balance: 5250),
            BankAccount(id: "savings", name: "Savings Account", maskedNumber: "**** 5678", balance: 12750),
            BankAccount(id: "credit", name: "Credit Card", maskedNumber: "**** 9012", balance: 1200)
        ]
    }
}

