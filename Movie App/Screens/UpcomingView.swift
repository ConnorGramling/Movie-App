//
//  UpcomingView.swift
//  Movie App
//
//  Created by Connor on 11/8/26.
//

import SwiftUI

struct UpcomingView: View {
    @State private var viewModel = UpcomingViewModel()
    @State private var navigationPath = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            GeometryReader {geo in
                switch viewModel.upcomingStatus {
                case .notStarted:
                    EmptyView()
                case .fetching:
                    ProgressView()
                        .frame(width: geo.size.width, height: geo.size.height)
                case .success:
                    VerticalListView(titles: viewModel.upcomingMovies, canDelete: false) { title in
                        navigationPath.append(title)
                    }
                        .refreshable {  // added here not in VerticalListView so the saved tab doesn't get it
                            await Task { await viewModel.refreshUpcomingMovies() }.value    // own task so a screen rebuild during refresh can't cancel the network call
                        }
                case .failed(let underlyingError):
                    Text(underlyingError.localizedDescription)
                        .errorMessage()
                        .frame(width: geo.size.width, height: geo.size.height)
                }
            }
            .task {
                await viewModel.getUpcomingMovies()
            }
            .navigationDestination(for: Title.self) { title in
                TitleDetailView(title: title)
            }
        }
    }
}

#Preview {
    UpcomingView()
}
