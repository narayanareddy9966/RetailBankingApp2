//
//  RetailBankingApp2Tests.swift
//  RetailBankingApp2Tests
//
//  Created by Narayana Reddy on 12/12/26.
//
import Foundation
import Testing
import XCTest
@testable import RetailBankingApp2

private let sampleUser = User(id: 1, name: "Narayana Reddy", username: "narayana",
                              email: "pnreddy9966@gmail.com", phone: "99962989966",
                              address: "Example address", company: "Nisum")

private struct AuthStub: AuthRepository {
    func login(username: String, password: String) async throws -> AuthSession {
        guard username == "narayana", password == "Reddy9966" else {
            throw BankingError.invalidCredentials
        }
        return AuthSession(username: username)
    }
}

@MainActor
private final class UserStub: UserRepository {
    var calls = 0
    var shouldFail = false
    var continuation: CheckedContinuation<User, any Error>?
    var suspend = false

    func fetchCustomer() async throws -> User {
        calls += 1
        if shouldFail { throw BankingError.invalidResponse }
        if suspend {
            return try await withCheckedThrowingContinuation { continuation = $0 }
        }
        return sampleUser
    }
}

private struct AccountStub: AccountRepository {
    func fetchAccounts() async throws -> [BankAccount] {
        [BankAccount(id: "current", name: "Current Account", maskedNumber: "**** 1234", balance: 5250)]
    }
}

@MainActor
@Suite struct LoginViewModelTests {
    private func makeModel() -> (LoginViewModel, AppState) {
        let state = AppState(userRepository: UserStub(), accountRepository: AccountStub())
        return (LoginViewModel(useCase: LoginUseCase(repository: AuthStub()), appState: state), state)
    }

    @Test func emptyFieldsShowValidation() async {
        let (model, state) = makeModel()
        await model.login()
        #expect(model.error != nil)
        #expect(state.session == nil)
    }

    @Test func invalidCredentialsShowError() async {
        let (model, state) = makeModel()
        model.username = "narayana"
        model.password = "wrong"
        await model.login()
        #expect(model.error != nil)
        #expect(model.password.isEmpty)
        #expect(state.session == nil)
    }

    @Test func validCredentialsAuthenticate() async {
        let (model, state) = makeModel()
        model.username = "narayana"
        model.password = "Reddy9966"
        await model.login()
        #expect(state.session == AuthSession(username: "narayana"))
        #expect(model.password.isEmpty)
        #expect(model.error == nil)
    }
}

@MainActor
@Suite struct HomeViewModelTests {
    private func makeModel(_ users: UserStub) -> HomeViewModel {
        HomeViewModel(profileUseCase: FetchCustomerProfileUseCase(repository: users),
                      accountRepository: AccountStub())
    }

    @Test func loadsCustomerAndAccountsOnlyOnceOnReappearance() async {
        let users = UserStub()
        let model = makeModel(users)
        await model.loadIfNeeded()
        await model.loadIfNeeded()
        #expect(model.customer == sampleUser)
        #expect(model.accounts.count == 1)
        #expect(users.calls == 1)
        #expect(!model.hasError)
    }

    @Test func failureAndRetryRecovery() async {
        let users = UserStub()
        users.shouldFail = true
        let model = makeModel(users)
        await model.loadIfNeeded()
        #expect(model.hasError)
        #expect(model.customer == nil)
        users.shouldFail = false
        await model.refresh()
        #expect(!model.hasError)
        #expect(model.customer == sampleUser)
        #expect(users.calls == 2)
    }

    @Test func logoutDiscardsInFlightResult() async {
        let users = UserStub()
        users.suspend = true
        let state = AppState(userRepository: users, accountRepository: AccountStub())
        state.signIn(AuthSession(username: "narayana"))
        let model = try! #require(state.home)
        let task = Task { await model.loadIfNeeded() }
        while users.continuation == nil { await Task.yield() }
        state.logout()
        users.continuation?.resume(returning: sampleUser)
        await task.value
        #expect(state.session == nil)
        #expect(state.home == nil)
        #expect(model.customer == nil)
        #expect(model.accounts.isEmpty)
    }
}


private final class StubURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        do {
            guard let handler = Self.handler else {
                throw URLError(.unknown)
            }
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
