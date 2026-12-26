# Completions for fclones (pkolaczk/fclones), in the completion language.

const FCLONES_PROGRESS = {
    auto: "Report progress when stderr is a terminal (default)"
    "true": "Always show progress bars"
    "false": "Never show progress bars"
}

const FCLONES_FORMATS = {
    default: "Human- and machine-readable fclones group report (default)"
    fdupes: "Compatibility format matching fdupes output"
    csv: "Comma-separated values report"
    json: "Structured JSON report"
}

const FCLONES_HASH_FNS = {
    metro: "MetroHash128 fast non-cryptographic hash (default)"
    xxhash: "XXH3 128-bit fast non-cryptographic hash"
    xxhash3: "XXH3 128-bit fast non-cryptographic hash"
    blake3: "BLAKE3 cryptographic hash"
    sha256: "SHA-256 cryptographic hash"
    sha512: "SHA-512 cryptographic hash"
    sha3-256: "SHA3-256 cryptographic hash"
    sha3-512: "SHA3-512 cryptographic hash"
}

const FCLONES_PRIORITIES = {
    top: "Higher priority to files listed higher in input"
    bottom: "Higher priority to files listed lower in input"
    newest: "Higher priority to most recent creation time"
    oldest: "Higher priority to least recent creation time"
    most-recently-modified: "Higher priority to most recent modification time"
    least-recently-modified: "Higher priority to least recent modification time"
    most-recently-accessed: "Higher priority to most recent access time"
    least-recently-accessed: "Higher priority to least recent access time"
    most-recent-status-change: "Higher priority to most recent status change"
    least-recent-status-change: "Higher priority to least recent status change"
    most-nested: "Higher priority to deeper directory tree nesting"
    least-nested: "Higher priority to shallower directory tree nesting"
}

const FCLONES_THREAD_POOLS = {
    main: "Global CPU/hashing thread pool"
    default: "Default fallback device thread pool"
    ssd: "Solid-state drive I/O thread pool"
    hdd: "Rotational hard-drive I/O thread pool"
    removable: "Removable media I/O thread pool"
    unknown: "Unclassified device I/O thread pool"
}

const FCLONES_SIZE_UNITS = {options: {case_sensitive: false}, completions: {
    B: "Bytes"
    KB: "Kilobytes (10^3 B)"
    KiB: "Kibibytes (2^10 B)"
    MB: "Megabytes (10^6 B)"
    MiB: "Mebibytes (2^20 B)"
    GB: "Gigabytes (10^9 B)"
    GiB: "Gibibytes (2^30 B)"
    TB: "Terabytes (10^12 B)"
    TiB: "Tebibytes (2^40 B)"
    PB: "Petabytes (10^15 B)"
    PiB: "Pebibytes (2^50 B)"
    K: "Same as KB"
    M: "Same as MB"
    G: "Same as GB"
    T: "Same as TB"
    P: "Same as PB"
    Ki: "Same as KiB"
    Mi: "Same as MiB"
    Gi: "Same as GiB"
    Ti: "Same as TiB"
    Pi: "Same as PiB"
}}

const FCLONES_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

# Byte-size specification accepted by FileLen (e.g. 1, 4KiB, 100MB, 1.5GiB).
type fclones-size = [
    (n: int | f: float)
    (
        (" ")*
        unit: string@$FCLONES_SIZE_UNITS
    )?
]

# Thread-pool size spec: [<pool>|dev:<device>:]<rand>[,<seq>].
type fclones-threads = [
    (("dev:" dev: path | pool: string@$FCLONES_THREAD_POOLS) ":")?
    rand: int
    ("," seq: int)?
]

# Shared options for `fclones group`.
type fclones-group-flags = (
    --output(-o): path                              # Write report to file instead of stdout
    --format(-f): string@$FCLONES_FORMATS           # Output report format
    --depth(-d): int                                # Recursion depth limit (0 = disable dir descent)
    --hidden(-.)                                    # Include hidden files and directories
    --no-ignore(-A)                                 # Do not respect .gitignore and .fdignore
    --follow-links(-L)                              # Follow symbolic links during traversal
    --match-links(-H)                               # Treat hard/symbolic links to same file as duplicates
    --symbolic-links(-S)                            # Inspect symbolic links to files instead of ignoring
    --isolate(-I)                                   # Do not count matches inside same input root as duplicates
    --one-fs(-1)                                    # Do not match files across filesystem boundaries
    --transform: string                             # Pipe or $IN/$OUT command to transform files before hashing
    --in-place                                      # Read --transform output from original input path
    --no-copy                                       # Pass original path directly as $IN to --transform
    --rf-over(-n): int                              # Find over-replicated files with count > N (default 1)
    --rf-under: int                                 # Find under-replicated files with count < N
    --unique                                        # Find unique files instead of duplicates
    --min(-s): fclones-size                         # Minimum file size (inclusive, default 1)
    --max: fclones-size                             # Maximum file size (inclusive)
    --max-prefix-size: fclones-size                 # Maximum prefix chunk size to hash
    --max-suffix-size: fclones-size                 # Maximum suffix chunk size to hash
    --name*: string                                 # Include only file names matching pattern
    --path*: string                                 # Include only full paths matching pattern
    --exclude*: string                              # Exclude full paths matching pattern
    --ignore-case(-i)                               # Match patterns case-insensitively
    --regex(-x)                                     # Parse patterns as PCRE regular expressions
    --hash-fn: string@$FCLONES_HASH_FNS             # Digest algorithm for file content hashing
    --skip-content-hash                             # Skip full-content hashing after prefix/suffix check
    --cache                                         # Cache file hashes on disk across runs
    --threads(-t)*: fclones-threads                 # Configure thread-pool sizes ([name:]rand[,seq])
    --base-dir: directory@cwd                       # Base directory for resolving relative input paths
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
)

# Shared options for deduplication subcommands (`remove`, `link`, `dedupe`, `move`).
type fclones-dedupe-flags = (
    --dry-run                                       # Print planned file operations without modifying disk
    --output(-o): path                              # Write --dry-run log to file instead of stdout
    --modified-before(-m): string                   # Skip groups modified after timestamp
    --rf-over(-n): int                              # Keep at least N replicas untouched
    --name*: string                                 # Restrict acted-on files to matching file names
    --path*: string                                 # Restrict acted-on files to matching paths
    --priority*: string@$FCLONES_PRIORITIES         # Priority order deciding which replicas are removed/linked
    --keep-name*: string                            # Keep files whose names match pattern untouched
    --keep-path*: string                            # Keep files whose paths match pattern untouched
    --isolate*: path                                # Path prefixes whose duplicates are treated as one replica
    --match-links(-H)                               # Treat hard/symbolic links as duplicate candidates
    --no-lock                                       # Do not lock files while performing operations
    --no-check-size                                 # Allow current file size to differ from report size
    --help(-h)                                      # Print help information
)

# Efficient duplicate file finder and deduplicator.
@global [--progress --quiet]
@example "Move the duplicate files in a TXT file to a different directory" "open --raw <path_to_file_txt> | fclones move <path_to_target_directory>"
@example "Simulate soft links in a TXT file without actually linking" "open --raw <path_to_file_txt> | fclones link --soft --dry-run 2 o> /dev/null"
export extern fclones [
    --progress[=]: string@$FCLONES_PROGRESS      # Control stderr progress reporting
    --quiet(-q)                                     # Suppress progress output
    --help(-h)                                      # Print help information
    --version(-V)                                   # Print version information
]

# Scan input paths and produce groups of identical files.
@at-most-one [--isolate --follow-links]
@at-most-one [--rf-over --rf-under --unique]
@example "Search for duplicate files in the current directory" "fclones group ."
@example "Search multiple directories for duplicate files and cache the results" "fclones group --cache <path_to_directory1> <path_to_directory2>"
@example "Search only the specified directory for duplicate files, skipping subdirectories, and save the results into a file" "fclones group <path_to_directory> --depth 1 o> <path_to_file_txt>"
@example "Delete the newest duplicates from the current directory without storing them in a file" "fclones group . | fclones remove --priority newest"
@example "Preprocess JPEG files in the current directory by using an external command to strip their EXIF data before matching for duplicates" "fclones group . --name '*.jpg' -i --transform 'exiv2 -d a $IN' --in-place"
export extern "fclones group" [
    ...fclones-group-flags
    path: path                                      # Input file or directory to scan
    ...paths: path                                  # Additional input files or directories
]

# Scan newline-delimited input paths read from stdin.
@at-most-one [--isolate --follow-links]
@at-most-one [--rf-over --rf-under --unique]
export extern "fclones group" [
    ...fclones-group-flags
    (--stdin)                                       # Read input paths from standard input
    ...paths: path                                  # Optional extra input paths
]

# Remove redundant files from a `fclones group` report on stdin.
export extern "fclones remove" [
    ...fclones-dedupe-flags
]

# Replace redundant files with hard or symbolic links from report on stdin.
export extern "fclones link" [
    ...fclones-dedupe-flags
    --soft(-s)                                      # Create soft (symbolic) links instead of hard links
]

# Deduplicate file extents via copy-on-write reflinks from report on stdin.
export extern "fclones dedupe" [
    ...fclones-dedupe-flags
]

# Move redundant files into target directory from report on stdin.
export extern "fclones move" [
    ...fclones-dedupe-flags
    target: directory                               # Destination directory for redundant files
]

# Print shell completion script to stdout.
export extern "fclones complete" [
    shell: string@$FCLONES_SHELLS                   # Target shell
    --help(-h)                                      # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
