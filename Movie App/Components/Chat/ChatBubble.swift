//
//  ChatBubble.swift
//  Movie App
//
//  Created by Connor on 12/23/26.
//

import SwiftUI

// one message styled like the ios messages app, user on the right in blue and the bot on the left in gray
struct ChatBubble: View {
    let text: String
    let isFromUser: Bool

    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if isFromUser {
                Spacer(minLength: 60)
            } else {
                ChatAvatar()
            }

            Text(text)
                .chatBubble(isFromUser: isFromUser)

            if !isFromUser {
                Spacer(minLength: 40)
            }
        }
    }
}

// three pulsing dots shown while the bot is writing
struct TypingBubble: View {
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            ChatAvatar()

            Image(systemName: Constants.typingIconString)
                .symbolEffect(.variableColor.iterative)
                .font(.title2)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(.botBubble, in: .rect(cornerRadius: 18))
                .accessibilityLabel(Constants.typingString)

            Spacer()
        }
    }
}

#Preview {
    VStack {
        ForEach(ChatMessage.previewMessages) { message in
            ChatBubble(text: message.text, isFromUser: message.isFromUser)
        }
        TypingBubble()
    }
    .padding()
}
