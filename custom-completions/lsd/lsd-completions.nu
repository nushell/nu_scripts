# Completions for lsd, written in the completion language.
#
# lsd is an ls with colours, icons, trees and more (flags from `lsd --help`, lsd 1.x). The
# display styles, sort keys and blocks complete with descriptions; `--blocks` reads a comma list
# and `--date` a style or a `+FORMAT` strftime format. `--recursive` excludes `--tree` and
# `--directory-only`; of `--all`/`--almost-all`, the layouts and the sort orders the last wins.

# --- Sources --------------------------------------------------------------------------------------

# Named styles `--date` accepts.
const LSD_DATE_STYLES = {
    date: "Date and time (default)"
    locale: "The current locale's date format"
    relative: "Relative to now (e.g. 3 days ago)"
}

# The strftime specifiers of a `--date +FORMAT`.
const LSD_STRFTIME = {
    Y: "Four-digit year (2026)"
    y: "Two-digit year (26)"
    C: "Century (20)"
    m: "Month number (01-12)"
    b: "Abbreviated month name (Jan)"
    h: "Abbreviated month name (same as %b)"
    B: "Full month name (January)"
    d: "Day of month, zero-padded (01-31)"
    e: "Day of month, space-padded ( 1-31)"
    F: "ISO date (%Y-%m-%d)"
    D: "US date (%m/%d/%y)"
    v: "VMS date (%e-%b-%Y)"
    H: "Hour, 24-hour clock (00-23)"
    k: "Hour, 24-hour space-padded ( 0-23)"
    I: "Hour, 12-hour clock (01-12)"
    l: "Hour, 12-hour space-padded ( 1-12)"
    M: "Minute (00-59)"
    S: "Second (00-60)"
    T: "ISO time (%H:%M:%S)"
    R: "Hour and minute (%H:%M)"
    r: "12-hour time (%I:%M:%S %p)"
    p: "AM or PM"
    P: "am or pm"
    a: "Abbreviated weekday name (Mon)"
    A: "Full weekday name (Monday)"
    w: "Weekday number (0=Sun, 6=Sat)"
    u: "ISO weekday number (1=Mon, 7=Sun)"
    U: "Week number from first Sunday (00-53)"
    W: "Week number from first Monday (00-53)"
    G: "ISO 8601 week-based year"
    g: "Two-digit ISO week-based year"
    V: "ISO 8601 week number (01-53)"
    j: "Day of year (001-366)"
    s: "Unix timestamp in seconds"
    f: "Nanoseconds"
    ".f": "Dot followed by subseconds"
    ".3f": "Dot followed by milliseconds"
    ".6f": "Dot followed by microseconds"
    ".9f": "Dot followed by nanoseconds"
    z: "Numeric timezone offset (+0000)"
    ":z": "Timezone offset with colon (+00:00)"
    "#z": "Timezone offset hours only (+00)"
    Z: "Timezone abbreviation"
    c: "Locale date and time"
    x: "Locale date"
    X: "Locale time"
    n: "Newline"
    t: "Horizontal tab"
    "+": "ISO 8601 / RFC 3339 date and time"
    "%": "Literal percent sign"
}

# The blocks of the long view, in the order `--blocks` accepts them.
const LSD_BLOCKS = {
    permission: "File permissions"
    user: "Owner user"
    group: "Owner group"
    context: "SELinux security context"
    size: "File size"
    date: "Modification timestamp"
    name: "File name"
    inode: "Inode number"
    links: "Number of hard links"
    git: "Git file status"
}

# A strftime format, as `%Y-%m-%d %H:%M`.
type lsd-strftime = [(text | "%" ("-" | "_" | "0")? string@$LSD_STRFTIME)*]

# A `--date` value: a named style or `+FORMAT`.
type lsd-date = string@$LSD_DATE_STYLES | ["+" lsd-strftime]

# --- lsd ------------------------------------------------------------------------------------------

# Print help or the version.
@example "List files and directories, one per line" "lsd -1"
@example "List all files and directories, including hidden ones, in the current directory" "lsd -a"
@example "List files and directories with trailing `/` added to directory names" "lsd -F"
@example "List all files and directories in long format (permissions, ownership, size in human-readable format, and modification date)" "lsd -lha"
@example "List files and directories in long format, sorted by size (descending)" "lsd -lS"
@example "List files and directories in long format, sorted by modification date (oldest first)" "lsd -ltr"
@example "Only list directories" "lsd -d <value>"
@example "Recursively list all directories in a tree format" "lsd --tree -d"
export extern lsd [
    (
        --help           # Print help
        | --version(-V)  # Print the version
    )
]

# List directory contents with colours, icons, and tree views.
@at-most-one [--recursive --tree]
@at-most-one [--recursive --directory-only]
export extern lsd [
    ...paths: path                                             # Files and directories to list
    (
        --all(-a)                                              # Do not ignore entries starting with .
        | --almost-all(-A)                                     # Do not list implied . and ..
    )*
    --color: string@[always auto never]                        # When to use terminal colours
    --icon: string@[always auto never]                         # When to print icons
    --icon-theme: string@[fancy unicode]                       # Icon theme to use
    --classify(-F)                                             # Append file type indicator (*/=>@|) to names
    (
        --long(-l)                                             # Display extended file metadata as a table
        | --oneline(-1)                                        # Display one entry per line
    )*
    --recursive(-R)                                            # Recurse into directories
    --tree                                                     # Recurse and display entries as a tree
    --depth: int                                          # Stop recursing after reaching this depth
    --directory-only(-d)                                       # Display directories themselves, not their contents
    --classic                                                  # Enable classic ls-like output
    --ignore-config                                            # Ignore the configuration file
    --config-file: path                                        # Use a custom lsd configuration file
    --human-readable(-h)                                       # Human-readable sizes (ls compatibility, default)
    --permission: string@[rwx octal attributes disable]        # How to display permissions
    --size: string@[default short bytes]                       # How to display file sizes
    --total-size                                               # Display the total size of directories
    --date: lsd-date                                           # How to display dates (style or +FORMAT)
    (
        --timesort(-t)                                         # Sort by modification time
        | --sizesort(-S)                                       # Sort by file size
        | --extensionsort(-X)                                  # Sort by file extension
        | --gitsort(-G)                                        # Sort by Git status
        | --versionsort(-v)                                    # Natural sort of version numbers
        | --sort: string@[size time version extension git none]  # Sort by key instead of name
        | --no-sort(-U)                                        # Do not sort; list in directory order
    )*
    --reverse(-r)                                              # Reverse the sort order
    (
        --group-dirs: string@[none first last]                 # Group directories before or after files
        | --group-directories-first                            # Group directories first (--group-dirs=first)
    )*
    --blocks: list<string@$LSD_BLOCKS>                         # Comma-separated blocks to display in order
    --no-symlink                                               # Do not display symlink targets
    --ignore-glob(-I)*: string                            # Hide entries matching this glob pattern
    --inode(-i)                                                # Display the inode number of each file
    --git(-g)                                                  # Show Git status on files and directories (with -l)
    --dereference(-L)                                          # Show information for symlink targets
    --context(-Z)                                              # Print security context label of each file
    --hyperlink: string@[always auto never]                    # Attach hyperlinks to filenames
    --header                                                   # Display column headers for blocks
    --truncate-owner-after: int                           # Truncate owner names exceeding N characters
    --truncate-owner-marker: string                       # Marker appended to truncated owner names
    --system-protected                                         # Include Windows system-protected files
    --literal(-N)                                              # Print entry names without quoting
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
