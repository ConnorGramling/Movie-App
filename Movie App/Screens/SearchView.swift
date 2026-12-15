//
//  SearchView.swift
//  Movie App
//
//  Created by Connor on 11/12/26.
//

import SwiftUI

struct SearchView: View {
    @State private var searchByMovies = true
    @State private var searchText = ""
    @State private var searchViewModel = SearchViewModel()
    @State private var navigationPath = NavigationPath()

    // everything a search depends on, so one .task can watch both the text and the movie/tv toggle
    private struct SearchQuery: Equatable {
        let text: String
        let media: String
    }

    private var searchQuery: SearchQuery {
        SearchQuery(text: searchText, media: searchByMovies ? "movie" : "tv")
    }

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollView {
                if let error = searchViewModel.errorMessage {
                    Text(error)
                        .errorMessage()
                } else if !searchText.isEmpty && searchViewModel.searchTitles.isEmpty {     // empty text shows trending, so only a real search can have no results
                    Text(Constants.noResultsString)
                        .emptyMessage()
                        .containerRelativeFrame([.horizontal, .vertical])   // centers it in the scroll view
                }
                
                LazyVGrid(columns: [GridItem(), GridItem(), GridItem()]) {
                    ForEach(searchViewModel.searchTitles) { title in
                        PosterImage(posterPath: title.posterPath)
                            .clipShape(.rect(cornerRadius: 10))
                            .frame(width: 120, height: 200)
                        .onTapGesture {
                            navigationPath.append(title)
                        }
                    }
                }
            }
            .navigationTitle(searchByMovies ? Constants.movieSearchString : Constants.tvSearchString)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        searchByMovies.toggle()     // changes searchQuery, so the .task below runs the new search
                    } label: {
                        Image(systemName: searchByMovies ? Constants.movieIconString : Constants.tvIconString)
                    }
                }
            }
            .searchable(text: $searchText,
                        placement: .navigationBarDrawer(displayMode: .always),     // always show the bar, default can hide it under the title
                        prompt: searchByMovies ? Constants.moviePlaceHolderString : Constants.tvPlaceHolderString)
            .task(id: searchQuery) {    // reruns when the text or movie/tv changes, cancelling the old search so only the newest one shows
                try? await Task.sleep(for: .milliseconds(500)) // causes search to wait so no running immediatly after every keystroke

                if Task.isCancelled { // runs when search text or movie/tv changes during the wait
                    return
                }

                await searchViewModel.getSearchTitles(by: searchQuery.media, for: searchQuery.text)
            }
            .navigationDestination(for: Title.self) {title in
                TitleDetailView(title: title)
            }
        }
    }
}

#Preview {
    SearchView()
}
