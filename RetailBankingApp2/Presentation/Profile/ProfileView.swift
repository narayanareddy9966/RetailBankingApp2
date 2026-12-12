//
//  ProfileView.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import SwiftUI

struct ProfileView: View {
    let viewModel: HomeViewModel
    let appState: AppState

    var body: some View {
        List {
            if let customer = viewModel.customer {
                Section("Customer details") {
                    LabeledContent("Name", value: customer.name)
                    LabeledContent("Username", value: customer.username)
                    LabeledContent("Email", value: customer.email)
                    LabeledContent("Phone", value: customer.phone)
                    LabeledContent("Address", value: customer.address)
                    LabeledContent("Company", value: customer.company)
                }
            } else if viewModel.isLoading {
                ProgressView("Loading profile")
            } else if viewModel.hasError {
                Section {
                    Text("We couldn’t load your profile.")
                    Button("Retry") { Task { await viewModel.refresh() } }
                }
            }
            Section {
                Button("Log out", role: .destructive) { appState.logout() }
            }
        }
        .navigationTitle("Profile")
    }
}


//#Preview {
//    ProfileView()
//}
