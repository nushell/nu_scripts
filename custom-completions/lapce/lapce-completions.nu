# Completions for Lapce (`lapce`), a fast Rust code editor.

# File or folder path with optional 1-based `:line[:column]` cursor coordinates
type lapce-path-location = [path: path (":" line: int (":" column: int)?)?]

# Open files or folders in the Lapce code editor
export extern lapce [
    --new(-n)                     # Launch a new window even if Lapce is running
    --wait(-w)                    # Wait for opened files or window to close
    --plugin-path*: path          # Load extra plugin directory for development
    --help(-h)                    # Print help information and exit
    --version(-V)                 # Print version information and exit
    --
    ...paths: lapce-path-location # Files or folders to open, with optional :line[:col]
]
