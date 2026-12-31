# Completions for fd (sharkdp/fd), in the completion language.

const FD_TYPES = {
    f: "Regular file"
    file: "Regular file"
    d: "Directory"
    dir: "Directory"
    directory: "Directory"
    l: "Symbolic link"
    symlink: "Symbolic link"
    x: "Executable file"
    executable: "Executable file"
    e: "Empty file or directory"
    empty: "Empty file or directory"
    s: "Socket"
    socket: "Socket"
    p: "Named pipe (FIFO)"
    pipe: "Named pipe (FIFO)"
    b: "Block device"
    block-device: "Block device"
    c: "Character device"
    char-device: "Character device"
}

const FD_WHEN = {
    auto: "Enable on interactive terminals"
    always: "Always enable"
    never: "Never enable"
}

const FD_STRIP_CWD = {
    auto: "Strip ./ only without explicit search paths"
    always: "Always strip leading ./"
    never: "Never strip leading ./"
}

const FD_SHELLS = {
    bash: "Bash completions"
    elvish: "Elvish completions"
    fish: "Fish completions"
    powershell: "PowerShell completions"
    zsh: "Zsh completions"
}

const FD_SIZE_UNITS = {options: {case_sensitive: false}, completions: {
    b: "Bytes"
    k: "Kilobytes (10^3 B)"
    m: "Megabytes (10^6 B)"
    g: "Gigabytes (10^9 B)"
    t: "Terabytes (10^12 B)"
    ki: "Kibibytes (2^10 B)"
    mi: "Mebibytes (2^20 B)"
    gi: "Gibibytes (2^30 B)"
    ti: "Tebibytes (2^40 B)"
    kb: "Same as k"
    mb: "Same as m"
    gb: "Same as g"
    tb: "Same as t"
    kib: "Same as ki"
    mib: "Same as mi"
    gib: "Same as gi"
    tib: "Same as ti"
}}

const FD_TIME_UNITS = {
    s: "Seconds"
    sec: "Seconds"
    secs: "Seconds"
    second: "Seconds"
    seconds: "Seconds"
    m: "Minutes"
    min: "Minutes"
    mins: "Minutes"
    minute: "Minutes"
    minutes: "Minutes"
    h: "Hours"
    hr: "Hours"
    hrs: "Hours"
    hour: "Hours"
    hours: "Hours"
    d: "Days"
    day: "Days"
    days: "Days"
    w: "Weeks"
    wk: "Weeks"
    wks: "Weeks"
    week: "Weeks"
    weeks: "Weeks"
    M: "Months"
    mo: "Months"
    mos: "Months"
    month: "Months"
    months: "Months"
    y: "Years"
    yr: "Years"
    yrs: "Years"
    year: "Years"
    years: "Years"
}

const FD_FMT_FIELDS = {
    "}": "Full path ({})"
    "/}": "Basename ({/})"
    "//}": "Parent directory ({//})"
    ".}": "Path without extension ({.})"
    "/.}": "Basename without extension ({/.})"
    "{": "Literal { ({{)"
}

# File size filter: [+|-]<N><UNIT> (SI or binary prefix, optional trailing b/B).
type fd-size = [
    ("+" | "-")?
    n: int
    unit: string@$FD_SIZE_UNITS
]

# The designators of an ISO-8601 duration, in either case.
const FD_ISO_PERIOD = {options: {case_sensitive: false}, completions: {P: "A duration"}}
const FD_ISO_TIME = {options: {case_sensitive: false}, completions: {T: "The time part"}}
const FD_ISO_DATE_UNITS = {options: {case_sensitive: false}, completions: {
    Y: "Years"
    M: "Months"
    W: "Weeks"
    D: "Days"
}}
const FD_ISO_TIME_UNITS = {options: {case_sensitive: false}, completions: {
    H: "Hours"
    M: "Minutes"
    S: "Seconds"
}}

# ISO-8601 duration accepted by jiff::Span (e.g. P5D, PT10H, P5DT10H30M).
type fd-iso-duration = [
    string@$FD_ISO_PERIOD
    (dn: int string@$FD_ISO_DATE_UNITS)+
    (string@$FD_ISO_TIME (tn: int string@$FD_ISO_TIME_UNITS)+)?
] | [
    string@$FD_ISO_PERIOD string@$FD_ISO_TIME
    (tn: int string@$FD_ISO_TIME_UNITS)+
]

# Modification-time bound: human duration, @epoch, ISO-8601 duration, or YYYY-MM-DD[ HH:MM:SS].
type fd-time = [(n: int (" ")* unit: string@$FD_TIME_UNITS (" ")*)+] | ["@" epoch: int] | fd-iso-duration | [year: int "-" month: int "-" day: int ((" " | string@$FD_ISO_TIME) clock: text)?]

# Unix owner constraint: [!][user|uid][:[!][group|gid]].
type fd-owner = [
    (("!")? (user: string@users | uid: int))
    (":" (("!")? (group: string@groups | gid: int))?)?
] | [
    ":" ("!")? (group: string@groups | gid: int)
]

# Output format template with {}, {/}, {//}, {.}, {/.}, {{, }} tokens.
type fd-format = [(text | "{" field: string@$FD_FMT_FIELDS | "}}")*]

# Shared search, filter, output, and execution options for fd.
type fd-common-flags = (
    --[no-]hidden(-H)*                                                          # Search hidden files and directories
    (
        --no-ignore(-I)                                                         # Do not respect .(git|fd)ignore files
        | --ignore                                                              # Respect .(git|fd)ignore files
    )*
    (
        --no-ignore-vcs                                                         # Do not respect .gitignore files
        | --ignore-vcs                                                          # Respect .gitignore files
    )*
    (
        --no-require-git                                                        # Respect gitignore rules outside git repos
        | --require-git                                                         # Require a git repo to apply gitignores
    )*
    (
        --no-ignore-parent                                                      # Do not respect ignore files in parent dirs
        | --ignore-parent                                                       # Respect ignore files in parent dirs
    )*
    --no-global-ignore-file*                                                    # Do not respect the global ignore file
    --unrestricted(-u)*                                                         # Alias for --no-ignore --hidden
    (
        --case-sensitive(-s)                                                    # Case-sensitive search
        | --ignore-case(-i)                                                     # Case-insensitive search
    )*
    --glob(-g)*                                                                 # Glob-based search instead of regex
    --regex*                                                                    # Regular-expression search (default)
    --fixed-strings(-F --literal)*                                              # Treat pattern as literal substring
    --exact*                                                                    # Match entire filename literally
    --and*: string                                                              # Additional required search pattern
    (
        --absolute-path(-a)                                                     # Show absolute instead of relative paths
        | --relative-path                                                       # Show relative paths
    )*
    --list-details(-l)*                                                         # Use a long listing format like ls -l
    (
        --follow(-L --dereference)                                              # Follow symbolic links
        | --no-follow                                                           # Do not follow symbolic links
    )*
    --full-path(-p)*                                                            # Match pattern against full path
    --print0(-0)*                                                               # Separate search results with NUL
    --max-depth(-d --maxdepth): int                                             # Maximum directory traversal depth
    --min-depth(--mindepth): int                                                # Minimum depth before showing results
    --exact-depth: int                                                          # Show results only at exact depth
    --exclude(-E)*: string                                                      # Exclude entries matching glob pattern
    --prune*                                                                    # Do not traverse into matched directories
    --type(-t)*: string@$FD_TYPES                                               # Filter search by entry type
    --extension(-e)*: string                                                    # Filter results by file extension
    --size(-S)*: fd-size                                                        # Filter files by size ([+|-]<N><UNIT>)
    --changed-within(--change-newer-than --newer --changed-after): fd-time      # Filter entries modified newer than time/dur
    --changed-before(--change-older-than --older): fd-time                      # Filter entries modified older than time/dur
    --owner(-o): fd-owner                                                       # Filter by owning [!]user[:[!]group]
    --format: fd-format                                                         # Print results using template placeholders
    --exec(-x)*: string@(command --until [";"] --placeholder "{}")              # Execute command for each search result
    --exec-batch(-X)*: string@(command --until [";"] --placeholder "{}")        # Execute command once with all results
    --batch-size: int                                                           # Max arguments per --exec-batch invocation
    --ignore-file*: path                                                        # Add custom .gitignore-format ignore file
    --ignore-contain*: string                                                   # Ignore directories containing named entry
    --color(-c): string@$FD_WHEN                                                # When to colorize output
    --hyperlink(--hyper)[=]: string@$FD_WHEN                                    # Add file:// hyperlinks to output paths
    --threads(-j): int                                                          # Number of threads for search and execution
    --max-buffer-time: int                                                      # Milliseconds to buffer before streaming
    --max-results: int                                                          # Limit number of search results
    -1                                                                          # Limit search to a single result
    --quiet(-q --has-results)                                                   # Print nothing; exit 0 if match found
    --show-errors*                                                              # Show filesystem permission and symlink errors
    --base-directory(-C): directory@cwd                                         # Change working directory before searching
    --path-separator: string                                                    # Path separator used when printing paths
    --strip-cwd-prefix[=]: string@$FD_STRIP_CWD                                 # Control stripping of leading ./
    --one-file-system(--mount --xdev)*                                          # Do not cross filesystem boundaries
)

# Find entries in the filesystem with regex and glob matching.
@at-most-one [--glob --fixed-strings --exact]
@at-most-one [--glob --literal --exact]
@at-most-one [--list-details --absolute-path]
@at-most-one [--list-details --print0]
@at-most-one [--list-details --format]
@at-most-one [--exact-depth --max-depth]
@at-most-one [--exact-depth --maxdepth]
@at-most-one [--exact-depth --min-depth]
@at-most-one [--exact-depth --mindepth]
@at-most-one [--prune --size]
@at-most-one [--prune --exact-depth]
@at-most-one [--exec --exec-batch --list-details]
@at-most-one [--exec --max-results]
@at-most-one [--exec --quiet]
@at-most-one [--exec --has-results]
@at-most-one [--exec -1]
@at-most-one [--exec-batch --max-results]
@at-most-one [--exec-batch --quiet]
@at-most-one [--exec-batch --has-results]
@at-most-one [--exec-batch -1]
@at-most-one [--list-details --max-results]
@at-most-one [--list-details --quiet]
@at-most-one [--list-details --has-results]
@at-most-one [--list-details -1]
@at-most-one [--quiet --max-results]
@at-most-one [--has-results --max-results]
@requires [--batch-size] [--exec-batch]
@example "Print only the filename" 'fd --format "{/}"'
@example "Print the parent directory" 'fd --format "{//}"'
@example "Print the file path without file extension" 'fd --format "{.}"'
@example "Print only the filename without extension" 'fd --format "{/.}"'
@example "Prepend a `{` and append a `}` to the results" 'fd --format "\{\{ {} \}\}"'
@example "Prepend text to the results" 'fd --format "<text>{}"'
@example "Search for regular files" "fd -t f"
@example "Search for directories" "fd -t d"
@example "Search for files with the executable bit set" "fd -t x"
@example "Search for empty files and directories" "fd -t e"
@example "Search for symbolic links" "fd -t l"
@example "Search for block devices" "fd -t b"
@example "Search for regular files that are also empty" "fd -t f -t e"
@example "Recursively find files matching a specific pattern in the current directory" 'fd "<regex>"'
@example "Find files in a specific directory" 'fd "<regex>" <path_to_directory>'
@example "Find files with a specific extension" "fd -e <txt>"
@example "Find only directories matching a specific pattern" 'fd "<regex>" -t d'
@example "Include ignored and hidden files in the search" 'fd "<regex>" -HI'
@example "Exclude files that match a specific `glob` pattern" 'fd "<regex>" -E <glob>'
@example "Execute a command on each search result returned" 'fd "<regex>" -x <command>'
@example "Find files only in the current directory" 'fd "<regex>" -d 1'
@example "Simple search" "fd <search query>"
@example "Specifying the root directory for the search" "fd <search query> <directory>"
@example "Searching for a particular file extension" "fd -e <file extension> <search query>"
@example "Searching for a particular file name" "fd -g <file name>.<file extension>"
@example "Search for hidden and ignored files" "fd -H <search query>"
@example "Excluding specific files or directories" "fd -E <file or directories which should be excluded> <search query>"
export extern fd [
    ...fd-common-flags
    pattern?: string                                                            # Search pattern (regex unless --glob/-F)
    ...path: directory                                                          # Root directories to search
]

# Find entries in explicit --search-path directories (disallows positional paths).
@at-most-one [--glob --fixed-strings --exact]
@at-most-one [--glob --literal --exact]
@at-most-one [--list-details --absolute-path]
@at-most-one [--list-details --print0]
@at-most-one [--list-details --format]
@at-most-one [--exact-depth --max-depth]
@at-most-one [--exact-depth --maxdepth]
@at-most-one [--exact-depth --min-depth]
@at-most-one [--exact-depth --mindepth]
@at-most-one [--prune --size]
@at-most-one [--prune --exact-depth]
@at-most-one [--exec --exec-batch --list-details]
@at-most-one [--exec --max-results]
@at-most-one [--exec --quiet]
@at-most-one [--exec --has-results]
@at-most-one [--exec -1]
@at-most-one [--exec-batch --max-results]
@at-most-one [--exec-batch --quiet]
@at-most-one [--exec-batch --has-results]
@at-most-one [--exec-batch -1]
@at-most-one [--list-details --max-results]
@at-most-one [--list-details --quiet]
@at-most-one [--list-details --has-results]
@at-most-one [--list-details -1]
@at-most-one [--quiet --max-results]
@at-most-one [--has-results --max-results]
@requires [--batch-size] [--exec-batch]
export extern fd [
    ...fd-common-flags
    (--search-path: directory)+                                                 # Explicit directories to search
    pattern?: string                                                            # Search pattern (regex unless --glob/-F)
]

# Generate shell completions, print help, or show version.
export extern fd [
    (
        --gen-completions?: string@$FD_SHELLS                                   # Print completions for shell
        | --help(-h)                                                            # Print help information
        | --version(-V)                                                         # Print version information
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
