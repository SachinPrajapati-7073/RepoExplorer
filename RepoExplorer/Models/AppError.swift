//
//  AppError.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

import Foundation

enum AppError: LocalizedError, Sendable {
    
    case networkUnavailable
    case httpError(statusCode: Int)
    case decodingFailed(underlying: String)
    case rateLimitExceeded
    case emptyQuery
    case unknown(underlying: String)
    
    var errorDescription: String? {
        switch self {
        case .networkUnavailable:
            return "No internet connection. Please check your network and try again."
        case .httpError(let code):
            return "Server returned an error (HTTP \(code)). Please try again later."
        case .decodingFailed(let msg):
            return "Failed to read server response. (\(msg))"
        case .rateLimitExceeded:
            return "GitHub rate limit exceeded. Please wait a minute and try again."
        case .emptyQuery:
            return "Please enter a search term."
        case .unknown(let msg):
            return "An unexpected error occurred. (\(msg))"
        }
    }
    
    var title: String {
        switch self {
        case .networkUnavailable:   return "No Connection"
        case .httpError:            return "Server Error"
        case .decodingFailed:       return "Data Error"
        case .rateLimitExceeded:    return "Rate Limit"
        case .emptyQuery:           return "Empty Search"
        case .unknown:              return "Error"
        }
    }
}
