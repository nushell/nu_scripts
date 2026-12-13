# Completions for sccache, the shared compilation cache, written in the completion language.
#
# Checked against sccache 0.19. `sccache <compiler> <args>` runs the compiler through the cache, so
# the compiler's own completions apply after it.

const SCCACHE_STATS_FORMATS = {
    text: "A table (default)"
    json: "A JSON object"
}

# Show or manage the cache and its server.
@example "Show compilation statistics" "sccache -s"
@example "Run `gcc` (or any compiler command) through `sccache`" "sccache gcc <path_to_file_c>"
@example "Start `sccache` server in the foreground and print logs" "sccache --stop-server; SCCACHE_LOG=trace SCCACHE_START_SERVER=1 SCCACHE_NO_DAEMON=1 sccache"
@example "Ask scheduler for distributed compilation status" "sccache --dist-status"
export extern sccache [
    (
        --show-stats(-s)                           # Show cache statistics
        | --show-adv-stats                         # Show advanced cache statistics
        | --start-server                           # Start the background server
        | --stop-server                            # Stop the background server
        | --zero-stats(-z)                         # Zero the statistics counters
        | --dist-auth                              # Authenticate for distributed compilation
        | --dist-status                            # Show the status of the distributed client
        | --debug-preprocessor-cache               # Show all preprocessor cache entries
        | --package-toolchain: (exe: path, out: path)  # Package a toolchain for distributed compilation
    )
    --stats-format: string@$SCCACHE_STATS_FORMATS  # Output format of the statistics
]

# Print help or the version.
export extern sccache [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Run a compiler through the cache.
@options-first
export extern sccache [
    ...command: string@command  # The compiler and its arguments
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
