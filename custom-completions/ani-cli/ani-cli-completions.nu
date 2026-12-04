# Completions for ani-cli, a command-line anime browser, in the completion language.
# Load with `use ani-cli-completions.nu *`.

# Episode numbers offered for --episode and --range.
const ANI_EPISODES = [1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24]

# An episode, or a range of episodes (`3-7`).
type ani-episodes = [from: int@$ANI_EPISODES ("-" to: int@$ANI_EPISODES)?]

# Help or version instead of a search.
export extern ani-cli [
  (
      --help(-h)  # Show the summary of options
    | --version(-V)  # Show the script version
  )
]

# Browse, stream and download anime from the command line.
@at-most-one [--quality --range]
export extern ani-cli [
    ...query: string@none  # Anime title to search for
    --quality(-q): string@[best worst "360" "480" "720" "1080"]  # Video quality
    --episode(-e): ani-episodes  # Episode, or range of episodes (3-7), to watch
    --range(-r): ani-episodes  # Range of episodes to watch, e.g. 1-6
    --select-nth(-S): int@none  # Select the nth search result
    --skip-title: string@none  # Use the given title as the ani-skip query
    --syncplay(-s)  # Watch together through Syncplay (mpv only)
    --download(-d)  # Download the video instead of playing it
    --continue(-c)  # Continue watching from history
    --delete(-D)  # Delete the watch history
    --logview(-l)  # Show the logs
    --update(-U)  # Update the script
    --nextep-countdown(-N)  # Show a countdown to the next episode
    --vlc(-v)  # Use VLC as the media player
    --skip  # Skip the intro with ani-skip (mpv only)
    --dub  # Play the dubbed version
    --rofi  # Use rofi instead of fzf for the menu
    --no-detach  # Do not detach the player (mpv only)
    --exit-after-play  # Exit after playing and return the player's code
]
