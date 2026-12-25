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
    static let chatTabString = "AI Picks"
    static let searchString = "Search"
    static let saveString = "Save"
    static let savedTabString = "Saved"
    static let viewString = "View"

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
    static let noResultsString = "No Results"

    // Save strings
    static let savedString = "Saved"     // popup after saving and the button once a title is saved
    static let noSavedTitlesString = "No Saved Titles"

    // Trailer strings
    static let trailerUnavailableString = "No trailer available"

    // Detail screen strings
    static let overviewString = "Overview"
    static let movieLabelString = "Movie"
    static let tvLabelString = "TV"

    // Chat strings
    static let chatBotNameString = "Movie Picker"    // also used in the bot's personality, so it knows its own name
    static let messagePlaceHolderString = "Message"
    static let sendString = "Send"
    static let newChatString = "New Chat"
    static let typingString = "Typing"
    static let tryAgainString = "Try Again"
    static let suggestionsMissingString = "Couldn't load those titles"
    static let chatBottomID = "chatBottom"  // marks the end of the chat for scrolling

    // Icons (SF Symbols)
    static let homeIconString = "house"
    static let upcomingIconString = "play.circle"
    static let chatIconString = "sparkles"
    static let newChatIconString = "arrow.counterclockwise"
    static let sendIconString = "arrow.up.circle.fill"
    static let typingIconString = "ellipsis"
    static let searchIconString = "magnifyingglass"
    static let savedIconString = "bookmark"
    static let tvIconString = "tv"
    static let movieIconString = "movieclapper"
    static let posterFallbackIconString = "film"
    static let deleteIconString = "trash"
    static let saveButtonIconString = "bookmark"
    static let savedButtonIconString = "bookmark.fill"
    static let ratingIconString = "star.fill"

    // URLs
    static let posterURLStart = "https://image.tmdb.org/t/p/w500"
}

// TMDB video values used to pick the trailer
enum TMDBVideoStrings: String {
    case youtube = "YouTube"
    case trailer = "Trailer"
    case teaser = "Teaser"
}
