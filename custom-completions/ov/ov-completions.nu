# Completions for ov (feature-rich terminal pager).
# Load with `use custom-completions/ov/ov-completions.nu *`.

const OV_SHELLS = {
    bash: "Bourne Again SHell completion script"
    zsh: "Z shell completion script"
    fish: "Friendly Interactive SHell completion script"
    powershell: "PowerShell completion script"
}

const OV_CONFIG_TEMPLATES = {
    default: "Default ov keybinding configuration template"
    less: "less-compatible keybinding configuration template"
}

const OV_CONVERTERS = {
    es: "Interpret ANSI escape sequences (default)"
    raw: "Display escape sequences as raw literal text"
    align: "Align delimited column widths automatically"
    wordwrap: "Wrap lines at word boundaries"
}

const OV_WRAP_MODES = {
    char: "Wrap long lines by character"
    character: "Wrap long lines by character"
    word: "Wrap long lines at word boundaries"
    none: "Disable line wrapping"
}

const OV_DELIMITERS = {
    ",": "Comma column delimiter"
    "|": "Vertical pipe column delimiter"
    '\t': "Tab column delimiter"
    "│": "Box-drawing vertical bar delimiter"
}

const OV_RULERS = {
    "0": "Hide column ruler"
    "1": "Show relative column ruler"
    "2": "Show absolute column ruler"
}

const OV_VIEW_MODES = {
    markdown: "Markdown section and word-wrap preset"
    psql: "PostgreSQL table header and column preset"
    mysql: "MySQL table header and column preset"
    ps: "ps fixed-width rainbow column preset"
}

const OV_SIDEBAR_MODES = {
    help: "Show keybinding reference in sidebar"
    marks: "Show bookmarked lines in sidebar"
    documents: "Show open documents list in sidebar"
    sections: "Show section outline in sidebar"
    styles: "Show active highlight styles in sidebar"
    none: "Close sidebar"
}

# Horizontal scroll step: columns (`10`), screen percent (`10%`), or fraction (`.1`).
type ov-hscroll-width = [
    cols: int ("%")?
    | "." fraction: int
]

# Startup jump target: line (`42`), percent (`50%`), fraction (`.5`), or section regex.
type ov-jump-target = [
    line: int ("%")?
    | "." fraction: int
]

# Shared pflag options for ov file-viewing and --exec command-viewing modes
type ov-common-flags = (
    --config: path                                      # Configuration YAML file path
    --version(-v)                                       # Display version and revision
    --help(-h)                                          # Display help message
    --help-key                                          # List all configured key bindings
    --list-view-modes                                   # List view modes defined in config
    --force-screen                                      # Display TUI even when stdout is redirected
    --completion: string@$OV_SHELLS                     # Generate shell completion script
    --generate-config[=]: string@$OV_CONFIG_TEMPLATES   # Print sample config (attach with '=')
    --pattern: string                                   # Initial search pattern on startup
    --filter: string                                    # Show only lines matching pattern
    --non-match-filter: string                          # Hide lines matching pattern
    --mark-by-pattern: string                           # Bookmark lines matching pattern
    --skip-extract                                      # View compressed archives without extracting
    --converter: string@$OV_CONVERTERS                  # Content processing converter mode
    --align(-l)                                         # Align output columns for readability
    --raw(-r)                                           # Show escape sequences as literal text
    --tab-width(-x): int                                # Tab stop width in columns (default 8)
    --header(-H): int                                   # Pin N top lines as fixed header
    --vertical-header(-y): int                          # Pin N left characters as vertical header
    --header-column(-Y): int                            # Pin N left columns as vertical header
    --skip-lines: int                                   # Skip N lines at top of each file
    --alternate-rows(-C)                                # Highlight even and odd rows alternately
    --column-mode(-c)                                   # Split lines into columns at delimiter
    --column-width                                      # Split columns by fixed-width fields
    --column-rainbow                                    # Colorize each column distinctly
    --line-number(-n)                                   # Display line numbers
    --wrap(-w)[=]: string@$OV_WRAP_MODES                # Wrap long lines (char or word)
    --break-indent: string                              # Wrapped-line indent (0, N, L, L+N, L-N)
    --sign-mode: int                                    # Wrap/truncation markers bitmask (1|2|4)
    --plain(-p)                                         # Strip ANSI colors and styles from input
    --column-delimiter(-d): string@$OV_DELIMITERS | string  # Column delimiter string
    --section-delimiter: string                         # Regexp marking section boundaries
    --section-start: int                                # Line offset from section delimiter
    --section-header                                    # Pin section delimiter as fixed header
    --section-header-num: int                           # Number of pinned section header lines
    --follow-mode(-f)                                   # Follow growing file output
    --follow-all(-A)                                    # Follow multiple files and jump to newest
    --follow-section                                    # Follow most recently updated section
    --follow-name                                       # Follow file by path across log rotation
    --watch(-T): int                                    # Re-read and refresh view every N seconds
    --multi-color(-M)*: list<string>                    # Highlight comma-separated words distinctly
    --jump-target(-j): ov-jump-target | string  # Initial jump target (N, N%, .N, or section)
    --hscroll-width: ov-hscroll-width                   # Horizontal scroll width (N, N%, or .N)
    --caption: string                                   # Custom label for status line filename
    --hide-other-section                                # Hide all sections except current one
    --status-line[=]: bool                              # Show status line at bottom (default true)
    --ruler[=]: string@$OV_RULERS                       # Display column ruler (0=none, 1=rel, 2=abs)
    --notify-eof[=]: int                                # Notify N times when reaching EOF
    --quit-if-one-screen(-F)                            # Quit immediately if content fits one screen
    --exit-write(-X)                                    # Print current screen contents on exit
    --exit-write-before(-b): int                        # Extra lines above view to print on exit
    --exit-write-after(-a): int                         # Extra lines below view to print on exit
    --case-sensitive(-i)                                # Force case-sensitive search
    --smart-case-sensitive                              # Case-sensitive only when pattern has uppercase
    --regexp-search                                     # Interpret search patterns as regexps
    --incsearch[=]: bool                                # Enable incremental search (default true)
    --memory-limit: int                                 # Max chunks kept in memory (-1 unlimited)
    --memory-limit-file: int                            # Max chunks kept in memory per file
    --disable-mouse                                     # Disable mouse scrolling and selection
    --disable-column-cycle                              # Prevent column cursor from wrapping around
    --view-mode(-m): string@$OV_VIEW_MODES | string  # Apply predefined view mode settings
    --sidebar-mode: string@$OV_SIDEBAR_MODES            # Open sidebar panel on startup
    --set-terminal-title                                # Set terminal window title to filename
    --debug                                             # Print config diagnostics in debug mode
)

# Feature-rich terminal pager supporting compressed files, columns, and sections.
@at-most-one [--vertical-header --header-column]
export extern ov [
    ...ov-common-flags
    ...files: path                                      # Files to view (default: stdin)
]

# Execute a command and page its stdout/stderr live in ov.
@at-most-one [--vertical-header --header-column]
export extern ov [
    ...ov-common-flags
    (--exec(-e))                                        # Run command and display its output
    ...command: string@command                          # Command and arguments to execute
]
