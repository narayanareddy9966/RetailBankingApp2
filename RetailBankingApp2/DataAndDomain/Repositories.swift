//
//  Repositories.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import Foundation

protocol AuthRepository {
    func login(username: String, password: String) async throws -> AuthSession
}

protocol UserRepository {
    func fetchCustomer() async throws -> User
}

protocol AccountRepository {
    func fetchAccounts() async throws -> [BankAccount]
}

struct LoginUseCase {
    let repository: any AuthRepository

    func execute(username: String, password: String) async throws -> AuthSession {
        try await repository.login(username: username, password: password)
    }
}

struct FetchCustomerProfileUseCase {
    let repository: any UserRepository

    func execute() async throws -> User {
        try await repository.fetchCustomer()
    }
}

