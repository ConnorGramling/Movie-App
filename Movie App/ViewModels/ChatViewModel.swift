//
//  ChatViewModel.swift
//  Movie App
//
//  Created by Connor on 12/23/26.
//

import Foundation

@Observable
class ChatViewModel {
    private(set) var chatStatus: FetchStatus = .notStarted      // fetching means the bot is typing
    private(set) var messages: [ChatMessage] = []
    private var history: [ClaudeMessage] = []   // what claude sees, separate from messages since it has the hidden opener and raw replies
    private let claudeFetcher = ClaudeFetcher()
    private let tmdbFetcher = TMDBFetcher()

    var isReplying: Bool {
        if case .fetching = chatStatus { return true }
        return false
    }

    // quick replies only make sense for the newest message
    var quickReplies: [String] {
        isReplying ? [] : messages.last?.quickReplies ?? []
    }

    // gets the bot's greeting the first time, does nothing when coming back to a chat
    func startChat() async {
        guard messages.isEmpty, !isReplying else { return }
        history = [ClaudeMessage(role: "user", content: ClaudePrompt.opener)]
        await getReply()
    }

    // sends what the user typed or tapped
    func send(_ text: String) async {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isReplying else { return }
        messages.append(ChatMessage(text: text, isFromUser: true))
        history.append(ClaudeMessage(role: "user", content: text))
        await getReply()
    }

    // asks for the reply again after an error, the user's message is already in the chat
    func tryAgain() async {
        await getReply()
    }

    // clears everything and gets a fresh greeting
    func newChat() async {
        guard !isReplying else { return }
        messages = []
        await startChat()
    }

    // gets the bot's next message and looks up any titles it suggested
    private func getReply() async {
        chatStatus = .fetching

        do {
            let (reply, rawText) = try await claudeFetcher.fetchReply(to: history)
            let suggestions = await findSuggestions(for: reply.titles)

            history.append(ClaudeMessage(role: "assistant", content: rawText))
            messages.append(ChatMessage(
                text: reply.message,
                isFromUser: false,
                suggestions: suggestions,
                quickReplies: reply.quickReplies,
                suggestionsMissing: suggestions.isEmpty && !reply.titles.isEmpty
            ))
            chatStatus = .success
        } catch {
            if error.isCancellation {     // left the tab before the greeting loaded, startChat tries again when they come back
                chatStatus = .notStarted
                return
            }

            print(error)
            chatStatus = .failed(underlyingError: error)
        }
    }

    // finds the bot's picks on tmdb, drops made up titles and ones already shown in this chat
    private func findSuggestions(for picks: [ClaudePick]) async -> [ChatSuggestion] {
        var shown = messages.flatMap(\.suggestions).map(\.title)
        var suggestions: [ChatSuggestion] = []

        for pick in picks {
            do {
                guard let title = try await tmdbFetcher.findTitle(named: pick.name, year: pick.released, media: pick.media),
                      !title.isSaved(in: shown) else { continue }
                shown.append(title)
                suggestions.append(ChatSuggestion(title: title, reason: pick.why))
            } catch {
                print(error)    // one failed lookup shouldn't lose the whole reply
            }
        }
        return suggestions
    }
}
