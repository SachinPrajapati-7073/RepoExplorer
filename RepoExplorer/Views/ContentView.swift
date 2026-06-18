//
//  ContentView.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import SwiftUI

struct ContentView: View {
    
    @Environment(\.networkService) private var networkService
    @Environment(\.historyService)  private var historyService
    
    @State private var viewModel: SearchViewModel?
    
    var body: some View {
        Group {
            if let vm = viewModel {
                SearchView(viewModel: vm)
            } else {
                ProgressView()
            }
        }
        .task {
            // Build the ViewModel once, on the main actor.
            viewModel = SearchViewModel(
                networkService: networkService,
                historyService: historyService
            )
        }
    }
}


#Preview {
    ContentView()
}
