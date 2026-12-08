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
    @State private var downloadMessage: String?
    @State private var downloadFailed = false

    var body: some View {
        GeometryReader { geometry in
            switch viewModel.videoIdStatus {
            case .notStarted:
                EmptyView()
            case .fetching:
                ProgressView()
                    .frame(width: geometry.size.width, height: geometry.size.height)
            case .success:
                ScrollView {
                    LazyVStack(alignment: .leading) {
                        YoutubePlayer(videoId: viewModel.videoId)
                            .aspectRatio(1.3, contentMode: .fit)
                        
                        Text(titleName)
                            .bold()
                            .font(.title2)
                            .padding(5)
                        
                        Text(title.overview ?? "")
                            .padding(5)
                        
                        HStack {
                            Spacer()
                            
                            Button {
                                downloadTitle()
                            } label: {
                                Text(Constants.downloadString)
                                    .ghostButton()
                            }
                            
                            Spacer()
                        }
                    }
                }
            case .failed(let underlyingError):
                Text(underlyingError.localizedDescription)
                    .errorMessage()
                    .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
        .fadingMessage($downloadMessage, isError: downloadFailed)
        .task {
            await viewModel.getVideoID(for: titleName)
        }
    }

    // saves this title to downloads and shows a message saying if it worked, stays on screen so the message can be seen
    private func downloadTitle() {
        let saveTitle = title
               saveTitle.title = titleName
               modelContext.insert(saveTitle)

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
    TitleDetailView(title: Title.previewTitles[0])
}
