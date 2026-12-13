# Completions for sd v1.0, an intuitive find-and-replace CLI.
# Load with `use sd-completions.nu *`.

const SD_FLAGS = {
    c: "Case-sensitive matching"
    e: "Disable multi-line matching"
    i: "Case-insensitive matching"
    m: "Multi-line matching (^ and $ match line boundaries)"
    s: "Make . match newlines"
    w: "Match full words only"
}

# Combined regex modifier flags (e.g. `mc`, `iw`, `si`).
type sd-regex-flags = [(flag: string@$SD_FLAGS)+]

# Print help or version information.
@example "Find and replace in a specific file (output stream: `stdout`)" "sd -p '<window_fetch>' '<fetch>' <path_to_file_js>"
export extern sd [
    (
        --help(-h)  # Print help information
        | --version(-V)  # Print version information
    )
]

# Intuitive find-and-replace CLI (modifies files in-place by default, or filters stdin).
export extern sd [
    --preview(-p)  # Preview replacements on stdout without modifying files in-place
    (
        --fixed-strings(-F)  # Treat find and replace_with as literal strings instead of regex
        | --string-mode(-s)  # Alias for --fixed-strings (-F)
    )?
    --max-replacements(-n): int  # Maximum replacements per file (0 means unlimited)
    --flags(-f): sd-regex-flags  # Combined regex flags (`c`, `e`, `i`, `m`, `s`, `w`)
    --across(-A)  # Process each file/stream as a whole across line boundaries
    find: string  # Regular expression or literal string to find
    replace_with: string  # Replacement string (supports $1, ${name} captures in regex mode)
    ...files: path  # Files to modify in-place (reads from stdin when omitted)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
