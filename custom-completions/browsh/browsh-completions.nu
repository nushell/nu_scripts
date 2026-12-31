# Completions for browsh (browsh-org/browsh: interfacer/src/browsh/{config.go,browsh.go}).

# Modern text-based terminal web browser backed by headless Firefox
@example "Start browsh in a specific webpage" "browsh --startup-url <url>"
@example "Display help" "browsh -h"
export extern browsh [
    --debug                  # Log diagnostic details to ./debug.log
    --time-limit: int        # Exit Browsh after the given number of seconds
    --http-server-mode       # Run Browsh as an HTTP rendering service
    --startup-url: string    # Initial URL to open at startup (default: https://www.brow.sh)
    --firefox.path: path     # Path to Firefox executable
    --firefox.with-gui       # Launch visible Firefox GUI instead of headless mode
    --firefox.use-existing   # Connect to an existing running Firefox instance
    --monochrome             # Render in monochrome mode
    --name                   # Print application name and exit
    --version                # Print Browsh version and exit
    --help(-h)               # Display help
    ...urls: string          # URLs to open in tabs at startup
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
