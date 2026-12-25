//
//  ChatView.swift
//  Movie App
//
//  Created by Connor on 12/23/26.
//

import SwiftUI

struct ChatView: View {
    @State private var viewModel = ChatViewModel()
    @State private var navigationPath = NavigationPath()
    @State private var draft = ""

    var body: some View {
        NavigationStack(path: $navigationPath) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            messageView(message)
                                .id(message.id)
                        }

                        chatStatusView
                            .id(Constants.chatBottomID)
                    }
                    .padding()
                }
                .defaultScrollAnchor(.bottom, for: .sizeChanges)    // stays at the newest message when the keyboard opens
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: viewModel.messages.count) {
                    scrollToNewest(with: proxy)
                }
            }
            .safeAreaInset(edge: .bottom) {
                messageBar
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        ChatAvatar()
                        Text(Constants.chatBotNameString)
                            .font(.headline)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(Constants.newChatString, systemImage: Constants.newChatIconString) {
                        Task { await viewModel.newChat() }
                    }
                    .disabled(viewModel.isReplying)
                }
            }
            .task {
                await viewModel.startChat()
            }
            .navigationDestination(for: Title.self) { title in
                TitleDetailView(title: title)
            }
        }
    }

    // a bubble with any suggested titles under it
    private func messageView(_ message: ChatMessage) -> some View {
        VStack(spacing: 8) {
            ChatBubble(text: message.text, isFromUser: message.isFromUser)

            ForEach(message.suggestions) { suggestion in
                ChatTitleRow(suggestion: suggestion) { title in
                    navigationPath.append(title)
                }
            }

            if message.suggestionsMissing {
                Text(Constants.suggestionsMissingString)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // typing dots or an error under the newest message
    @ViewBuilder
    private var chatStatusView: some View {
        switch viewModel.chatStatus {
        case .notStarted, .success:
            EmptyView()
        case .fetching:
            TypingBubble()
        case .failed(let underlyingError):
            VStack(spacing: 8) {
                Text(underlyingError.localizedDescription)
                    .errorMessage()

                Button(Constants.tryAgainString) {
                    Task { await viewModel.tryAgain() }
                }
            }
        }
    }

    // quick replies and the text box, stays above the keyboard
    private var messageBar: some View {
        VStack(spacing: 8) {
            if !viewModel.quickReplies.isEmpty {
                ScrollView(.horizontal) {
                    HStack {
                        ForEach(viewModel.quickReplies, id: \.self) { quickReply in
                            Button {
                                send(quickReply)
                            } label: {
                                Text(quickReply)
                                    .quickReply()
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .scrollIndicators(.hidden)
            }

            HStack(alignment: .bottom, spacing: 8) {
                TextField(Constants.messagePlaceHolderString, text: $draft, axis: .vertical)
                    .lineLimit(1...5)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background {
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(.chatBorder)
                    }

                Button {
                    send(draft)
                    draft = ""
                } label: {
                    Image(systemName: Constants.sendIconString)
                        .font(.system(size: 32))
                        .foregroundStyle(canSend ? Color.chatAccent : Color.disabledButton)
                }
                .disabled(!canSend)
                .accessibilityLabel(Constants.sendString)
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
        .background {
            Rectangle()
                .fill(.bar)
                .ignoresSafeArea(edges: .bottom)    // goes behind the keyboard too, so its rounded corners don't leave gaps
        }
    }

    private var canSend: Bool {
        !viewModel.isReplying && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // sends a typed or tapped message
    private func send(_ text: String) {
        Task { await viewModel.send(text) }
    }

    // shows the typing dots after the user sends, or the start of the bot's new message so long replies read from the top
    private func scrollToNewest(with proxy: ScrollViewProxy) {
        guard let newest = viewModel.messages.last else { return }
        withAnimation {
            if newest.isFromUser {
                proxy.scrollTo(Constants.chatBottomID, anchor: .bottom)
            } else {
                proxy.scrollTo(newest.id, anchor: newest.suggestions.isEmpty ? .bottom : .top)
            }
        }
    }
}

#Preview {
    ChatView()
}
