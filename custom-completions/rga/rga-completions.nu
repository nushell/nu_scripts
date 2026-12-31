# Completions for ripgrep-all (`rga` and `rga-preproc`, phiresky/ripgrep-all), in the completion language.

const RGA_ADAPTERS = {
    pandoc: "Convert EPUB, ODT, DOCX, FB2, IPYNB, and HTML documents via pandoc"
    poppler: "Extract plain text from PDF files via pdftotext"
    postprocpagebreaks: "Prefix PDF text lines with page numbers from ASCII form feeds"
    ffmpeg: "Extract media metadata, chapters, subtitles, and lyrics via ffprobe/ffmpeg"
    zip: "Stream and recurse into ZIP, JAR, XPI, KRA, and SNAGX archives"
    decompress: "Decompress GZ, BZ2, XZ, ZST, TGZ, TBZ, TBZ2, and ALS streams"
    mail: "Extract emails and attachments from MBOX, MBX, and EML files (disabled by default)"
    tar: "Stream and recurse into TAR archives"
    sqlite: "Dump SQLite (.db, .db3, .sqlite, .sqlite3) database tables to text"
}

const RGA_BLOB_UNITS = {
    k: "Kilobytes (10^3 B)"
    M: "Megabytes (10^6 B)"
    G: "Gigabytes (10^9 B)"
}

const RGA_RG_ENCODINGS = {
    auto: "Detect UTF-8/UTF-16 by BOM (default)"
    none: "Disable transcoding and search raw bytes"
    utf-8: "UTF-8"
    utf-16: "UTF-16 (BOM-detected endianness)"
    utf-16le: "UTF-16 little-endian"
    utf-16be: "UTF-16 big-endian"
    latin1: "ISO-8859-1 Western European"
    windows-1252: "Windows-1252 Western European"
    shift_jis: "Shift_JIS Japanese"
    euc-jp: "EUC-JP Japanese"
    gbk: "GBK Simplified Chinese"
    big5: "Big5 Traditional Chinese"
    euc-kr: "EUC-KR Korean"
}

const RGA_RG_ENGINES = {
    default: "Rust finite-automaton regex engine"
    pcre2: "PCRE2 engine (look-around and backreferences)"
    auto: "Automatically choose engine per pattern"
}

const RGA_RG_SORT_KEYS = {
    none: "Do not sort results (fastest, parallel)"
    path: "Sort by file path"
    modified: "Sort by last modification timestamp"
    accessed: "Sort by last access timestamp"
    created: "Sort by creation timestamp"
}

const RGA_RG_COLOR_WHEN = {
    never: "Never emit ANSI colors"
    auto: "Emit colors on interactive terminals"
    always: "Always emit ANSI colors"
    ansi: "Always emit ANSI escape sequences"
}

const RGA_RG_COLOR_NAMES = {
    red: "ANSI red"
    blue: "ANSI blue"
    green: "ANSI green"
    cyan: "ANSI cyan"
    magenta: "ANSI magenta"
    yellow: "ANSI yellow"
    white: "ANSI white"
    black: "ANSI black"
}

const RGA_RG_HYPERLINKS = {
    default: "Platform default file:// hyperlink format"
    none: "Disable hyperlinks"
    file: "file://{host}{path}"
    "grep+": "grep+:// scheme for macOS grep+"
    kitty: "file:// with #line fragment for kitty"
    macvim: "mvim:// scheme for MacVim"
    textmate: "txmt:// scheme for TextMate"
    vscode: "vscode://file scheme for VS Code"
    vscode-insiders: "vscode-insiders://file scheme"
    vscodium: "vscodium://file scheme for VSCodium"
}

const RGA_RG_GENERATE = {
    man: "Generate ripgrep roff man page"
    complete-bash: "Generate Bash completion script"
    complete-zsh: "Generate Zsh completion script"
    complete-fish: "Generate Fish completion script"
    complete-powershell: "Generate PowerShell completion script"
}

# Query ripgrep's built-in file types (`rg --type-list`) when rg is installed.
@refresh once
def rga-rg-types []: nothing -> table<name: string, description: string> {
    let res = try { ^rg --type-list | complete } catch { return [] }
    if $res.exit_code != 0 { return [] }
    $res.stdout | lines | parse "{name}: {description}"
}

# Adapter selector entry: optional leading `+` (enable/prepend) or `-` (disable) + adapter name.
type rga-adapter-spec = [("+" | "-")? adapter: string@$RGA_ADAPTERS]

# Maximum compressed cache blob size: integer bytes with optional k, M, or G suffix.
type rga-blob-size = [n: int (unit: string@$RGA_BLOB_UNITS)?]

# ripgrep `--type-add` specification (`NAME:GLOB` or `NAME:include:TYPE,...`).
type rga-rg-type-add = [name: string@rga-rg-types.name ":" ("include:" list<string@rga-rg-types.name> | text)]

# ripgrep `--colors` specification (`TYPE:none`, `TYPE:fg|bg:COLOR`, or `TYPE:style:STYLE`).
type rga-rg-color-spec = [
    target: string@[path line column highlight match]
    ":"
    (
        "none"
        | ("fg" | "bg") ":" (color: string@$RGA_RG_COLOR_NAMES | text)
        | "style:" style: string@[bold nobold intense nointense underline nounderline italic noitalic]
    )
]

# ripgrep-all adapter, cache, archive-recursion, and config options (`RgaConfig`).
type rga-own-flags = (
    --rga-accurate                                              # Match files by magic-byte MIME type in addition to extensions
    --rga-adapters*: list<rga-adapter-spec>          # Select, add (+a,b), or remove (-a,b) file adapters
    --rga-no-cache                                              # Disable Zstandard/SQLite caching of extracted text
    --rga-cache-max-blob-len: rga-blob-size             # Max compressed byte size to store in cache (k, M, G)
    --rga-cache-compression-level: int                  # Zstandard compression level for cache blobs (1..=22)
    --rga-cache-path: directory                           # Directory path storing ripgrep-all's cache.sqlite3
    --rga-max-archive-recursion: int                    # Maximum nested archive recursion depth (default 5)
    --rga-no-prefix-filenames                                   # Do not prefix lines inside archives with inner entry path
    --rga-config-file: path                              # Override path to ripgrep-all JSONC configuration file
    --rga-fzf-path: string                               # Internal fzf preview path passthrough (`_<path>`)
)

# Inherited ripgrep (`rg`) search, filtering, and output flags forwarded by `rga`.
type rga-rg-flags = (
    --regexp(-e)*: string                                       # Regex pattern to search for
    --file(-f)*: path                                           # Read newline-separated patterns from file
    --pre: [cmd: string@command]                                # Custom preprocessor executable
    --no-pre                                                    # Disable preprocessor
    --pre-glob*: string                                         # Restrict preprocessor to files matching glob
    --[no-]search-zip(-z)                                       # Search inside compressed files natively in rg
    (
        --case-sensitive(-s)                                    # Search case-sensitively
        | --ignore-case(-i)                                     # Search case-insensitively
        | --smart-case(-S)                                      # Case-insensitive unless pattern contains uppercase
    )*
    --[no-]crlf                                                 # Treat CRLF as line terminator
    --dfa-size-limit: string                                    # Upper size limit of regex DFA (NUM+SUFFIX)
    --encoding(-E): string@$RGA_RG_ENCODINGS                    # Text encoding of searched files
    --no-encoding                                               # Disable transcoding
    --engine: string@$RGA_RG_ENGINES                            # Regex engine to use
    --[no-]fixed-strings(-F)                                    # Treat patterns as literal strings
    --[no-]invert-match(-v)                                     # Print lines that do not match
    --line-regexp(-x)                                           # Match whole lines only
    --max-count(-m): int                                        # Max matching lines per file
    --[no-]mmap                                                 # Search using memory maps when possible
    --[no-]multiline(-U)                                        # Allow matches spanning multiple lines
    --[no-]multiline-dotall                                     # Allow `.` to match line terminators
    --[no-]unicode                                              # Toggle Unicode mode in regex patterns
    --null-data                                                 # Use NUL byte as line terminator
    --[no-]pcre2(-P)                                            # Enable PCRE2 regex engine
    --regex-size-limit: string                                  # Compiled regex size limit (NUM+SUFFIX)
    --stop-on-nonmatch                                          # Stop reading file after first non-matching line
    --[no-]text(-a)                                             # Search binary files as text
    --threads(-j): int                                          # Approximate number of search threads
    --word-regexp(-w)                                           # Match patterns only on word boundaries
    --[no-]auto-hybrid-regex                                    # Automatically fall back to PCRE2
    --[no-]pcre2-unicode                                        # Unicode mode for PCRE2
    --[no-]binary                                               # Search binary files without printing binary data
    --[no-]follow(-L)                                           # Follow symbolic links
    --glob(-g)*: string                                         # Include or exclude files matching glob
    --[no-]glob-case-insensitive                                # Match --glob patterns case-insensitively
    --[no-]hidden(-.)                                           # Search hidden files and directories
    --iglob*: string                                            # Case-insensitive include/exclude glob
    --ignore-file*: path                                        # Additional .gitignore-style ignore file
    --[no-]ignore-file-case-insensitive                         # Match ignore-file rules case-insensitively
    --max-depth(-d): int                                        # Maximum directory traversal depth
    --max-filesize: string                                      # Skip files larger than NUM+SUFFIX
    --[no-]ignore                                               # Respect ignore files
    --[no-]ignore-dot                                           # Respect .ignore and .rgignore files
    --[no-]ignore-exclude                                       # Respect .git/info/exclude files
    --[no-]ignore-files                                         # Respect --ignore-file paths
    --[no-]ignore-global                                        # Respect global gitignore file
    --[no-]ignore-parent                                        # Respect ignore files in parent directories
    --[no-]ignore-vcs                                           # Respect VCS ignore files (.gitignore, .hgignore)
    --[no-]require-git                                          # Require git repository to apply .gitignore
    --[no-]one-file-system                                      # Do not cross filesystem boundaries
    --type(-t)*: string@rga-rg-types.name                       # Search only files of given ripgrep type
    --type-not(-T)*: string@rga-rg-types.name                   # Exclude files of given ripgrep type
    --type-add*: rga-rg-type-add                                # Add glob or include rule to a ripgrep file type
    --type-clear*: string@rga-rg-types.name                     # Clear existing globs of a ripgrep file type
    --unrestricted(-u)*                                         # Reduce smart filtering (-u, -uu, -uuu)
    --after-context(-A): int                                    # Show N lines after each match
    --before-context(-B): int                                   # Show N lines before each match
    --[no-]block-buffered                                       # Force block buffering on stdout
    --[no-]byte-offset(-b)                                      # Print 0-based byte offset of matching lines
    --color: string@$RGA_RG_COLOR_WHEN                          # When to colorize output
    --colors*: rga-rg-color-spec                                # Customize color and style attributes
    --[no-]column                                               # Show 1-based column numbers
    --context(-C): int                                          # Show N lines before and after each match
    --context-separator: string                                 # Separator string between context chunks
    --no-context-separator                                      # Omit separator between context chunks
    --field-context-separator: string                           # Field delimiter on context lines
    --field-match-separator: string                             # Field delimiter on matching lines
    --[no-]heading                                              # Group matches under each file path heading
    --hostname-bin: [cmd: string@command]                       # Executable run to determine hostname for hyperlinks
    --hyperlink-format: string@$RGA_RG_HYPERLINKS               # OSC 8 hyperlink format template or alias
    --[no-]include-zero                                         # Include 0-match files in count summaries
    --[no-]line-buffered                                        # Force line buffering on stdout
    (
        --line-number(-n)                                       # Show 1-based line numbers
        | --no-line-number(-N)                                  # Suppress line numbers
    )*
    --max-columns(-M): int                                      # Omit lines longer than N bytes
    --[no-]max-columns-preview                                  # Preview truncated long lines
    --null(-0)                                                  # Print NUL byte after file paths
    --only-matching(-o)                                         # Print only matched parts of matching lines
    --path-separator: string                                    # Path separator used when printing paths
    --passthru                                                  # Print both matching and non-matching lines
    --pretty(-p)                                                # Enable colors, headings, and line numbers
    --quiet(-q)                                                 # Print nothing; exit 0 on first match
    --replace(-r): string                                       # Replace every match with given text
    (
        --sort: string@$RGA_RG_SORT_KEYS                        # Sort results ascending
        | --sortr: string@$RGA_RG_SORT_KEYS                     # Sort results descending
    )*
    --[no-]trim                                                 # Trim leading ASCII whitespace from output lines
    --vimgrep                                                   # Print every match in vim-compatible format
    (
        --with-filename(-H)                                     # Prefix matches with file path
        | --no-filename(-I)                                     # Never print file paths
    )*
    --[no-]sort-files                                           # Sort results by file path (deprecated)
    (
        --count(-c)                                             # Print count of matching lines per file
        | --count-matches                                       # Print count of individual matches per file
        | --files-with-matches(-l)                              # Print paths with at least one match
        | --files-without-match                                 # Print paths with zero matches
        | --files                                               # Print files that would be searched
    )?
    --[no-]json                                                 # Emit results as JSON Lines
    --debug                                                     # Enable debug logging
    --trace                                                     # Enable trace logging
    --[no-]ignore-messages                                      # Show ignore-file parse error messages
    --[no-]messages                                             # Show filesystem/read error messages
    --[no-]stats                                                # Print aggregate search statistics
    --no-config                                                 # Do not load ripgrep configuration files
)

# Search text across PDFs, Office docs, e-books, SQLite DBs, media subtitles, and nested archives via ripgrep.
@at-most-one [--json --vimgrep]
@example "Search recursively for a pattern in all files in the current directory" "rga <regex>"
@example "List available adapters" "rga --rga-list-adapters"
@example "Change which adapters to use (e.g. `ffmpeg`, `pandoc`, `poppler` etc.)" "rga --rga-adapters=<adapter1_adapter2> <regex>"
@example "Search for a pattern using the mime type instead of the file extension (slower)" "rga --rga-accurate <regex>"
@example "Display help" "rga --help"
export extern rga [
    ...rga-own-flags
    ...rga-rg-flags
    pattern?: string                                            # Regex pattern to search for (unless -e/-f/--files)
    ...paths: path                                              # Files and directories to search
]

# List rga adapters, print JSON config schema, or show rga / ripgrep help and version.
export extern rga [
    ...rga-own-flags
    (
        --rga-list-adapters                                     # List all enabled and disabled rga adapters
        | --rga-print-config-schema                             # Print JSON Schema for rga's config.jsonc
        | --rg-help                                             # Show ripgrep's own --help output
        | --rg-version                                          # Show ripgrep's own --version output
        | --help(-h)                                            # Show rga help information
        | --version(-V)                                         # Show rga version information
        | --pcre2-version                                       # Show ripgrep's PCRE2 version
        | --type-list                                           # List ripgrep's supported file types
        | --generate: string@$RGA_RG_GENERATE                   # Generate ripgrep man page or shell completions
    )
]

# Preprocess a single archive, document, database, or media file to plain text on stdout for ripgrep.
export extern rga-preproc [
    ...rga-own-flags
    --debug                                                     # Enable debug logging
    file: path                                                  # Input file to extract plain text from
]

# Print rga-preproc help, version, adapter list, or config schema.
export extern rga-preproc [
    (
        --rga-list-adapters                                     # List all enabled and disabled rga adapters
        | --rga-print-config-schema                             # Print JSON Schema for rga's config.jsonc
        | --help(-h)                                            # Show rga-preproc help information
        | --version(-V)                                         # Show rga-preproc version information
    )
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
