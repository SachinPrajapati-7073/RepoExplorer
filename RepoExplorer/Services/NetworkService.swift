//
//  NetworkService.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//


import Foundation
import SwiftUI

// MARK: - NetworkServiceProtocol

protocol NetworkServiceProtocol: Sendable {
    func searchRepositories(query: String, page: Int) async throws -> SearchResponse
}

// NetworkService
final class NetworkService: NetworkServiceProtocol, @unchecked Sendable {

    private enum API {
        static let baseURL = "https://api.github.com"
        static let perPage = 20
    }

    // Session
    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.httpAdditionalHeaders = [
            "Accept":               "application/vnd.github+json",
            "X-GitHub-Api-Version": "2022-11-28",
//            "Authorization":        "YOUR_GITHUB_TOKEN"
            
            // With Authorization, you can make up to 30 search requests per minute using the GitHub Search API. Without Authorization, GitHub treats you as an unauthenticated user, and the limit is reduced to 10 search requests per minute.
            
        ]
        config.timeoutIntervalForRequest  = 15
        config.timeoutIntervalForResource = 30
        return URLSession(configuration: config)
    }()

    // Decoder
    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    // Public API function
    func searchRepositories(query: String, page: Int = 1) async throws -> SearchResponse {

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw AppError.emptyQuery }

        guard var components = URLComponents(string: "\(API.baseURL)/search/repositories") else {
            throw AppError.unknown(underlying: "Failed to build URL")
        }
        components.queryItems = [
            URLQueryItem(name: "q",        value: trimmed),
            URLQueryItem(name: "sort",     value: "stars"),
            URLQueryItem(name: "order",    value: "desc"),
            URLQueryItem(name: "per_page", value: "\(API.perPage)"),
            URLQueryItem(name: "page",     value: "\(page)")
        ]
        guard let url = components.url else {
            throw AppError.unknown(underlying: "Invalid URL components")
        }

        print("REQUEST: \(url.absoluteString)")

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(from: url)
        } catch let urlError as URLError {
            print("NETWORK ERROR: \(urlError.localizedDescription)")
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .cannotFindHost:
                throw AppError.networkUnavailable
            default:
                throw AppError.unknown(underlying: urlError.localizedDescription)
            }
        }

        // 4. HTTP status check
        if let httpResponse = response as? HTTPURLResponse {
            print("HTTP STATUS: \(httpResponse.statusCode)")
            switch httpResponse.statusCode {
            case 200...299:
                break
            case 403:
//                try? await Task.sleep(for: .seconds(60))
                throw AppError.rateLimitExceeded
            default:
                throw AppError.httpError(statusCode: httpResponse.statusCode)
            }
        }

        do {
            let result = try decoder.decode(SearchResponse.self, from: data)
            print("SUCCESS: \(result.items.count) repos decoded (total: \(result.totalCount))")
            return result
        } catch {
            print("DECODE ERROR: \(error)")
            if let raw = String(data: data, encoding: .utf8) {
                print("RAW JSON: \(raw.prefix(500))")
            }
            throw AppError.decodingFailed(underlying: error.localizedDescription)
        }
    }
}

// Environment Key
private struct NetworkServiceKey: EnvironmentKey {
    static let defaultValue: any NetworkServiceProtocol = NetworkService()
}

extension EnvironmentValues {
    var networkService: any NetworkServiceProtocol {
        get { self[NetworkServiceKey.self] }
        set { self[NetworkServiceKey.self] = newValue }
    }
}
