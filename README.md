# Movie-App
- Change 'YourAPIConfig' to just 'APIConfig'

## Bugs
- Search bar hidden when first opening search

## Error handling to add
- replace try? modelContext.save() in HomeView and TitleDetailView with do/catch and show feedback if save fails
- fetchVideoId returns "" when no trailer found - throw an error or show "No trailer available" instead of a broken player
- SearchView error text should use .errorMessage() instead of custom red styling
- YoutubePlayer guard returns silently when config or bundle id is missing - show something to the user

## Cleanup
- rename NetworkError.badURLResponse - it's really a bad HTTP status code
- search toggle button starts its own Task which can race with the debounced .task(id:) search
 - organize files into folders

## Future Features
- Add no search result handling
- change upcoming and download to use navigationpath instead of link also make give feed back for download
- scroll up to refresh page
- ai movie recommendation
- Style updates
