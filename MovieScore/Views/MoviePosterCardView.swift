//
//  MoviePosterCardView.swift
//  MovieScore
//
//  Individual movie poster card used in horizontal category rows
//

import SwiftUI

/// Movie poster card for category rows
/// Displays: Movie poster image, title below poster, TMDb rating, and favorite button
/// Fixed aspect ratio (2:3) ensures consistent size across all categories
struct MoviePosterCardView: View {
    let movie: Movie
    let movieService: MovieService
    
    @EnvironmentObject var favoritesStorage: FavoritesStorage
    @State private var isFavorite: Bool = false
    
    var body: some View {
        // VStack: Poster on top, title below with spacing, rating at bottom
        // Alignment: .leading ensures title aligns with poster's left edge
        VStack(alignment: .leading, spacing: 0) {
            posterImage
            
            // Vertical spacing between poster and title (6 points)
            Spacer()
                .frame(height: 6)
            
            // Title below poster, left-aligned with poster's leading edge
            movieTitle
            
            // Small spacing before rating
            Spacer()
                .frame(height: 4)
            
            movieRating
        }
        // Fixed width ensures consistent card size and prevents cutoff
        .frame(width: 120, alignment: .leading)
        .onAppear {
            isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
        }
        .onChange(of: favoritesStorage.favoriteMovieIds) { _ in
            isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
        }
    }
    
    // MARK: - Poster Image
    // Fixed dimensions: 120x180 maintains 2:3 aspect ratio (standard poster ratio)
    // Includes heart button overlay in top-right corner
    private var posterImage: some View {
        let posterURLString = movieService.getPosterURL(posterPath: movie.posterPath)
        let posterURL = URL(string: posterURLString)
        
        return ZStack(alignment: .topTrailing) {
            AsyncImage(url: posterURL) { phase in
                posterImageContent(phase: phase)
            }
            .frame(width: 120, height: 180)
            .aspectRatio(2/3, contentMode: .fit)
            .cornerRadius(8)
            .clipped()
            
            // Heart button overlay in top-right corner
            favoriteButton
                .padding(6)
        }
        .frame(width: 120, height: 180)
    }
    
    // MARK: - Poster Image Content
    @ViewBuilder
    private func posterImageContent(phase: AsyncImagePhase) -> some View {
        switch phase {
        case .empty:
            emptyPosterState
        case .success(let image):
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        case .failure:
            failurePosterState
        @unknown default:
            EmptyView()
        }
    }
    
    // MARK: - Empty Poster State
    private var emptyPosterState: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .overlay(ProgressView().tint(.white))
            .frame(width: 120, height: 180)
    }
    
    // MARK: - Failure Poster State
    private var failurePosterState: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .overlay(
                Image(systemName: "photo")
                    .foregroundColor(.white)
            )
            .frame(width: 120, height: 180)
    }
    
    // MARK: - Movie Title
    // Title is below the poster, left-aligned with poster's leading edge
    // Fully visible and readable, no cutting off
    private var movieTitle: some View {
        Text(movie.title)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(.white)
            .lineLimit(2)
            .multilineTextAlignment(.leading)
            .frame(width: 120, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
    
    // MARK: - Movie Rating
    private var movieRating: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .foregroundColor(.yellow)
                .font(.system(size: 10))
            Text(String(format: "%.1f", movie.voteAverage))
                .font(.caption2)
                .foregroundColor(.gray)
        }
    }
    
    // MARK: - Favorite Button
    // Heart button overlay on poster (top-right corner)
    private var favoriteButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                favoritesStorage.toggleFavorite(movie: movie)
                isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
            }
        }) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundColor(isFavorite ? .red : .white)
                .font(.system(size: 16, weight: .semibold))
                .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                .padding(6)
                .background(
                    Circle()
                        .fill(Color.black.opacity(0.4))
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    HStack {
        MoviePosterCardView(
            movie: Movie(
                id: 1,
                title: "Sample Movie",
                overview: "Overview",
                voteAverage: 8.5,
                posterPath: "/sample.jpg",
                backdropPath: nil
            ),
            movieService: MovieService()
        )
        .environmentObject(FavoritesStorage())
    }
    .padding()
    .background(Color.black)
}
