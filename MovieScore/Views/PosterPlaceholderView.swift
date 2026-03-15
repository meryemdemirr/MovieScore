//
//  PosterPlaceholderView.swift
//  MovieScore
//
// 

import SwiftUI

struct PosterPlaceholderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 120, height: 180)
                .overlay(
                    ProgressView()
                        .tint(.white)
                )
            
            
            Spacer()
                .frame(height: 6)
        
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.2))
                .frame(width: 120, height: 12)
            
            Spacer()
                .frame(height: 4)
            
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
