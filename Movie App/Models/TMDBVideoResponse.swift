//
//  TMDBVideoResponse.swift
//  Movie App
//
//  Created by Connor on 12/9/26.
//

import Foundation

struct TMDBVideoResponse: Decodable {
    let results: [TMDBVideo]
}

struct TMDBVideo: Decodable {
    let key: String?    // youtube video id when site is YouTube
    let site: String?
    let type: String?   // Trailer, Teaser, Clip, ...
    let official: Bool?
}
