//
//  FeaturedMovieView.swift
//  MovieScore
//

import SwiftUI


struct FeaturedMovieView: View {
    let movie: Movie
    let movieService: MovieService
    
    @EnvironmentObject var favoritesStorage: FavoritesStorage
    @State private var isFavorite: Bool = false
    
    var body: some View {
        NavigationLink(destination: MovieDetailView(movie: movie, movieService: movieService)) {
            ZStack {
                // Wide horizontal backdrop image
                backdropImage
                
                // Gradient overlay for text readability
                gradientOverlay
                
                // Title overlay on bottom-left
                VStack {
                    Spacer()
                    HStack {
                        titleOverlay
                        Spacer()
                    }
                }
                
                // Heart button overlay in top-right corner
                VStack {
                    HStack {
                        Spacer()
                        favoriteButton
                            .padding(16)
                    }
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 200) // Landscape-style height
            .cornerRadius(12)
            .clipped()
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .onAppear {
            isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
        }
        .onChange(of: favoritesStorage.favoriteMovieIds) { _ in
            isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
        }
    }

    private var backdropImage: some View {
        let backdropURLString: String
        if let backdropPath = movie.backdropPath {
            backdropURLString = movieService.getBackdropURL(backdropPath: backdropPath)
        } else {
            // Fallback to poster if no backdrop available
            backdropURLString = movieService.getPosterURL(posterPath: movie.posterPath)
        }
        let backdropURL = URL(string: backdropURLString)
        
        return AsyncImage(url: backdropURL) { phase in
            backdropImageContent(phase: phase)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .clipped()
    }
    

    @ViewBuilder
    private func backdropImageContent(phase: AsyncImagePhase) -> some View {
        switch phase {
        case .empty:
            emptyBackdropState
        case .success(let image):
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        case .failure:
            failureBackdropState
        @unknown default:
            EmptyView()
        }
    }
    
    
    private var emptyBackdropState: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .overlay(ProgressView().tint(.white))
            .frame(maxWidth: .infinity)
            .frame(height: 200)
    }
    
   
    private var failureBackdropState: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .overlay(
                Image(systemName: "photo")
                    .foregroundColor(.white)
                    .font(.system(size: 40))
            )
            .frame(maxWidth: .infinity)
            .frame(height: 200)
    }
    
  
    private var gradientOverlay: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.black.opacity(0.7),  // Stronger at bottom for text
                Color.black.opacity(0.3),  // Medium in middle
                Color.clear                // Transparent at top
            ]),
            startPoint: .bottom,
            endPoint: .top
        )
        .frame(height: 200)
    }
    
   
    private var titleOverlay: some View {
        Text(movie.title)
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(.white)
            .lineLimit(2)
            .multilineTextAlignment(.leading)
            .shadow(color: .black.opacity(0.8), radius: 4, x: 0, y: 2)
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    
    private var favoriteButton: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                favoritesStorage.toggleFavorite(movie: movie)
                isFavorite = favoritesStorage.isFavorite(movieId: movie.id)
            }
        }) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundColor(isFavorite ? .red : .white)
                .font(.system(size: 18, weight: .semibold))
                .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                .padding(8)
                .background(
                    Circle()
                        .fill(Color.black.opacity(0.4))
                )
        }
        .buttonStyle(.plain)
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
    .environmentObject(FavoritesStorage())
    .background(Color.black)
}
