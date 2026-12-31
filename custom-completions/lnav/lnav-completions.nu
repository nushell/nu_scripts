# Completions for lnav (The Logfile Navigator).
# Load with `use custom-completions/lnav/lnav-completions.nu *`.

const LNAV_COMMANDS = {
    "add-source-path": "Add directory to source code search path"
    "adjust-log-time": "Shift timestamps of current log file"
    "alt-msg": "Set alternating message help prompt"
    annotate: "Run log annotations on visible messages"
    "append-to": "Append marked log lines to a file"
    breakpoint: "Set a breakpoint on log schema:line"
    cd: "Change current working directory"
    "clear-adjusted-log-time": "Reset adjusted timestamps on log file"
    "clear-all-sticky-headers": "Remove all pinned sticky header lines"
    "clear-breakpoint": "Remove matching log breakpoints"
    "clear-comment": "Remove comment attached to current log line"
    "clear-file-timezone": "Clear timezone override for log files"
    "clear-filter-expr": "Clear active SQLite filter expression"
    "clear-highlight": "Remove pattern highlight by regex"
    "clear-highlight-field": "Remove highlight rule on log field"
    "clear-mark-expr": "Clear bookmarking SQLite expression"
    "clear-partition": "Remove partition label at current line"
    "clear-timeline-metric": "Clear metrics plotted in timeline view"
    close: "Close current or matching log file"
    comment: "Attach a markdown comment to current line"
    config: "Read or change an lnav configuration option"
    "convert-time-to": "Convert timestamp string to local zone"
    "create-logline-table": "Create SQLite table from current log line"
    "create-named-search": "Save search regex under a reusable name"
    "create-search-table": "Create SQLite virtual table from regex"
    "current-time": "Print current wall-clock timestamp"
    "delete-filter": "Delete an existing text or SQL filter"
    "delete-logline-table": "Drop user-created logline table"
    "delete-named-search": "Delete a saved named search"
    "delete-search-table": "Drop user-created regex search table"
    "delete-tags": "Delete tags from matching log lines"
    "disable-breakpoint": "Disable breakpoint without deleting it"
    "disable-filter": "Temporarily disable a log filter"
    "disable-named-search": "Disable a named search highlight"
    "disable-word-wrap": "Disable line wrapping in current view"
    echo: "Print message string to command output"
    "enable-breakpoint": "Re-enable a disabled breakpoint"
    "enable-filter": "Re-enable a disabled log filter"
    "enable-named-search": "Enable a named search highlight"
    "enable-word-wrap": "Wrap long lines in current view"
    eval: "Evaluate command or SQL with variable substitution"
    "export-session-to": "Export current session state to script"
    "external-access": "Start external-access HTTP/WebSocket port"
    "external-access-login": "Print login URL for external access"
    "filter-context": "Set context lines shown around filter hits"
    "filter-expr": "Filter log messages by SQLite expression"
    "filter-in": "Show only lines matching regular expression"
    "filter-in-statement": "Show only log statements matching SQL"
    "filter-out": "Hide lines matching regular expression"
    "filter-out-statement": "Hide log statements matching SQL"
    "focus-next-search": "Cycle focus to next search hit"
    "focus-prev-search": "Cycle focus to previous search hit"
    "focus-search": "Focus a specific named search"
    goto: "Jump to line number, percent, or timestamp"
    help: "Open built-in lnav command documentation"
    "hide-fields": "Hide named log message fields"
    "hide-file": "Hide log file from merged log view"
    "hide-in-timeline": "Hide category or row in timeline view"
    "hide-lines-after": "Hide log messages after given timestamp"
    "hide-lines-before": "Hide log messages before given timestamp"
    "hide-unmarked-lines": "Hide all lines without user bookmarks"
    highlight: "Highlight text matching regular expression"
    "highlight-field": "Highlight values of a specific log field"
    "load-session": "Restore saved bookmarks, filters, and state"
    mark: "Bookmark the top line in current view"
    "mark-expr": "Bookmark lines matching SQLite expression"
    "next-location": "Jump forward in location history"
    "next-mark": "Jump to next bookmark of given type"
    "next-search-hit": "Jump to next search match"
    "next-section": "Jump to next document section"
    open: "Open additional log files, globs, or URLs"
    "partition-name": "Start named log partition at current line"
    "pipe-line-to": "Pipe current log line into shell command"
    "pipe-to": "Pipe marked log lines into shell command"
    "prev-location": "Jump backward in location history"
    "prev-mark": "Jump to previous bookmark of given type"
    "prev-search-hit": "Jump to previous search match"
    "prev-section": "Jump to previous document section"
    prompt: "Open interactive prompt of given type"
    quit: "Exit lnav"
    rebuild: "Force rebuild of log indices"
    "redirect-to": "Redirect command/SQL output to file"
    redraw: "Force full terminal redraw"
    "relative-goto": "Move cursor relatively by lines or time"
    "reload-view": "Reload data backing the current view"
    "reset-config": "Reset configuration option to default"
    "reset-session": "Clear all session filters and bookmarks"
    "save-session": "Persist current session state to disk"
    session: "Queue a session command for startup"
    "set-file-timezone": "Assign default timezone to log files"
    "set-min-log-level": "Hide log entries below minimum severity"
    "set-text-view-mode": "Switch text view rendering mode"
    sh: "Execute shell command and capture output"
    "show-fields": "Reveal previously hidden log fields"
    "show-file": "Re-enable a hidden log file in view"
    "show-in-timeline": "Show hidden category in timeline view"
    "show-lines-before-and-after": "Reset timestamp visibility bounds"
    "show-only-in-timeline": "Isolate single item in timeline view"
    "show-only-this-file": "Hide all log files except current one"
    "show-unmarked-lines": "Reveal lines without user bookmarks"
    spectrogram: "Open spectrogram view for numeric field"
    summarize: "Compute statistical summary of column"
    "switch-to-view": "Switch display to named view"
    tag: "Attach #tag(s) to current log message"
    "timeline-metric": "Configure metric plotted in timeline"
    "timeline-metric-sql": "Define custom SQL metric for timeline"
    "toggle-breakpoint": "Toggle breakpoint on current log line"
    "toggle-filtering": "Toggle all active filters on or off"
    "toggle-sticky-header": "Pin or unpin current line as header"
    "toggle-view": "Toggle between named view and previous view"
    "unix-time": "Convert epoch seconds to human timestamp"
    untag: "Remove #tag(s) from current log message"
    "write-csv-to": "Write SQL result rows as CSV to file"
    "write-debug-log-to": "Flush internal debug ring buffer to file"
    "write-html-to": "Write view or SQL result as HTML to file"
    "write-json-cols-to": "Write SQL result as JSON arrays to file"
    "write-json-to": "Write SQL result as JSON array to file"
    "write-jsonlines-to": "Write SQL result as JSON Lines to file"
    "write-raw-to": "Write raw unformatted output to file"
    "write-screen-to": "Write current screen lines to file"
    "write-table-to": "Write ASCII table of SQL results to file"
    "write-to": "Write marked lines in current view to file"
    "write-view-to": "Write entire contents of current view to file"
    xopen: "Open path or URL with external handler"
    "zoom-to": "Set zoom level in histogram or spectrogram"
}

const LNAV_MGMT_MODES = {
    apps: "Manage lnav apps"
    file: "Perform operations on log files"
    config: "Inspect lnav configuration options"
    format: "Inspect, test, and edit log file formats"
    piper: "Manage piper capture storage"
    regex101: "Create and edit formats via regex101.com"
    crash: "Manage crash logs"
    instances: "Discover running lnav external-access instances"
}

const LNAV_APPS_ACTIONS = {
    create: "Create a new lnav app directory"
}

const LNAV_FILE_ACTIONS = {
    split: "Split a file into smaller indexable chunks"
}

const LNAV_CONFIG_ACTIONS = {
    get: "Print current active configuration as JSON"
    blame: "Print configuration options and their source"
    "file-options": "Print options applied to a specific file"
}

const LNAV_FORMAT_ACTIONS = {
    get: "Print detailed information about log format"
    test: "Test log format against a sample file"
    source: "Print path of first source file defining format"
    sources: "Print paths of all source files defining format"
    regex: "Inspect or sync format regular expressions"
}

const LNAV_REGEX101_OPS = {
    push: "Create or update entry for regex on regex101.com"
    pull: "Create patch format file from regex101.com entry"
    delete: "Delete regex101.com entry created by push"
}

const LNAV_PIPER_ACTIONS = {
    list: "Print available piper captures"
    clean: "Remove piper captures"
}

const LNAV_R101_ACTIONS = {
    list: "List format regexes linked to regex101.com"
    import: "Create a new format from a regex101.com URL"
}

const LNAV_CRASH_ACTIONS = {
    upload: "Upload stored crash logs"
}

const LNAV_INSTANCES_ACTIONS = {
    list: "Print running instances matching filters"
}

const LNAV_INSTANCE_OUTPUTS = {
    text: "Human-readable instance table"
    json: "Newline-delimited JSON objects"
    url: "External-access URLs"
}

# An lnav `-c` command argument: `:command`, `;sql`, `|script`, or `/regex`.
type lnav-command = [
    ":" command: string@$LNAV_COMMANDS ((" ")* args: text)?
    | ":" custom: text
    | ";" sql: text
    | "|" script: text
    | "/" pattern: text
]

# Global options shared by lnav viewer and management CLI modes
type lnav-global-flags = (
    -d: path          # Write debug messages to file
    -D                # Enable notcurses debugging
    -I*: directory    # Add configuration directory
    -q                # Suppress informational messages
    -v*               # Increase verbosity level
    --version(-V)     # Print version information and exit
    --help(-h)        # Print usage message and exit
)

# Terminal log file navigator with automatic format detection and SQL queries.
@requires [-i] [logfile]
@at-most-one [-i -N]
@at-most-one [-i -t]
@at-most-one [-i -R]
@at-most-one [-i -r]
@at-most-one [-i -n]
@at-most-one [-i -c]
@at-most-one [-i -f]
@at-most-one [-i -e]
@example "View logs of a program, specifying log files, directories, or URLs" "lnav <path_to_log_or_directory_url>"
@example "View logs of a specific remote host (SSH passwordless login required)" "lnav <ssh> <user>@<host1_example_com>:<var_log_syslog_log>"
@example "Validate the format of log files against the configuration and report any errors" "lnav -C <path_to_log_directory>"
export extern lnav [
    ...lnav-global-flags
    -H                        # Open internal help view on startup
    -C                        # Check configuration files and exit
    -i                        # Install given format files (or 'extra') and exit
    -u                        # Update formats installed from git repositories
    -N                        # Do not open default syslog when no files are given
    -R                        # Load older rotated log files as well
    -r                        # Recursively load files from directories
    -t                        # Treat stdin data as a timestamped log file
    -W                        # Print configuration warnings on startup
    -n                        # Run headless without the curses UI
    --since(-S): string       # Only index log content at or after time
    --until(-U): string       # Only index log content at or before time
    --stop                    # Pause startup and wait for debugger attachment
    -c*: lnav-command         # Execute :command, ;SQL, |script, or /search
    -f*: path                 # Execute lnav commands from script file
    -e*: string@(script sh)   # Execute shell command line and view output
    ...logfile: path          # Log files, directories, or remote URLs to view
]

# Switch lnav into management CLI mode (`lnav -m <mode>`).
export extern lnav [
    ...lnav-global-flags
    (-m: string@$LNAV_MGMT_MODES)  # Switch to management CLI mode
]

# Manage lnav apps (`lnav -m apps [create <name>]`).
export extern "lnav -m apps" [
    action?: string@$LNAV_APPS_ACTIONS   # Apps management operation
    name?: string                        # Name of the app to create
]

# Perform operations on log files (`lnav -m file split [options] [file]`).
export extern "lnav -m file" [
    action?: string@$LNAV_FILE_ACTIONS   # Log file operation
    --lines: int                         # Maximum lines per split output file
    --size: string                       # Maximum byte size per split file (e.g. 1GB)
    --time: string                       # Time window per split file (e.g. 1h)
    --since(-S): string                  # Only write messages at or after timestamp
    --until(-U): string                  # Only write messages at or before timestamp
    --output-dir(-o): directory          # Directory to write split files into
    file?: path                          # Log file to split
]

# Inspect lnav configuration (`lnav -m config [get | blame | file-options <file>]`).
export extern "lnav -m config" [
    action?: string@$LNAV_CONFIG_ACTIONS # Configuration query action
    file?: path                          # File path for file-options query
]

# Inspect, test, and edit log file format definitions.
export extern "lnav -m format" [
    format_name?: string                 # Log format name to inspect
    action?: string@$LNAV_FORMAT_ACTIONS # Format operation to run
    target?: path | string               # Sample file to test or regex name
    service?: string@[regex101]          # Edit regex via regex101.com
    operation?: string@$LNAV_REGEX101_OPS # Sync operation on regex101.com
]

# Manage lnav piper capture storage (`lnav -m piper [list | clean]`).
export extern "lnav -m piper" [
    action?: string@$LNAV_PIPER_ACTIONS  # Piper storage operation
]

# Create and manage log format regular expressions on regex101.com.
export extern "lnav -m regex101" [
    action?: string@$LNAV_R101_ACTIONS   # Regex101 management operation
    url?: string                         # Source regex101.com permalink URL
    name?: string                        # Name for the generated log format
    regex_name?: string                  # Name for the imported regular expression
]

# Manage lnav crash logs (`lnav -m crash [upload]`).
export extern "lnav -m crash" [
    action?: string@$LNAV_CRASH_ACTIONS  # Crash log operation
]

# Discover running lnav instances (`lnav -m instances [list [options]]`).
export extern "lnav -m instances" [
    action?: string@$LNAV_INSTANCES_ACTIONS      # Instances operation
    --name: string                               # Filter instances by glob pattern on name
    --cwd: directory                             # Filter instances inside working directory
    --path: path                                 # Filter instances viewing matching path
    --output(-o): string@$LNAV_INSTANCE_OUTPUTS  # Output format (text, json, url)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
