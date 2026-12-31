# Completions for sig (sigrs) v0.3.0, interactive streaming grep.
# Load with `use sig-completions.nu *`.

# Interactive grep for live and static streams.
export extern sig [
    --retrieval-timeout: int  # Timeout to read the next line from stream in milliseconds (default: 10)
    --render-interval: int  # Minimum interval between line renders in milliseconds
    --queue-capacity(-q): int  # Maximum number of lines buffered in memory (default: 1000)
    --ignore-case(-i)  # Enable case-insensitive regex matching
    --cmd: string@(script sh)  # Shell command to execute initially and on Ctrl+R retry
    --query(-Q): string  # Initial query pre-filled in the search editor
    --config(-c): path  # Path to custom TOML configuration file
    --version(-V)  # Print version information
    --help(-h)  # Print help information
]
