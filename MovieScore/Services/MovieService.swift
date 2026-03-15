//
//  MovieService.swift
//  MovieScore
//
//  Created by Meryem Demir on 13.03.2026.
//

import Foundation


class MovieService: ObservableObject {
    // TMDb API configuration
    private let apiKey = "71d40113208a23f015fd42a9470d4f12"
    private let baseURL = "https://api.themoviedb.org/3"
    private let imageBaseURL = "https://image.tmdb.org/t/p/w500"
    private let backdropBaseURL = "https://image.tmdb.org/t/p/w1280"
    
    
    func fetchPopularMovies() async throws -> [Movie] {
        let endpoint = "\(baseURL)/movie/popular"
        return try await fetchMovies(from: endpoint)
    }
    
    
    func fetchMoviesByGenre(genreId: Int) async throws -> [Movie] {
        let endpoint = "\(baseURL)/discover/movie"
        guard var urlComponents = URLComponents(string: endpoint) else {
            throw URLError(.badURL)
        }
        
        
        urlComponents.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "with_genres", value: "\(genreId)"),
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "sort_by", value: "popularity.desc")
        ]
        
        guard let url = urlComponents.url else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoder = JSONDecoder()
        let movieResponse = try decoder.decode(MovieResponse.self, from: data)
        
        return movieResponse.results
    }
    
    
    private func fetchMovies(from endpoint: String) async throws -> [Movie] {
        guard var urlComponents = URLComponents(string: endpoint) else {
            throw URLError(.badURL)
        }
        
        urlComponents.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "page", value: "1")
        ]
        
        guard let url = urlComponents.url else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoder = JSONDecoder()
        let movieResponse = try decoder.decode(MovieResponse.self, from: data)
        
        return movieResponse.results
    }
    
   
    func getPosterURL(posterPath: String) -> String {
        return imageBaseURL + posterPath
    }
    

    func getBackdropURL(backdropPath: String) -> String {
        return backdropBaseURL + backdropPath
    }
}
