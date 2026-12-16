//
//  Title.swift
//  Movie App
//
//  Created by Connor on 10/17/26.
//

import SwiftData

struct TMDBAPIObject: Decodable {
    var results: [Title] = []
}

@Model  // marks the class as storable
class Title: Decodable, Identifiable, Hashable {
    #Unique<Title>([\.id, \.mediaType])     // a movie and a tv show can share an id, so unique means id + type together

    // ? marks unfilled properties as nil - missing data
    var id: Int?
    var title: String?  // for movies
    var name: String?   // for tv
    var overview: String?
    var posterPath: String?
    var mediaType: String?  // "movie" or "tv", set by DataFetcher since most tmdb lists don't include it
    var releaseDate: String?    // "yyyy-mm-dd", movies send release_date and tv sends first_air_date
    var voteAverage: Double?    // tmdb rating out of 10

    init(id: Int? = nil, title: String? = nil, name: String? = nil, overview: String? = nil, posterPath: String? = nil, mediaType: String? = nil, releaseDate: String? = nil, voteAverage: Double? = nil) {
         self.id = id
        self.title = title
        self.name = name
        self.overview = overview
        self.posterPath = posterPath
        self.mediaType = mediaType
        self.releaseDate = releaseDate
        self.voteAverage = voteAverage
    }
    
    enum CodingKeys: CodingKey {
        case id
        case title
        case name
        case overview
        case posterPath
        case releaseDate
        case firstAirDate
        case voteAverage
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decodeIfPresent(Int.self, forKey: .id)
        title = try container.decodeIfPresent(String.self, forKey: .title)
        name = try container.decodeIfPresent(String.self, forKey: .name)
        overview = try container.decodeIfPresent(String.self, forKey: .overview)
        posterPath = try container.decodeIfPresent(String.self, forKey: .posterPath)
        mediaType = nil     // not in the json, DataFetcher fills it in
        releaseDate = try container.decodeIfPresent(String.self, forKey: .releaseDate)
            ?? container.decodeIfPresent(String.self, forKey: .firstAirDate)
        voteAverage = try container.decodeIfPresent(Double.self, forKey: .voteAverage)
    }
    
    // tv uses name and movies use title, this gives whichever one is there
    var displayName: String {
        (name ?? title) ?? ""
    }

    // first 4 characters of the release date, nil when tmdb has no date
    var releaseYear: String? {
        guard let releaseDate, releaseDate.count >= 4 else { return nil }
        return String(releaseDate.prefix(4))
    }

    // true if this title is in the saved list, matches id + media type since a movie and a tv show can share an id
    func isSaved(in savedTitles: [Title]) -> Bool {
        savedTitles.contains { $0.id == id && $0.mediaType == mediaType }
    }
    
    // sample poster urls, only used by previewTitles
    private static let previewPosterURL1 = "https://image.tmdb.org/t/p/w500/iXD2VjzyXmOGJrR0Kt46IUpH3DE.jpg"
    private static let previewPosterURL2 = "https://image.tmdb.org/t/p/w500/bvYjhsbxOBwpm8xLE5BhdA3a8CZ.jpg"
    private static let previewPosterURL3 = "https://image.tmdb.org/t/p/w500/wFSpyMsp7H0ttERbxY7Trlv8xry.jpg"

    // for testing
    static var previewTitles = [
        Title(id: 1, title: "Monsters Inc", name: "Monsters Inc", overview: "A movie about Monsters Inc", posterPath: previewPosterURL1, mediaType: "movie", releaseDate: "2001-11-02", voteAverage: 7.8),
        Title(id: 2, title: "Pulp Fiction", name: "Pulp Fiction", overview: "A movie about Pulp Fiction", posterPath: previewPosterURL2, mediaType: "movie"),
        Title(id: 3, title: "Movie movie", name: "Movie movie", overview: "A movie about Movies", posterPath: previewPosterURL3, mediaType: "movie"),
        Title(id: 4, title: "No Poster", name: "No Poster", overview: "A movie with no poster", posterPath: nil, mediaType: "movie")  // shows the fallback image in previews
    ]
}
