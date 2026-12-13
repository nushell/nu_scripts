# Completions for difft (Difftastic structural AST differ), in the completion language.
# Load with `use custom-completions/difft/difft-completions.nu *`.

const DIFFT_COLOR = {
    always: "Always emit ANSI colors"
    auto: "Use color on TTY or git pager"
    never: "Disable ANSI colors"
}

const DIFFT_BACKGROUND = {
    dark: "Brighter palette for dark backgrounds"
    light: "Darker palette for light backgrounds"
}

const DIFFT_DISPLAY = {
    "side-by-side": "Two-column aligned view (single for pure add/del)"
    "side-by-side-show-both": "Two-column aligned view for all files"
    inline: "Single-column unified structural diff"
    json: "Machine-readable JSON (requires DFT_UNSTABLE=yes)"
}

const DIFFT_ON_OFF = {
    on: "Enable feature"
    off: "Disable feature"
}

const DIFFT_BUILTIN_LANGS = [
    Ada Apex Assembly Bash C Clojure CMake "Common Lisp" "C++" "C#" CSS Dart
    "Device Tree" Dockerfile Elixir Elm "Emacs Lisp" Erlang Fish Fortran Gleam
    Go Haskell HCL HTML Janet Java JavaScript "JavaScript JSX" JSON Julia
    Kotlin LaTeX Lua Make Newick Nix Objective-C OCaml "OCaml Interface"
    Pascal Perl PHP Proto Python QML R Racket Ruby Rust Scala Scheme Solidity
    SQL Swift TOML TypeScript "TypeScript TSX" VHDL XML YAML Zig text
]

# Languages supported by difftastic (`difft --list-languages`), plus `text`.
@refresh once
def difft-languages []: nothing -> table<name: string, description: string> {
    let out = try {
        '' | ^difft --color=never --list-languages | complete
    } catch { {exit_code: 1, stdout: ''} }
    if $out.exit_code != 0 or ($out.stdout | str trim | is-empty) {
        return ($DIFFT_BUILTIN_LANGS | each {|name| {name: $name, description: "Difftastic language"} })
    }
    let lines = ($out.stdout | ansi strip | lines | where $it != '')
    mut rows = []
    mut cur_name = ''
    for line in $lines {
        if ($line | str starts-with ' ') {
            if $cur_name != '' {
                $rows = ($rows | append {name: $cur_name, description: ($line | str trim)})
                $cur_name = ''
            }
        } else {
            if $cur_name != '' {
                $rows = ($rows | append {name: $cur_name, description: ''})
            }
            $cur_name = ($line | str replace ' (from override)' '' | str trim)
        }
    }
    if $cur_name != '' {
        $rows = ($rows | append {name: $cur_name, description: ''})
    }
    $rows | append [{name: "text", description: "Treat matching files as plain text"}] | uniq-by name
}

# `GLOB:LANG` language override rule (`--override '*.c:C++'`).
type difft-override = [pattern: string ":" lang: string@difft-languages.name]

# Common display, limit, and language-override options for difft.
type difft-flags = (
    --background: string@$DIFFT_BACKGROUND # Background brightness palette
    --byte-limit: int # Fallback to line diff above byte size
    --check-only # Report presence of changes without full diff
    --color: string@$DIFFT_COLOR # When to use color output
    --context(-c): int # Context lines around changed regions
    --display: string@$DIFFT_DISPLAY # Output layout mode
    --exit-code # Exit 1 when syntactic or byte changes exist
    --graph-limit: int # Max graph vertices before line-diff fallback
    --ignore-comments # Ignore comment nodes during AST diffing
    --override*: difft-override # Associate glob with language (GLOB:LANG)
    --override-binary*: glob # Always treat matching files as binary
    --parse-error-limit: int # Max parse errors before line-diff fallback
    --skip-unchanged # Omit unchanged files when diffing directories
    --sort-paths # Sort directory diff results by file path
    --strip-cr: string@$DIFFT_ON_OFF # Strip carriage returns before diffing
    --syntax-highlight: string@$DIFFT_ON_OFF # Toggle tree-sitter syntax highlighting
    --tab-width: int # Spaces per tab character
    --width: int # Column width used for wrapping output
)

# Query supported languages, help, version, or dump a single file's parse tree.
@example "Compare two files or directories" "difft <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Only report the presence of differences between the files" "difft --check-only <path_to_file1> <path_to_file2>"
@example "Specify the display mode (default is `side-by-side`)" "difft --display <side-by-side_side-by-side-show-both_inline_json> <path_to_file1> <path_to_file2>"
@example "Ignore comments when comparing" "difft --ignore-comments <path_to_file1> <path_to_file2>"
@example "Enable/Disable syntax highlighting of source code (default is `on`)" "difft --syntax-highlight <on_off> <path_to_file1> <path_to_file2>"
@example "Do not output anything at all if there are no differences between files" "difft --skip-unchanged <path_to_file_or_directory1> <path_to_file_or_directory2>"
export extern difft [
    (
        --help(-h) # Print help information
        | --version(-V) # Print version information
        | --list-languages # Print supported languages and extensions
        | --dump-syntax: path # Parse one file and dump difftastic syntax tree
        | --dump-syntax-dot: path # Dump difftastic syntax tree as DOT graph
        | --dump-ts: path # Parse one file and dump tree-sitter parse tree
    )
    --color: string@$DIFFT_COLOR # When to use color output
    --ignore-comments # Ignore comments when dumping syntax
    --override*: difft-override # Associate glob with language (GLOB:LANG)
]

# Structural diff of two files/directories, or one file with conflict markers.
export extern difft [
    ...difft-flags
    old_path: path # Old file/directory, or single file with conflicts
    new_path?: path # New file or directory to compare against
]

# GIT_EXTERNAL_DIFF 7-argument invocation form.
export extern difft [
    ...difft-flags
    display_path: path # Display path passed by Git
    old_file: path # Temporary or working old file path
    old_hex: string # Old blob SHA-1/SHA-256 hash
    old_mode: string # Old octal file mode
    new_file: path # Temporary or working new file path
    new_hex: string # New blob SHA-1/SHA-256 hash
    new_mode: string # New octal file mode
]

# GIT_EXTERNAL_DIFF 9-argument rename invocation form.
export extern difft [
    ...difft-flags
    old_name: path # Original path before rename
    old_file: path # Temporary or working old file path
    old_hex: string # Old blob SHA-1/SHA-256 hash
    old_mode: string # Old octal file mode
    new_file: path # Temporary or working new file path
    new_hex: string # New blob SHA-1/SHA-256 hash
    new_mode: string # New octal file mode
    new_name: path # Destination path after rename
    metadata: string # Git rename similarity metadata
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
