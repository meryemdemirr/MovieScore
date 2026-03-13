//
//  MovieService.swift
//  MovieScore
//
//  Created by Meryem Demir on 13.03.2026.
//

import Foundation

/// Service class for fetching movies from TMDb API
class MovieService: ObservableObject {
    // TMDb API configuration
    private let apiKey = "71d40113208a23f015fd42a9470d4f12"
    private let baseURL = "https://api.themoviedb.org/3"
    private let imageBaseURL = "https://image.tmdb.org/t/p/w500"
    private let backdropBaseURL = "https://image.tmdb.org/t/p/w1280"
    
    /// Fetches popular movies from TMDb API
    /// - Returns: Array of Movie objects
    func fetchPopularMovies() async throws -> [Movie] {
        let endpoint = "\(baseURL)/movie/popular"
        return try await fetchMovies(from: endpoint)
    }
    
    /// Fetches movies by genre ID from TMDb API
    /// Uses /discover/movie endpoint with with_genres parameter to filter movies by specific genre
    /// - Parameter genreId: The genre ID (e.g., 16 for Animation, 28 for Action, 35 for Comedy)
    /// - Returns: Array of Movie objects filtered by the specified genre
    /// - Note: This ensures movies are correctly categorized and displayed in the right category row
    func fetchMoviesByGenre(genreId: Int) async throws -> [Movie] {
        let endpoint = "\(baseURL)/discover/movie"
        guard var urlComponents = URLComponents(string: endpoint) else {
            throw URLError(.badURL)
        }
        
        // Query parameters ensure movies are filtered by genre
        // with_genres parameter filters results to ONLY include movies with the specified genre
        urlComponents.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "language", value: "en-US"),
            URLQueryItem(name: "with_genres", value: "\(genreId)"),  // Genre filter - ensures correct category assignment
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "sort_by", value: "popularity.desc")   // Sort by popularity for best results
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
    
    /// Generic method to fetch movies from any endpoint
    /// - Parameter endpoint: The API endpoint URL
    /// - Returns: Array of Movie objects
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
    
    /// Constructs the full poster image URL from poster path
    /// - Parameter posterPath: The poster path from the API
    /// - Returns: Full URL string for the poster image
    func getPosterURL(posterPath: String) -> String {
        return imageBaseURL + posterPath
    }
    
    /// Constructs the full backdrop image URL from backdrop path
    /// - Parameter backdropPath: The backdrop path from the API
    /// - Returns: Full URL string for the backdrop image
    func getBackdropURL(backdropPath: String) -> String {
        return backdropBaseURL + backdropPath
    }
}
