//
//  RetailBankingApp2App.swift
//  RetailBankingApp2
//
//  Created by Narayana Reddy on 12/12/26.
//

import SwiftUI

@main
struct RetailBankingApp2App: App {
    @State private var appState = AppDependencies.makeState()

    var body: some Scene {
        WindowGroup {
            ContentView(appState: appState)
        }
    }
}
