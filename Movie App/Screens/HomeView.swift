//
//  HomeView.swift
//  Movie App
//
//  Created by Connor on 10/7/26.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    
    @State private var viewModel = HomeViewModel()
    @State private var titleDetailPath = NavigationPath()
    @Environment(\.modelContext) var modelContext
    @State private var downloadMessage: String?
    @State private var downloadFailed = false
    
    var body: some View {
        NavigationStack(path: $titleDetailPath) {
            GeometryReader { geo in
                ScrollView {
                    switch viewModel.homeStatus {
                    case .notStarted:
                        EmptyView()
                    case .fetching:
                        ProgressView()
                            .frame(width: geo.size.width, height: geo.size.height)
                    case .success:
                        LazyVStack {
                            if let heroTitle = viewModel.heroTitle {   // only show the hero once there's a real title for it
                                PosterImage(posterPath: heroTitle.posterPath)
                                    .overlay {
                                        LinearGradient(
                                            stops: [Gradient.Stop(color: .clear, location: 0.8),
                                                    Gradient.Stop(color: .gradient, location: 1)],
                                            startPoint: .top,
                                            endPoint: .bottom)
                                    }
                                    .frame(width: geo.size.width, height: geo.size.height * 0.85)

                                HStack {
                                    Button {
                                        titleDetailPath.append(heroTitle)
                                    } label: {
                                        Text(Constants.playString)
                                            .ghostButton()
                                    }

                                    Button {
                                        downloadTitle(heroTitle)
                                    } label: {
                                        Text(Constants.downloadString)
                                            .ghostButton()
                                    }
                                }
                            }
                            
                            HorizontalListView(header: Constants.trendingMovieString, titles: viewModel.trendingMovies) { title in
                                titleDetailPath.append(title)
                            }
                            HorizontalListView(header: Constants.trendingTVString, titles: viewModel.trendingTV) { title in
                                titleDetailPath.append(title)
                            }
                            HorizontalListView(header: Constants.topRatedMovieString, titles: viewModel.topRatedMovies) { title in
                                titleDetailPath.append(title)
                            }
                            HorizontalListView(header: Constants.topRatedTVString, titles: viewModel.topRatedTV) { title in
                                titleDetailPath.append(title)
                            }
                            
                        }
                        
                    case .failed(let error):
                        Text(error.localizedDescription)
                            .errorMessage()
                            .frame(width: geo.size.width, height: geo.size.height)
                    }
                }
                .task {
                    await viewModel.getTitles()
                }
                .refreshable {
                    await Task { await viewModel.refreshTitles() }.value    // own task so a screen rebuild during refresh can't cancel the network calls
                }
                .fadingMessage($downloadMessage, isError: downloadFailed)
                .navigationDestination(for: Title.self) { title in
                    TitleDetailView(title: title)
                }
            }
        }
    }

    // saves a title to downloads and shows a message saying if it worked
    private func downloadTitle(_ title: Title) {
        modelContext.insert(title)

        do {
            try modelContext.save()
            downloadFailed = false
            downloadMessage = Constants.downloadedString
        } catch {
            print(error)
            modelContext.rollback()     // removes the unsaved insert so it doesn't show up in downloads anyway
            downloadFailed = true
            downloadMessage = DataStoreError.saveFailed(underlyingError: error).localizedDescription
        }
    }
}

#Preview {
    HomeView()
}
