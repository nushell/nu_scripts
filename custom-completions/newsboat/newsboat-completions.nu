# Completions for newsboat, the RSS/Atom feed reader, and podboat, its podcast download manager,
# written in the completion language. OPML import and export exclude each other, as do the
# import and export of read articles.

const NEWSBOAT_COMMANDS = {
    reload: "Reload all configured RSS/Atom feeds and exit"
    print-unread: "Print the number of unread articles and exit"
}

const NEWSBOAT_LOG_LEVELS = {
    "1": "UserError: user-facing errors only"
    "2": "Critical: critical errors and above"
    "3": "Error: errors and above"
    "4": "Warn: warnings and above"
    "5": "Info: informational messages and above"
    "6": "Debug: full verbose debug logging"
}

# Terminal RSS/Atom feed reader
@at-most-one [--import-from-opml --export-to-opml --export-to-opml2]
@at-most-one [--import-from-file --export-to-file]
@example "First import feed URLs from an OPML file" "newsboat -i <my-feeds_xml>"
@example "Start Newsboat and refresh all feeds on startup" "newsboat -r"
@example "Execute one or more commands in non-interactive mode" "newsboat -x <reload_print-unread>"
export extern newsboat [
    --export-to-opml(-e) # Export feed URLs as OPML 1.0 to stdout and exit
    --export-to-opml2 # Export feed URLs (with tags) as OPML 2.0 to stdout and exit
    --import-from-opml(-i): path # Import feed URLs from an OPML file and exit
    --refresh-on-start(-r) # Refresh all feeds immediately on startup
    --url-file(-u): path # Read feed URLs from an alternative urls file
    --cache-file(-c): path # Use an alternative SQLite cache file
    --config-file(-C): path # Read settings from an alternative configuration file
    --queue-file: path # Use an alternative Podboat podcast queue file
    --search-history-file: path # Save and load search queries using an alternative history file
    --cmdline-history-file: path # Save and load command-line history using an alternative file
    --vacuum(-X) # Compact the SQLite cache database (`VACUUM`) and exit
    --cleanup # Remove unreferenced feeds and articles from the cache and exit
    --execute(-x)*: ...string@$NEWSBOAT_COMMANDS # Execute one or more headless commands and exit
    --quiet(-q) # Suppress startup and shutdown status messages
    --version(-v)* # Print version and compiled feature details (repeat for system info)
    -V* # Print version and compiled feature details (repeat for system info)
    --log-level(-l): int@$NEWSBOAT_LOG_LEVELS # Write log messages up to severity level 1..6
    --log-file(-d): path # Write diagnostic log output to a file
    --export-to-file(-E): path # Export list of read article GUIDs to a file and exit
    --import-from-file(-I): path # Import list of read article GUIDs from a file and exit
    --help(-h) # Display command-line usage help and exit
]

# Companion podcast download queue manager for Newsboat
@prefix
export extern podboat [
    --config-file(-C): path # Read settings from an alternative configuration file
    --queue-file(-q): path # Read podcast download queue from an alternative file
    --lock-file: path # Use an alternative lock file path
    --autodownload(-a) # Automatically start downloading queued podcasts on startup
    --log-level(-l): int@$NEWSBOAT_LOG_LEVELS # Write log messages up to severity level 1..6
    --log-file(-d): path # Write diagnostic log output to a file
    --version(-v)* # Print Podboat version information
    -V* # Print Podboat version information
    --help(-h) # Display command-line usage help and exit
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
