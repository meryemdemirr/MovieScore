//
//  CategoryHeaderView.swift
//  MovieScore
//
//  Category title header displayed above each horizontal movie row
//

import SwiftUI


struct CategoryHeaderView: View {
    let title: String
    
    var body: some View {
        
        Text(title)
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)  
            .padding(.top, 16)
            .padding(.bottom, 10)
    }
}

#Preview {
    CategoryHeaderView(title: "Action")
        .background(Color.black)
}
