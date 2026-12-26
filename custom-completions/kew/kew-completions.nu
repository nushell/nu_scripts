# Completions for `kew`, a terminal music player for the shell.

const kew_builtin_themes = {
    default: "Default 16-color ANSI terminal theme"
    neutral: "Neutral low-saturation terminal theme"
    albumcolors: "Dynamic color palette extracted from album cover art"
    onealbumcolor: "Single accent color extracted from album cover art"
}

# User-installed `.theme` names from kew's themes directory.
@refresh 30sec
def kew-user-themes []: nothing -> list<string> {
    let config_root = ($env.XDG_CONFIG_HOME? | default ($nu.home-dir? | default "~" | path expand | path join ".config"))
    let themes_dir = ($config_root | path join "kew" "themes")
    try {
        %ls $themes_dir
        | where type == file and ($it.name | str ends-with ".theme")
        | get name
        | path basename
        | str replace --regex '\.theme$' ''
    } catch { [] }
}

# Play music from your music library by partial artist, album, folder, or track name.
@global [--nocover --noui --quitonstop --exact --verbose]
export extern kew [
    --help(-h)              # Display help manual and exit
    -?                      # Display help manual and exit
    --version(-v)           # Display version information and exit
    --nocover               # Hide album cover art
    --noui                  # Completely hide the terminal user interface
    --quitonstop(-q)        # Exit automatically after playing the playlist
    --exact(-e)             # Require case-insensitive exact search matches
    --verbose               # Enable verbose diagnostic mode
    ...query: string        # Partial artist, album, folder, or song search terms
]

# Set the path to the music library directory and exit.
export extern "kew path" [
    library_path: directory # Directory containing your music library
]

# Apply a color theme from kew's themes directory.
export extern "kew theme" [
    theme_name: string@$kew_builtin_themes | string@kew-user-themes | string  # Theme name (without .theme extension)
]

# Load and play all songs in the music library.
export extern "kew all" []

# Queue all albums in random order one after another.
export extern "kew albums" []

# Play the `kew favorites.m3u` playlist.
export extern "kew ." []

# Play audio files or directories once without changing the configured library.
export extern "kew play" [
    ...paths: path          # Audio files or directories to play
]

# Search for and play an `.m3u` playlist in the music library.
export extern "kew list" [
    ...playlist_query: string # Partial or exact `.m3u` playlist name
]

# Match and play a directory rather than an individual song.
export extern "kew dir" [
    ...dir_query: string    # Partial or exact directory name to play
]

# Match and play an individual song rather than a directory.
export extern "kew song" [
    ...song_query: string   # Partial or exact song title to play
]

# Shuffle matching tracks, albums, directories, or playlists before playback.
export extern "kew shuffle(random rand)" [
    ...query: string        # Partial artist, album, folder, or song search terms
]

# Search for an `.m3u` playlist and shuffle it before playback.
export extern "kew shuffle list" [
    ...playlist_query: string # Partial or exact `.m3u` playlist name
]

# Shuffle and play specific audio files or directories once.
export extern "kew shuffle play" [
    ...paths: path          # Audio files or directories to shuffle and play
]

# Match a directory and shuffle its tracks before playback.
export extern "kew shuffle dir" [
    ...dir_query: string    # Partial or exact directory name to shuffle
]

# Match an individual song with shuffle mode enabled.
export extern "kew shuffle song" [
    ...song_query: string   # Partial or exact song title to play
]
