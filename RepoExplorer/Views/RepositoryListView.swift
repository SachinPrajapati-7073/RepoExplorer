//
//  RepositoryListView.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import SwiftUI

struct RepositoryListView: View {

    @Bindable var viewModel: SearchViewModel

    var body: some View {
        List {
            
            Section {
                ForEach(viewModel.repositories) { repo in
                    // Navigate List to DetailsPage
                    NavigationLink(destination: RepositoryDetailView(repository: repo)) {
                        RepositoryRowView(repository: repo)
                    }
                    // Pagination trigger (+20)
                    .onAppear {
                        if repo.id == viewModel.repositories.last?.id {
                            viewModel.loadNextPage()
                        }
                    }
                }
            } header: {
                resultCountHeader // show total (repositories) counts
            } footer: {
                paginationFooter // Spinner during pagination OR "All results loaded"
            }
        }
        .listStyle(.plain)
        // Append animation when pagination append new item/data
        .animation(.default, value: viewModel.repositories.count)
    }

    // Header (Count View)
    @ViewBuilder
    private var resultCountHeader: some View {
        if viewModel.totalCount > 0 {
            Text("\(viewModel.totalCount.formatted()) repositories found")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .textCase(nil)
        }
    }

    // MARK: - Pagination Footer
    @ViewBuilder
    private var paginationFooter: some View {
        if viewModel.isLoading && !viewModel.repositories.isEmpty {
            HStack {
                Spacer()
                ProgressView()
                    .padding()
                Spacer()
            }
        } else if !viewModel.hasMorePages && !viewModel.repositories.isEmpty {
            Text("All results loaded")
                .font(.footnote)
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
    }
}

// MARK: - RepositoryRowView
struct RepositoryRowView: View {

    let repository: Repository

    var body: some View {
        HStack(alignment: .top, spacing: 12) {

            // Owner avatar
            CachedAsyncImage(url: repository.avatarURL, size: 44)

            // Text content
            VStack(alignment: .leading, spacing: 4) {

                // Repo full name (owner/repo)
                Text(repository.fullName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)

                // Description
                if let desc = repository.description {
                    Text(desc)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                // Stats row
                HStack(spacing: 12) {
                    StatBadge(icon: "star.fill",   value: repository.formattedStars, color: .yellow)
                    StatBadge(icon: "tuningfork",  value: "\(repository.forksCount)", color: .blue)

                    if let lang = repository.language {
                        StatBadge(icon: "chevron.left.forwardslash.chevron.right",
                                  value: lang,
                                  color: .purple)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - StatBadge View
struct StatBadge: View {
    let icon: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(color)
            Text(value)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}
