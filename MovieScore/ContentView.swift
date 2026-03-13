//
//  ContentView.swift
//  MovieScore
//
//  Minimal SwiftUI view demonstrating TMDb API integration
//  Ready for rebuilding UI from scratch
//

import SwiftUI

struct ContentView: View {
    @StateObject private var movieService = MovieService()
    @State private var movies: [Movie] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if isLoading {
                    ProgressView("Loading movies...")
                } else if let error = errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.largeTitle)
                            .foregroundColor(.orange)
                        Text("Error")
                            .font(.headline)
                        Text(error)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button("Retry") {
                            loadMovies()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    Text("Movies loaded: \(movies.count)")
                        .font(.headline)
                    
                    // Example: Display first movie title
                    if let firstMovie = movies.first {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("First Movie:")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(firstMovie.title)
                                .font(.title3)
                                .fontWeight(.semibold)
                            Text(firstMovie.overview)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(3)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }
            .navigationTitle("MovieScore")
            .onAppear {
                if movies.isEmpty {
                    loadMovies()
                }
            }
        }
    }
    
    /// Example: Fetch popular movies using MovieService
    private func loadMovies() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let fetchedMovies = try await movieService.fetchPopularMovies()
                await MainActor.run {
                    self.movies = fetchedMovies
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
    ContentView()
}
