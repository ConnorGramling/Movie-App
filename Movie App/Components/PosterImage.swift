//
//  PosterImage.swift
//  Movie App
//
//  Created by Connor on 12/6/26.
//

import SwiftUI

struct PosterImage: View {
    let posterPath: String?
    var contentMode: ContentMode = .fit     // .fill lets it cover a box, like the blurred trailer background
    private let posterAspectRatio: CGFloat = 2 / 3     // tmdb posters are 2:3, keeps fallback the same shape

    var body: some View {
        if let posterPath, let url = URL(string: posterPath) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()  // still loading
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                case .failure:
                    fallbackImage
                @unknown default:
                    fallbackImage
                }
            }
        } else {
            fallbackImage   // a nil url never fails, it just stays loading forever, so skip AsyncImage
        }
    }

    // gray card with an icon shown when the poster is missing or fails to load
    private var fallbackImage: some View {
        Image(systemName: Constants.posterFallbackIconString)
            .font(.largeTitle)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.quaternary)
            .aspectRatio(posterAspectRatio, contentMode: .fit)
    }
}

#Preview {
    HStack {
        ForEach(Title.previewTitles) { title in
            PosterImage(posterPath: title.posterPath)
                .clipShape(.rect(cornerRadius: 10))
        }
    }
    .frame(height: 200)
}
