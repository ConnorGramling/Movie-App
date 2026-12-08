//
//  ViewModel.swift
//  Movie App
//
//  Created by Connor on 10/21/26.
//

import Foundation

@Observable
class ViewModel {
    enum FetchStatus {
        case notStarted
        case fetching
        case success
        case failed(underlyingError: Error)
    }
    private(set) var homeStatus: FetchStatus = .notStarted
    private(set) var videoIdStatus: FetchStatus = .notStarted
    private(set) var upcomingStatus: FetchStatus = .notStarted
    
    private let dataFetcher = DataFetcher()
    var trendingMovies: [Title] = []
    var trendingTV: [Title] = []
    var topRatedMovies: [Title] = []
    var topRatedTV: [Title] = []
    var upcomingMovies: [Title] = []
    var heroTitle = Title.previewTitles[0]
    var videoId = ""
    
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
            if isCancellation(error) {     // a cancelled load isn't a real failure, keep the titles already on screen
                return
            }

            print(error)
            homeStatus = .failed(underlyingError: error)
        }
    }

    // true when a fetch was cancelled (left the screen or refresh restarted) instead of actually failing
    private func isCancellation(_ error: Error) -> Bool {
        error is CancellationError || (error as? URLError)?.code == .cancelled
    }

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
            if isCancellation(error) {     // a cancelled load isn't a real failure, keep the list already on screen
                return
            }

            print(error)
            upcomingStatus = .failed(underlyingError: error)
        }
    }
}
