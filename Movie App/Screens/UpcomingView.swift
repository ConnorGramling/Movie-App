//
//  UpcomingView.swift
//  Movie App
//
//  Created by Connor on 11/8/26.
//

import SwiftUI

struct UpcomingView: View {
    @State private var viewModel = UpcomingViewModel()
    
    var body: some View {
        NavigationStack {
            GeometryReader {geo in
                switch viewModel.upcomingStatus {
                case .notStarted:
                    EmptyView()
                case .fetching:
                    ProgressView()
                        .frame(width: geo.size.width, height: geo.size.height)
                case .success:
                    VerticalListView(titles: viewModel.upcomingMovies, canDelete: false)
                        .refreshable {  // added here not in VerticalListView so the download tab doesn't get it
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
        }
    }
}

#Preview {
    UpcomingView()
}
