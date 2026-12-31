# Completions for `termusic` and `termusic-server`, a terminal music and podcast player.

const termusic_backends = {
    rusty: "Built-in Symphonia + Rodio Rust audio backend (default)"
    mpv: "libmpv playback backend"
    gstreamer: "GStreamer multimedia framework backend"
    gst: "Alias for the GStreamer playback backend"
}

const termusic_sort_criteria = {
    alphanumeric: "Sort tracks alphanumerically ascending"
    atoz: "Sort tracks A to Z ascending"
    ztoa: "Sort tracks Z to A descending"
    "first-added": "Sort by oldest added tracks first"
    "last-added": "Sort by most recently added tracks first"
    duration: "Sort by track duration shortest first"
    "lowest-duration": "Sort by track duration shortest first"
    "highest-duration": "Sort by track duration longest first"
    "most-played": "Sort by play count highest first"
    "least-played": "Sort by play count lowest first"
    recency: "Sort by last played timestamp"
    frecency: "Sort by combined play frequency and recency"
}

const termusic_bool_values = {
    "true": "Enable file logging"
    "false": "Disable file logging"
}

# Shared server/client logging and playback flags
type termusic-common-flags = (
    --disable-discord(-d)                           # Disable Discord Rich Presence representation
    --max-depth(-m): int                            # Maximum directory scan depth (default: 4)
    --backend(-b): string@$termusic_backends        # Select audio playback backend
    --log-to-file[=]: string@$termusic_bool_values  # Enable or disable logging to a file
    --log-file: path                                # Log file destination path
    --log-filecolor                                 # Emit ANSI colors in log file output
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
)

# Terminal music and podcast player TUI client.
@example "Open termusic to a specific directory. (It can be set permanently in `~/.config/termusic/config.toml`)" "termusic <path_to_directory>"
@example "Disable showing the album cover for a specific file" "termusic -c <path_to_music_file>"
@example "Display help" "termusic --help"
export extern termusic [
    --hide-cover(-c)                                # Hide album cover art in the TUI
    --disable-cover                                 # Disable album cover support completely
    ...termusic-common-flags
    music_directory?: directory                     # Music root folder (default: ~/Music)
]

# Podcast feed management commands.
export extern "termusic podcast" [
    --help(-h)                                      # Print help for podcast commands
]

# Export podcast feeds to an OPML file.
export extern "termusic podcast export" [
    --help(-h)                                      # Print help for podcast export
    file: path                                      # Output OPML file path
]

# Import podcast feeds from an OPML file.
export extern "termusic podcast import" [
    --help(-h)                                      # Print help for podcast import
    file: path                                      # Input OPML file path
]

# Refresh all subscribed podcast feeds.
export extern "termusic podcast refresh" [
    --help(-h)                                      # Print help for podcast refresh
]

# Playlist ordering and loop mode commands.
export extern "termusic playlist" [
    --help(-h)                                      # Print help for playlist commands
]

# Shuffle the current playlist.
export extern "termusic playlist shuffle" [
    --help(-h)                                      # Print help for playlist shuffle
]

# Sort the current playlist by a criterion.
export extern "termusic playlist sort" [
    --invert(-i)                                    # Invert the default sort direction
    --help(-h)                                      # Print help for playlist sort
    criterion: string@$termusic_sort_criteria       # Criterion to sort playlist tracks by
]

# Cycle playlist loop mode (list -> track -> one -> list).
export extern "termusic playlist cycle-loop" [
    --help(-h)                                      # Print help for playlist cycle-loop
]

# Skip to the next track.
export extern "termusic next(n)" [
    --help(-h)                                      # Print help for next
]

# Skip to the previous track.
export extern "termusic previous(p prev)" [
    --help(-h)                                      # Print help for previous
]

# Resume audio playback.
export extern "termusic play(unpause resume)" [
    --help(-h)                                      # Print help for play
]

# Pause audio playback.
export extern "termusic pause" [
    --help(-h)                                      # Print help for pause
]

# Toggle between play and pause.
export extern "termusic toggle-pause(t play-pause)" [
    --help(-h)                                      # Print help for toggle-pause
]

# Increase playback volume.
export extern "termusic volume-up(v-up volumeup)" [
    --help(-h)                                      # Print help for volume-up
]

# Decrease playback volume.
export extern "termusic volume-down(v-down volumedown)" [
    --help(-h)                                      # Print help for volume-down
]

# Increase playback speed.
export extern "termusic speed-up" [
    --help(-h)                                      # Print help for speed-up
]

# Decrease playback speed.
export extern "termusic speed-down" [
    --help(-h)                                      # Print help for speed-down
]

# Restart the current track from the beginning.
export extern "termusic restart-track" [
    --help(-h)                                      # Print help for restart-track
]

# Seek forward in the current track.
export extern "termusic seek-forward" [
    --help(-h)                                      # Print help for seek-forward
]

# Seek backward in the current track.
export extern "termusic seek-backward" [
    --help(-h)                                      # Print help for seek-backward
]

# Quit the running termusic server.
export extern "termusic quit" [
    --help(-h)                                      # Print help for quit
]

# Print help for termusic or a subcommand.
export extern "termusic help" [
    ...subcommand: string                           # Subcommand path to inspect
]

# Termusic background audio playback and gRPC daemon server.
export extern termusic-server [
    ...termusic-common-flags
    music_directory?: directory                     # Music root folder (default: ~/Music)
]

# Podcast feed management commands on termusic-server.
export extern "termusic-server podcast" [
    --help(-h)                                      # Print help for podcast commands
]

# Export podcast feeds to an OPML file.
export extern "termusic-server podcast export" [
    --help(-h)                                      # Print help for podcast export
    file: path                                      # Output OPML file path
]

# Import podcast feeds from an OPML file.
export extern "termusic-server podcast import" [
    --help(-h)                                      # Print help for podcast import
    file: path                                      # Input OPML file path
]

# Refresh all subscribed podcast feeds.
export extern "termusic-server podcast refresh" [
    --help(-h)                                      # Print help for podcast refresh
]

# Print help for termusic-server or a subcommand.
export extern "termusic-server help" [
    ...subcommand: string                           # Subcommand path to inspect
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
