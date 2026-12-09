//
//  HomeViewModel.swift
//  Movie App
//
//  Created by Connor on 12/8/26.
//

import Foundation

@Observable
class HomeViewModel {
    private(set) var homeStatus: FetchStatus = .notStarted
    private(set) var trendingMovies: [Title] = []
    private(set) var trendingTV: [Title] = []
    private(set) var topRatedMovies: [Title] = []
    private(set) var topRatedTV: [Title] = []
    private(set) var heroTitle: Title?     // nil until trending movies load, home hides the hero section until then
    private let dataFetcher = DataFetcher()

    // loads home titles the first time, then reuses them so switching tabs doesn't reload
    func getTitles() async {
        if trendingMovies.isEmpty {     // prevents page reset, used when data does not change too often
            homeStatus = .fetching      // only show the spinner when actually fetching, stops flicker
            await fetchHomeTitles()
        } else {
            homeStatus = .success
        }
    }

    // pull to refresh, gets fresh titles and a new hero title
    func refreshTitles() async {
        await fetchHomeTitles()     // no .fetching here, refreshable shows its own spinner and keeps old titles on screen
    }

    // fetches all 4 home lists at once and picks a random hero title
    private func fetchHomeTitles() async {
        do {
            async let tMovies = dataFetcher.fetchTitles(for: "movie", by: "trending")
            async let tTV = dataFetcher.fetchTitles(for: "tv", by: "trending")
            async let tRMovies = dataFetcher.fetchTitles(for: "movie", by: "top_rated")
            async let tRTV = dataFetcher.fetchTitles(for: "tv", by: "top_rated")

            // set all 4 at once after they all finish, so a cancel can't leave some lists updated and some empty
            (trendingMovies, trendingTV, topRatedMovies, topRatedTV) = try await (tMovies, tTV, tRMovies, tRTV)

            if let title = trendingMovies.randomElement() {
                heroTitle = title
            }
            homeStatus = .success
        } catch {
            if error.isCancellation {     // a cancelled load isn't a real failure, keep the titles already on screen
                return
            }

            print(error)
            homeStatus = .failed(underlyingError: error)
        }
    }
}
