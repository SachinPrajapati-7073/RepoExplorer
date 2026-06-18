//
//  Repository.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import Foundation

// MARK: - Repository Response Model
struct Repository: Identifiable, Decodable, Sendable, Hashable {
    
    let id: Int
    let name: String
    let fullName: String
    let description: String?
    let stargazersCount: Int
    let forksCount: Int
    let openIssuesCount: Int
    let watchersCount: Int
    let language: String?
    let htmlUrl: String
    let topics: [String]
    let license: License?
    let owner: Owner
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case fullName        = "full_name"
        case description
        case stargazersCount = "stargazers_count"
        case forksCount      = "forks_count"
        case openIssuesCount = "open_issues_count"
        case watchersCount   = "watchers_count"
        case language
        case htmlUrl         = "html_url"
        case topics
        case license
        case owner
        case updatedAt       = "updated_at"
    }
}

// MARK: - Owner
struct Owner: Decodable, Sendable, Hashable {
    let login: String
    let avatarUrl: String
    
    enum CodingKeys: String, CodingKey {
        case login
        case avatarUrl = "avatar_url"
    }
}

// MARK: - License
struct License: Decodable, Sendable, Hashable {
    let name: String
}

// MARK: - SearchResponse
struct SearchResponse: Decodable, Sendable {
    let totalCount: Int
    let incompleteResults: Bool
    let items: [Repository]
    
    enum CodingKeys: String, CodingKey {
        case totalCount       = "total_count"
        case incompleteResults = "incomplete_results"
        case items
    }
}

// MARK: - Convenience Helpers
extension Repository {
    
    var formattedStars: String {
        if stargazersCount >= 1_000 {
            let k = Double(stargazersCount) / 1_000
            return String(format: "%.1fk", k)
        }
        return "\(stargazersCount)"
    }
    var avatarURL: URL? { URL(string: owner.avatarUrl) }
    var repoURL: URL? { URL(string: htmlUrl) }
    var updatedAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: updatedAt, relativeTo: .now)
    }
}



