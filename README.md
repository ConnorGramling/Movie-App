# Movie-App

## Setup Instructions
- Change 'YourAPIConfig' to just 'APIConfig' (in `Movie App/Networking/`)

## Bugs
- Trailer player goes blank for a second and reloads when switching back to a tab that has a detail page open (YoutubePlayer reloads in updateUIView)

## Error handling to add

## Cleanup

## Future Features
- delete saved animation
- when pressing saved button again unsaves and removes from saved list

## Style updates
- Change search tv/movie switch icon into a pill switch in center header
- update home screen featured title buttons to better match details page button
- each pages style

## AI Feature (on hold)
The AI Picks tab is a chat with Movie Picker. It asks its own questions based on what the user is in the mood for, then suggests titles from TMDB that open the detail screen.

- Change the AI model: `ClaudeModel.current` in `Movie App/Networking/ClaudeModel.swift`
- Change how the bot talks: `Movie App/Support/ClaudePrompt.swift`
- Change the bot's name: `chatBotNameString` in `Movie App/Support/Constants.swift`

### Possible issues
- The Claude key is inside the built app, so it's personal use only. Sharing the app would mean moving the Claude call to a server
- TMDB's terms limit using it with AI apps, ask TMDB before sharing the app
- The bot sometimes describes its picks in the message and then again on the cards
- Picks can miss, like a kids movie with scary parts after saying nothing scary. It also may not know new releases
- If every pick was already shown in the chat, it says "Couldn't load those titles" even though nothing failed
- The whole chat is sent with every message, so very long chats get slower and cost more
- New Chat clears everything right away without asking
- Not tested yet: a real iPhone, turning the internet off, and Try Again after the connection comes back

### Possible updates
- More chat styling so it feels closer to iOS Messages
- Keep chats after closing the app
- Try the Sonnet model if the replies feel too plain (about 1-3 cents a chat instead of a tenth of a cent)
- More variety in the greeting, it's almost the same every time
- Save button on the suggested titles
- Use the saved list so it doesn't suggest titles already saved
