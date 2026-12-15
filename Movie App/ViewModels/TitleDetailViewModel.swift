//
//  TitleDetailViewModel.swift
//  Movie App
//
//  Created by Connor on 12/8/26.
//

import Foundation

@Observable
class TitleDetailViewModel {
    private(set) var videoIdStatus: FetchStatus = .notStarted
    private(set) var videoId = ""
    private let dataFetcher = DataFetcher()

    // fetches the title's youtube trailer id from tmdb and updates videoIdStatus
    func getVideoID(for title: Title) async {
        videoIdStatus = .fetching

        do {
            videoId = try await dataFetcher.fetchVideoId(for: title)
            videoIdStatus = .success
        } catch {
            print(error)
            videoIdStatus = .failed(underlyingError: error)
        }
    }
}
