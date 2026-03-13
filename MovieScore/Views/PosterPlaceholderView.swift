//
//  PosterPlaceholderView.swift
//  MovieScore
//
//  Placeholder view shown during loading to maintain consistent layout
//

import SwiftUI

/// Placeholder view for movie posters during loading
/// Maintains the same dimensions as MoviePosterCardView to prevent layout shifts
struct PosterPlaceholderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Placeholder poster with loading indicator
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 120, height: 180)
                .overlay(
                    ProgressView()
                        .tint(.white)
                )
            
            // Vertical spacing between poster and title (matches MoviePosterCardView: 6 points)
            Spacer()
                .frame(height: 6)
            
            // Placeholder title (below poster, left-aligned)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.2))
                .frame(width: 120, height: 12)
            
            // Small spacing before rating (matches MoviePosterCardView: 4 points)
            Spacer()
                .frame(height: 4)
            
            // Placeholder rating
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.2))
                .frame(width: 60, height: 10)
        }
        .frame(width: 120, alignment: .leading)
    }
}

#Preview {
    HStack {
        PosterPlaceholderView()
        PosterPlaceholderView()
        PosterPlaceholderView()
    }
    .padding()
    .background(Color.black)
}
