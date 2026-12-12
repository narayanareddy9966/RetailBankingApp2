//
//  AppState.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class AppState {
    private(set) var session: AuthSession?
    private(set) var home: HomeViewModel?

    private let userRepository: any UserRepository
    private let accountRepository: any AccountRepository

    init(userRepository: any UserRepository, accountRepository: any AccountRepository) {
        self.userRepository = userRepository
        self.accountRepository = accountRepository
    }

    func signIn(_ session: AuthSession) {
        self.session = session
        home = HomeViewModel(profileUseCase: FetchCustomerProfileUseCase(repository: userRepository),
                             accountRepository: accountRepository)
    }

    func logout() {
        home?.invalidate()
        home = nil
        session = nil
    }
}

@MainActor
enum AppDependencies {
    static func makeState() -> AppState {
        AppState(userRepository: RemoteUserRepository(client: APIClient()),
                 accountRepository: MockAccountRepository())
    }

    static func makeLogin(state: AppState) -> LoginViewModel {
        LoginViewModel(useCase: LoginUseCase(repository: MockAuthRepository()), appState: state)
    }
}

