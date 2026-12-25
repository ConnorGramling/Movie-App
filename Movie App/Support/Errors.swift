//
//  Errors.swift
//  Movie App
//
//  Created by Connor on 10/18/26.
//

import Foundation

enum APIConfigError: Error, LocalizedError {
    case fileNotFound
    case dataLoadingFailed(underlyingError: Error)
    case decodingFailed(underlyingError: Error)
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "API configuration file not found."
        case .dataLoadingFailed(underlyingError: let error):
            return "Failed to load data from API configuration file: \(error.localizedDescription)."
        case .decodingFailed(underlyingError: let error):
            return "Failed to decode API configuration: \(error.localizedDescription)."
        }
    }
}

enum NetworkError: Error, LocalizedError {
    case badStatusCode(statusCode: Int)     // server answered but not with 200 OK
    case missingConfig
    case urlBuildFailed
    case noTrailerFound     // tmdb has no youtube trailer or teaser for the title

    var errorDescription: String? {
        switch self {
            case .badStatusCode(statusCode: let statusCode):
                return "Server returned an error (code \(statusCode))."
            case .missingConfig:
                return "Missing API Configuration."
            case .urlBuildFailed:
                return "Failed to build URL."
            case .noTrailerFound:
                return "No trailer available."
        }
    }
}

enum ChatError: Error, LocalizedError {
    case badKey     // wrong or expired, the expiration date is in PRIVATE_NOTES.md
    case noReply    // reply was cut off or declined

    var errorDescription: String? {
        switch self {
            case .badKey:
                return "The chat key is invalid or expired."
            case .noReply:
                return "Couldn't come up with a reply."
        }
    }
}

enum DataStoreError: Error, LocalizedError {
    case saveFailed(underlyingError: Error)
    case deleteFailed(underlyingError: Error)
    
    var errorDescription: String? {
        switch self {
            case .saveFailed(underlyingError: let error):
                return "Failed to save title: \(error.localizedDescription)."
            case .deleteFailed(underlyingError: let error):
                return "Failed to remove saved title: \(error.localizedDescription)."
        }
    }
}

extension Error {
    // true when a fetch was cancelled (left the screen, refresh or search restarted) instead of actually failing
    var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }
}
