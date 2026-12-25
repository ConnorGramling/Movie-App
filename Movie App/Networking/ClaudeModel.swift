//
//  ClaudeModel.swift
//  Movie App
//
//  Created by Connor on 12/24/26.
//

import Foundation

// which model answers the chat, change current to switch
enum ClaudeModel: String {
    case haiku = "claude-haiku-5-5"     // cheapest, about a tenth of a cent per chat
    case sonnet = "claude-sonnet-5-6"   // 1-3 cents, funnier and better picks
    case opus = "claude-opus-5-6"       // 2-5 cents, best at feeling like a friend

    static let current: ClaudeModel = .haiku

    // how hard the model thinks before answering, haiku needs a bit more to keep track of the chat
    var effort: String {
        switch self {
        case .haiku:
            return "medium"
        case .sonnet, .opus:
            return "low"
        }
    }
}
