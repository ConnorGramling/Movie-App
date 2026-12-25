//
//  ClaudeFetcher.swift
//  Movie App
//
//  Created by Connor on 12/23/26.
//

import Foundation

struct ClaudeFetcher {
    let claudeBaseURL = APIConfig.shared?.claudeBaseURL
    let claudeAPIKey = APIConfig.shared?.claudeAPIKey

    // sends the whole chat so far and gets the bot's next reply, claude doesn't remember anything between calls
    func fetchReply(to history: [ClaudeMessage]) async throws -> (reply: ClaudeReply, rawText: String) {
        let request = try buildRequest(for: history)
        let (data, urlResponse) = try await URLSession.shared.data(for: request)

        let statusCode = (urlResponse as? HTTPURLResponse)?.statusCode ?? -1  //if no code found default -1
        guard statusCode == 200 else {
            print(String(decoding: data, as: UTF8.self))    // claude explains what went wrong, like no credits left
            throw statusCode == 401 ? ChatError.badKey : NetworkError.badStatusCode(statusCode: statusCode)
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let response = try decoder.decode(ClaudeResponse.self, from: data)

        guard response.stopReason == "end_turn" else {      // cut off or declined, so the json can't be trusted
            throw ChatError.noReply
        }

        let rawText = response.content.filter { $0.type == "text" }.compactMap(\.text).joined()
        let reply = try JSONDecoder().decode(ClaudeReply.self, from: Data(rawText.utf8))
        return (reply, rawText)
    }

    //https://api.anthropic.com/v1/messages
    // builds the request with the personality, the chat, and the shape the reply has to be in
    private func buildRequest(for history: [ClaudeMessage]) throws -> URLRequest {
        guard let baseURL = claudeBaseURL,
              let apiKey = claudeAPIKey else {
            throw NetworkError.missingConfig
        }
        guard let url = URL(string: baseURL)?.appending(path: "v1/messages") else {
            throw NetworkError.urlBuildFailed
        }

        let schema = try JSONSerialization.jsonObject(with: Data(ClaudeReply.schema.utf8))
        let body: [String: Any] = [
            "model": ClaudeModel.current.rawValue,
            "max_tokens": 4000,     // includes its thinking, real replies are much shorter
            "system": ClaudePrompt.personality,
            "messages": history.map { ["role": $0.role, "content": $0.content] },
            "output_config": [
                "effort": ClaudeModel.current.effort,
                "format": ["type": "json_schema", "schema": schema]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2026-10-21", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body, options: .sortedKeys)    // sorted so the reply fields keep the same order every time
        return request
    }
}
