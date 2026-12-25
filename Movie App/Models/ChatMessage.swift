//
//  ChatMessage.swift
//  Movie App
//
//  Created by Connor on 12/23/26.
//

import Foundation

// one message on the chat screen
struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isFromUser: Bool
    var suggestions: [ChatSuggestion] = []
    var quickReplies: [String] = []
    var suggestionsMissing = false      // the bot suggested titles but none could be loaded from tmdb

    // sample chat for previews
    static let previewMessages = [
        ChatMessage(text: "Hey! What kind of night is it?", isFromUser: false),
        ChatMessage(text: "long week, something fun but not dumb", isFromUser: true),
        ChatMessage(
            text: "Say no more, start with this one.",
            isFromUser: false,
            suggestions: Title.previewTitles.map { ChatSuggestion(title: $0, reason: "Smart, silly, and over before you fall asleep.") },
            quickReplies: ["seen it", "something lighter"]
        )
    ]
}

// a suggested title and why the bot picked it
struct ChatSuggestion: Identifiable {
    let id = UUID()
    let title: Title
    let reason: String
}
