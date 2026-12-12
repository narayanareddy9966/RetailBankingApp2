//
//  Models.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import Foundation

struct User: Equatable, Sendable {
    let id: Int
    let name: String
    let username: String
    let email: String
    let phone: String
    let address: String
    let company: String
}

struct BankAccount: Identifiable, Equatable, Sendable {
    let id: String
    let name: String
    let maskedNumber: String
    let balance: Decimal
}

struct AuthSession: Equatable, Sendable {
    let username: String
}

enum BankingError: Error {
    case invalidCredentials
    case invalidResponse
    case noCustomer
}

struct UserDTO: Decodable {
    struct Address: Decodable {
        let street: String
        let suite: String
        let city: String
        let zipcode: String
    }

    struct Company: Decodable {
        let name: String
    }

    let id: Int
    let name: String
    let username: String
    let email: String
    let phone: String
    let address: Address
    let company: Company

    func toDomain() -> User {
        User(id: id, name: name, username: username, email: email, phone: phone,
             address: [address.suite, address.street, address.city, address.zipcode].joined(separator: ", "),
             company: company.name)
    }
}
