# Completions for scooter v0.10, interactive find-and-replace in the terminal.
# Load with `use scooter-completions.nu *`.

const SCOOTER_LOG_LEVELS = {
    off: "Disable all log output"
    error: "Log errors only"
    warn: "Log warnings and errors"
    info: "Log informational messages, warnings, and errors (default)"
    debug: "Log debug diagnostics"
    trace: "Log verbose trace events"
}

# Interactive find-and-replace TUI (with headless batch mode).
@at-most-one [--no-tui --immediate --immediate-search]
@at-most-one [--no-tui --immediate --immediate-replace]
@at-most-one [--no-tui --immediate --print-results]
@requires [--immediate-search --immediate --no-tui] [--search-text]
export extern scooter [
    --hidden(-.)  # Include hidden dotfiles and dot-directories
    --include-git-folders  # Search inside .git directories
    --log-level: string@$SCOOTER_LOG_LEVELS  # Logging verbosity level
    --advanced-regex(-a)  # Enable advanced regex features such as look-around
    --multiline(-U)  # Allow patterns to match across line boundaries
    --interpret-escape-sequences(-e)  # Interpret \n, \t, and \\ escapes in replacement text
    --immediate-search(-S)  # Start searching immediately on launch without showing input form
    --immediate-replace(-R)  # Perform replacements immediately once search finishes
    --print-results(-P)  # Print summary results to stdout instead of final TUI screen
    --immediate(-X)  # Combine --immediate-search, --immediate-replace, and --print-results
    --no-tui(-N)  # Run search and replace headlessly without launching the TUI
    --config-dir(-c): directory  # Override configuration directory path
    --no-stdin  # Ignore piped stdin and search directory files instead
    --print-on-exit  # Print transformed stdin content to stdout on exit
    --editor-command: string@(script sh)  # Override editor command (%file and %line placeholders)
    --search-text(-s): string  # Initial search regex or literal text
    --replace-text(-r): string  # Initial replacement text
    --fixed-strings(-f)  # Treat search text as a literal string rather than a regex
    --match-whole-word(-w)  # Only match whole words
    --case-insensitive(-i)  # Match search text case-insensitively
    --files-to-include(-I): list<glob>  # Comma-separated globs of file paths to include
    --files-to-exclude(-E): list<glob>  # Comma-separated globs of file paths to exclude
    --version(-V)  # Print version information
    --help(-h)  # Print help information
    directory?: directory  # Root directory to search (defaults to current directory)
]
