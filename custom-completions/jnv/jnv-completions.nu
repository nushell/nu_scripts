# Completions for jnv (https://github.com/ynqa/jnv), from src/main.rs.

# Print jnv help or version
export extern jnv [
    (
        --help(-h)                              # Print help information
        | --version(-V)                         # Print version information
    )
]

# Interactive JSON navigator and jq filter TUI
export extern jnv [
    --config(-c): path                          # Path to TOML configuration file
    --default-filter: string                    # Initial jq filter expression applied on startup
    --write-to-stdout                           # Write the current JSON result to stdout on exit
    input?: path                                # Input JSON file (or '-' for stdin)
]
