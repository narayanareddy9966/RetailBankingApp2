//
//  ContentView.swift
//  RetailBankingApp2
//
//  Created by Narayana Reddy on 12/12/26.
//

import SwiftUI


struct ContentView: View {
    let appState: AppState

    var body: some View {
        Group {
            if let home = appState.home, appState.session != nil {
                MainTabView(home: home, appState: appState)
            } else {
                LoginScreen(appState: appState)
            }
        }
        .tint(.blue)
    }
}

private struct LoginScreen: View {
    @State private var viewModel: LoginViewModel

    init(appState: AppState) {
        _viewModel = State(initialValue: AppDependencies.makeLogin(state: appState))
    }

    var body: some View {
        LoginView(viewModel: viewModel)
    }
}
