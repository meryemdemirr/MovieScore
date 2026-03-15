//
//  FavoritesStorage.swift
//  MovieScore
//
//  Service for managing user favorites using UserDefaults
//

import Foundation

class FavoritesStorage: ObservableObject {
    private let favoritesKey = "favoriteMovies"
    private let favoriteIdsKey = "favoriteMovieIds"
    @Published var favoriteMovieIds: Set<Int> = []
    @Published var favoriteMovies: [Movie] = []
    
    init() {
        loadFavorites()
    }
    
    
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
            favoriteMovieIds = Set(movies.map { $0.id })
        }
    }
    
    private func saveFavoriteIds() {
        let ids = Array(favoriteMovieIds)
        if let encoded = try? JSONEncoder().encode(ids) {
            UserDefaults.standard.set(encoded, forKey: favoriteIdsKey)
        }
    }
    
    
    private func saveFavoriteMovies() {
        if let encoded = try? JSONEncoder().encode(favoriteMovies) {
            UserDefaults.standard.set(encoded, forKey: favoritesKey)
        }
    }
    
    
    func addFavorite(movie: Movie) {
        // Remove if already exists (to update)
        favoriteMovies.removeAll { $0.id == movie.id }
        favoriteMovies.append(movie)
        favoriteMovieIds.insert(movie.id)
        saveFavoriteMovies()
        saveFavoriteIds()
    }
    
    
    func removeFavorite(movieId: Int) {
        favoriteMovies.removeAll { $0.id == movieId }
        favoriteMovieIds.remove(movieId)
        saveFavoriteMovies()
        saveFavoriteIds()
    }
    
    func isFavorite(movieId: Int) -> Bool {
        return favoriteMovieIds.contains(movieId)
    }
    
    
    func toggleFavorite(movie: Movie) {
        if isFavorite(movieId: movie.id) {
            removeFavorite(movieId: movie.id)
        } else {
            addFavorite(movie: movie)
        }
    }
    
    func getAllFavoriteMovies() -> [Movie] {
        return favoriteMovies
    }
}
