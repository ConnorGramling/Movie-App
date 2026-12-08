//
//  UpcomingViewModel.swift
//  Movie App
//
//  Created by Connor on 12/8/26.
//

import Foundation

@Observable
class UpcomingViewModel {
    private(set) var upcomingStatus: FetchStatus = .notStarted
    private(set) var upcomingMovies: [Title] = []
    private let dataFetcher = DataFetcher()

    // loads upcoming movies the first time, then reuses them so switching tabs doesn't reload
    func getUpcomingMovies() async {
        if upcomingMovies.isEmpty {
            upcomingStatus = .fetching      // only show the spinner when actually fetching, stops flicker
            await fetchUpcomingMovies()
        } else {
            upcomingStatus = .success
        }
    }

    // pull to refresh for upcoming, keeps the old list on screen while loading
    func refreshUpcomingMovies() async {
        await fetchUpcomingMovies()
    }

    // fetches upcoming movies and updates upcomingStatus
    private func fetchUpcomingMovies() async {
        do {
            upcomingMovies = try await dataFetcher.fetchTitles(for: "movie", by: "upcoming")
            upcomingStatus = .success
        } catch {
            if error.isCancellation {     // a cancelled load isn't a real failure, keep the list already on screen
                return
            }

            print(error)
            upcomingStatus = .failed(underlyingError: error)
        }
    }
}
