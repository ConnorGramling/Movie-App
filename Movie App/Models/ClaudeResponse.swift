//
//  ClaudeResponse.swift
//  Movie App
//
//  Created by Connor on 12/23/26.
//

import Foundation

// one turn of the chat the way claude's api wants it
struct ClaudeMessage {
    let role: String        // "user" or "assistant"
    let content: String
}

// what claude's api sends back
struct ClaudeResponse: Decodable {
    let content: [ClaudeContent]
    let stopReason: String?     // "end_turn" when the reply finished normally
}

struct ClaudeContent: Decodable {
    let type: String?   // text or thinking, only text has the reply
    let text: String?
}

// the json inside the reply text, shape set by schema below
struct ClaudeReply: Decodable {
    let message: String
    let quickReplies: [String]
    let titles: [ClaudePick]

    // the json shape every reply has to follow, has to match the properties above
    // fields get filled in alphabetical order, so the names are picked to put name before why
    static let schema = """
        {
            "type": "object",
            "additionalProperties": false,
            "required": ["message", "quickReplies", "titles"],
            "properties": {
                "message": {"type": "string", "description": "What to say in the chat bubble"},
                "quickReplies": {"type": "array", "items": {"type": "string"}},
                "titles": {
                    "type": "array",
                    "description": "Titles to show under the message, empty while still chatting",
                    "items": {
                        "type": "object",
                        "additionalProperties": false,
                        "required": ["media", "name", "released", "why"],
                        "properties": {
                            "media": {"type": "string", "enum": ["movie", "tv"]},
                            "name": {"type": "string", "description": "Official English title as listed on TMDB"},
                            "released": {"type": "integer", "description": "Year it first came out"},
                            "why": {"type": "string", "description": "One short sentence tying it to something they said"}
                        }
                    }
                }
            }
        }
        """
}

// a title the bot wants to suggest, has to be found on tmdb before it's shown
struct ClaudePick: Decodable {
    let media: String       // "movie" or "tv"
    let name: String
    let released: Int
    let why: String
}
