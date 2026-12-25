//
//  ChatTitleRow.swift
//  Movie App
//
//  Created by Connor on 12/23/26.
//

import SwiftUI

// a suggested title in the chat, poster on the left with the name, year, rating, and the bot's reason
struct ChatTitleRow: View {
    let suggestion: ChatSuggestion
    let onSelect: (Title) -> Void   // the screen adds the title to its navigation path

    var body: some View {
        Button {
            onSelect(suggestion.title)
        } label: {
            HStack(alignment: .top, spacing: 12) {
                PosterImage(posterPath: suggestion.title.posterPath)
                    .frame(width: 70, height: 105)
                    .clipShape(.rect(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 4) {
                    Text(suggestion.title.displayName)
                        .font(.headline)

                    HStack(spacing: 8) {
                        if let year = suggestion.title.releaseYear {
                            Text(year)
                        }
                        if let rating = suggestion.title.voteAverage, rating > 0 {     // tmdb sends 0 for titles nobody has rated yet
                            Text("\(Image(systemName: Constants.ratingIconString)) \(rating.formatted(.number.precision(.fractionLength(1))))")
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    Text(suggestion.reason)
                        .font(.subheadline)
                }
                .multilineTextAlignment(.leading)

                Spacer(minLength: 0)
            }
            .padding(10)
            .background(.chatCard, in: .rect(cornerRadius: 16))
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ChatTitleRow(suggestion: ChatSuggestion(title: Title.previewTitles[0], reason: "Smart, silly, and over before you fall asleep.")) { title in

    }
    .padding()
}
