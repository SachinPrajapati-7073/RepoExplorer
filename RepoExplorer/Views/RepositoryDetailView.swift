//
//  RepositoryDetailView.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import SwiftUI

struct RepositoryDetailView: View {

    let repository: Repository

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Header Card View
                headerCard

                // Stats grid
                statsGrid

                // Topics Section
                if !repository.topics.isEmpty {
                    topicsSection
                }

                // License
                if let license = repository.license {
                    infoRow(icon: "doc.text", label: "License", value: license.name)
                }

                // Last updated
                infoRow(icon: "clock", label: "Last updated", value: repository.updatedAgo)

                // Open Safari
                if let url = repository.repoURL {
                    Link(destination: url) {
                        Label("Open on GitHub", systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.accentColor)
                    .padding(.top, 8)
                }
            }
            .padding()
        }
        .navigationTitle(repository.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header Card View
    private var headerCard: some View {
        HStack(alignment: .center, spacing: 16) {
            CachedAsyncImage(url: repository.avatarURL, size: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text(repository.fullName)
                    .font(.headline)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                if let desc = repository.description {
                    Text(desc)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(4)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Stats Grid
    private var statsGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
            spacing: 12
        ) {
            StatCard(icon: "star.fill",       label: "Stars",   value: repository.formattedStars, color: .yellow)
            StatCard(icon: "tuningfork",       label: "Forks",   value: "\(repository.forksCount)", color: .blue)
            StatCard(icon: "exclamationmark.circle", label: "Issues", value: "\(repository.openIssuesCount)", color: .orange)
        }
    }

    // MARK: - Topics Section View
    private var topicsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Topics")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            FlowLayout(spacing: 8) {
                ForEach(repository.topics, id: \.self) { topic in
                    Text(topic)
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(.blue.opacity(0.12), in: Capsule())
                        .foregroundStyle(.blue)
                }
            }
        }
    }

    // MARK: - Info Row View
    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .frame(width: 20)
                .foregroundStyle(.secondary)
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
        .font(.subheadline)
    }
}

// MARK: - StatCardView
struct StatCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.headline)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - FlowLayout
// Simple wrapping layout for topic tags — no third-party library needed.

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var height: CGFloat = 0
        var x: CGFloat = 0
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > width, x > 0 {
                height += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: width, height: height + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}


