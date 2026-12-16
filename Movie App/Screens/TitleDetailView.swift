//
//  TitleDetailView.swift
//  Movie App
//
//  Created by Connor on 11/2/26.
//

import SwiftUI
import SwiftData

struct TitleDetailView: View {
    let title: Title
    var titleName: String {
        return (title.name ?? title.title) ?? ""        //combines both movie and tv names into one variable
    }
    @State private var viewModel = TitleDetailViewModel()
    @Environment(\.modelContext) var modelContext
    @Query private var savedTitles: [Title]
    @State private var saveMessage: String?
    @State private var saveFailed = false
    var isSaved: Bool {
        title.isSaved(in: savedTitles)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                trailerArea

                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top, spacing: 14) {
                        PosterImage(posterPath: title.posterPath)
                            .frame(width: 100)
                            .clipShape(.rect(cornerRadius: 10))
                            .shadow(color: .black.opacity(0.25), radius: 6, y: 3)

                        VStack(alignment: .leading, spacing: 10) {
                            Text(titleName)
                                .font(.title2)
                                .bold()
                                .fixedSize(horizontal: false, vertical: true)   // wraps long names instead of cutting them off

                            infoChips
                        }
                    }

                    Button {
                        saveTitle()
                    } label: {
                        Text("\(Image(systemName: isSaved ? Constants.savedButtonIconString : Constants.saveButtonIconString)) \(isSaved ? Constants.savedString : Constants.saveString)")
                            .primaryButton(isEnabled: !isSaved)
                    }
                    .disabled(isSaved)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(Constants.overviewString)
                            .font(.headline)

                        Text(title.overview ?? "")
                            .foregroundStyle(.secondary)
                            .lineSpacing(4)
                    }
                }
                .padding(.horizontal)
            }
            .padding(.bottom)
        }
        .fadingMessage($saveMessage, isError: saveFailed)
        .task {
            await viewModel.getVideoID(for: title)
        }
    }

    // trailer at youtube's 16:9 shape, blurred poster behind the loading spinner or the no trailer message
    private var trailerArea: some View {
        Color.clear     // keeps the player's space the same while loading or when there's no trailer
            .aspectRatio(16 / 9, contentMode: .fit)
            .overlay {
                switch viewModel.videoIdStatus {
                case .notStarted:
                    blurredPoster
                case .fetching:
                    blurredPoster
                        .overlay {
                            ProgressView()
                                .tint(.white)
                        }
                case .success:
                    blurredPoster
                        .overlay {
                            YoutubePlayer(videoId: viewModel.videoId)   // poster shows through while youtube loads
                        }
                case .failed(let underlyingError):
                    blurredPoster
                        .overlay {
                            if isNoTrailer(underlyingError) {     // expected for some titles, so a quiet message instead of an error
                                Text(Constants.trailerUnavailableString)
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            } else {
                                Text(underlyingError.localizedDescription)
                                    .errorMessage()
                            }
                        }
                }
            }
            .clipped()
    }

    // the poster stretched over the trailer box, blurred and darkened so text on top is readable
    private var blurredPoster: some View {
        PosterImage(posterPath: title.posterPath, contentMode: .fill)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .blur(radius: 20)
            .overlay(Color.black.opacity(0.35))
    }

    // year, rating, and movie or tv, each only shown when tmdb has it
    private var infoChips: some View {
        HStack(spacing: 8) {
            if let year = title.releaseYear {
                Text(year)
                    .infoChip()
            }
            if let rating = title.voteAverage, rating > 0 {     // tmdb sends 0 for titles nobody has rated yet
                Text("\(Image(systemName: Constants.ratingIconString)) \(rating.formatted(.number.precision(.fractionLength(1))))")
                    .infoChip()
            }
            if let mediaType = title.mediaType {
                Text(mediaType == "tv" ? Constants.tvLabelString : Constants.movieLabelString)
                    .infoChip()
            }
        }
    }

    // true when the trailer failed only because tmdb has none, not because of a real error
    private func isNoTrailer(_ error: Error) -> Bool {
        if case NetworkError.noTrailerFound? = error as? NetworkError {
            return true
        }
        return false
    }

    // saves this title and shows a message saying if it worked, stays on screen so the message can be seen
    private func saveTitle() {
        let saveTitle = title
               saveTitle.title = titleName
               modelContext.insert(saveTitle)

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
    TitleDetailView(title: Title.previewTitles[0])
}
