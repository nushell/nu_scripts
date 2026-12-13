# Completions for slides (terminal-based Markdown presentation tool).
# Load with `use custom-completions/slides/slides-completions.nu *`.

const SLIDES_SUBCOMMANDS = {
    serve: "Start an SSH server to run slides"
    server: "Alias for serve"
}

# Present Markdown slide decks directly in the terminal.
export extern slides [
    --help(-h)                          # Print help information
    file?: path                         # Markdown presentation file (default: stdin or tutorial)
]

# Start an SSH server to serve a Markdown slide presentation remotely.
export extern "slides serve(server)" [
    --host: string@hosts                # Host address to bind SSH server to (default localhost)
    --port: int                         # TCP port to bind SSH server to (default 53531)
    --keyPath: path                     # Server SSH private key path (default slides)
    --help(-h)                          # Print help information for serve
    file?: path                         # Markdown presentation file to serve
]

# Show help for slides or one of its subcommands.
export extern "slides help" [
    --help(-h)                          # Print help information
    subcommand?: string@$SLIDES_SUBCOMMANDS  # Subcommand to display help for
]
