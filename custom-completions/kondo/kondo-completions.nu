# Completions for kondo (tbillington/kondo), in the completion language.

const KONDO_AGE_UNITS = {
    m: "Minutes"
    h: "Hours"
    d: "Days"
    w: "Weeks"
    M: "Months (4 weeks)"
    y: "Years (365 days)"
}

const KONDO_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

# Minimum project age filter: <N><m|h|d|w|M|y> (e.g. 20d, 3M, 1y).
type kondo-age = [n: int unit: string@$KONDO_AGE_UNITS]

# Recursively discover and clean build artifacts from software project directories.
@at-most-one [--all --dry-run]
@requires [--quiet] [--all]
export extern kondo [
    ...dirs: directory                              # Root directories to examine (defaults to .)
    --ignored-dirs(-I)*: directory                  # Directories to ignore and skip traversing into
    --quiet(-q)*                                    # Quiet mode (-q hides listings, -qq hides summary; requires --all)
    --all(-a)                                       # Clean all discovered projects without confirmation
    --follow-symlinks(-L)                           # Follow symbolic links during project scan
    --same-filesystem(-s)                           # Restrict directory traversal to starting filesystem
    --older(-o): kondo-age                          # Clean only projects last modified at least N units ago
    --default(-d)                                   # Default interactive prompt to yes on empty input
    --dry-run(-n)                                   # List cleanable artifact directories without deleting
    --single-key                                    # Accept single-keystroke prompt responses without Enter
    --completions: string@$KONDO_SHELLS             # Generate shell completion script to stdout
    --help(-h)                                      # Print help information
]
