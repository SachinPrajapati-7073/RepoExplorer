//
//  SearchHistoryService.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import Foundation
import SwiftUI

// SearchHistoryServiceProtocol
protocol SearchHistoryServiceProtocol: Sendable {
    func load() -> [String]
    func save(_ queries: [String])
}

// SearchHistoryService
final class SearchHistoryService: SearchHistoryServiceProtocol, @unchecked Sendable {

    private enum Constants {
        static let userDefaultsKey = "com.repoexplorer.searchHistory"
        static let maxItems = 20
    }

    // Loads the persisted query list.
    func load() -> [String] {
        UserDefaults.standard.stringArray(forKey: Constants.userDefaultsKey) ?? []
    }

    // Persists the given query list, capping at max items
    func save(_ queries: [String]) {
        let capped = Array(queries.prefix(Constants.maxItems))
        UserDefaults.standard.set(capped, forKey: Constants.userDefaultsKey)
    }
}

// Environment Key
private struct HistoryServiceKey: EnvironmentKey {
    static let defaultValue: any SearchHistoryServiceProtocol = SearchHistoryService()
}

extension EnvironmentValues {
    var historyService: any SearchHistoryServiceProtocol {
        get { self[HistoryServiceKey.self] }
        set { self[HistoryServiceKey.self] = newValue }
    }
}
