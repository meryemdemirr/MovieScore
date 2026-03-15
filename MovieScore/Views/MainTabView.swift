//
//  MainTabView.swift
//  MovieScore
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var favoritesStorage = FavoritesStorage()
    
    var body: some View {
        TabView {
            // Home Tab
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            // Favorites Tab
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
        }
        .preferredColorScheme(.dark)
        .environmentObject(favoritesStorage)
    }
}

#Preview {
    MainTabView()
}
