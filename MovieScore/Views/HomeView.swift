//
//  HomeView.swift
//  MovieScore
//
//  Main home screen with featured movie and category sections
//

import SwiftUI

struct HomeView: View {
    @StateObject private var movieService = MovieService()
    
    @State private var featuredMovie: Movie?
    @State private var popularMovies: [Movie] = []
    @State private var actionMovies: [Movie] = []
    @State private var comedyMovies: [Movie] = []
    @State private var animationMovies: [Movie] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    
    private let actionGenreId = 28
    private let comedyGenreId = 35
    private let animationGenreId = 16
    
    var body: some View {
        NavigationView {
            ZStack {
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
  
    private var moviesContentView: some View {
        ScrollView {
            VStack(spacing: 0) {
                
                if let featured = featuredMovie {
                    featuredMovieSection(featured)
                } else if isLoading {
                    featuredMoviePlaceholder
                }
                
                
                categoryRowsSection
            }
        }
    }
    
   
    private func featuredMovieSection(_ movie: Movie) -> some View {
        VStack(alignment: .center, spacing: 0) {
            FeaturedMovieView(movie: movie, movieService: movieService)
        }
        .padding(.top, 16)
        .padding(.bottom, 40) // Extra spacing to separate from category rows
        .frame(maxWidth: .infinity)
    }
    
    
    private var featuredMoviePlaceholder: some View {
        ZStack(alignment: .bottomLeading) {
            Rectangle()
                .fill(Color.gray.opacity(0.3))
                .frame(maxWidth: .infinity)
                .frame(height: 200)
                .cornerRadius(12)
                .overlay(
                    ProgressView()
                        .tint(.white)
                )
            
            // Placeholder for title
            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(width: 200, height: 24)
                .cornerRadius(4)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 40)
        .frame(maxWidth: .infinity)
    }
    

    @ViewBuilder
    private var categoryRowsSection: some View {
        
        categoryRow(title: "Comedy", movies: comedyMovies, isLoading: isLoading && comedyMovies.isEmpty)
        
        categoryRow(title: "Teen Series", movies: animationMovies, isLoading: isLoading && animationMovies.isEmpty)
        
        categoryRow(title: "Action", movies: actionMovies, isLoading: isLoading && actionMovies.isEmpty)
        
    }
    
    
    private func categoryRow(title: String, movies: [Movie], isLoading: Bool) -> some View {
        CategorySectionView(
            title: title,
            movies: movies,
            movieService: movieService,
            isLoading: isLoading
        )
        .padding(.bottom, 24)
    }
    
  
    private func loadAllMovies() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let popular = try await movieService.fetchPopularMovies()
                
                async let action = movieService.fetchMoviesByGenre(genreId: actionGenreId)
                async let comedy = movieService.fetchMoviesByGenre(genreId: comedyGenreId)
                async let animation = movieService.fetchMoviesByGenre(genreId: animationGenreId)
                
                let (act, com, anim) = try await (action, comedy, animation)
                
                await MainActor.run {
                    
                    self.popularMovies = popular
                    self.featuredMovie = popular.first
                    self.actionMovies = act
                    self.comedyMovies = com
                    self.animationMovies = anim      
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
