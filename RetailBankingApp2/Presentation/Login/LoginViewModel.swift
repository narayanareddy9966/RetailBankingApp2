//
//  LoginViewModel.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class LoginViewModel {
    var username = ""
    var password = ""
    private(set) var error: LocalizedStringResource?
    private(set) var isLoading = false
    private let useCase: LoginUseCase
    private let appState: AppState

    init(useCase: LoginUseCase, appState: AppState) {
        self.useCase = useCase
        self.appState = appState
    }

    func login() async {
        guard !isLoading else { return }
        let username = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !username.isEmpty, !password.isEmpty else {
            error = "Enter your username and password."
            password = ""
            return
        }
        let submittedPassword = password
        password = ""
        error = nil
        isLoading = true
        defer { isLoading = false }
        do {
            let session = try await useCase.execute(username: username, password: submittedPassword)
            appState.signIn(session)
        } catch {
            self.error = "Username or password is incorrect."
        }
    }
}

