//
//  Configuration.swift
//  MovieScore
//
//  Created by Meryem Demir on 13.03.2026.
//

import Foundation

enum Configuration {
    // Reads TMDB_API_KEY from Info.plist, which is populated at build time from Secrets.xcconfig.
    // If the key is missing, the app fails at startup rather than making silent network errors.
    static var tmdbAPIKey: String {
        guard let key = Bundle.main.infoDictionary?["TMDB_API_KEY"] as? String,
              !key.isEmpty,
              key != "your_api_key_here" else {
            fatalError(
                "TMDB_API_KEY bulunamadı veya geçersiz.\n" +
                "Config/Secrets.xcconfig.example dosyasını Config/Secrets.xcconfig olarak kopyalayın " +
                "ve gerçek API anahtarınızı girin."
            )
        }
        return key
    }
}
