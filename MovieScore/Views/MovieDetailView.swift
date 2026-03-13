//
//  MovieDetailView.swift
//  MovieScore
//
//  Movie detail screen showing full movie information
//

import SwiftUI

/// Detail view showing full movie information
/// Displays: poster, title, overview, vote_average
/// Optional: favorite functionality with local storage
struct MovieDetailView: View {
    let movie: Movie
    let movieService: MovieService
    
    @EnvironmentObject var favoritesStorage: FavoritesStorage
    @State private var isFavorite: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Movie poster
                AsyncImage(url: URL(string: movieService.getPosterURL(posterPath: movie.posterPath))) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(height: 400)
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                            .frame(height: 400)
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 400)
                .clipped()
                
                VStack(alignment: .leading, spacing: 16) {
                    // Movie title
                    Text(movie.title)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.horizontal)
                    
                    // TMDb score
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text("TMDb Score: \(String(format: "%.1f", movie.voteAverage))")
                            .font(.headline)
                    }
                    .padding(.horizontal)
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // Overview
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Overview")
                            .font(.headline)
                        Text(movie.overview)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                // Heart button for favorites
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        favoritesStorage.toggleFavorite(movie: movie)
                        isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
                    }
                }) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(isFavorite ? .red : .primary)
                        .font(.title3)
                }
            }
        }
        .onAppear {
            isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
        }
        .onChange(of: favoritesStorage.favoriteMovieIds) { _ in
            isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
        }
    }
}

#Preview {
    NavigationView {
        MovieDetailView(
            movie: Movie(
                id: 1,
                title: "Sample Movie",
                overview: "This is a sample movie overview that describes the plot and story of the movie.",
                voteAverage: 8.5,
                posterPath: "/sample.jpg",
                backdropPath: "/sample_backdrop.jpg"
            ),
            movieService: MovieService()
        )
        .environmentObject(FavoritesStorage())
    }
}
