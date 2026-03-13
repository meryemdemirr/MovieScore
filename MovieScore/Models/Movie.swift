//
//  Movie.swift
//  MovieScore
//
//  Created by Meryem Demir on 13.03.2026.
//

import Foundation

/// Movie model representing a movie from TMDb API
/// Contains only the essential fields needed for API integration
struct Movie: Codable, Identifiable {
    let id: Int
    let title: String
    let overview: String
    let voteAverage: Double
    let posterPath: String
    let backdropPath: String?
    
    enum CodingKeys: String, CodingKey {
        case id, title, overview
        case voteAverage = "vote_average"
        case posterPath = "poster_path"
        case backdropPath = "backdrop_path"
    }
}

/// Response wrapper for TMDb API movie list
struct MovieResponse: Codable {
    let results: [Movie]
}
