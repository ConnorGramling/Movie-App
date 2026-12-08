//
//  FetchStatus.swift
//  Movie App
//
//  Created by Connor on 12/8/26.
//

import Foundation

// loading state shared by every view model, views switch on it to show a spinner, content, or an error
enum FetchStatus {
    case notStarted
    case fetching
    case success
    case failed(underlyingError: Error)
}
