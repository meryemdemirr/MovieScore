//
//  MainTabView.swift
//  MovieScore
//
//  Main tab bar view with Home and Favorites tabs
//

import SwiftUI

/// Main tab view containing Home and Favorites tabs
/// Tab bar is fixed at the bottom with clear icons and titles
/// Maintains dark theme and consistent styling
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
