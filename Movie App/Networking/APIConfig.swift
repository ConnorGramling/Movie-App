//
//  APIConfig.swift
//  Movie App
//
//  Created by Connor on 10/17/26.
//

import Foundation

struct APIConfig: Decodable {
    let tmdbBaseURL: String
    let tmdbAPIKey: String
    let youtubeBaseURL: String
    let claudeBaseURL: String
    let claudeAPIKey: String    // private, only goes in APIConfig.json which git ignores
//    let youtubeAPIKey : String      // only used by the old youtube search, extra keys in the json are just ignored
//    let youtubeSearchURL : String
    
    static let shared: APIConfig? = {           //static property
        do {
            return try loadConfig()
        } catch {
            print("Failed to load API config: \(error.localizedDescription)")
            return nil
        }
    }()
    
    private static func loadConfig() throws -> APIConfig {
        guard let url = Bundle.main.url(forResource: "APIConfig", withExtension: "json") else {
            throw APIConfigError.fileNotFound
        }
        
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(APIConfig.self, from: data)
        } catch let error as DecodingError {
            throw APIConfigError.decodingFailed(underlyingError: error)
        } catch {
            throw APIConfigError.dataLoadingFailed(underlyingError: error)
        }
    }
}
