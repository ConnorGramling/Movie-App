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
    case badURLResponse(underlyingError: Error)
    case missingConfig
    case urlBuildFailed
    
    var errorDescription: String? {
        switch self {
            case .badURLResponse(underlyingError: let error):
                return "Failed to parse URL response: \(error.localizedDescription)."
            case .missingConfig:
                return "Missing API Configuration."
            case .urlBuildFailed:
                return "Failed to build URL."
        }
    }
}

enum DataStoreError: Error, LocalizedError {
    case saveFailed(underlyingError: Error)
    case deleteFailed(underlyingError: Error)
    
    var errorDescription: String? {
        switch self {
            case .saveFailed(underlyingError: let error):
                return "Failed to download title: \(error.localizedDescription)."
            case .deleteFailed(underlyingError: let error):
                return "Failed to delete download: \(error.localizedDescription)."
        }
    }
}

extension Error {
    // true when a fetch was cancelled (left the screen, refresh or search restarted) instead of actually failing
    var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }
}
