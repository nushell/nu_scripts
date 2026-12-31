# Completions for `ncspot`, a cross-platform ncurses Spotify client.

const ncspot_subcommands = {
    info: "Print platform configuration, cache, and runtime directory paths"
    help: "Print help information for ncspot or a subcommand"
}

# Cross-platform ncurses Spotify client powered by librespot.
@example "Enable logging to the specified file" "ncspot -d <path_to_file>"
@example "Use a different configuration file (in the directory reported by `ncspot info`; default: `config.toml`)" "ncspot -c <file_name>"
export extern ncspot [
    --debug(-d): path       # Enable debug logging to the specified file
    --basepath(-b): directory # Custom base directory for config and cache files
    --config(-c): path      # Config filename inside basepath (default: config.toml)
    --help(-h)              # Print help information
    --version(-V)           # Print version information
]

# Print platform configuration, cache, and runtime directory paths.
export extern "ncspot info" [
    --help(-h)              # Print help for info
]

# Print help information for ncspot or a subcommand.
export extern "ncspot help" [
    subcommand?: string@$ncspot_subcommands # Subcommand to show help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
