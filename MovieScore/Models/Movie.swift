//
//  Movie.swift
//  MovieScore
//
//  Created by Meryem Demir on 13.03.2026.
//

import Foundation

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


struct MovieResponse: Codable {
    let results: [Movie]
}
