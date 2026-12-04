# Completions for ripgrep, written in the completion language.
#
# ripgrep 15.x, flags from `rg --help`. File types (`-t`, `-T`, `--type-clear`) come from `rg
# --type-list`, described by their globs. `--type-add` reads `NAME:GLOB` or `NAME:include:TYPE,…`,
# `--colors` reads `TYPE:ATTRIBUTE:VALUE` with the colours and styles ripgrep knows, and the sort
# keys, engines, encodings and hyperlink formats complete with descriptions. Every flag ripgrep can
# negate takes its `--no-` form; contradicting flags (case modes, output modes) exclude each other.

# The text encodings `--encoding` accepts (any WHATWG label works; these are the common ones).
const rg_encodings = [
    [value description];
    [auto "Detect UTF-8/UTF-16 by BOM (default)"]
    [none "No transcoding, search raw bytes"]
    [utf-8 "UTF-8"]
    [utf-16 "UTF-16 (little-endian unless a BOM says otherwise)"]
    [utf-16le "UTF-16 little-endian"]
    [utf-16be "UTF-16 big-endian"]
    [latin1 "ISO-8859-1"]
    [windows-1252 "Windows Western European"]
    [shift_jis "Shift JIS Japanese"]
    [euc-jp "EUC-JP Japanese"]
    [gbk "GBK Simplified Chinese"]
    [big5 "Big5 Traditional Chinese"]
    [euc-kr "EUC-KR Korean"]
]

# The regex engines of `--engine`.
const rg_engines = [
    [value description];
    [default "Rust regex engine"]
    [pcre2 "PCRE2 (look-around, backreferences)"]
    [auto "Pick the engine per pattern"]
]

# The keys of `--sort` and `--sortr`.
const rg_sort_keys = [
    [value description];
    [none "No sorting (fastest, parallel)"]
    [path "By file path"]
    [modified "By last modification time"]
    [accessed "By last access time"]
    [created "By creation time"]
]

# The hyperlink formats ripgrep has aliases for.
const rg_hyperlink_formats = [
    [value description];
    [default "The platform's default file:// format"]
    [none "No hyperlinks"]
    [file "file://{host}{path}"]
    [grep+ "grep+:// for the grep+ macOS app"]
    [kitty "file:// with #line, for kitty"]
    [macvim "mvim:// for MacVim"]
    [textmate "txmt:// for TextMate"]
    [vscode "vscode://file"]
    [vscode-insiders "vscode-insiders://file"]
    [vscodium "vscodium://file"]
]

# What `--generate` can generate.
const rg_generate_kinds = [
    [value description];
    [man "The man page (roff)"]
    [complete-bash "Bash completions"]
    [complete-zsh "Zsh completions"]
    [complete-fish "Fish completions"]
    [complete-powershell "PowerShell completions"]
]

# The colours and styles of `--colors`.
const rg_color_values = [
    [value description];
    [red "Colour"] [blue "Colour"] [green "Colour"] [cyan "Colour"]
    [magenta "Colour"] [yellow "Colour"] [white "Colour"] [black "Colour"]
]

# The file types ripgrep knows, each described by its globs, and `all`.
@refresh once
def rg-types []: nothing -> table<value: string, description: string> {
    let listed = try { ^rg --type-list | complete } catch { return [] }
    if $listed.exit_code != 0 { return [] }
    $listed.stdout | lines | parse '{value}: {description}'
}

# A `--type-add` spec: `NAME:GLOB`, or `NAME:include:TYPE,…` to combine existing types.
type rg-type-spec = [name: string@rg-types ":" ("include:" list<string@rg-types> | text)]

# A `--colors` spec: `TYPE:none`, `TYPE:fg|bg:COLOUR` or `TYPE:style:STYLE`. A colour is one of
# eight names, a 256-colour number or `R,G,B`.
type rg-color-spec = [
    string@[path line column highlight match] ":"
    ("none" | ("fg" | "bg") ":" (string@$rg_color_values | text) | "style" ":" string@[bold nobold intense nointense underline nounderline italic noitalic])
]

# Recursively search the current directory for lines matching a regex pattern.
@at-most-one [--json --vimgrep]
export extern rg [
    --regexp(-e)*: string@none                        # A pattern to search for
    --file(-f)*: path                                 # Search for patterns from this file
    --pre: string@command                             # Search the output of this command for each path
    --no-pre                                          # Don't use a preprocessor
    --pre-glob*: string@none                          # Only run the preprocessor on files matching this glob
    --[no-]search-zip(-z)                             # Search in compressed files
    (
        | --case-sensitive(-s)                        # Search case sensitively (default)
        | --ignore-case(-i)                           # Search case insensitively
        | --smart-case(-S)                            # Case insensitive unless the pattern has upper case
    )*
    --[no-]crlf                                       # Use CRLF line terminators (nice for Windows)
    --dfa-size-limit: string@none                     # Upper size limit of the regex DFA (NUM+SUFFIX)
    --encoding(-E): string@$rg_encodings              # Text encoding of the files searched
    --no-encoding                                     # Don't transcode, search raw bytes
    --engine: string@$rg_engines                      # Regex engine to use
    --[no-]fixed-strings(-F)                          # Treat all patterns as literals
    --[no-]invert-match(-v)                           # Print the lines that don't match
    --line-regexp(-x)                                 # Only show matches surrounded by line boundaries
    --max-count(-m): int                              # Limit the number of matching lines per file
    --[no-]mmap                                       # Search with memory maps when possible
    --[no-]multiline(-U)                              # Enable matches spanning multiple lines
    --[no-]multiline-dotall                           # Make '.' match line terminators
    --[no-]unicode                                    # Unicode mode (on by default)
    --null-data                                       # Use NUL as the line terminator
    --[no-]pcre2(-P)                                  # Use the PCRE2 regex engine
    --regex-size-limit: string@none                   # Size limit of the compiled regex (NUM+SUFFIX)
    --stop-on-nonmatch                                # Stop reading a file after a non-matching line
    --[no-]text(-a)                                   # Search binary files as if they were text
    --threads(-j): int                                # Approximate number of threads to use
    --word-regexp(-w)                                 # Only show matches surrounded by word boundaries
    --[no-]auto-hybrid-regex                          # (Deprecated) Use PCRE2 if appropriate
    --[no-]pcre2-unicode                              # (Deprecated) Unicode mode for PCRE2
    --[no-]binary                                     # Search binary files
    --[no-]follow(-L)                                 # Follow symbolic links
    --glob(-g)*: string@none                          # Include or exclude paths matching this glob
    --[no-]glob-case-insensitive                      # Match all globs case insensitively
    --[no-]hidden(-.)                                 # Search hidden files and directories
    --iglob*: string@none                             # Include or exclude paths, case insensitively
    --ignore-file*: path                              # Use this additional ignore file
    --[no-]ignore-file-case-insensitive               # Match ignore files case insensitively
    --max-depth(-d): int                              # Descend at most this many directories
    --max-filesize: string@none                       # Ignore files larger than this (NUM+SUFFIX)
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
    --after-context(-A): int                          # Show this many lines after each match
    --before-context(-B): int                         # Show this many lines before each match
    --[no-]block-buffered                             # Force block buffering
    --[no-]byte-offset(-b)                            # Print the byte offset of each matching line
    --color: string@[never auto always ansi]          # When to use colour
    --colors*: rg-color-spec                          # Configure a colour or style of the output
    --[no-]column                                     # Show column numbers
    --context(-C): int                                # Show this many lines before and after each match
    --context-separator: string@none                  # Separator between contextual chunks
    --no-context-separator                            # Print no separator between contextual chunks
    --field-context-separator: string@none            # Separator between fields of context lines
    --field-match-separator: string@none              # Separator between fields of matching lines
    --[no-]heading                                    # Group matches under each file name
    --hostname-bin: string@command                    # Run this program to get the host name
    --hyperlink-format: string@$rg_hyperlink_formats  # Format of the hyperlinks printed
    --[no-]include-zero                               # Include files with zero matches in summaries
    --[no-]line-buffered                              # Force line buffering
    (
        | --line-number(-n)                           # Show line numbers
        | --no-line-number(-N)                        # Suppress line numbers
    )*
    --max-columns(-M): int                            # Omit lines longer than this many bytes
    --[no-]max-columns-preview                        # Preview lines that exceed --max-columns
    --null(-0)                                        # Print a NUL byte after file paths
    --only-matching(-o)                               # Print only the matched parts of a line
    --path-separator: string@none                     # Path separator to print paths with
    --passthru                                        # Print both matching and non-matching lines
    --pretty(-p)                                      # Colours, headings and line numbers
    --quiet(-q)                                       # Print nothing to stdout
    --replace(-r): string@none                        # Replace every match with this text
    (
        | --sort: string@$rg_sort_keys                # Sort results in ascending order
        | --sortr: string@$rg_sort_keys               # Sort results in descending order
    )*
    --[no-]trim                                       # Trim leading whitespace from matches
    --vimgrep                                         # Print results in a vim-compatible format
    (
        | --with-filename(-H)                         # Print the path with each matching line
        | --no-filename(-I)                           # Never print the path with each matching line
    )*
    --[no-]sort-files                                 # (Deprecated) Sort results by file path
    (
        | --count(-c)                                 # Count the matching lines of each file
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
    pattern?: string@none                             # The regex to search for (unless -e or -f is given)
    ...paths: path                                    # Files and directories to search
]

# Print help, a version, the file types, or generated man pages and completions.
export extern rg [
    (
        | --help(-h)                             # Show help output
        | --version(-V)                          # Print ripgrep's version
        | --pcre2-version                        # Print the version of PCRE2 ripgrep uses
        | --type-list                            # Show all supported file types
        | --generate: string@$rg_generate_kinds  # Generate a man page or completion script
    )
]
