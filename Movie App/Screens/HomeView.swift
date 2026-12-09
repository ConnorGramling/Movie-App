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
    @Query private var savedTitles: [Title]
    @State private var saveMessage: String?
    @State private var saveFailed = false
    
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
                                        Text(Constants.viewString)
                                            .ghostButton()
                                    }

                                    let heroIsSaved = heroTitle.isSaved(in: savedTitles)
                                    Button {
                                        saveTitle(heroTitle)
                                    } label: {
                                        Text(heroIsSaved ? Constants.savedString : Constants.saveString)
                                            .ghostButton()
                                            .opacity(heroIsSaved ? 0.5 : 1)     // ghostButton colors don't grey out on their own when disabled
                                    }
                                    .disabled(heroIsSaved)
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
                .fadingMessage($saveMessage, isError: saveFailed)
                .navigationDestination(for: Title.self) { title in
                    TitleDetailView(title: title)
                }
            }
        }
    }

    // saves a title and shows a message saying if it worked
    private func saveTitle(_ title: Title) {
        modelContext.insert(title)

        do {
            try modelContext.save()
            saveFailed = false
            saveMessage = Constants.savedString
        } catch {
            print(error)
            modelContext.rollback()     // removes the unsaved insert so it doesn't show up in saved anyway
            saveFailed = true
            saveMessage = DataStoreError.saveFailed(underlyingError: error).localizedDescription
        }
    }
}

#Preview {
    HomeView()
}
