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
    @Environment(\.modelContext) var modelContext

    var body: some View {
        List(titles) { title in
            NavigationLink {        // simpler way to create navigation but loses features
                TitleDetailView(title: title)
            } label: {
                HStack {    // text outside the poster so the name shows even while loading or with no poster
                    PosterImage(posterPath: title.posterPath)
                        .clipShape(.rect(cornerRadius: 10))
                        .padding(5)

                    Text((title.name ?? title.title) ?? "")  //tv or movie
                        .font(.system(size: 14))
                        .bold()
                }
                .frame(height: 150)
            }
            .swipeActions(edge: .trailing) {
                if canDelete {
                    Button {
                        modelContext.delete(title)
                    } label: {
                        Image(systemName: "trash")
                            .tint(.red)
                    }
                }
            }
        }
    }
}

#Preview {
    VerticalListView(titles: Title.previewTitles, canDelete: true)
}
