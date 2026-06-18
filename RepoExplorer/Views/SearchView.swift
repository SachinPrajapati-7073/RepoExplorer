//
//  SearchView.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import SwiftUI

struct SearchView: View {
    
    @Bindable var viewModel: SearchViewModel
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                // Search Bar
                SearchBarView(
                    query: $viewModel.query,
                    isFocused: $isSearchFocused,
                    onCommit: { viewModel.commitSearch() },
                    onClear:  { viewModel.clearResults() }
                )
                .padding(.horizontal)
                .padding(.vertical, 8)

                Divider()

                ZStack {
                    if isSearchFocused && viewModel.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        HistoryListView(viewModel: viewModel)
                            .transition(.opacity)
                    }

                    else {
                        switch viewModelState {
                        case .idle: // No search has been run yet
                            IdleStateView()

                        case .loading: // Load the Request
                            LoadingView()

                        case .error(let err): // Handle Error State and show Error View
                            ErrorStateView(error: err) {
                                viewModel.commitSearch()
                            }

                        case .results:
                            RepositoryListView(viewModel: viewModel) // Show Response Data
                        }
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: isSearchFocused) // ApplyAnimtion the history results transition for better UI
            }
            .navigationTitle("RepoExplorer")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { // Done Button click Dissmiss the Keyboard
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isSearchFocused = false }
                }
            }
        }
    }

    // Derived State
    private enum ViewModelState {
        case idle, loading, error(AppError), results
    }

    private var viewModelState: ViewModelState {
        if viewModel.isLoading && viewModel.repositories.isEmpty { return .loading }
        if let err = viewModel.error { return .error(err) }
        if !viewModel.repositories.isEmpty { return .results }
        return .idle
    }
}

// MARK: - Subviews
// Search Bar
struct SearchBarView: View {
    @Binding var query: String
    var isFocused: FocusState<Bool>.Binding
    var onCommit: () -> Void
    var onClear: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search repositories…", text: $query)
                .focused(isFocused)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .submitLabel(.search)
                .onSubmit(onCommit)

            if !query.isEmpty {
                Button {
                    query = ""
                    onClear()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(10)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }
}

// Idle State View (First time this view show)
struct IdleStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "magnifyingglass.circle")
                .font(.system(size: 64))
                .foregroundStyle(.quaternary)
            Text("Search GitHub")
                .font(.title2.weight(.semibold))
                .foregroundStyle(.primary)
            Text("Type a topic, language, or library name\nto find open-source projects.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .font(.subheadline)
            Spacer()
        }
        .padding()
    }
}

// - Loading View (the first page of results is loading (not in pagination))
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            ProgressView()
                .scaleEffect(1.5)
            Text("Searching…")
                .foregroundStyle(.secondary)
                .font(.subheadline)
            Spacer()
        }
    }
}

// - Error State View (If Time time/data is not found so this view is appear)
struct ErrorStateView: View {
    let error: AppError
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 52))
                .foregroundStyle(.orange)
            Text(error.title) // "Rate Limit"
                .font(.title3.weight(.semibold))
            Text(error.errorDescription ?? "Unknown error")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .font(.subheadline)
                .padding(.horizontal, 32)
            Button("Try Again", action: retry)
                .buttonStyle(.borderedProminent)
            Spacer()
        }
        .padding()
    }
}
