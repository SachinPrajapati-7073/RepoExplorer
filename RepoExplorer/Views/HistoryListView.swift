//
//  HistoryListView.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import SwiftUI

struct HistoryListView: View {
    
    @Bindable var viewModel: SearchViewModel
    
    var body: some View {
        List {
            if viewModel.searchHistory.isEmpty {
                // Empty state
                ContentUnavailableView(
                    "No Recent Searches",
                    systemImage: "clock.arrow.circlepath",
                    description: Text("Your recent searches will appear here.")
                )
                .listRowSeparator(.hidden)
            } else {
                // Header row with "Clear All" button
                Section {
                    ForEach(viewModel.searchHistory, id: \.self) { item in
                        Button {
                            viewModel.select(historyItem: item)
                        } label: {
                            HistoryRowView(query: item)
                        }
                        .listRowBackground(Color.clear)
                    }
                    .onDelete { offsets in
                        viewModel.deleteHistory(at: offsets)
                    }
                } header: {
                    HStack {
                        Text("Recent Searches")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button("Clear All") {
                            viewModel.clearHistory()
                        }
                        .font(.footnote)
                        .foregroundStyle(.red)
                    }
                }
            }
        }
        .listStyle(.plain)
    }
}

// MARK: - HistoryRowView
struct HistoryRowView: View {
    let query: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "clock")
                .foregroundStyle(.secondary)
                .frame(width: 20)
            
            Text(query)
                .foregroundStyle(.primary)
            
            Spacer()
            
            Image(systemName: "arrow.up.left")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle()) // makes the whole row tappable
        .padding(.vertical, 2)
    }
}
