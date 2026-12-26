# Completions for mcfly, in the completion language. Some of its long flags are spelled with
# underscores (`--session_id`, `--mcfly_history`), as mcfly reads them.

const mcfly_history_formats = {
    bash: "Plain-text bash history format (default)",
    zsh: "Plain-text zsh history format without timestamps",
    "zsh-extended": "Zsh extended history format with timestamps",
    fish: "Fish pseudo-YAML history format",
}

const mcfly_init_shells = {
    bash: "Bourne Again SHell integration script",
    zsh: "Z shell integration script",
    fish: "Friendly Interactive Shell integration script",
    powershell: "PowerShell integration script",
}

const mcfly_sort_orders = {options: {case_sensitive: false}, completions: {
    ASC: "Sort dumped history entries oldest-first (default)"
    DESC: "Sort dumped history entries newest-first"
}}

const mcfly_dump_formats = {
    json: "Dump history as JSON (default)",
    csv: "Dump history as CSV",
}

const mcfly_subcommands = {
    add: "Add commands to the history",
    search: "Search the history",
    move: "Move recorded history entries from an old directory path to a new one",
    train: "Train the suggestion neural network (developer tool)",
    init: "Print the shell integration code for mcfly",
    dump: "Dump history entries to stdout sorted by timestamp",
    stats: "Print command and directory statistics",
    help: "Print help for mcfly or a subcommand",
}

# Fly through your shell history.
@global [--help]
export extern mcfly [
    --debug(-d)                                       # Enable debug logging
    --session_id: string                              # Session ID to record or search under ($MCFLY_SESSION_ID)
    --mcfly_history: path                             # Shell history file to read from ($MCFLY_HISTORY)
    --history_format: string@$mcfly_history_formats   # Shell history file format
    --version(-V)                                     # Print version information
    --help(-h)                                        # Print help information
]

# Add commands to the history database.
@example "Add a new command to the history" 'mcfly add "<command>"'
export extern "mcfly add(a)" [
    --exit(-e): int                  # Exit code of the command that was run
    --append-to-histfile(-a): path   # Also append the command to the given history file
    --when(-w): int                  # Unix epoch timestamp when the command ran (default now)
    --dir(-d): directory             # Directory where the command ran (default $PWD)
    --old-dir(-o): directory         # Previous working directory before the command ($OLDPWD)
    ...command: string               # Command words that were run
]

# Search the shell history interactively.
@example "Search the history for a command, with 20 results" 'mcfly search --results 20 "<search_terms>"'
export extern "mcfly search(s)" [
    --dir(-d): directory             # Directory where command was run (default $PWD)
    --results(-r): int               # Number of results to return (default 30)
    --fuzzy(-f): int                 # Fuzzy-find weight (0 is off; higher weights earlier/shorter matches)
    --delete_without_confirm         # Delete selected history entries without confirmation
    --output-selection(-o): path     # Write selection mode and chosen command line to file
    ...command: string               # Initial command search terms
]

# Record a directory move, updating stored history paths from old to new.
@example "Record that a directory has moved and transfer the historical records from the old path to the new one" 'mcfly move "<path_to_old_directory>" "<path_to_new_directory>"'
export extern "mcfly move" [
    old_dir_path: directory          # Old directory path recorded in history
    new_dir_path: directory          # New directory path to update records to
]

# Train the suggestion engine (developer tool).
export extern "mcfly train" [
    --refresh_cache(-r)              # Refresh the training cache before training
]

# Print the shell integration script used to execute mcfly.
@example "Print the mcfly integration code for the specified shell" "mcfly init <bash_fish_zsh>"
export extern "mcfly init" [
    shell: string@$mcfly_init_shells # Shell to emit initialization code for
]

# Dump history entries to stdout sorted by timestamp.
export extern "mcfly dump" [
    --since: string                              # Select commands run since this timestamp or chronometer expression
    --before: string                             # Select commands run before this timestamp or chronometer expression
    --sort(-s): string@$mcfly_sort_orders        # Timestamp sort order (ASC or DESC)
    --regex(-r): string                          # Filter dumped commands matching this regular expression
    --format(-f): string@$mcfly_dump_formats     # Output serialization format (json or csv)
]

# Print summary statistics about recorded shell history.
export extern "mcfly stats" [
    --min-cmd-length(-m): int            # Minimum command length for top-N commands (default 0)
    --cmds(-c): int                      # Number of top-N commands to display (default 10)
    --dirs(-d): int                      # Break down by top directories (default 0, unlimited)
    --global-commands-to-ignore(-g): int # Top global commands to skip in per-directory breakdown (default 10)
    --only-dir(-o): directory            # Show commands from this directory only
]

# Print help for mcfly or one of its subcommands.
@example "Display help for a specific subcommand" "mcfly help <subcommand>"
export extern "mcfly help" [
    subcommand?: string@$mcfly_subcommands   # Subcommand to show help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
