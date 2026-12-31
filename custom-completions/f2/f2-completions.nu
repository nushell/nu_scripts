# Completions for f2 (ayoisaiah/f2), in the completion language.

const F2_SORT_KEYS = {
    default: "Lexicographical path order"
    size: "File size"
    natural: "Natural alphanumeric order"
    mtime: "File modification timestamp"
    btime: "File creation/birth timestamp"
    atime: "File access timestamp"
    ctime: "File metadata-change timestamp"
    time_var: "Sort by --sort-var parsed as timestamp"
    int_var: "Sort by --sort-var parsed as integer"
    string_var: "Sort by --sort-var parsed as string"
}

const F2_DT_ATTRS = {
    mtime: "Modification time ({mtime.dt.*})"
    atime: "Access time ({atime.dt.*})"
    btime: "Creation/birth time ({btime.dt.*})"
    ctime: "Metadata-change time ({ctime.dt.*})"
    now: "Current time ({now.dt.*})"
}

# Variable expression wrapped in braces for --sort-var (e.g. {xt.CreateDate}, {id3.track}).
type f2-sort-var = ["{" var: text "}"]

# Custom conflict suffix pattern containing %d or %<N>d (e.g. _%d, (%02d), -%2d-).
type f2-conflict-pattern = [(prefix: text)? "%" (width: int)? "d" (suffix: text)?]

# Single index or inclusive start..end range for --replace-range.
type f2-range-part = [start: int ".." end: int] | [index: int]

# Semicolon-separated match indices or ranges (e.g. 1..3;5;-1).
type f2-replace-range = [first: f2-range-part (";" (" ")* rest: f2-range-part)*]

# Cross-platform batch file and directory renamer with safety checks and undo.
@at-most-one [--sort --sortr]
export extern f2 [
    (
        --find(-f): string                          # Regex or literal pattern to match (repeatable)
        | --replace(-r): string                     # Replacement template with variables (repeatable)
        | --csv: path                               # Load rename pairs from CSV file
        | --undo(-u)                                # Undo the last rename operation in working dir
    )+
    --allow-overwrites                              # Allow overwriting existing destination files
    --clean(-c)                                     # Remove empty directories after renaming
    --dt: [attr: string@$F2_DT_ATTRS | "xt." tag: text]              # Default timestamp variable for bare date tokens
    --exclude(-E)*: string                          # Exclude files/dirs matching regex pattern
    --exclude-dir*: string                          # Exclude directories from traversal by regex
    --exec(-x)                                      # Execute the renaming operation (commit changes)
    --exiftool-opts: string                         # Options forwarded to ExifTool (--api, --dateFormat, ...)
    --fix-conflicts(-F)                             # Automatically resolve naming conflicts
    --fix-conflicts-pattern: f2-conflict-pattern    # Custom printf-style %d pattern for conflict resolution
    --hidden(-H)                                    # Include hidden files and directories
    --include(-I)*: string                          # Only include files matching regex pattern
    --include-dir(-d)                               # Include directories in matched targets
    --ignore-case(-i)                               # Match patterns case-insensitively
    --ignore-ext(-e)                                # Ignore file extension when matching/replacing
    --json                                          # Always emit dry-run or execution report as JSON
    --max-depth(-m): int                            # Maximum directory recursion depth (0 = unlimited)
    --no-color                                      # Disable ANSI color styling
    --only-dir(-D)                                  # Rename only directories (implies --include-dir)
    --pair(-p)                                      # Pair files sharing the same stem in the same dir
    --pair-order: list<string>                      # Comma-separated extension priority for --pair (e.g. dng,jpg)
    --quiet(-q)                                     # Do not print anything to stdout or stderr
    --recursive(-R)                                 # Recursively traverse subdirectories
    --replace-limit(-l): int                        # Limit replacements per file (negative = from end)
    --replace-range(-L): f2-replace-range           # Specific match indices/ranges to replace (e.g. 1..3;5)
    --reset-index-per-dir                           # Reset {%d} numbering counter in each directory
    --sort: string@$F2_SORT_KEYS                    # Sort matches in ascending order
    --sortr: string@$F2_SORT_KEYS                   # Sort matches in descending order
    --sort-per-dir                                  # Sort matches separately within each directory
    --sort-var: f2-sort-var                         # Variable expression `{...}` for *_var sort modes
    --string-mode(-s)                               # Treat --find pattern as literal string instead of regex
    --target-dir(-t): directory                     # Move renamed files into target directory
    --timezone: string                              # IANA timezone for date variables (e.g. UTC, America/Los_Angeles)
    --verbose(-V)                                   # Enable verbose progress and diagnostic output
    ...paths: path                                  # Target files and directories (defaults to .)
]

# Print f2 help or version information.
export extern f2 [
    (
        --help(-h)                                  # Print help information
        | --version(-v)                             # Print version information
    )
]
