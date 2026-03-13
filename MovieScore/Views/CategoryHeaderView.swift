//
//  CategoryHeaderView.swift
//  MovieScore
//
//  Category title header displayed above each horizontal movie row
//

import SwiftUI

/// Category header text (e.g., "Teen Series", "Comedy", "Popular Choices", "Action")
/// Always visible above the horizontal scrollable movie row
/// Netflix-style: Bold, prominent titles that are always visible
/// 
/// IMPORTANT: Category title MUST accurately describe the movies in the row below
/// Movies are filtered by genre via TMDb API to ensure correct category assignment
struct CategoryHeaderView: View {
    let title: String  // Category name that matches the genre of movies displayed below
    
    var body: some View {
        // Netflix-style: Bold, prominent category title
        // Always visible, never scrolls away - even during loading or when movies array is empty
        // Horizontal padding (16pt) ensures alignment with first movie poster below
        Text(title)
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)  // Matches movie row leading padding for perfect alignment
            .padding(.top, 16)
            .padding(.bottom, 10)
    }
}

#Preview {
    CategoryHeaderView(title: "Action")
        .background(Color.black)
}
