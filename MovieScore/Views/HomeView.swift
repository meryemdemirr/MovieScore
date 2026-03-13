//
//  HomeView.swift
//  MovieScore
//
//  Main home screen with featured movie and category sections
//

import SwiftUI

/// Netflix-style home view with featured movie and horizontal category rows
struct HomeView: View {
    @StateObject private var movieService = MovieService()
    
    @State private var featuredMovie: Movie?
    @State private var popularMovies: [Movie] = []
    @State private var actionMovies: [Movie] = []
    @State private var comedyMovies: [Movie] = []
    @State private var animationMovies: [Movie] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    // MARK: - TMDb Genre IDs
    // Verified TMDb API genre IDs for correct category filtering:
    // - Action: 28 (Action movies)
    // - Comedy: 35 (Comedy movies)
    // - Animation: 16 (Animated movies - used for "Teen Series" category)
    // Note: "Popular Choices" uses /movie/popular endpoint (not genre-filtered)
    private let actionGenreId = 28      // Action genre
    private let comedyGenreId = 35      // Comedy genre
    private let animationGenreId = 16   // Animation genre (used for "Teen Series")
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background for Netflix-style look
                Color.black.ignoresSafeArea()
                
                if let error = errorMessage {
                    errorView(error: error)
                } else {
                    moviesContentView
                }
            }
            .navigationTitle("MovieScore")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(.dark)
            .onAppear {
                if featuredMovie == nil {
                    loadAllMovies()
                }
            }
        }
    }
    
    // MARK: - Error View
    private func errorView(error: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            Text("Error loading movies")
                .font(.headline)
                .foregroundColor(.white)
            Text(error)
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Retry") {
                loadAllMovies()
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    // MARK: - Movies Content View
    // Netflix-style: Only category rows, no featured movie at top
    // Screen is never empty - categories always visible
    private var moviesContentView: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Optional: Featured movie (commented out for Netflix-style layout)
                // Uncomment if you want featured movie at top
                /*
                if let featured = featuredMovie {
                    FeaturedMovieView(movie: featured, movieService: movieService)
                        .padding(.bottom, 24)
                }
                */
                
                // Category sections - ALWAYS visible, even during loading
                // Categories start immediately, no empty screen
                categoryRowsSection
            }
        }
    }
    
    // MARK: - Featured Movie Placeholder
    private var featuredMoviePlaceholder: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(height: 500)
            .overlay(
                ProgressView()
                    .tint(.white)
            )
    }
    
    // MARK: - Category Rows Section
    // Netflix-style: Manual category titles, always visible
    // All categories are ALWAYS shown with their titles, even during loading
    // Screen is never empty - categories appear immediately
    // 
    // IMPORTANT: Each category title MUST match the movies displayed:
    // - "Teen Series" → Animation genre (ID: 16) movies
    // - "Comedy" → Comedy genre (ID: 35) movies
    // - "Popular Choices" → Popular movies (not genre-filtered)
    // - "Action" → Action genre (ID: 28) movies
    @ViewBuilder
    private var categoryRowsSection: some View {
        // Category titles are manually assigned and MUST match the movie data
        // Each category is ALWAYS shown, even during loading
        // Movies are filtered by genre via TMDb API to ensure correct category assignment
        
        // Teen Series: Animation genre movies (Genre ID: 16)
        categoryRow(title: "Teen Series", movies: animationMovies, isLoading: isLoading && animationMovies.isEmpty)
        
        // Comedy: Comedy genre movies (Genre ID: 35)
        categoryRow(title: "Comedy", movies: comedyMovies, isLoading: isLoading && comedyMovies.isEmpty)
        
        // Popular Choices: Popular movies from /movie/popular endpoint (not genre-filtered)
        categoryRow(title: "Popular Choices", movies: popularMovies, isLoading: isLoading && popularMovies.isEmpty)
        
        // Action: Action genre movies (Genre ID: 28)
        categoryRow(title: "Action", movies: actionMovies, isLoading: isLoading && actionMovies.isEmpty)
        
        // Easy to add more categories here (ensure genre ID matches category title):
        // categoryRow(title: "Horror", movies: horrorMovies, isLoading: isLoading && horrorMovies.isEmpty)
        // categoryRow(title: "Drama", movies: dramaMovies, isLoading: isLoading && dramaMovies.isEmpty)
    }
    
    // MARK: - Helper: Category Row
    // Creates a CategorySectionView with manual title
    // Category title remains visible at all times (during loading and after data loads)
    // Fixed: Always creates the view, ensuring title is always visible
    private func categoryRow(title: String, movies: [Movie], isLoading: Bool) -> some View {
        CategorySectionView(
            title: title,  // Manual title (not from TMDb) - always shown
            movies: movies,
            movieService: movieService,
            isLoading: isLoading
        )
        .padding(.bottom, 24)
    }
    
    // MARK: - Data Loading
    /// Loads all movies (featured, popular, and by category)
    /// Movies are filtered by genre via TMDb API to ensure correct category assignment
    /// Each category receives movies filtered by its specific genre ID
    private func loadAllMovies() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Fetch popular movies (for "Popular Choices" category)
                // Note: Popular movies are NOT genre-filtered - they come from /movie/popular endpoint
                let popular = try await movieService.fetchPopularMovies()
                
                // Fetch movies by genre in parallel
                // Each genre fetch ensures movies are correctly filtered for their category
                async let action = movieService.fetchMoviesByGenre(genreId: actionGenreId)      // Action genre (ID: 28)
                async let comedy = movieService.fetchMoviesByGenre(genreId: comedyGenreId)      // Comedy genre (ID: 35)
                async let animation = movieService.fetchMoviesByGenre(genreId: animationGenreId) // Animation genre (ID: 16)
                
                let (act, com, anim) = try await (action, comedy, animation)
                
                await MainActor.run {
                    // Assign movies to their correct categories
                    // Each array contains ONLY movies from its specific genre (except Popular)
                    self.popularMovies = popular      // Popular movies (any genre)
                    self.featuredMovie = popular.first
                    self.actionMovies = act           // Action genre movies only
                    self.comedyMovies = com           // Comedy genre movies only
                    self.animationMovies = anim       // Animation genre movies only
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
}

#Preview {
    HomeView()
}
