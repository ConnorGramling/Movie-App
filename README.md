# Movie-App
Add no search result handling
change upcoming and download to use navigationpath instead of link also make give feed back for download
## Bugs
- Search bar hidden when first opening search

## Error handling to add
- replace try? modelContext.save() in HomeView and TitleDetailView with do/catch and show feedback if save fails
- fetchVideoId returns "" when no trailer found - throw an error or show "No trailer available" instead of a broken player
- SearchView error text should use .errorMessage() instead of custom red styling
- AsyncImage spins forever when posterPath is nil - use phase version and show fallback image
- YoutubePlayer guard returns silently when config or bundle id is missing - show something to the user

## Cleanup
- rename NetworkError.badURLResponse - it's really a bad HTTP status code
- getTitles() sets .fetching even when data is cached, causes flicker on Home
- search toggle button starts its own Task which can race with the debounced .task(id:) search
