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
            LazyVStack(alignment: .leading) {
                Color.clear     // keeps the player's space the same while loading or when there's no trailer
                    .aspectRatio(1.3, contentMode: .fit)
                    .overlay {
                        switch viewModel.videoIdStatus {
                        case .notStarted:
                            EmptyView()
                        case .fetching:
                            ProgressView()
                        case .success:
                            YoutubePlayer(videoId: viewModel.videoId)
                        case .failed(let underlyingError):
                            Text(underlyingError.localizedDescription)
                                .errorMessage()
                        }
                    }
                
                Text(titleName)
                    .bold()
                    .font(.title2)
                    .padding(5)
                
                Text(title.overview ?? "")
                    .padding(5)
                
                HStack {
                    Spacer()
                    
                    Button {
                        saveTitle()
                    } label: {
                        Text(isSaved ? Constants.savedString : Constants.saveString)
                            .ghostButton()
                            .opacity(isSaved ? 0.5 : 1)     // ghostButton colors don't grey out on their own when disabled
                    }
                    .disabled(isSaved)
                    
                    Spacer()
                }
            }
        }
        .fadingMessage($saveMessage, isError: saveFailed)
        .task {
            await viewModel.getVideoID(for: title)
        }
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
