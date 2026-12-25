//
//  ContentView.swift
//  Movie App
//
//  Created by Connor on 10/7/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab(Constants.homeString, systemImage: Constants.homeIconString){
                HomeView()
            }
            Tab(Constants.upcomingString, systemImage: Constants.upcomingIconString){
                UpcomingView()
            }
            Tab(Constants.chatTabString, systemImage: Constants.chatIconString){
                ChatView()
            }
            Tab(Constants.searchString, systemImage: Constants.searchIconString){
                SearchView()
            }
            Tab(Constants.savedTabString, systemImage: Constants.savedIconString){
                SavedView()
            }

        }
    }
}

#Preview {
    ContentView()
}
