//
//  RepoExplorerApp.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import SwiftUI

@main
struct RepoExplorerApp: App {

    // Handles all GitHub API networking.
    private let networkService = NetworkService()

    // search history from UserDefaults.
    private let historyService = SearchHistoryService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.networkService, networkService)
                .environment(\.historyService, historyService)
        }
    }
}
