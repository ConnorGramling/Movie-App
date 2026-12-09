//
//  Constants.swift
//  Movie App
//
//  Created by Connor on 10/7/26.
//

import Foundation

struct Constants {

    // Tab and button strings
    static let homeString = "Home"
    static let upcomingString = "Upcoming"
    static let searchString = "Search"
    static let downloadString = "Download"
    static let playString = "Play"

    // Home section headers
    static let trendingMovieString = "Trending Movies"
    static let trendingTVString = "Trending TV"
    static let topRatedMovieString = "Top Rated Movies"
    static let topRatedTVString = "Top Rated TV"

    // Search strings
    static let movieSearchString = "Movie Search"
    static let tvSearchString = "TV Search"
    static let moviePlaceHolderString = "Search for a Movie"
    static let tvPlaceHolderString = "Search for a TV Show"

    // Download strings
    static let downloadedString = "Download Complete"
    static let noDownloadsString = "No Downloads"

    // Icons (SF Symbols)
    static let homeIconString = "house"
    static let upcomingIconString = "play.circle"
    static let searchIconString = "magnifyingglass"
    static let downloadIconString = "arrow.down.to.line"
    static let tvIconString = "tv"
    static let movieIconString = "movieclapper"
    static let posterFallbackIconString = "film"
    static let deleteIconString = "trash"

    // URLs
    static let posterURLStart = "https://image.tmdb.org/t/p/w500"
}

// YouTube search URL pieces
enum YoutubeURLStrings: String {
    case trailer = "trailer"
    case queryShorten = "q"
    case space = " "
    case key = "key"
}
