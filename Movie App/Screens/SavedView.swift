//
//  SavedView.swift
//  Movie App
//
//  Created by Connor on 11/18/26.
//

import SwiftUI
import SwiftData

struct SavedView: View {
    @Query(sort: \Title.title) var savedTitles: [Title]
    @State private var navigationPath = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            Group {     // destination goes on the group so it's there even while the list is empty
                if savedTitles.isEmpty {
                    Text(Constants.noSavedTitlesString)
                        .emptyMessage()
                } else {
                    VerticalListView(titles: savedTitles, canDelete: true) { title in
                        navigationPath.append(title)
                    }
                }
            }
            .navigationDestination(for: Title.self) { title in
                TitleDetailView(title: title)
            }
        }
    }
}

#Preview {
    SavedView()
}
