# Completions for tokei (fast code statistics counter), in the completion language.
# Load with `use custom-completions/tokei/tokei-completions.nu *`.

const TOKEI_FORMATS = {
    json: "Serialize code statistics as JSON"
    yaml: "Serialize code statistics as YAML"
    cbor: "Serialize code statistics as hex-encoded CBOR"
}

const TOKEI_STREAMING = {
    simple: "Stream fixed-width (language, path, lines, code) rows"
    json: "Stream newline-delimited JSON records per file"
}

const TOKEI_SORT_COLUMNS = {
    files: "Sort languages by number of files"
    lines: "Sort languages by total line count"
    blanks: "Sort languages by blank line count"
    code: "Sort languages by lines of code"
    comments: "Sort languages by comment line count"
}

const TOKEI_NUM_FORMATS = {
    plain: "Plain integers without separators (1234)"
    commas: "Comma thousands separator (1,234)"
    dots: "Dot thousands separator (1.234)"
    underscores: "Underscore thousands separator (1_234)"
}

const TOKEI_DEFAULT_LANGS = [
    ABAP Ada Agda Assembly Autoconf Awk Bash Batch C "C Header" "C#" "C++"
    "C++ Header" Clojure CMake COBOL CoffeeScript Coq Crystal CSS CUDA Cython
    D Dart DeviceTree Dhall Dockerfile Elixir Elm "Emacs Lisp" Erlang Fennel
    Fish FlatBuffers Forth Fortran "F#" GDScript Gleam GLSL Go GraphQL Groovy
    Handlebars Haskell HCL HTML Idris Ini Janet Java JavaScript JSON JSX Julia
    Just Kotlin LaTeX Lean Less Liquid Lisp LLVM Lua Makefile Markdown Meson
    Module-Definition MSBuild Mustache Nim Nix Nushell "Objective-C"
    "Objective-C++" OCaml Odin Org Oz Pascal Perl Pest PHP Polly Pony
    PowerShell Processing Prolog "Protocol Buffers" Pug PureScript Python QCL
    QMake QML R Racket Rakefile Razor ReScript ReStructuredText RON RPMSpec
    Ruby Rust Sass Scala Scheme Scons Solidity SQL Stylus Svelte SVG Swift
    SWIG SystemVerilog Tcl Tera TeX PlainText Thrift TOML TSX Twig TypeScript
    Typst UnrealScript Vala VB6 VBScript Velocity Verilog VHDL VimScript Vue
    WebAssembly WGSL XML XSL YAML Zig Zsh
]

# Supported languages and extensions (`tokei --languages`).
@refresh once
def tokei-languages []: nothing -> table<name: string, description: string> {
    let out = try {
        '' | ^tokei --languages | complete
    } catch { {exit_code: 1, stdout: ''} }
    if $out.exit_code != 0 or ($out.stdout | str trim | is-empty) {
        return ($TOKEI_DEFAULT_LANGS | each {|name| {name: $name, description: "Tokei language type"} })
    }
    # Rows of a box-drawn table: `┃ Rust                 rs ┃`.
    $out.stdout
    | ansi strip
    | lines
    | where {|line| $line | str starts-with '┃' }
    | each {|line|
        let row = ($line | str trim --char '┃' | str trim | parse --regex '^(?<name>.+?)\s{2,}(?<exts>.*)$')
        if ($row | is-empty) or ($row.0.name == 'Language') { null } else {
            {name: $row.0.name, description: $row.0.exts}
        }
    }
    | compact
    | uniq-by name
}

# Previous run statistics source: `'stdin'` or a saved file path.
type tokei-previous-input = ["stdin" | path]

# Print supported languages, help, or version information.
@example "Display a report for the code in a directory and all subdirectories" "tokei <path_to_directory>"
@example "Display a report for a directory excluding `.min.js` files" "tokei <path_to_directory> -e <min_js>"
@example "Display statistics for individual files in a directory" "tokei <path_to_directory> -f"
@example "Display a report for all files of type Rust and Markdown" "tokei <path_to_directory> -t <Rust>,<Markdown>"
export extern tokei [
    (
        --languages(-l) # Print supported languages and extensions
        | --help(-h) # Print help information
        | --version(-V) # Print version information
    )
    --verbose(-v)* # Increase log verbosity (-v, -vv, -vvv)
]

# Count code, comments, and blanks across files and directories.
@at-most-one [--output --columns]
@at-most-one [--output --num-format]
export extern tokei [
    --columns(-c): int # Strict terminal output column width
    --exclude(-e)*: glob # Ignore files and directories matching pattern
    --files(-f) # Print statistics for individual files
    --input(-i): tokei-previous-input # Merge stats from previous run file or 'stdin'
    --hidden # Count hidden files and directories
    --no-ignore # Do not respect any ignore files
    --no-ignore-parent # Do not respect ignore files in parent directories
    --no-ignore-dot # Do not respect .ignore and .tokeignore files
    --no-ignore-vcs # Do not respect VCS ignore files (.gitignore, etc.)
    --output(-o): string@$TOKEI_FORMATS # Output serialized statistics in given format
    --streaming: string@$TOKEI_STREAMING # Stream per-file records for batch processing
    (
        --sort(-s): string@$TOKEI_SORT_COLUMNS # Sort languages ascending by column
        | --rsort(-r): string@$TOKEI_SORT_COLUMNS # Reverse-sort languages by column
    )?
    --types(-t)*: list<string@tokei-languages.name> # Filter output by comma-separated language types
    --compact(-C) # Omit embedded language breakdown statistics
    --num-format(-n): string@$TOKEI_NUM_FORMATS # Thousands separator format for numbers
    --verbose(-v)* # Increase log verbosity (-v, -vv, -vvv)
    --help(-h) # Print help information
    --version(-V) # Print version information
    ...input: path # Files or directories to count
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
