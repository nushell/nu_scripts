# Completions for `spotify_player`, a fast and configurable terminal Spotify client.

const spotify_get_keys = {
    playback: "Current playback state and active track metadata"
    devices: "Available Spotify Connect playback devices"
    "user-playlists": "Playlists owned or followed by the current user"
    "user-liked-tracks": "Saved tracks in the user's Liked Songs library"
    "user-saved-albums": "Albums saved in the user's library"
    "user-followed-artists": "Artists followed by the current user"
    "user-top-tracks": "User's most played tracks"
    queue: "Current playback queue"
}

const spotify_context_types = {
    playlist: "Spotify playlist context"
    album: "Spotify album context"
    artist: "Spotify artist context"
}

const spotify_item_types = {
    playlist: "Spotify playlist item"
    album: "Spotify album item"
    artist: "Spotify artist item"
    track: "Spotify track item"
}

const spotify_edit_actions = {
    add: "Append a track or album to the playlist"
    delete: "Remove a track or album from the playlist"
}

const spotify_shells = {
    bash: "Bourne Again SHell completions"
    elvish: "Elvish shell completions"
    fish: "Friendly Interactive SHell completions"
    powershell: "PowerShell completions"
    zsh: "Z shell completions"
}

const spotify_config_keys = {
    theme: "Color theme name (e.g. default, dracula, gruvbox_dark)"
    client_id: "Spotify application OAuth client ID"
    client_port: "Local UDP client socket port"
    login_redirect_uri: "OAuth redirect URI"
    playback_format: "Playback status format template"
    notify_format: "Desktop notification format record"
    tracks_playback_limit: "Maximum number of tracks queued per context"
    app_refresh_duration_in_ms: "UI refresh interval in milliseconds"
    playback_refresh_duration_in_ms: "Playback state polling interval in milliseconds"
    page_size_in_rows: "Page scroll step size in rows"
    enable_media_control: "Enable OS MPRIS / media key integration"
    enable_streaming: "Enable built-in librespot streaming client"
    enable_notify: "Enable desktop track change notifications"
    enable_cover_image_cache: "Cache downloaded album art on disk"
    default_device: "Preferred Spotify Connect device name"
    "device.name": "Integrated librespot device display name"
    "device.device_type": "Integrated device icon type (speaker, computer, etc.)"
    "device.volume": "Initial integrated device volume percentage (0-100)"
    "device.bitrate": "Integrated streaming bitrate in kbps (96, 160, 320)"
    "device.audio_cache": "Cache streamed audio files locally"
    "device.normalization": "Enable ReplayGain loudness normalization"
    "device.autoplay": "Autoplay similar songs when queue finishes"
}

# Config override key-value assignment (`KEY=VALUE`).
type spotify-config-override = [key: string@$spotify_config_keys | string "=" val: string]

# Required Spotify item selector (`--id` or `--name`).
type spotify-required-target = (
    (
        --id(-i): string    # Target item by Spotify ID
        | --name(-n): string # Target item by display name
    )
)

# Optional Spotify item selector (`--id` or `--name`).
type spotify-optional-target = (
    (
        --id(-i): string    # Target item by Spotify ID
        | --name(-n): string # Target item by display name
    )?
)

# Fast, configurable terminal Spotify player with daemon and CLI control.
@example "Start a daemon that plays music in the background" "spotify_player -d"
@example "Use the specified theme" "spotify_player -t <theme_name>"
@example "Use configuration files (`app.toml`, `keymap.toml`, and `theme.toml`) in the specified directory" "spotify_player -c <path_to_directory>"
export extern spotify_player [
    --theme(-t): string                             # Application color theme name
    --config-folder(-c): directory                  # Path to the application's config folder
    --cache-folder(-C): directory                   # Path to the application's cache folder
    --config-override(-o)*: spotify-config-override # Override a config option (KEY=VALUE)
    --daemon(-d)                                    # Run the application as a background daemon
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]

# Query Spotify data as JSON from the running client.
export extern "spotify_player get" [
    --help(-h)                                      # Print help for get commands
]

# Get Spotify state or user library data by top-level key.
export extern "spotify_player get key" [
    --help(-h)                                      # Print help for get key
    key: string@$spotify_get_keys                   # Data key to retrieve
]

# Get metadata for a specific Spotify playlist, album, artist, or track.
export extern "spotify_player get item" [
    ...spotify-required-target
    --help(-h)                                      # Print help for get item
    item_type: string@$spotify_item_types           # Category of Spotify item to fetch
]

# Control active Spotify playback.
export extern "spotify_player playback" [
    --help(-h)                                      # Print help for playback commands
]

# Start a new playback session (context, track, liked, or radio).
export extern "spotify_player playback start" [
    --help(-h)                                      # Print help for playback start
]

# Start playback of a playlist, album, or artist context.
export extern "spotify_player playback start context" [
    ...spotify-required-target
    --shuffle(-s)                                   # Shuffle tracks within the launched playback
    --help(-h)                                      # Print help for start context
    context_type: string@$spotify_context_types     # Type of context to play
]

# Start playback for a single track.
export extern "spotify_player playback start track" [
    ...spotify-required-target
    --help(-h)                                      # Print help for start track
]

# Start playback from the user's Liked Songs library.
export extern "spotify_player playback start liked" [
    --limit(-l): int                                # Maximum number of liked tracks to play (default: 200)
    --random(-r)                                    # Pick liked tracks randomly instead of from the start
    --help(-h)                                      # Print help for start liked
]

# Start a seed radio station based on a playlist, album, artist, or track.
export extern "spotify_player playback start radio" [
    ...spotify-required-target
    --help(-h)                                      # Print help for start radio
    item_type: string@$spotify_item_types           # Seed item category for radio playback
]

# Toggle between play and pause.
export extern "spotify_player playback play-pause" [
    --help(-h)                                      # Print help for play-pause
]

# Resume current playback if paused or stopped.
export extern "spotify_player playback play" [
    --help(-h)                                      # Print help for play
]

# Pause current playback if playing.
export extern "spotify_player playback pause" [
    --help(-h)                                      # Print help for pause
]

# Skip to the next track in the queue.
export extern "spotify_player playback next" [
    --help(-h)                                      # Print help for next
]

# Return to the previous track.
export extern "spotify_player playback previous" [
    --help(-h)                                      # Print help for previous
]

# Toggle shuffle mode on the active playback.
export extern "spotify_player playback shuffle" [
    --help(-h)                                      # Print help for shuffle
]

# Cycle repeat mode (off, track, context).
export extern "spotify_player playback repeat" [
    --help(-h)                                      # Print help for repeat
]

# Set playback volume percentage or adjust it by a signed offset.
export extern "spotify_player playback volume" [
    --offset                                        # Treat percent as a relative signed delta (-100..100)
    --help(-h)                                      # Print help for volume
    percent: int                                    # Target volume percentage or signed offset
]

# Seek by a signed millisecond offset in the active track.
export extern "spotify_player playback seek" [
    --help(-h)                                      # Print help for seek
    position_offset_ms: int                         # Signed seek offset in milliseconds
]

# Connect active playback to a Spotify Connect device.
export extern "spotify_player connect" [
    ...spotify-required-target
    --help(-h)                                      # Print help for connect
]

# Like (or unlike) the currently playing track.
export extern "spotify_player like" [
    --unlike(-u)                                    # Remove the currently playing track from Liked Songs
    --help(-h)                                      # Print help for like
]

# Authenticate the application with Spotify Web API and librespot.
export extern "spotify_player authenticate" [
    --help(-h)                                      # Print help for authenticate
]

# Generate shell completions for spotify_player.
export extern "spotify_player generate" [
    --help(-h)                                      # Print help for generate
    shell: string@$spotify_shells                   # Target shell to emit completions for
]

# Create, list, edit, fork, import, sync, or delete playlists.
export extern "spotify_player playlist" [
    --help(-h)                                      # Print help for playlist commands
]

# Create a new Spotify playlist.
export extern "spotify_player playlist new" [
    --public(-p)                                    # Set the created playlist to public
    --collab(-c)                                    # Set the created playlist to collaborative
    --help(-h)                                      # Print help for playlist new
    name: string                                    # Display name of the new playlist
    playlist_desc?: string                            # Optional playlist description
]

# Delete (unfollow) a Spotify playlist by ID.
export extern "spotify_player playlist delete" [
    --help(-h)                                      # Print help for playlist delete
    id: string                                      # Spotify playlist ID to delete
]

# Import all tracks from one playlist into another playlist.
export extern "spotify_player playlist import" [
    --delete(-d)                                    # Remove previously imported tracks deleted upstream
    --help(-h)                                      # Print help for playlist import
    from: string                                    # Source Spotify playlist ID
    to: string                                      # Destination Spotify playlist ID
]

# List all playlists owned or followed by the user.
export extern "spotify_player playlist list" [
    --help(-h)                                      # Print help for playlist list
]

# Create a copy of a playlist and track it for future syncs.
export extern "spotify_player playlist fork" [
    --help(-h)                                      # Print help for playlist fork
    id: string                                      # Source Spotify playlist ID to fork
]

# Sync imported tracks for all playlists or a specific playlist.
export extern "spotify_player playlist sync" [
    --delete(-d)                                    # Remove tracks deleted from upstream playlists
    --help(-h)                                      # Print help for playlist sync
    id?: string                                     # Specific destination playlist ID to sync
]

# Add or remove a track or album in a playlist.
export extern "spotify_player playlist edit" [
    (
        --track-id(-t): string                      # Track ID to add or remove
        | --album-id(-a): string                    # Album ID to add or remove
    )
    --help(-h)                                      # Print help for playlist edit
    action: string@$spotify_edit_actions            # Edit operation (add or delete)
    playlist_id: string                             # Target Spotify playlist ID
]

# Search Spotify tracks, albums, artists, and playlists.
export extern "spotify_player search" [
    --help(-h)                                      # Print help for search
    query: string                                   # Search query string
]

# Print compiled-in Cargo features and audio backends.
export extern "spotify_player features" [
    --help(-h)                                      # Print help for features
]

# Print lyrics for a specified track or the currently playing track.
export extern "spotify_player lyrics" [
    ...spotify-optional-target
    --help(-h)                                      # Print help for lyrics
]

# Print help for spotify_player or a subcommand.
export extern "spotify_player help" [
    ...subcommand: string                           # Subcommand path to inspect
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
