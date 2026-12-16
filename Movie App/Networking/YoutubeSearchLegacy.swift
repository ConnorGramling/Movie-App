//
//  YoutubeSearchLegacy.swift
//  Movie App
//
//  Created by Connor on 11/6/26.
//

import Foundation

// OLD youtube search trailer lookup, all commented out and kept for reference
// replaced by TMDB videos (DataFetcher.fetchVideoId(for: Title)) since search picked wrong trailers and the api allows ~100 searches/day
// to bring it back: uncomment these, the youtubeAPIKey/youtubeSearchURL fields in APIConfig, and move the properties and function into DataFetcher

// YouTube search URL pieces, unused since trailers come from TMDB, kept for reference
//enum YoutubeURLStrings: String {
//    case trailer = "trailer"
//    case queryShorten = "q"
//    case space = " "
//    case key = "key"
//}

// DataFetcher properties the old search used
//    let youtubeSearchURL = APIConfig.shared?.youtubeSearchURL    // only used by the old youtube search fetchVideoId
//    let youtubeAPIKey = APIConfig.shared?.youtubeAPIKey

// old DataFetcher function, searched youtube for "<title> trailer" and took the first result
//    //https://www.googleapis.com/youtube/v3/search?q=Breaking%20Bad%20trailer&key=APIKEY
//    func fetchVideoId(for title: String) async throws -> String {
//        guard let baseSearchURL = youtubeSearchURL else {
//            throw NetworkError.missingConfig
//        }

//        guard let searchAPIKey = youtubeAPIKey else {
//            throw NetworkError.missingConfig
//        }

//        let trailerSearch =
//            title + YoutubeURLStrings.space.rawValue
//            + YoutubeURLStrings.trailer.rawValue  // enum instead of hardcoding

//        guard
//            let fetchVideoURL = URL(string: baseSearchURL)?.appending(
//                queryItems: [
//                    URLQueryItem(
//                        name: YoutubeURLStrings.queryShorten.rawValue,
//                        value: trailerSearch
//                    ),
//                    URLQueryItem(
//                        name: YoutubeURLStrings.key.rawValue,
//                        value: searchAPIKey
//                    ),
//                ])
//        else {
//            throw NetworkError.urlBuildFailed
//        }

//        //print(fetchVideoURL)

//        return try await fetchAndDecode(
//            url: fetchVideoURL,
//            type: YoutubeSearchResponse.self
//        ).items?.first?.id?.videoId ?? ""
//    }

// youtube search json, only the video id was used
//struct YoutubeSearchResponse: Codable {
//    let items: [ItemProperties]?
//}

//struct ItemProperties: Codable {
//    let id: IdProperties?
//}

//struct IdProperties: Codable {
//    let videoId: String?
//}
