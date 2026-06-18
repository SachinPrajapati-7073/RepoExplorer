//
//  SearchViewModel.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import Foundation
import Observation
import SwiftUI

// MARK: - SearchViewModel

@Observable
@MainActor
final class SearchViewModel {
    
    var query: String = "" {
        didSet { liveSearch() }
    }
    var repositories: [Repository] = []
    var isLoading: Bool = false
    var error: AppError?
    var searchHistory: [String] = []
    var isSearchFocused: Bool = false
    private(set) var currentPage: Int = 1
    private(set) var hasMorePages: Bool = false
    private(set) var totalCount: Int = 0
    private let networkService: any NetworkServiceProtocol
    private let historyService: any SearchHistoryServiceProtocol
    private var searchTask: Task<Void, Never>?
    private let debounceSeconds: Double = 0.4
    
    // - Init
    init(networkService: any NetworkServiceProtocol, historyService: any SearchHistoryServiceProtocol) {
        self.networkService = networkService
        self.historyService = historyService
        self.searchHistory  = historyService.load()
    }
    
    //Public Actions
    // Called when the user taps the Search button or hits Return.
    func commitSearch() {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        performSearch(query: query, page: 1)
    }
    
    // Called when the user taps a history row.
    func select(historyItem: String) {
        query = historyItem
        commitSearch()
    }
    
    // Removes a single history entry (swipe-to-delete).
    func deleteHistory(at offsets: IndexSet) {
        searchHistory.remove(atOffsets: offsets)
        historyService.save(searchHistory)
    }
    
    // Removes ALL history entries.
    func clearHistory() {
        searchHistory.removeAll()
        historyService.save(searchHistory)
    }
    
    // Loads the next page of results (called when the user scrolls to the bottom).
    func loadNextPage() {
        guard hasMorePages, !isLoading else { return }
        performSearch(query: query, page: currentPage + 1, appending: true)
    }
    
    // Resets state when the search field is cleared.
    func clearResults() {
        searchTask?.cancel()
        repositories = []
        error        = nil
        isLoading    = false
        currentPage  = 1
        hasMorePages = false
        totalCount   = 0
    }
    
    // Private Helpers
    
    // Debounced live search — fires 0.4 s after the user stops typing.
    private func liveSearch() {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            clearResults()
            return
        }
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            guard let self else { return }
            do { try await Task.sleep(for: .seconds(self.debounceSeconds)) }
            catch { return }
            self.performSearch(query: trimmed, page: 1)
        }
    }
    
    // Core search function — always runs on @MainActor.
    private func performSearch(query: String, page: Int, appending: Bool = false) {
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            guard let self else { return }
            
            self.isLoading = true
            if !appending { self.error = nil }
            
            defer { self.isLoading = false }
            
            do {
                let response = try await self.networkService.searchRepositories(
                    query: query,
                    page: page
                )
                try Task.checkCancellation()
                
                self.totalCount   = response.totalCount
                self.currentPage  = page
                self.hasMorePages = response.items.count == 20 // GitHub returns <= 20 per page
                
                if appending {
                    self.repositories.append(contentsOf: response.items)
                } else {
                    self.repositories = response.items
                    self.addToHistory(query)
                }
            } catch is CancellationError {
            } catch let appError as AppError {
                if !appending { self.repositories = [] }
                self.error = appError
            } catch {
                if !appending { self.repositories = [] }
                self.error = .unknown(underlying: error.localizedDescription)
            }
        }
    }
    
    private func addToHistory(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        searchHistory.removeAll { $0.lowercased() == trimmed.lowercased() }
        searchHistory.insert(trimmed, at: 0)
        historyService.save(searchHistory)
    }
}

