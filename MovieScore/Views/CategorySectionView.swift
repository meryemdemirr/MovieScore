//
//  CategorySectionView.swift
//  MovieScore
//
//  Category section with header and horizontally scrollable movie row
//

import SwiftUI

/// Category section view
/// Shows category title (always visible) and horizontally scrollable movie posters
/// First movie in each row is fully visible at the left edge, aligned under the category title
/// Layout remains stable during loading to prevent shifts
/// 
/// IMPORTANT: The title parameter MUST match the movies array content:
/// - Movies are filtered by genre via TMDb API before being passed to this view
/// - Category title should accurately describe the genre of movies in the array
struct CategorySectionView: View {
    let title: String          // Category title (e.g., "Action", "Comedy", "Teen Series")
    let movies: [Movie]        // Movies filtered by genre - MUST match the category title
    let movieService: MovieService
    let isLoading: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Category title - ALWAYS visible above ScrollView, regardless of loading state
            // Fixed: Title is rendered first and always visible, outside ScrollView
            // Title remains visible even when movies are loading or array is empty
            CategoryHeaderView(title: title)
            
            // Horizontal scrollable movie row below the title
            // Fixed height ensures layout doesn't shift when data loads
            Group {
                if isLoading {
                    loadingView
                } else if movies.isEmpty {
                    // Show empty state if no movies (shouldn't happen, but handle gracefully)
                    emptyStateView
                } else {
                    horizontalScrollView
                }
            }
        }
        // Ensure the entire section maintains its space
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Horizontal Scroll View
    // ScrollViewReader ensures first item aligns perfectly with left edge
    // Fixed height prevents layout shifts when data loads
    private var horizontalScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            ScrollViewReader { proxy in
                movieItemsStack
                    .onAppear {
                        // Ensure first item scrolls to left edge when row appears
                        // This prevents partial visibility of the first poster
                        scrollToFirstItem(proxy: proxy)
                    }
            }
        }
        // Prevent elastic scrolling left beyond content bounds
        // This ensures users cannot scroll left past the first movie
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        // Fixed height accounts for poster (180) + spacing (6) + title (~30) + rating (~20) + padding
        // Total: ~240 points to accommodate poster and text below
        .frame(height: 240)
    }
    
    // MARK: - Movie Items Stack
    // Horizontal stack of movie posters
    // First movie aligns perfectly under the category title (16pt from left edge)
    // No posters are cut off - first poster is fully visible
    private var movieItemsStack: some View {
        HStack(spacing: 12) {
            ForEach(movies) { movie in
                NavigationLink(destination: MovieDetailView(movie: movie, movieService: movieService)) {
                    MoviePosterCardView(movie: movie, movieService: movieService)
                }
                .buttonStyle(.plain)
                .id(movie.id) // Required for ScrollViewReader to align first item
            }
        }
        // Leading padding: 16pt matches category title padding, ensuring first poster aligns under title
        // This ensures the first movie poster is perfectly aligned under the category header
        // Trailing padding: provides spacing at the end of the row
        .padding(.leading, 16)  // Matches CategoryHeaderView horizontal padding
        .padding(.trailing, 16)
    }
    
    // MARK: - Loading View
    // Shows placeholder posters during loading to maintain layout consistency
    // Same height as horizontalScrollView to prevent layout shifts
    private var loadingView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // Show 5 placeholder cards during loading
                // Same spacing and padding as actual movie cards
                ForEach(0..<5, id: \.self) { _ in
                    PosterPlaceholderView()
                }
            }
            .padding(.leading, 16)
            .padding(.trailing, 16)
        }
        // Fixed height matches horizontalScrollView to prevent layout shifts
        // Same height as horizontalScrollView (240) to accommodate poster + title + rating
        .frame(height: 240)
    }
    
    // MARK: - Empty State View
    // Shown if movies array is empty (shouldn't happen, but handle gracefully)
    private var emptyStateView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                Text("No movies available")
                    .foregroundColor(.gray)
                    .padding(.leading, 16)
            }
        }
        // Fixed height matches other views to prevent layout shifts
        .frame(height: 240)
    }
    
    // MARK: - Scroll To First Item
    // Ensures first poster is fully visible at left edge, aligned under category title
    // Called when movies are loaded to align first poster perfectly
    // First movie aligns with the category title's left edge (16pt from screen edge)
    private func scrollToFirstItem(proxy: ScrollViewProxy) {
        guard let firstMovie = movies.first else { return }
        
        // Small delay ensures UI is fully laid out before scrolling
        // This prevents partial visibility of the first poster
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.none) {
                // .leading anchor ensures first item aligns perfectly with left edge
                // First poster will be fully visible, not half-cut
                // Alignment matches category title padding (16pt from left)
                proxy.scrollTo(firstMovie.id, anchor: .leading)
            }
        }
    }
}

#Preview {
    CategorySectionView(
        title: "Action",
        movies: [],
        movieService: MovieService(),
        isLoading: true
    )
    .background(Color.black)
}
