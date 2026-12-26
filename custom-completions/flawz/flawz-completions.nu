# Completions for flawz (orhun/flawz: src/{args.rs,theme.rs}).

const FLAWZ_THEMES = {
    dracula: "Dracula dark purple theme (default)"
    nord: "Nord arctic bluish theme"
    one-dark: "Atom One Dark theme"
    solarized-dark: "Ethan Schoonover's Solarized Dark theme"
    gruvbox-light: "Gruvbox warm retro light theme"
    gruvbox-material-dark-hard: "Gruvbox Material Dark Hard contrast theme"
    catppuccin: "Catppuccin pastel dark theme"
}

const FLAWZ_SPECIAL_FEEDS = {
    recent: "CVEs published in the last 8 days"
    modified: "CVEs modified in the last 8 days"
}

type flawz-feed = [
    special: string@$FLAWZ_SPECIAL_FEEDS
    | start_year: int (":" end_year: int)?
]

# Terminal user interface for browsing and searching NVD CVE security vulnerabilities
export extern flawz [
    --feeds(-f): ...flawz-feed         # Feeds to sync: year (`2026`), range (`2002:2026`), `recent`, `modified`
    --db(-d): path                     # SQLite database path for cached CVE entries
    --api-key(-k): string              # NIST NVD API key for 10x higher sync rate limit (or NVD_API_KEY)
    --force-update(-u)                 # Re-download feeds even if already cached locally
    --offline(-o)                      # Browse cached SQLite database without network sync
    --query(-q): string                # Initial CVE search query at startup
    --theme(-t): string@$FLAWZ_THEMES  # Built-in Ratatui color theme (default: dracula)
    --help(-h)                         # Print help
    --version(-V)                      # Print version
]
