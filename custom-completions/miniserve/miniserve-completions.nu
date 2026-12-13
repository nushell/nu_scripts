# Completions for miniserve (svenstaro/miniserve: src/{args.rs,listing.rs,renderer.rs}).

const MINISERVE_SORT_METHODS = {
    name: "Sort entries naturally by filename (default)"
    size: "Sort entries by file size"
    date: "Sort entries by last modification timestamp"
}

const MINISERVE_SORT_ORDERS = {
    asc: "Ascending order"
    desc: "Descending order (default)"
}

const MINISERVE_THEMES = {
    squirrel: "Squirrel light theme (default light)"
    archlinux: "Arch Linux dark theme (default dark)"
    ayu-dark: "Ayu Dark theme"
    ayu_dark: "Ayu Dark theme"
    zenburn: "Zenburn low-contrast dark theme"
    monokai: "Monokai dark theme"
}

const MINISERVE_MEDIA_TYPES = {
    image: "Allow image/* uploads"
    audio: "Allow audio/* uploads"
    video: "Allow video/* uploads"
}

const MINISERVE_DUP_MODES = {
    error: "Reject upload when destination filename exists (default)"
    overwrite: "Overwrite existing file on name collision"
    rename: "Append numeric suffix (`file-1.txt`) on collision"
}

const MINISERVE_SIZE_DISPLAY = {
    human: "Human-readable binary units (KiB, MiB, GiB; default)"
    exact: "Exact byte count"
}

const MINISERVE_LOG_COLOR = {
    auto: "Colorize logs only when attached to a TTY (default)"
    always: "Always emit ANSI color codes in logs"
    never: "Never emit ANSI color codes in logs"
}

const MINISERVE_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

type miniserve-auth = [
    user: string ":" (
        ("sha256:" | "sha512:") hash: text
        | password: text
    )
]

type miniserve-header = [
    name: string ":" (" ")* value: text
]

# Self-contained CLI HTTP file server with auth, uploads, archives, QR codes, and WebDAV
@at-most-one [--route-prefix --random-route]
@at-most-one [--media-type --raw-media-type]
@requires [--spa] [--index]
@requires [--temp-directory] [--upload-files]
@requires [--chmod] [--upload-files]
@requires [--mkdir] [--upload-files]
@requires [--pastebin] [--upload-files]
@requires [--media-type] [--upload-files]
@requires [--raw-media-type] [--upload-files]
@requires [--tls-cert] [--tls-key]
@requires [--tls-key] [--tls-cert]
@example "Serve a directory" "miniserve <path_to_directory>"
@example "Serve a single file" "miniserve <path_to_file>"
@example "Serve a directory using HTTP basic authentication" "miniserve -a <username>:<password> <path_to_directory>"
export extern miniserve [
    --verbose(-v)                                             # Emit verbose logs including HTTP access logs
    --temp-directory: directory                               # Staging directory for in-progress file uploads
    --index: path                                             # Index file to serve instead of directory listing
    --spa                                                     # Single-Page App mode: serve --index on 404 routes
    --quiet                                                   # Silence warnings and reduce console output
    --pretty-urls                                             # Serve `<route>.html` when `/<route>` is requested
    --port(-p): int                                           # TCP port to listen on (default: 8080)
    --interfaces(-i)*: string@hosts                           # IP address to bind (repeatable)
    --workers: int                                            # Actix HTTP worker thread count (default: 4)
    --auth(-a)*: miniserve-auth                               # Require HTTP auth (`user:pass` or `user:sha256:hex`)
    --auth-file: path                                         # File containing newline-delimited auth credentials
    --route-prefix: string                                    # Serve files under custom URL path prefix
    --random-route                                            # Serve files under a random 6-hex-digit route
    --no-symlinks(-P)                                         # Hide symlinks and block following them
    --hidden(-H)                                              # Include dotfiles in directory listings
    --default-sorting-method(-S): string@$MINISERVE_SORT_METHODS # Initial file listing sort column
    --default-sorting-order(-O): string@$MINISERVE_SORT_ORDERS   # Initial file listing sort direction
    --color-scheme(-c): string@$MINISERVE_THEMES              # Default light-mode UI theme
    --color-scheme-dark(-d): string@$MINISERVE_THEMES         # Default dark-mode UI theme
    --qrcode(-q)                                              # Render server URL QR code in terminal
    --upload-files(-u)?: path                                 # Enable file uploads (optional allowed relative subpaths)
    --web-upload-files-concurrency: int                       # Max parallel browser uploads (0 = unlimited)
    --chmod: string                                           # Octal Unix permissions for uploaded files (`0600`)
    --directory-size                                          # Calculate recursive directory sizes
    --mkdir(-U)                                               # Allow creating directories via web UI
    --pastebin                                                # Enable plaintext pastebin uploads
    --media-type(-m)*: string@$MINISERVE_MEDIA_TYPES          # Restrict uploads to `image`, `audio`, or `video`
    --raw-media-type(-M): string                              # Raw MIME accept filter for uploads
    --on-duplicate-files(-o): string@$MINISERVE_DUP_MODES     # Collision policy for uploaded filenames
    --rm-files(-R)?: directory                                # Allow deleting files/dirs (optional allowed subpaths)
    --enable-tar(-r)                                          # Enable on-the-fly `.tar` folder downloads
    --enable-tar-gz(-g)                                       # Enable on-the-fly `.tar.gz` folder downloads
    --enable-zip(-z)                                          # Enable in-memory `.zip` folder downloads
    --compress-response(-C)                                   # Enable HTTP response compression
    --dirs-first(-D)                                          # List directories above regular files
    --title(-t): string                                       # Custom page title and heading
    --header*: miniserve-header                               # Custom HTTP response header (`Header: Value`)
    --show-symlink-info(-l)                                   # Show symlink target paths in directory listing
    --hide-version-footer(-F)                                 # Hide miniserve version banner in footer
    --hide-theme-selector                                     # Hide theme switcher dropdown in web UI
    --show-wget-footer(-W)                                    # Display recursive `wget` download command in footer
    --print-completions: string@$MINISERVE_SHELLS             # Print shell completion script and exit
    --print-manpage                                           # Print ROFF manpage and exit
    --tls-cert: path                                          # TLS certificate PEM file (requires --tls-key)
    --tls-key: path                                           # TLS private key PEM file (requires --tls-cert)
    --readme                                                  # Render directory `README.md` below file table
    --disable-indexing(-I)                                    # Disable directory listings (direct file links only)
    --enable-webdav                                           # Enable read-only WebDAV `PROPFIND` support
    --size-display: string@$MINISERVE_SIZE_DISPLAY            # Format file sizes as human units or exact bytes
    --file-external-url: string                               # External base URL prepended to file download links
    --log-color: string@$MINISERVE_LOG_COLOR                  # Log ANSI coloring policy
    --help(-h)                                                # Print help
    --version(-V)                                             # Print version
    path?: path                                               # File or directory to serve (or MINISERVE_PATH)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
