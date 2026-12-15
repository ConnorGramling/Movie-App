//
//  VerticalListView.swift
//  Movie App
//
//  Created by Connor on 11/8/26.
//

import SwiftUI
import SwiftData

struct VerticalListView: View {
    var titles: [Title]
    let canDelete: Bool
    let onSelect: (Title) -> Void   // the screen adds the title to its navigation path
    @Environment(\.modelContext) var modelContext
    @State private var deleteErrorMessage: String?

    var body: some View {
        List(titles) { title in
            Button {
                onSelect(title)
            } label: {
                HStack {    // text outside the poster so the name shows even while loading or with no poster
                    PosterImage(posterPath: title.posterPath)
                        .clipShape(.rect(cornerRadius: 10))
                        .padding(5)

                    Text((title.name ?? title.title) ?? "")  //tv or movie
                        .font(.system(size: 14))
                        .bold()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 150)
                .contentShape(.rect)    // makes the whole row tappable, not just the poster and name
            }
            .buttonStyle(.plain)    // keeps the name its normal color instead of blue
            .swipeActions(edge: .trailing) {
                if canDelete {
                    Button {
                        deleteTitle(title)
                    } label: {
                        Image(systemName: Constants.deleteIconString)
                            .tint(.red)
                    }
                }
            }
        }
        .fadingMessage($deleteErrorMessage, isError: true)
    }

    // deletes a title from saved titles and saves right away, shows an error if it fails
    private func deleteTitle(_ title: Title) {
        modelContext.delete(title)

        do {
            try modelContext.save()     // without this the delete could be lost if the app closes before autosave
        } catch {
            print(error)
            modelContext.rollback()     // puts the title back in the list since it wasn't really deleted
            deleteErrorMessage = DataStoreError.deleteFailed(underlyingError: error).localizedDescription
        }
    }
}

#Preview {
    VerticalListView(titles: Title.previewTitles, canDelete: true) { title in
        
    }
}
