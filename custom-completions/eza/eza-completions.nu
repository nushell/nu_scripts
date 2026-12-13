# nu-version: 0.116.2
# Completions for eza v0.23, a modern replacement for ls, in the completion language.
# Load with `use eza-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Fields `--sort` accepts.
const EZA_SORT = {
    name: "Name, lowercase before uppercase (case-insensitive order)"
    filename: "Alias of name"
    Name: "Name, uppercase before lowercase (ASCII order)"
    Filename: "Alias of Name"
    ".name": "Name ignoring leading dot, case-insensitive"
    ".filename": "Alias of .name"
    ".Name": "Name ignoring leading dot, uppercase first"
    ".Filename": "Alias of .Name"
    size: "File size, smallest first"
    ext: "File extension, case-insensitive"
    extension: "Alias of ext"
    Ext: "File extension, uppercase first"
    Extension: "Alias of Ext"
    date: "Modification timestamp, oldest first"
    modified: "Alias of date"
    mod: "Alias of date"
    time: "Alias of date"
    new: "Alias of date (newest at the bottom)"
    newest: "Alias of date (newest at the bottom)"
    age: "Modification age, newest first"
    old: "Alias of age (oldest at the bottom)"
    oldest: "Alias of age (oldest at the bottom)"
    changed: "Status change timestamp"
    ch: "Alias of changed"
    accessed: "Access timestamp"
    acc: "Alias of accessed"
    created: "Creation timestamp"
    cr: "Alias of created"
    inode: "Inode number"
    type: "File type (directories, files, symlinks)"
    none: "Unsorted directory order"
}

# Named timestamp styles for `--time-style`.
const EZA_TIME_STYLES = {
    default: "Locale-dependent default"
    iso: "ISO date, with time for recent files"
    long-iso: "YYYY-MM-DD HH:MM"
    full-iso: "Full timestamp with nanoseconds and offset"
    relative: "Relative age (e.g. 2 hours ago)"
}

# Chrono strftime specifiers for custom `+FORMAT` in `--time-style`.
const EZA_STRFTIME = {
    Y: "Four-digit year (2026)"
    y: "Two-digit year (26)"
    m: "Month number (01-12)"
    b: "Abbreviated month name (Jan)"
    B: "Full month name (January)"
    d: "Day of month, zero-padded (01-31)"
    e: "Day of month, space-padded ( 1-31)"
    F: "ISO date (%Y-%m-%d)"
    H: "Hour, 24-hour clock (00-23)"
    I: "Hour, 12-hour clock (01-12)"
    M: "Minute (00-59)"
    S: "Second (00-60)"
    T: "ISO time (%H:%M:%S)"
    R: "Hour and minute (%H:%M)"
    r: "12-hour time (%I:%M:%S %p)"
    p: "AM or PM"
    P: "am or pm"
    a: "Abbreviated weekday name (Mon)"
    A: "Full weekday name (Monday)"
    z: "Numeric timezone offset (+0000)"
    ":z": "Timezone offset with colon (+00:00)"
    Z: "Timezone abbreviation"
    s: "Unix timestamp in seconds"
    f: "Nanoseconds"
    "3f": "Milliseconds (3 digits)"
    "6f": "Microseconds (6 digits)"
    "9f": "Nanoseconds (9 digits)"
    j: "Day of year (001-366)"
    V: "ISO week number (01-53)"
    u: "ISO weekday (1=Mon, 7=Sun)"
    c: "Locale date and time"
    x: "Locale date"
    X: "Locale time"
    "+": "ISO 8601 / RFC 3339 date and time"
    "%": "Literal percent sign"
}

# A chrono strftime pattern after `+` in `--time-style`.
type eza-strftime = [(text | "%" string@$EZA_STRFTIME)*]

# A `--time-style` value: a named style or `+FORMAT`.
type eza-time-style = string@$EZA_TIME_STYLES | ["+" eza-strftime]

# --- eza ------------------------------------------------------------------------------------------

# Print help or version and exit.
@example "List files one per line" "eza -1"
@example "List all files, including hidden files" "eza -a"
@example "List all files in long format (permissions, ownership, size, and modification date)" "eza -al"
@example "List files with the largest at the top" "eza -r -s <size>"
@example "Display a tree of files, three levels deep" "eza -lT -L 3"
@example "List files sorted by modification date (oldest first)" "eza -l -s <modified>"
@example "List files with their headers, icons, and Git statuses" "eza -lh --icons --git"
@example "Don't list files mentioned in `.gitignore`" "eza --git-ignore"
export extern eza [
    (
        --help(-?)       # Print help
        | --version(-v)  # Print version of eza
    )
]

# A modern, maintained replacement for ls.
@at-most-one [--treat-dirs-as-files --recurse]
@at-most-one [--treat-dirs-as-files --tree]
@at-most-one [--time --modified]
@at-most-one [--time --accessed]
@at-most-one [--time --changed]
@at-most-one [--time --created]
export extern eza [
    ...paths: path                                                   # Files and directories to list
    --oneline(-1)                                                    # Display one entry per line
    --long(-l)                                                       # Display extended file metadata as a table
    --grid(-G)                                                       # Display entries as a grid (combinable with -l)
    --across(-x)                                                     # Sort the grid across rather than downwards
    --recurse(-R)                                                    # Recurse into directories
    --tree(-T)                                                       # Recurse into directories as a tree
    --level(-L): int                                            # Limit the depth of recursion
    --follow-symlinks                                                # Drill down into symlinks pointing to directories
    --width(-w): int                                            # Set screen width in columns
    --classify(-F)[=]: string@[always auto never]                              # Display file type indicator by file names
    --dereference(-X)                                                # Dereference symlinks when displaying information
    --absolute[=]: string@[on follow off]                            # Display entries with their absolute path
    (
        --color[=]: string@[always auto never]                                 # When to use terminal colors
        | --colour[=]: string@[always auto never]                              # When to use terminal colours
    )*
    (
        --color-scale[=]: string@[all age size]                      # Highlight levels of age or size distinctly
        | --colour-scale[=]: string@[all age size]                   # Highlight levels of age or size distinctly
    )*
    (
        --color-scale-mode: string@[fixed gradient]                  # Use fixed or gradient colors in --color-scale
        | --colour-scale-mode: string@[fixed gradient]               # Use fixed or gradient colours in --colour-scale
    )*
    --icons[=]: string@[always auto never]                                     # When to display icons
    --hyperlink                                                      # Display entries as hyperlinks
    --no-quotes                                                      # Do not quote file names with spaces
    --all(-a)*                                                       # Show hidden files (twice: also '.' and '..')
    --almost-all(-A)                                                 # Show hidden files except '.' and '..'
    --treat-dirs-as-files(-d)                                        # List directories themselves, not their contents
    (
        --only-dirs(-D)                                              # List only directories
        | --only-files(-f)                                           # List only regular files
    )*
    (
        --show-symlinks                                              # Explicitly show symlinks with -D or -f
        | --no-symlinks                                              # Do not show symbolic links
    )*
    --ignore-glob(-I): string                                   # Pipe-separated globs of files to ignore
    --git-ignore                                                     # Ignore files mentioned in .gitignore
    (
        --group-directories-first                                    # List directories before other files
        | --group-directories-last                                   # List directories after other files
    )*
    --sort(-s): string@$EZA_SORT                                     # Field to sort entries by
    --reverse(-r)                                                    # Reverse the sort order
    --header(-h)                                                     # Add a header row to each column
    --inode(-i)                                                      # List each file's inode number
    --octal-permissions(-o)                                          # List each file's permissions in octal format
    --links(-H)                                                      # List each file's number of hard links
    (
        --binary(-b)                                                 # List file sizes with binary prefixes
        | --bytes(-B)                                                # List file sizes in exact bytes
    )*
    --total-size                                                     # Show directory size as total of its contents
    --blocksize(-S)                                                  # Show size of allocated filesystem blocks
    --group(-g)                                                      # List each file's group
    --smart-group                                                    # Only show group when different from owner
    --numeric(-n)                                                    # List numeric user and group IDs
    --time(-t): string@[modified mod accessed acc changed ch created cr]                              # Timestamp field to display
    --modified(-m)                                                   # Display the modified timestamp column
    --accessed(-u)                                                   # Display the accessed timestamp column
    --changed                                                        # Display the status-changed timestamp column
    --created(-U)                                                    # Display the created timestamp column
    --time-style: eza-time-style                                     # How to format timestamps (style or +FORMAT)
    --flags(-O)                                                      # List file flags (macOS, BSD, Windows)
    --context(-Z)                                                    # List each file's security context
    --[no-]git                                                       # List each file's Git status, or suppress Git fields
    --git-repos                                                      # List root status of Git repositories
    --git-repos-no-status                                            # List Git repository branch names without status
    --mounts(-M)                                                     # Show mount details (Linux and macOS)
    --extended(-@)                                                   # List extended attributes and sizes
    --no-permissions                                                 # Suppress the permissions column
    --no-filesize                                                    # Suppress the file size column
    --no-user                                                        # Suppress the user column
    --no-time                                                        # Suppress the timestamp column
    --stdin                                                          # Read file names from standard input
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
