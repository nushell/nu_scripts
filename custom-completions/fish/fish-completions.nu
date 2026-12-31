# Completions for fish, fish_indent and fish_key_reader, in the completion language.

# Debug categories for `--debug`.
const fish_debug_categories = {
    abbrs: "Abbreviation expansion"
    "ast-construction": "Parsing fish AST"
    autoload: "Function and completion autoloading"
    "char-encoding": "Character encoding issues"
    complete: "The completion system"
    config: "Finding and reading configuration"
    debug: "Debugging aid (on by default)"
    "deprecated-test": "Warnings for zero- or one-argument test invocations"
    "env-dispatch": "Reacting to variable changes"
    "env-export": "Changes to exported variables"
    "env-locale": "Changes to locale variables"
    error: "Serious unexpected errors (on by default)"
    event: "Firing events"
    exec: "Errors reported by exec (on by default)"
    "exec-fork": "Calls to fork()"
    "exec-job-exec": "Jobs being executed"
    "exec-job-status": "Jobs changing status"
    "fd-monitor": "File descriptor monitor events"
    history: "Command history events"
    "history-file": "Reading and writing the history file"
    iothread: "Background I/O thread events"
    "output-invalid": "Trying to print invalid output"
    path: "Searching and using paths"
    "proc-internal-proc": "Internal (non-forked) process events"
    "proc-job-run": "Jobs getting started or continued"
    "proc-pgroup": "Process groups"
    "proc-reap-external": "Reaping external (forked) processes"
    "proc-reap-internal": "Reaping internal (non-forked) processes"
    "proc-termowner": "Terminal ownership events"
    "profile-history": "History performance measurements"
    reader: "Interactive reader and input system"
    "reader-render": "Rendering the command line"
    refcell: "Refcell dynamic borrowing"
    screen: "Screen repaints"
    "synced-file-access": "Synchronized file access"
    "term-support": "Terminal feature detection"
    "topic-monitor": "Internal details of the topic monitor"
    "uvar-file": "Reading and writing the universal variable store"
    "uvar-notifier": "Notifications about universal variable changes"
    warning: "Warnings (on by default)"
    "warning-path": "Warnings about unusable config/history paths (on by default)"
}

# Feature flags and version groups for `--features`.
const fish_features = {
    all: "Enable or disable all modifiable feature flags"
    "3.0": "Fish 3.0 feature group (stderr-nocaret, qmark-noglob)"
    "3.1": "Fish 3.1 feature group (regex-easyesc)"
    "3.4": "Fish 3.4 feature group (ampersand-nobg-in-token)"
    "4.0": "Fish 4.0 feature group (remove-percent-self, test-require-arg, mark-prompt)"
    "4.1": "Fish 4.1 feature group (ignore-terminfo, query-term)"
    "4.3": "Fish 4.3 feature group (omit-term-workarounds)"
    "ampersand-nobg-in-token": "& only backgrounds if followed by a separator"
    "ignore-terminfo": "Do not look up $TERM in terminfo database (historical, read-only)"
    "mark-prompt": "Write OSC 133 prompt markers to the terminal"
    "omit-term-workarounds": "Skip workarounds for incompatible terminals"
    "qmark-noglob": "? no longer globs"
    "query-term": "Query the TTY to enable extra functionality"
    "regex-easyesc": "string replace -r needs fewer backslashes"
    "remove-percent-self": "%self is no longer expanded (use $fish_pid)"
    "stderr-nocaret": "^ no longer redirects stderr (historical, read-only)"
    "test-require-arg": "builtin test requires an argument"
}

type fish-debug-item = [("-")? category: string@$fish_debug_categories] | [("-")? "*"] | [("-")? prefix: text "*"]
type fish-feature-item = [("no-")? feature: string@$fish_features]

# The friendly interactive shell
@options-first
@example "Start an interactive shell session without loading startup configs" "fish -N"
@example "Execute specific commands" 'fish -c "<echo_fish_is_executed>"'
@example "Execute a specific script" "fish <path_to_script_fish>"
@example "Check a specific script for syntax errors" "fish -n <path_to_script_fish>"
@example "Start an interactive shell session in private mode, where the shell does not access old history or save new history" "fish -P"
export extern fish [
    --command(-c)*: string                      # Execute specified fish command instead of interactive shell
    --init-command(-C)*: string                 # Execute specified command after reading configuration
    --debug(-d)*: list<fish-debug-item>         # Enable or disable (-cat) comma-separated debug categories or globs
    --debug-output(-o): path                    # Write debug output to file instead of stderr
    --debug-stack-frames(-D): int               # Specify how many stack frames to show in debug messages
    --features(-f)*: list<fish-feature-item>    # Enable or disable (no-feat) comma-separated feature flags
    --help(-h)                                  # Display help and exit
    --interactive(-i)                           # Run in interactive mode
    --login(-l)                                 # Run as a login shell
    --no-config(-N)                             # Do not read configuration files (implies private mode)
    --no-execute(-n)                            # Only parse input for syntax errors without executing
    --profile(-p): path                         # Write command execution profile after startup to file
    --profile-startup: path                     # Write startup execution profile to file
    --private(-P)                               # Do not persist command history to disk
    --print-rusage-self                         # Print getrusage resource usage statistics on exit
    --print-debug-categories                    # Print all debug categories and descriptions then exit
    --version(-v)                               # Display version and exit
    file?: path                                 # Fish script file to execute
    ...args: string                             # Arguments passed in $argv to script or -c commands
]

# Fish code indenter and syntax prettifier
@options-first
export extern fish_indent [
    --help(-h)                                  # Display help and exit
    --version(-v)                               # Display version and exit
    --no-indent(-i)                             # Do not indent output, only reformat into one job per line
    --only-indent                               # Do not reformat tokens, only indent lines
    --only-unindent                             # Do not reformat tokens, only unindent lines
    (
        --write(-w)                             # Write reformatted output back to input file in place
        | --ansi                                # Colorize output using ANSI escape sequences
        | --html                                # Output syntax-highlighted HTML spans
        | --pygments                            # Output token ranges and highlight roles as CSV
        | --check(-c)                           # Check formatting and exit non-zero if any file would change
    )*
    --dump-parse-tree                           # Dump parsed AST information and metrics to stderr
    ...files: path                              # Fish source files to format or check (reads stdin if omitted)
]

# Inspect terminal keystrokes and print corresponding `bind` commands
@options-first
export extern fish_key_reader [
    --help(-h)                                  # Display help and exit
    --version(-v)                               # Display version and exit
    --continuous(-c)                            # Start continuous session until exit, quit, or double Ctrl-C/Ctrl-D
    --verbose(-V)                               # Output raw decoded escape sequence details
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
