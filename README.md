# Movie-App
- Change 'YourAPIConfig' to just 'APIConfig'

## Bugs
- Scroll up refresh seeing canceled error often usually when refreshing quickly
- Search bar hidden when first opening search

## Error handling to add
- fetchVideoId returns "" when no trailer found - throw an error or show "No trailer available" instead of a broken player
- SearchView error text should use .errorMessage() instead of custom red styling
- YoutubePlayer guard returns silently when config or bundle id is missing - show something to the user

## Cleanup
- rename download to save and saved and play button to view
- rename NetworkError.badURLResponse - it's really a bad HTTP status code
- search toggle button starts its own Task which can race with the debounced .task(id:) search
- clean up and organize constants
- organize files into folders

## Future Features
- Scroll up refresh only on home add to upcoming
- Add no search result handling
- change upcoming and download to use navigationpath instead of link
- scroll up to refresh page
- ai movie recommendation
- Style updates
- App icon
- Downloaded movies change button to say downloaded
