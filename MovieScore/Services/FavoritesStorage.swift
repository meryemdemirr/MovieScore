//
//  FavoritesStorage.swift
//  MovieScore
//
//  Service for managing user favorites using UserDefaults
//

import Foundation

/// Service class for managing user favorites using UserDefaults
class FavoritesStorage: ObservableObject {
    private let favoritesKey = "favoriteMovies"
    private let favoriteIdsKey = "favoriteMovieIds"
    @Published var favoriteMovieIds: Set<Int> = []
    @Published var favoriteMovies: [Movie] = []
    
    init() {
        loadFavorites()
    }
    
    /// Loads all favorite movie IDs and full movie objects from UserDefaults
    private func loadFavorites() {
        // Load favorite IDs
        if let data = UserDefaults.standard.data(forKey: favoriteIdsKey),
           let ids = try? JSONDecoder().decode([Int].self, from: data) {
            favoriteMovieIds = Set(ids)
        }
        
        // Load full movie objects
        if let data = UserDefaults.standard.data(forKey: favoritesKey),
           let movies = try? JSONDecoder().decode([Movie].self, from: data) {
            favoriteMovies = movies
            // Sync IDs with movies
            favoriteMovieIds = Set(movies.map { $0.id })
        }
    }
    
    /// Saves favorite movie IDs to UserDefaults
    private func saveFavoriteIds() {
        let ids = Array(favoriteMovieIds)
        if let encoded = try? JSONEncoder().encode(ids) {
            UserDefaults.standard.set(encoded, forKey: favoriteIdsKey)
        }
    }
    
    /// Saves full movie objects to UserDefaults
    private func saveFavoriteMovies() {
        if let encoded = try? JSONEncoder().encode(favoriteMovies) {
            UserDefaults.standard.set(encoded, forKey: favoritesKey)
        }
    }
    
    /// Adds a movie to favorites
    /// - Parameter movie: The Movie object to add
    func addFavorite(movie: Movie) {
        // Remove if already exists (to update)
        favoriteMovies.removeAll { $0.id == movie.id }
        favoriteMovies.append(movie)
        favoriteMovieIds.insert(movie.id)
        saveFavoriteMovies()
        saveFavoriteIds()
    }
    
    /// Removes a movie from favorites
    /// - Parameter movieId: The ID of the movie to remove
    func removeFavorite(movieId: Int) {
        favoriteMovies.removeAll { $0.id == movieId }
        favoriteMovieIds.remove(movieId)
        saveFavoriteMovies()
        saveFavoriteIds()
    }
    
    /// Checks if a movie is in favorites
    /// - Parameter movieId: The ID of the movie to check
    /// - Returns: True if the movie is favorited, false otherwise
    func isFavorite(movieId: Int) -> Bool {
        return favoriteMovieIds.contains(movieId)
    }
    
    /// Toggles favorite status for a movie
    /// - Parameter movie: The Movie object to toggle
    func toggleFavorite(movie: Movie) {
        if isFavorite(movieId: movie.id) {
            removeFavorite(movieId: movie.id)
        } else {
            addFavorite(movie: movie)
        }
    }
    
    /// Returns all favorite movies
    /// - Returns: Array of favorite Movie objects
    func getAllFavoriteMovies() -> [Movie] {
        return favoriteMovies
    }
}
