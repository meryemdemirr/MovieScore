//
//  FavoritesView.swift
//  MovieScore
//
//  Favorites tab showing all user's favorited movies
//

import SwiftUI

/// Favorites view displaying all favorited movies in a vertical list
/// Shows placeholder message if no movies are favorited
struct FavoritesView: View {
    @EnvironmentObject var favoritesStorage: FavoritesStorage
    @StateObject private var movieService = MovieService()
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background for Netflix-style look
                Color.black.ignoresSafeArea()
                
                if favoritesStorage.favoriteMovies.isEmpty {
                    emptyStateView
                } else {
                    favoritesList
                }
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
        }
    }
    
    // MARK: - Favorites List
    // Vertical ScrollView showing all favorited movies
    private var favoritesList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(favoritesStorage.favoriteMovies) { movie in
                    NavigationLink(destination: MovieDetailView(movie: movie, movieService: movieService)) {
                        FavoriteMovieRow(movie: movie, movieService: movieService)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - Empty State View
    // Shown when no movies are favorited
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("You have not favorited any movies yet.")
                .font(.headline)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            
            Text("Tap the heart icon on any movie to add it to your favorites.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }
}

// MARK: - Favorite Movie Row
// Individual row item for favorited movies in the list
struct FavoriteMovieRow: View {
    let movie: Movie
    let movieService: MovieService
    @EnvironmentObject var favoritesStorage: FavoritesStorage
    @State private var isFavorite: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            // Movie poster
            AsyncImage(url: URL(string: movieService.getPosterURL(posterPath: movie.posterPath))) { phase in
                switch phase {
                case .empty:
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(ProgressView().tint(.white))
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .overlay(
                            Image(systemName: "photo")
                                .foregroundColor(.white)
                        )
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 80, height: 120)
            .cornerRadius(8)
            .clipped()
            
            // Movie info
            VStack(alignment: .leading, spacing: 8) {
                Text(movie.title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(2)
                
                // TMDb rating
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .font(.system(size: 12))
                    Text(String(format: "%.1f", movie.voteAverage))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            // Heart button (to unfavorite)
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    favoritesStorage.toggleFavorite(movie: movie)
                    isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
                }
            }) {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .foregroundColor(isFavorite ? .red : .gray)
                    .font(.title3)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 8)
        .onAppear {
            isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
        }
        .onChange(of: favoritesStorage.favoriteMovieIds) { _ in
            isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
        }
    }
}

#Preview {
    FavoritesView()
        .environmentObject(FavoritesStorage())
}
