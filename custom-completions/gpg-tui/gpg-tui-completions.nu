# Completions for gpg-tui (orhun/gpg-tui: src/{args.rs,app/selection.rs,app/style.rs,gpg/key.rs,widget/style.rs}).

const GPG_TUI_STYLES = {
    plain: "Minimalist terminal styling"
    colored: "Highlighted widgets and multi-color status badges (default)"
}

const GPG_TUI_DETAILS = {
    minimum: "Primary key and primary user ID only (default)"
    min: "Alias for minimum"
    "1": "Alias for minimum"
    standard: "All subkeys and user IDs"
    "2": "Alias for standard"
    full: "All subkeys, user IDs, and cryptographic signatures"
    "3": "Alias for full"
}

const GPG_TUI_SELECTIONS = {
    row1: "Copy primary table row format"
    row_1: "Alias for row1"
    "1": "Alias for row1"
    row2: "Copy secondary table row format"
    row_2: "Alias for row2"
    "2": "Alias for row2"
    key: "Export and copy selected public/secret key block"
    key-id: "Copy short/long key ID"
    key_id: "Alias for key-id"
    keyid: "Alias for key-id"
    id: "Alias for key-id"
    key-fingerprint: "Copy full key fingerprint"
    key_fingerprint: "Alias for key-fingerprint"
    fingerprint: "Alias for key-fingerprint"
    fpr: "Alias for key-fingerprint"
    user-id: "Copy key User ID string"
    user_id: "Alias for user-id"
    userid: "Alias for user-id"
    user: "Alias for user-id"
}

const GPG_TUI_COLORS = {
    black: "Terminal black"
    red: "Terminal red"
    green: "Terminal green"
    yellow: "Terminal yellow"
    blue: "Terminal blue"
    magenta: "Terminal magenta"
    cyan: "Terminal cyan"
    gray: "Terminal gray (default)"
    darkgray: "Terminal dark gray"
    lightred: "Bright red"
    lightgreen: "Bright green"
    lightyellow: "Bright yellow"
    lightblue: "Bright blue"
    lightmagenta: "Bright magenta"
    lightcyan: "Bright cyan"
    white: "Terminal white"
}

type gpg-tui-color = [
    named: string@$GPG_TUI_COLORS
    | "#" hex: string
    | raw_hex: string
]

# Terminal user interface for GnuPG key management
@example "Start `gpg-tui` with color and ASCII armored output" "gpg-tui -s <colored> -a"
export extern gpg-tui [
    --armor(-a)                                 # Enable ASCII-armored key exports
    --splash                                    # Show animated ASCII splash banner at startup
    --config: path                              # Custom TOML configuration file (or GPG_TUI_CONFIG)
    --homedir: directory                        # Custom GnuPG home directory (or GNUPGHOME)
    --outdir(-o): directory                     # Output directory for exported keys
    --outfile: string                           # Output filename template (default: `{type}_{query}.{ext}`)
    --default-key(-d): string                   # Default signing key ID or fingerprint
    --tick-rate(-t): int                        # TUI event loop tick interval in ms (default: 250)
    --color(-c): gpg-tui-color                  # Accent color name or hex RGB code (default: gray)
    --style(-s): string@$GPG_TUI_STYLES         # Widget visual style (`plain` or `colored`)
    --file-explorer(-f): string                 # External file picker utility (default: `xplr`)
    --detail-level: string@$GPG_TUI_DETAILS     # Key list detail verbosity
    --log-file: path                            # Write diagnostic logs to file
    --select: string@$GPG_TUI_SELECTIONS        # Selection mode: copy chosen property and exit
    --help(-h)                                  # Print help
    --version(-V)                               # Print version
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
