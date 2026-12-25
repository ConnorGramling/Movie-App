//
//  ChatAvatar.swift
//  Movie App
//
//  Created by Connor on 12/23/26.
//

import SwiftUI

// the bot's round profile picture, a robot drawn with shapes since there's no robot SF Symbol
struct ChatAvatar: View {
    var size: CGFloat = 30

    var body: some View {
        VStack(spacing: 0) {
            Circle()    // antenna
                .frame(width: size * 0.1, height: size * 0.1)
            Rectangle()
                .frame(width: size * 0.04, height: size * 0.07)

            RoundedRectangle(cornerRadius: size * 0.12)     // head
                .frame(width: size * 0.56, height: size * 0.42)
                .overlay {
                    VStack(spacing: size * 0.07) {
                        HStack(spacing: size * 0.13) {
                            Circle()
                                .frame(width: size * 0.1, height: size * 0.1)
                            Circle()
                                .frame(width: size * 0.1, height: size * 0.1)
                        }
                        Capsule()   // mouth
                            .frame(width: size * 0.22, height: size * 0.05)
                    }
                    .foregroundStyle(.chatAccent)
                }
        }
        .foregroundStyle(.white)
        .offset(y: -size * 0.03)    // the antenna makes it look low without this
        .frame(width: size, height: size)
        .background(.chatAccent, in: .circle)
        .accessibilityHidden(true)
    }
}

#Preview {
    ChatAvatar(size: 120)
}
