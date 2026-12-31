# Completions for typos (low false-positive source code spell checker), in the completion language.
# Load with `use custom-completions/typos/typos-completions.nu *`.

const TYPOS_FORMATS = {
    silent: "Suppress all output (exit code only)"
    brief: "Compact single-line diagnostic per typo"
    long: "Annotated source snippet per typo (default)"
    json: "Newline-delimited JSON event messages"
    sarif: "SARIF v2.1.0 static analysis JSON document"
}

const TYPOS_LOCALES = {
    en: "Accept all English regional spellings (default)"
    "en-us": "American English spelling conventions"
    "en-gb": "British English (-ise) spelling conventions"
    "en-ca": "Canadian English spelling conventions"
    "en-au": "Australian English spelling conventions"
}

const TYPOS_COLORS = {
    auto: "Emit color when writing to a terminal"
    always: "Always emit ANSI colors"
    ansi: "Always emit ANSI escape sequences"
    never: "Disable colored output"
}

# Shared config, walk, mode, and output flags for `typos`.
type typos-flags = (
    --threads(-j): int # Approximate number of worker threads (0 = auto)
    --sort # Sort results deterministically by file name
    --force-exclude # Apply exclude rules even to explicit paths
    --config(-c): path # Load custom TOML configuration file
    --isolated # Ignore implicit project configuration files
    --exclude*: glob # Ignore files and directories matching glob
    --[no-]hidden # Search or skip hidden files and directories
    --[no-]ignore # Disable or enable all ignore files
    --[no-]ignore-dot # Disable or enable .ignore files
    --[no-]ignore-global # Disable or enable global gitignore files
    --[no-]ignore-parent # Disable or enable parent-directory ignore files
    --[no-]ignore-vcs # Disable or enable VCS (.gitignore) files
    --[no-]binary # Check or skip binary files
    --[no-]check-filenames # Verify or skip spelling in file names
    --[no-]check-files # Verify or skip spelling inside file contents
    --[no-]unicode # Allow or forbid non-ASCII characters in identifiers
    --locale: string@$TYPOS_LOCALES # English dialect used for spelling suggestions
    (
        --diff # Print unified diff of fixes without modifying files
        | --write-changes(-w) # Write unambiguous spelling fixes in place
        | --files # Debug: print each file that would be checked
        | --file-types # Debug: print detected file type for each file
        | --highlight-identifiers # Debug: highlight extracted identifiers in files
        | --identifiers # Debug: list every extracted identifier
        | --highlight-words # Debug: highlight split words in files
        | --words # Debug: list every split word checked
        | --dump-config: path # Write effective TOML config to file or '-'
        | --type-list # List all built-in and configured file types
    )?
    --format: string@$TYPOS_FORMATS # Diagnostic output format
    --color: string@$TYPOS_COLORS # When to colorize diagnostic output
    --verbose(-v)* # Increase logging verbosity (-v, -vv, -vvv)
    --quiet(-q)* # Decrease logging verbosity
    --help(-h) # Print help information
    --version(-V) # Print version information
)

# Check source code files and directories for spelling mistakes.
@at-most-one [--verbose --quiet]
@example "Check a file or directory for spelling mistakes" "typos <path_to_file_or_directory>"
@example "Fix typos automatically in a file or directory" "typos -w <path_to_file_or_directory>"
@example "Preview the changes before applying them" "typos --diff <path_to_file_or_directory>"
@example "Check a file or directory, including hidden files and directories" "typos --hidden <path_to_file_or_directory>"
@example "Check a file or directory, ignoring files that match a specific `glob` pattern" "typos --exclude <pattern> <path_to_file_or_directory>"
@example "Write the current configuration to a specific file" "typos --dump-config <path_to_typos_toml>"
@example "List all supported file types" "typos --type-list"
@example "Show spelling mistakes in a specific output format (defaults to `long`)" "typos --format <brief_long_json> <path_to_file_or_directory>"
export extern typos [
    ...typos-flags
    ...path: path # Files or directories to check ('-' for stdin)
]

# Check newline-separated paths read from `--file-list` (mutually exclusive with positional paths).
@at-most-one [--verbose --quiet]
export extern typos [
    --file-list: path # Read newline-separated file paths from file or '-'
    ...typos-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
