//
//  CategorySectionView.swift
//  MovieScore
//
//  Category section with header and horizontally scrollable movie row
//

import SwiftUI


struct CategorySectionView: View {
    let title: String
    let movies: [Movie]
    let movieService: MovieService
    let isLoading: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            CategoryHeaderView(title: title)
            Group {
                if isLoading {
                    loadingView
                } else if movies.isEmpty {
                    emptyStateView
                } else {
                    horizontalScrollView
                }
            }
        }
        
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
  
    private var horizontalScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            ScrollViewReader { proxy in
                movieItemsStack
                    .onAppear {
                        scrollToFirstItem(proxy: proxy)
                    }
            }
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .frame(height: 240)
    }
    
    private var movieItemsStack: some View {
        HStack(spacing: 12) {
            ForEach(movies) { movie in
                NavigationLink(destination: MovieDetailView(movie: movie, movieService: movieService)) {
                    MoviePosterCardView(movie: movie, movieService: movieService)
                }
                .buttonStyle(.plain)
                .id(movie.id)
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 16)
    }
    
  
    private var loadingView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(0..<5, id: \.self) { _ in
                    PosterPlaceholderView()
                }
            }
            .padding(.leading, 16)
            .padding(.trailing, 16)
        }
        .frame(height: 240)
    }
    
    private var emptyStateView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                Text("No movies available")
                    .foregroundColor(.gray)
                    .padding(.leading, 16)
            }
        }
        .frame(height: 240)
    }
    
   
    private func scrollToFirstItem(proxy: ScrollViewProxy) {
        guard let firstMovie = movies.first else { return }
    
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation(.none) {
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
