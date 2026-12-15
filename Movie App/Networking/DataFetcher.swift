//
//  DataFetcher.swift
//  Movie App
//
//  Created by Connor on 10/20/26.
//

import Foundation

struct DataFetcher {
    let tmdbBaseURL = APIConfig.shared?.tmdbBaseURL
    let tmdbAPIKey = APIConfig.shared?.tmdbAPIKey  // ? optional stops definition if nil after shared
//    let youtubeSearchURL = APIConfig.shared?.youtubeSearchURL    // only used by the old youtube search fetchVideoId
//    let youtubeAPIKey = APIConfig.shared?.youtubeAPIKey

    //https://api.themoviedb.org/3/trending/movie/day?api_key=MY_API_KEY
    //https://api.themoviedb.org/3/movie/top_rated?api_key=MY_API_KEY
    //https://api.themoviedb.org/3/movie/upcoming?api_key=MY_API_KEY
    //https://api.themoviedb.org/3/search/movie?api_key=MY_API_KEY&query=Avengers

    func fetchTitles(for media: String, by type: String, with title:String? = nil) async throws -> [Title] {  //use async throws to call on seperate thread incase failure and to prevent app lag
        let fetchTitlesURL = try buildURL(media: media, type: type, searchPhrase: title)

        guard let fetchTitlesURL = fetchTitlesURL else {
            throw NetworkError.urlBuildFailed
        }

        //print(fetchTitlesURL)
        var titles = try await fetchAndDecode(
            url: fetchTitlesURL,
            type: TMDBAPIObject.self
        ).results

        addPosterPath(to: &titles)

        for title in titles {   // tmdb only includes media_type on some lists, so set it from what was asked for
            title.mediaType = media
        }
        return titles
    }

    // tmdb only sends the end of the poster path, this adds the start so it's a full image url
    private func addPosterPath(to titles: inout [Title]) {
        for index in titles.indices {   //gives index for all titles in array
            if let path = titles[index].posterPath {
                titles[index].posterPath = Constants.posterURLStart + path
            }
        }
    }

    //https://api.themoviedb.org/3/movie/550/videos?api_key=MY_API_KEY
    // gets the youtube id of the title's trailer from tmdb, official trailer first, then any trailer, then a teaser
    func fetchVideoId(for title: Title) async throws -> String {
        guard let media = title.mediaType,
              let id = title.id else {
            throw NetworkError.urlBuildFailed
        }

        let videosURL = try buildURL(media: media, type: "videos", titleId: id)

        guard let videosURL = videosURL else {
            throw NetworkError.urlBuildFailed
        }

        let youtubeVideos = try await fetchAndDecode(
            url: videosURL,
            type: TMDBVideoResponse.self
        ).results.filter { $0.site == TMDBVideoStrings.youtube.rawValue }

        let trailers = youtubeVideos.filter { $0.type == TMDBVideoStrings.trailer.rawValue }
        let teasers = youtubeVideos.filter { $0.type == TMDBVideoStrings.teaser.rawValue }
        let bestVideo = trailers.first { $0.official == true } ?? trailers.first ?? teasers.first

        guard let videoId = bestVideo?.key else {
            throw NetworkError.noTrailerFound
        }
        return videoId
    }

    // OLD youtube search version, replaced by tmdb videos above (wrong trailers + ~100 searches/day quota), kept for reference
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

    // generic helper function for decoding urls
    func fetchAndDecode<T: Decodable>(url: URL, type: T.Type) async throws -> T
    {
        let (data, urlResponse) = try await URLSession.shared.data(from: url)  //returns 2 types - data raw json data and request meta data, try - external network, await - async thread

        guard let response = urlResponse as? HTTPURLResponse,
            response.statusCode == 200
        else {  //check if valid url and success(200)
            throw NetworkError.badStatusCode(
                statusCode: (urlResponse as? HTTPURLResponse)?.statusCode ?? -1  //if no code found default -1
            )
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase  //convert snake_case to camelCase
        return try decoder.decode(type, from: data)
    }

    // helper function change depending on what is needed from MovieAPI (ex: trending, top rated,...)
    private func buildURL(media: String, type: String, searchPhrase:String? = nil, titleId: Int? = nil) throws -> URL? {
        guard let baseURL = tmdbBaseURL else {
            throw NetworkError.missingConfig
        }
        guard let apiKey = tmdbAPIKey else {
            throw NetworkError.missingConfig
        }

        var path: String

        switch type {
        case "trending":
            path = "3/\(type)/\(media)/day"
        case "top_rated", "upcoming":
            path = "3/\(media)/\(type)"
        case "search":
            path = "3/\(type)/\(media)"
        case "videos":
            guard let titleId else {
                throw NetworkError.urlBuildFailed
            }
            path = "3/\(media)/\(titleId)/\(type)"
        default:
            throw NetworkError.urlBuildFailed
        }
        
        var urlQueryItems = [
            URLQueryItem(name: "api_key", value: apiKey)
        ]
        
        if let searchPhrase {   // if search phrase present add to url
            urlQueryItems.append(URLQueryItem(name: "query", value: searchPhrase))
        }

        guard let url = URL(string: baseURL)?
                .appending(path: path)
                .appending(queryItems: urlQueryItems)
        else {
            throw NetworkError.urlBuildFailed
        }

        return url
    }
}
