//
//  HomeViewModel.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class HomeViewModel {
    private(set) var customer: User?
    private(set) var accounts: [BankAccount] = []
    private(set) var isLoading = false
    private(set) var hasError = false
    private let profileUseCase: FetchCustomerProfileUseCase
    private let accountRepository: any AccountRepository
    private var active = true
    private var hasLoaded = false

    init(profileUseCase: FetchCustomerProfileUseCase, accountRepository: any AccountRepository) {
        self.profileUseCase = profileUseCase
        self.accountRepository = accountRepository
    }

    func loadIfNeeded() async {
        guard !hasLoaded else { return }
        await load()
    }

    func refresh() async {
        await load()
    }

    func invalidate() {
        active = false
        customer = nil
        accounts = []
    }

    private func load() async {
        guard active, !isLoading else { return }
        isLoading = true
        hasError = false
        defer { isLoading = false }
        do {
            async let fetchedCustomer = profileUseCase.execute()
            async let fetchedAccounts = accountRepository.fetchAccounts()
            let (customer, accounts) = try await (fetchedCustomer, fetchedAccounts)
            guard active, !Task.isCancelled else { return }
            self.customer = customer
            self.accounts = accounts
            hasLoaded = true
        } catch {
            guard active, !Task.isCancelled else { return }
            hasError = true
        }
    }
}

