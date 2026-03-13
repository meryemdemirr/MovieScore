# MovieScore - Netflix-Style iOS SwiftUI Movie App

A complete Netflix-style iOS SwiftUI application for browsing movies from TMDb API with horizontal scrolling categories, featured movies, and personal rating features.

## Features

### Home Screen (Netflix-Style)
- **Featured Movie**: Large hero movie at the top with backdrop image, title, and overview
- **Category Sections**: Multiple horizontally scrollable categories (Popular, Action, Animation, Horror)
- **Category Headers**: Always visible category titles that never disappear
- **Horizontal Scrolling**: Smooth horizontal scrolling with first poster fully aligned to left edge
- **Loading Placeholders**: Skeleton placeholders during loading to maintain layout consistency
- **Fixed Poster Sizes**: Consistent 120x180 poster dimensions with 2:3 aspect ratio

### Movie Detail Screen
- Full movie poster and information
- TMDb score display
- Movie overview
- Personal rating system (1-5 stars)
- Comment functionality
- Favorites support (heart button)

### Additional Features
- **Favorites Tab**: View all favorited movies
- **Local Storage**: Reviews and favorites saved using UserDefaults
- **Modern UI**: Dark theme with Netflix-style red accent color
- **Responsive Design**: Fully responsive layout with proper spacing

## Project Structure

```
MovieScore/
├── Models/
│   └── Movie.swift                    # Movie model with Codable support
├── Services/
│   ├── MovieService.swift            # TMDb API integration
│   ├── ReviewStorage.swift           # UserDefaults for reviews
│   └── FavoritesStorage.swift        # UserDefaults for favorites
├── Views/
│   ├── HomeView.swift                # Main home screen (lightweight coordinator)
│   ├── FeaturedMovieView.swift       # Hero movie at top
│   ├── CategorySectionView.swift     # Category with horizontal scroll
│   ├── CategoryHeaderView.swift      # Category title header
│   ├── MoviePosterCardView.swift     # Individual movie poster card
│   ├── PosterPlaceholderView.swift   # Loading placeholder
│   ├── MovieDetailView.swift         # Movie detail and review screen
│   ├── FavoritesView.swift           # Favorites list
│   └── MovieListView.swift           # Legacy list view (optional)
└── MovieScoreApp.swift               # App entry point with TabView
```

## Requirements

- iOS 15.0+
- Xcode 14.0+
- Swift 5.0+
- Active internet connection for API calls

## API Configuration

The app uses the TMDb API with the following configuration:
- API Key: `71d40113208a23f015fd42a9470d4f12`
- Endpoint: `https://api.themoviedb.org/3/movie/popular`
- Image Base URL: `https://image.tmdb.org/t/p/w500`

## How to Run

1. Open `MovieScore.xcodeproj` in Xcode
2. Select a simulator or connected device
3. Build and run the project (⌘R)

## Features Explained

### Home View
- **Netflix-Style Layout**: Featured movie at top, categories below
- **Category Headers Always Visible**: Headers remain visible during loading and scrolling
- **Horizontal Scrolling**: Each category scrolls horizontally with first poster fully visible
- **Loading States**: Placeholder posters shown during loading to maintain layout
- **Fixed Aspect Ratios**: All posters maintain 2:3 aspect ratio (120x180)

### Category Sections
- **ScrollViewReader**: Ensures first poster aligns perfectly with left edge
- **Scroll Bounce Behavior**: Prevents scrolling left beyond first item
- **Consistent Spacing**: 12pt spacing between posters, 16pt edge padding
- **AsyncImage**: Handles loading, success, and error states gracefully

### Movie Detail View
- Full-size movie poster with AsyncImage
- Complete movie information (title, overview, TMDb score)
- Interactive star rating (1-5 stars)
- Text editor for personal comments
- Favorites toggle (heart button)
- Save/Delete review functionality
- Displays saved reviews with timestamp

### Data Persistence
- **Reviews**: Stored locally using UserDefaults (MovieReview)
- **Favorites**: Stored locally using UserDefaults (full Movie objects)
- Data persists across app launches

## Technical Implementation

### SwiftUI Best Practices
- **Separated Views**: Complex UI split into reusable components
- **Type Safety**: Avoided compiler type-checking errors by breaking down complex expressions
- **AsyncImage**: Used for all image loading with proper error handling
- **ScrollViewReader**: Ensures proper scroll positioning
- **State Management**: Proper use of @StateObject and @State

### API Integration
- **TMDb API**: Fetches popular movies and movies by genre
- **Async/Await**: Modern Swift concurrency for API calls
- **Error Handling**: Comprehensive error states and retry functionality
- **Parallel Loading**: Categories load in parallel for better performance

### Layout & Design
- **Fixed Dimensions**: Posters are 120x180 (2:3 aspect ratio)
- **Consistent Spacing**: 16pt horizontal padding, 12pt between items
- **Dark Theme**: Netflix-style black background
- **Responsive**: Adapts to different screen sizes

## Code Organization

- **Models**: Data structures conforming to Codable for JSON decoding
- **Services**: Business logic for API calls and data storage (ObservableObject)
- **Views**: SwiftUI views split into small, focused components
- **Comments**: All code includes detailed comments explaining functionality
- **Separation of Concerns**: HomeView is lightweight, delegates to specialized views
