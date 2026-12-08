//
//  FadingMessage.swift
//  Movie App
//
//  Created by Connor on 12/6/26.
//

import SwiftUI

struct FadingMessage: ViewModifier {
    @Binding var message: String?
    let isError: Bool

    // shows the message at the bottom and clears it after a few seconds
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message {
                    Group {
                        if isError {
                            Text(message).errorMessage()
                        } else {
                            Text(message).toastMessage()
                        }
                    }
                    .padding()
                    .transition(.opacity)
                }
            }
            .animation(.easeInOut, value: message)
            .task(id: message) {
                guard message != nil else { return }
                try? await Task.sleep(for: .seconds(isError ? 4 : 2))     // errors stay longer so they can be read

                if Task.isCancelled {   // a new message came in, let its own timer clear it
                    return
                }

                message = nil
            }
            .onDisappear {
                message = nil   // leaving the screen cancels the timer above, so clear it here or it shows again when coming back
            }
    }
}

extension View {
    // shows a message that fades out on its own, red error style when isError is true
    func fadingMessage(_ message: Binding<String?>, isError: Bool) -> some View {
        modifier(FadingMessage(message: message, isError: isError))
    }
}

#Preview {
    @Previewable @State var message: String? = Constants.downloadedString

    Text(Title.previewTitles[0].title ?? "")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .fadingMessage($message, isError: false)
}
