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

    // fetches the youtube trailer id for a title and updates videoIdStatus
    func getVideoID(for title: String) async {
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
