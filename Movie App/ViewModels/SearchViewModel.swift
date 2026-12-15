//
//  SearchViewModel.swift
//  Movie App
//
//  Created by Connor on 11/13/26.
//

import Foundation

@Observable
class SearchViewModel {
    private(set) var errorMessage: String?
    private(set) var searchTitles: [Title] = []
    private let dataFetcher = DataFetcher()
    
    // searches movies or tv for the text, shows trending when the text is empty
    func getSearchTitles(by media: String, for title: String) async {
        do {
            errorMessage = nil
            if title.isEmpty { //if nothing searched just show trending titles
                searchTitles = try await dataFetcher.fetchTitles(for: media, by: "trending")
            } else {
                searchTitles = try await dataFetcher.fetchTitles(for: media, by: "search", with: title)
            }
        } catch {
            if error.isCancellation {   // a newer search replaced this one, not a real failure
                return
            }

            print(error)
            searchTitles = []   // so the error doesn't show above the last search's posters
            errorMessage = error.localizedDescription
        }
    }
}
