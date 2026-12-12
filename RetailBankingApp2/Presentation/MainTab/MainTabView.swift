//
//  MainTabView.swift
//  RetailBankingApp
//
//  Created by Narayana Reddy on 10/12/26.
//

import SwiftUI

struct MainTabView: View {
    let home: HomeViewModel
    let appState: AppState

    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                NavigationStack { HomeView(viewModel: home) }
            }
            Tab("Payments", systemImage: "arrow.left.arrow.right") {
                NavigationStack { PaymentsView() }
            }
            Tab("Cards", systemImage: "creditcard") {
                NavigationStack { CardsView() }
            }
            Tab("Profile", systemImage: "person.crop.circle") {
                NavigationStack { ProfileView(viewModel: home, appState: appState) }
            }
        }
        .task { await home.loadIfNeeded() }
    }
}

//#Preview {
//    MainTabView()
//}
