//
//  FeaturedMovieView.swift
//  MovieScore
//
//  Featured movie hero section displayed at the top of the home screen
//

import SwiftUI

/// Featured movie view with large backdrop image and title overlay
/// Displays the most popular movie at the top of the screen
struct FeaturedMovieView: View {
    let movie: Movie
    let movieService: MovieService
    
    var body: some View {
        NavigationLink(destination: MovieDetailView(movie: movie, movieService: movieService)) {
            ZStack(alignment: .bottomLeading) {
                backdropImage
                gradientOverlay
                movieInfoOverlay
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Backdrop Image
    private var backdropImage: some View {
        let pathToUse: String = movie.backdropPath ?? movie.posterPath
        let backdropURLString = movieService.getBackdropURL(backdropPath: pathToUse)
        let backdropURL = URL(string: backdropURLString)
        
        return AsyncImage(url: backdropURL) { phase in
            backdropImageContent(phase: phase)
        }
        .frame(height: 500)
        .clipped()
    }
    
    // MARK: - Backdrop Image Content
    @ViewBuilder
    private func backdropImageContent(phase: AsyncImagePhase) -> some View {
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
                        .font(.system(size: 50))
                )
        @unknown default:
            EmptyView()
        }
    }
    
    // MARK: - Gradient Overlay
    private var gradientOverlay: some View {
        LinearGradient(
            gradient: Gradient(colors: [Color.clear, Color.black.opacity(0.8)]),
            startPoint: .top,
            endPoint: .bottom
        )
        .frame(height: 500)
    }
    
    // MARK: - Movie Info Overlay
    private var movieInfoOverlay: some View {
        VStack(alignment: .leading, spacing: 8) {
            movieTitle
            movieRating
            movieOverview
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var movieTitle: some View {
        Text(movie.title)
            .font(.system(size: 32, weight: .bold))
            .foregroundColor(.white)
            .lineLimit(2)
    }
    
    private var movieRating: some View {
        HStack(spacing: 8) {
            Image(systemName: "star.fill")
                .foregroundColor(.yellow)
            Text(String(format: "%.1f", movie.voteAverage))
                .foregroundColor(.white)
                .font(.headline)
        }
    }
    
    private var movieOverview: some View {
        Text(movie.overview)
            .font(.subheadline)
            .foregroundColor(.white.opacity(0.9))
            .lineLimit(3)
    }
}

#Preview {
    FeaturedMovieView(
        movie: Movie(
            id: 1,
            title: "Sample Movie",
            overview: "This is a sample movie overview.",
            voteAverage: 8.5,
            posterPath: "/sample.jpg",
            backdropPath: "/sample_backdrop.jpg"
        ),
        movieService: MovieService()
    )
}
