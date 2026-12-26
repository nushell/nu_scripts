# Completions for ripgrep, written in the completion language.
#
# ripgrep 16, flags from `rg --help`. File types (`-t`, `-T`, `--type-clear`) come from `rg
# --type-list`, described by their globs. `--type-add` reads `NAME:GLOB` or `NAME:include:TYPE,…`,
# `--colors` reads `TYPE:ATTRIBUTE:VALUE` with the colours and styles ripgrep knows, sizes read
# `NUM[K|M|G]`, and the sort keys, engines, encodings and hyperlink formats complete with
# descriptions. Every flag ripgrep can negate takes its `--no-` form; contradicting flags (case
# modes, output modes) exclude each other.

# --- Sources --------------------------------------------------------------------------------------

# The text encodings `--encoding` accepts (any WHATWG label works; these are the common ones).
const rg_encodings = {
    auto: "Detect UTF-8/UTF-16 by BOM (default)"
    none: "No transcoding, search raw bytes"
    utf-8: "UTF-8"
    utf-16: "UTF-16 (little-endian unless a BOM says otherwise)"
    utf-16le: "UTF-16 little-endian"
    utf-16be: "UTF-16 big-endian"
    latin1: "ISO-8859-1"
    windows-1252: "Windows Western European"
    shift_jis: "Shift JIS Japanese"
    euc-jp: "EUC-JP Japanese"
    gbk: "GBK Simplified Chinese"
    big5: "Big5 Traditional Chinese"
    euc-kr: "EUC-KR Korean"
}

# The regex engines of `--engine`.
const rg_engines = {
    default: "Rust regex engine"
    pcre2: "PCRE2 (look-around, backreferences)"
    auto: "Pick the engine per pattern"
}

# The keys of `--sort` and `--sortr`.
const rg_sort_keys = {
    none: "No sorting (fastest, parallel)"
    path: "By file path"
    modified: "By last modification time"
    accessed: "By last access time"
    created: "By creation time"
}

# The hyperlink formats ripgrep has aliases for.
const rg_hyperlink_formats = {
    default: "The platform's default file:// format"
    none: "No hyperlinks"
    file: "file://{host}{path}"
    "grep+": "grep+:// for the grep+ macOS app"
    kitty: "file:// with #line, for kitty"
    macvim: "mvim:// for MacVim"
    textmate: "txmt:// for TextMate"
    vscode: "vscode://file"
    vscode-insiders: "vscode-insiders://file"
    vscodium: "vscodium://file"
}

# What `--generate` can generate.
const rg_generate_kinds = {
    man: "The man page (roff)"
    complete-bash: "Bash completions"
    complete-zsh: "Zsh completions"
    complete-fish: "Fish completions"
    complete-powershell: "PowerShell completions"
}

# The parts of the output `--colors` configures.
const rg_color_parts = {
    path: "File path"
    line: "Line number"
    column: "Column number"
    match: "Matched text"
    highlight: "Entire matching line"
}

# The colours of `--colors`.
const rg_color_values = {
    black: "ANSI black"
    blue: "ANSI blue"
    green: "ANSI green"
    red: "ANSI red"
    cyan: "ANSI cyan"
    magenta: "ANSI magenta"
    yellow: "ANSI yellow"
    white: "ANSI white"
}

# The styles of `--colors`.
const rg_style_values = {
    bold: "Bold text"
    nobold: "Disable bold"
    intense: "High-intensity colour"
    nointense: "Disable high-intensity"
    underline: "Underlined text"
    nounderline: "Disable underline"
    italic: "Italic text"
    noitalic: "Disable italic"
}

# The units of a size.
const rg_size_units = {
    K: "KiB (1024 bytes)"
    M: "MiB (1024 KiB)"
    G: "GiB (1024 MiB)"
}

# The file types ripgrep knows, each described by its globs, and `all`.
@refresh once
def rg-types []: nothing -> table<value: string, description: string> {
    let listed = try { ^rg --type-list | complete } catch { return [] }
    if $listed.exit_code != 0 { return [] }
    [{value: all, description: "Every type ripgrep knows"}] | append ($listed.stdout | lines | parse '{value}: {description}')
}

# A size: a number of bytes, or of KiB, MiB or GiB (`10M`).
type rg-size = [n: int (unit: string@$rg_size_units)?]

# A `--type-add` spec: `NAME:GLOB`, or `NAME:include:TYPE,…` to combine existing types.
type rg-type-spec = [name: string@rg-types ":" ("include:" types: list<string@rg-types> | glob: text)]

# A `--colors` spec: `TYPE:none`, `TYPE:fg|bg:COLOUR` or `TYPE:style:STYLE`. A colour is one of
# eight names, a 256-colour number or `R,G,B`.
type rg-color-spec = [
    part: string@$rg_color_parts ":" (
        "none"
        | attr: string@[fg bg] ":" (color: string@$rg_color_values | code: text)
        | "style:" style: string@$rg_style_values
    )
]

# --- rg -------------------------------------------------------------------------------------------

# Print help, a version, the file types, or generated man pages and completions.
@example "Recursively search current directory for a pattern (`regex`)" "rg <pattern>"
@example "Recursively search for a pattern in a file or directory" "rg <pattern> <path_to_file_or_directory>"
@example "Search for a literal string pattern" "rg -F -- <string>"
@example "Include hidden files and entries listed in `.gitignore`" "rg -. --no-ignore <pattern>"
@example "Only search the files matching the `glob` pattern(s) (e.g. `README.*`, use `!filename_pattern` to exclude instead)" "rg <pattern> -g '<filename_glob_pattern>'"
@example "Recursively list filenames in the current directory and highlight ones that match a pattern" "rg --files | rg --passthru <pattern>"
@example "Only list matched files (useful when piping to other commands)" "rg -l <pattern>"
@example "Show lines that do not match the pattern" "rg -v <pattern>"
export extern rg [
    (
        --help(-h)  # Show short (-h) or full (--help) usage
        | --version(-V)  # Print ripgrep version
        | --pcre2-version  # Print PCRE2 version
        | --type-list  # List all supported file types and globs
        | --generate: string@$rg_generate_kinds  # Generate man page or shell completions
    )
]

# Recursively search the current directory for lines matching a regex pattern.
@at-most-one [--json --vimgrep]
export extern rg [
    pattern?: string                             # The regex to search for (unless -e or -f is given)
    ...paths: path                                    # Files and directories to search
    --regexp(-e)*: string                        # A pattern to search for
    --file(-f)*: path                                 # Search for patterns from this file
    --in*: path                                       # Read newline-delimited search paths from file
    --in0*: path                                      # Read NUL-delimited search paths from file
    --pre: string@command                         # Search the output of this command for each path
    --no-pre                                          # Don't use a preprocessor
    --pre-glob*: string                          # Only run the preprocessor on files matching this glob
    --[no-]search-zip(-z)                             # Search in compressed files
    (
        --case-sensitive(-s)                          # Search case sensitively (default)
        | --ignore-case(-i)                           # Search case insensitively
        | --smart-case(-S)                            # Case insensitive unless the pattern has upper case
    )*
    --[no-]fixed-strings(-F)                          # Treat all patterns as literals
    --[no-]invert-match(-v)                           # Print the lines that don't match
    --line-regexp(-x)                                 # Only show matches surrounded by line boundaries
    --word-regexp(-w)                                 # Only show matches surrounded by word boundaries
    --[no-]crlf                                       # Use CRLF line terminators (nice for Windows)
    --[no-]multiline(-U)                              # Enable matches spanning multiple lines
    --[no-]multiline-dotall                           # Make '.' match line terminators
    --null-data                                       # Use NUL as the line terminator
    --[no-]unicode                                    # Unicode mode (on by default)
    --[no-]pcre2(-P)                                  # Use the PCRE2 regex engine
    --engine: string@$rg_engines                      # Regex engine to use
    --encoding(-E): string@$rg_encodings | string  # Text encoding of the files searched
    --no-encoding                                     # Don't transcode, search raw bytes
    --max-count(-m): int                         # Limit the number of matching lines per file
    --stop-on-nonmatch                                # Stop reading a file after a non-matching line
    --[no-]mmap                                       # Search with memory maps when possible
    --[no-]text(-a)                                   # Search binary files as if they were text
    --[no-]binary                                     # Search binary files
    --dfa-size-limit: rg-size                         # Upper size limit of the regex DFA (NUM+SUFFIX)
    --regex-size-limit: rg-size                       # Size limit of the compiled regex (NUM+SUFFIX)
    --threads(-j): int                           # Approximate number of threads to use
    --[no-]auto-hybrid-regex                          # (Deprecated) Use PCRE2 if appropriate
    --[no-]pcre2-unicode                              # (Deprecated) Unicode mode for PCRE2
    --[no-]follow(-L)                                 # Follow symbolic links
    --glob(-g)*: string                          # Include or exclude paths matching this glob
    --glob-not(-G)*: string                      # Exclude paths matching glob
    --iglob*: string                             # Include or exclude paths, case insensitively
    --[no-]glob-case-insensitive                      # Match all globs case insensitively
    --[no-]hidden(-.)                                 # Search hidden files and directories
    --ignore-file*: path                              # Use this additional ignore file
    --[no-]ignore-file-case-insensitive               # Match ignore files case insensitively
    --max-depth(-d --maxdepth)*: int                  # Descend at most this many directories
    --max-filesize: rg-size                           # Ignore files larger than this (NUM+SUFFIX)
    --[no-]ignore                                     # Use ignore files
    --[no-]ignore-dot                                 # Use .ignore and .rgignore files
    --[no-]ignore-exclude                             # Use local exclusion files (.git/info/exclude)
    --[no-]ignore-files                               # Use --ignore-file arguments
    --[no-]ignore-global                              # Use global ignore files
    --[no-]ignore-parent                              # Use ignore files in parent directories
    --[no-]ignore-vcs                                 # Use ignore files from source control
    --[no-]require-git                                # Only use .gitignore inside git repositories
    --[no-]one-file-system                            # Skip directories on other file systems
    --type(-t)*: string@rg-types                      # Only search files of this type
    --type-not(-T)*: string@rg-types                  # Don't search files of this type
    --type-add*: rg-type-spec                         # Add a glob (or included types) to a file type
    --type-clear*: string@rg-types                    # Clear the globs of a file type
    --unrestricted(-u)*                               # Less smart filtering (-uu hidden, -uuu binary)
    --after-context(-A): int                     # Show this many lines after each match
    --before-context(-B): int                    # Show this many lines before each match
    --context(-C): int                           # Show this many lines before and after each match
    --context-separator: string                  # Separator between contextual chunks
    --no-context-separator                            # Print no separator between contextual chunks
    --field-context-separator: string            # Separator between fields of context lines
    --field-match-separator: string              # Separator between fields of matching lines
    --[no-]block-buffered                             # Force block buffering
    --[no-]line-buffered                              # Force line buffering
    --[no-]byte-offset(-b)                            # Print the byte offset of each matching line
    --color: string@[never auto always ansi]          # When to use colour
    --colors*: rg-color-spec                          # Configure a colour or style of the output
    --[no-]column                                     # Show column numbers
    --[no-]heading                                    # Group matches under each file name
    --hostname-bin: string@command                # Run this program to get the host name
    --hyperlink-format: string@$rg_hyperlink_formats | string  # Format of the hyperlinks printed
    --[no-]include-zero                               # Include files with zero matches in summaries
    (
        --line-number(-n)                             # Show line numbers
        | --no-line-number(-N)                        # Suppress line numbers
    )*
    --max-bytes: rg-size                              # Max bytes printed per matching line
    --max-columns(-M): int                       # Omit lines longer than this many bytes
    --[no-]max-columns-preview                        # Preview lines that exceed --max-columns
    --null(-0)                                        # Print a NUL byte after file paths
    --only-matching(-o)                               # Print only the matched parts of a line
    --path-separator: string                     # Path separator to print paths with
    --passthru(--passthrough)                    # Print both matching and non-matching lines
    --pretty(-p)                                      # Colours, headings and line numbers
    --quiet(-q)                                       # Print nothing to stdout
    --replace(-r): string                        # Replace every match with this text
    (
        --sort: string@$rg_sort_keys                  # Sort results in ascending order
        | --sortr: string@$rg_sort_keys               # Sort results in descending order
    )*
    --[no-]sort-files                                 # (Deprecated) Sort results by file path
    --[no-]trim                                       # Trim leading whitespace from matches
    --vimgrep                                         # Print results in a vim-compatible format
    (
        --with-filename(-H)                           # Print the path with each matching line
        | --no-filename(-I)                           # Never print the path with each matching line
    )*
    (
        --count(-c)                                   # Count the matching lines of each file
        | --count-matches                             # Count every match of each file
        | --files-with-matches(-l)                    # Print the paths with at least one match
        | --files-without-match                       # Print the paths with no match
        | --files                                     # Print each file that would be searched
    )?
    --[no-]json                                       # Show search results as JSON Lines
    --debug                                           # Show debug messages
    --trace                                           # Show trace messages
    --[no-]ignore-messages                            # Report ignore file parse errors
    --[no-]messages                                   # Report some error messages
    --[no-]stats                                      # Print statistics about the search
    --no-config                                       # Never read configuration files
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
