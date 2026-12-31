# Completions for ack 3, the grep-like source search tool, in the completion language.
# Load with `use ack-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# ack's default file types, for when ack can't list them itself.
const ACK_DEFAULT_TYPES = [[value description];
    [actionscript ".as .mxml"]
    [ada ".ada .adb .ads"]
    [asm ".asm .s"]
    [asp ".asp"]
    [aspx ".master .ascx .asmx .aspx .svc"]
    [batch ".bat .cmd"]
    [bazel ".bzl .bazelrc; BUILD, WORKSPACE"]
    [cc ".c .h .xs"]
    [cfmx ".cfc .cfm .cfml"]
    [clojure ".clj .cljs .edn .cljc"]
    [cmake "CMakeLists.txt; .cmake"]
    [coffeescript ".coffee"]
    [cpp ".cpp .cc .cxx .m .hpp .hh .h .hxx"]
    [crystal ".cr .ecr"]
    [csharp ".cs"]
    [css ".css"]
    [dart ".dart"]
    [delphi ".pas .int .dfm .nfm .dof .dpk .dproj .groupproj"]
    [elisp ".el"]
    [elixir ".ex .exs"]
    [elm ".elm"]
    [erlang ".erl .hrl"]
    [fortran ".f .f77 .f90 .f95 .f03 .for .ftn .fpp"]
    [go ".go"]
    [groovy ".groovy .gtmpl .gpp .grunit .gradle"]
    [gsp ".gsp"]
    [haskell ".hs .lhs"]
    [hh ".h"]
    [hpp ".hpp .hh .h .hxx"]
    [html ".htm .html .xhtml"]
    [jade ".jade"]
    [java ".java .properties"]
    [js ".js"]
    [json ".json .jsonc"]
    [jsp ".jsp .jspx .jspf .jhtm .jhtml"]
    [kotlin ".kt .kts"]
    [less ".less"]
    [lisp ".lisp .lsp"]
    [lua ".lua;lua shebang"]
    [make ".mk .mak; makefile, Makefile, GNUmakefile"]
    [markdown ".md .markdown"]
    [matlab ".m"]
    [md ".md .markdown"]
    [objc ".m .h"]
    [objcpp ".mm .h"]
    [ocaml ".ml .mli .mll .mly"]
    [perl ".pl .pm .pod .t .psgi; perl shebang"]
    [perltest ".t"]
    [php ".php .phpt .php3 .php4 .php5 .phtml; php shebang"]
    [plone ".pt .cpt .metadata .cpy .py"]
    [pod ".pod"]
    [powershell ".ps1 .psm1"]
    [purescript ".purs"]
    [pytest "test_*.py, *_test.py"]
    [python ".py; python shebang"]
    [rake "Rakefile"]
    [rr ".R .Rmd"]
    [rst ".rst"]
    [ruby ".rb .rhtml .rjs .rxml .erb .rake .spec; Rakefile; ruby shebang"]
    [rust ".rs"]
    [sass ".sass .scss"]
    [scala ".scala .sbt"]
    [scheme ".scm .ss"]
    [shell ".sh .bash .csh .tcsh .ksh .zsh .fish; sh shebang"]
    [smalltalk ".st"]
    [smarty ".tpl"]
    [sql ".sql .ctl"]
    [stylus ".styl"]
    [svg ".svg"]
    [swift ".swift; swift shebang"]
    [tcl ".tcl .itcl .itk"]
    [terraform ".tf .tfvars"]
    [tex ".tex .cls .sty"]
    [toml ".toml"]
    [ts ".ts .tsx"]
    [ttml ".tt .tt2 .ttml"]
    [vb ".bas .cls .frm .ctl .vb .resx"]
    [verilog ".v .vh .sv"]
    [vhdl ".vhd .vhdl"]
    [vim ".vim"]
    [xml ".xml .dtd .xsd .xsl .xslt .ent .wsdl; <?xml first line"]
    [yaml ".yaml .yml"]
]

# Filter kinds for `--type-add`, `--type-set`, `--ignore-file`, and `--ignore-dir`.
const ACK_FILTERS = {
    ext: "Comma-separated file extensions (e.g. rs,toml)"
    is: "Exact file or directory name (e.g. Makefile)"
    match: "Perl regex matching the file or directory name"
    firstlinematch: "Perl regex matching the first line (shebang)"
}

# Common extensions, for `TYPE:ext:`.
const ACK_SAMPLE_EXTS = {
    rs: "Rust source"
    py: "Python source"
    "ts,tsx": "TypeScript source"
    "js,jsx": "JavaScript source"
    "c,h": "C source and header"
    "cpp,hpp": "C++ source and header"
    go: "Go source"
    nu: "Nushell script"
    toml: "TOML config"
    "yaml,yml": "YAML config"
    json: "JSON document"
    md: "Markdown document"
    sh: "Shell script"
    sql: "SQL script"
}

# Term::ANSIColor attributes and colours for `--color-*`.
const ACK_COLORS = {
    bold: "Bold / bright attribute"
    dark: "Dark attribute"
    faint: "Faint attribute"
    underline: "Underlined text"
    underscore: "Same as underline"
    blink: "Blinking text"
    reverse: "Reverse foreground and background"
    concealed: "Concealed text"
    clear: "Reset attributes"
    reset: "Reset attributes"
    black: "Foreground black"
    red: "Foreground red"
    green: "Foreground green"
    yellow: "Foreground yellow"
    blue: "Foreground blue"
    magenta: "Foreground magenta"
    cyan: "Foreground cyan"
    white: "Foreground white"
    bright_black: "Bright foreground black"
    bright_red: "Bright foreground red"
    bright_green: "Bright foreground green"
    bright_yellow: "Bright foreground yellow"
    bright_blue: "Bright foreground blue"
    bright_magenta: "Bright foreground magenta"
    bright_cyan: "Bright foreground cyan"
    bright_white: "Bright foreground white"
    on_black: "Background black"
    on_red: "Background red"
    on_green: "Background green"
    on_yellow: "Background yellow"
    on_blue: "Background blue"
    on_magenta: "Background magenta"
    on_cyan: "Background cyan"
    on_white: "Background white"
    on_bright_black: "Bright background black"
    on_bright_red: "Bright background red"
    on_bright_green: "Bright background green"
    on_bright_yellow: "Bright background yellow"
    on_bright_blue: "Bright background blue"
    on_bright_magenta: "Bright background magenta"
    on_bright_cyan: "Bright background cyan"
    on_bright_white: "Bright background white"
}

# The file types ack knows (`ack --help-types`): the name, and the extensions or rules that select it.
@refresh once
def ack-types []: nothing -> table<value: string, description: string> {
    let out = try { ^ack --help-types | complete } catch { return $ACK_DEFAULT_TYPES }
    if $out.exit_code != 0 { return $ACK_DEFAULT_TYPES }
    let parsed = ($out.stdout | lines | parse --regex '^\s{4}(?:--\[no\])?(?<value>[A-Za-z0-9_-]+)\s+(?<description>.*)$')
    if ($parsed | is-empty) { $ACK_DEFAULT_TYPES } else { $parsed }
}

# Values for `--type`: `TYPE` to include, `noTYPE` to exclude.
@refresh once
def ack-type-filters []: nothing -> table<value: string, description: string> {
    let types = ack-types
    $types | append ($types | each {|t| {value: $"no($t.value)", description: $"Exclude ($t.description)"} })
}

# Structured `TYPE:FILTER:ARGS` for `--type-set` and `--type-add`.
type ack-type-def = [
    (type: string@ack-types | custom: text) ":" (
        filter: string@[ext] ":" (exts: string@$ACK_SAMPLE_EXTS | args: text)
        | filter: string@[is match firstlinematch] ":" args: text
    )
]

# Structured `FILTER:ARGS` for `--ignore-file` (and optionally `--ignore-dir`).
type ack-filter-spec = [
    filter: string@[ext] ":" (exts: string@$ACK_SAMPLE_EXTS | args: text)
    | filter: string@[is match firstlinematch] ":" args: text
]

# A Term::ANSIColor colour: attributes separated by spaces or commas, or an `rgbRGB` colour.
type ack-color-spec = [
    attr: string@$ACK_COLORS ((" " | ",") attr: string@$ACK_COLORS)*
    | rgb: text
]

# Line numbers/ranges for `--lines` (`3`, `7-10`, `3,7-10`).
type ack-line-range = [from: int ("-" to: int)?]

# --- ack ------------------------------------------------------------------------------------------

# Information about ack instead of a search.
@example "Search for files containing a string or `regex` in the current directory recursively" 'ack "<search_pattern>"'
@example "Search for a case-insensitive pattern" 'ack -i "<search_pattern>"'
@example "Search for lines matching a pattern, printing only the matched text and not the rest of the line" 'ack -o "<search_pattern>"'
@example "Limit search to files of a specific type" 'ack -t <ruby> "<search_pattern>"'
@example "Do not search in files of a specific type" 'ack -t no<ruby> "<search_pattern>"'
@example "Count the total number of matches found" 'ack -c -h "<search_pattern>"'
@example "Print the file names and the number of matches for each file only" 'ack -c -l "<search_pattern>"'
export extern ack [
    (
        --help(-?)        # Show command help
        | --help-types    # List known file types and rules
        | --help-colors   # Show colour combination samples
        | --help-rgb-colors  # Show 6x6x6 RGB colour chart
        | --man           # Display full manual page
        | --version       # Display version and copyright
        | --create-ackrc  # Output default .ackrc template
        | --thpppt        # Bill the Cat
        | --bar           # The warning admiral
        | --cathy         # Chocolate! Chocolate! Chocolate!
    )
]

# Search files for lines matching a Perl regular expression.
@at-most-one [--files-with-matches --files-without-matches]
@at-most-one [--with-filename --no-filename]
@at-most-one [--noenv --ackrc]
export extern ack [
    pattern?: string                  # Perl regular expression to search for
    ...files: path                         # Files or directories to search
    (
        --ignore-case(-i)                  # Case-insensitive matching
        | --[no-]smart-case(-S)            # Ignore case unless pattern contains uppercase
        | --no-ignore-case(-I)             # Force case-sensitive matching
    )*
    --invert-match(-v)                     # Select non-matching lines
    --word-regexp(-w)                      # Match whole words only
    --literal(-Q)                          # Quote metacharacters; match literal text
    --match: string                   # Specify search pattern explicitly
    --and*: string                    # Require lines to also match this pattern
    --or*: string                     # Allow lines matching this pattern too
    --not*: string                    # Exclude lines matching this pattern
    --range-start: string             # Start matching from lines matching pattern
    --range-end: string               # Stop matching at lines matching pattern
    --[no-]range-invert                    # Invert lines inside/outside --range-start..--range-end
    --lines*: list<ack-line-range>         # Print specific lines or ranges (e.g. 3,7-10)
    --files-with-matches(-l)               # Print only matching file names
    --files-without-matches(-L)            # Print only non-matching file names
    --count(-c)                            # Print count of matching lines per file
    --only-matching(-o)                    # Print only the matching part of each line
    --output: string                  # Evaluate Perl expression per match (e.g. '$1')
    --passthru                             # Print all lines, highlighting matches
    --max-count(-m): int              # Stop searching a file after N matching lines
    --with-filename(-H)                    # Prefix each match with file name
    --no-filename(-h)                      # Suppress file name prefixes
    --[no-]column                          # Show column number of first match
    --after-context(-A): int          # Print N lines after match
    --before-context(-B): int         # Print N lines before match
    --context(-C)?: int                    # Print N lines (default 2) around match
    --print0                               # Terminate file names with NUL byte
    --show-types                           # Print detected file types alongside file names
    -s                                     # Suppress open/read error messages
    (
        --pager: string@command            # Pipe output through pager command
        | --no-pager                       # Disable pager
    )?
    --[no-]heading                         # Print file heading above each file's matches
    --[no-]break                           # Print blank line between files
    --[no-]group                           # Group matches by file (--heading --break)
    (
        --proximate(-p)?: int              # Group matches within N lines (default 1)
        | -P                               # Disable proximate grouping (--proximate=0)
    )*
    --[no-]underline                       # Print caret underline beneath matches
    --[no-]color                           # Highlight matching text
    --[no-]colour                          # Highlight matching text (British spelling)
    --color-filename: ack-color-spec       # Term::ANSIColor attributes for file names
    --color-match: ack-color-spec          # Term::ANSIColor attributes for matched text
    --color-colno: ack-color-spec          # Term::ANSIColor attributes for column numbers
    --color-lineno: ack-color-spec         # Term::ANSIColor attributes for line numbers
    --flush                                # Flush output immediately after every line
    --sort-files                           # Sort discovered files lexically
    --files-from: path                     # Read list of files to search from file
    -x                                     # Read list of files to search from stdin
    --[no-]ignore-dir*: [ack-filter-spec | directory]  # Ignore (or unignore) directory or filter
    --[no-]ignore-directory*: [ack-filter-spec | directory]  # Synonym for --[no-]ignore-dir
    --ignore-file*: ack-filter-spec        # Ignore files matching FILTER:ARGS
    (
        --[no-]recurse(-r)                 # Recurse into subdirectories (default)
        | -R                               # Same as -r / --recurse
        | -n                               # Do not descend into subdirectories
    )*
    --[no-]follow                          # Follow symbolic links
    --known-types(-k)                      # Search only files of recognised types
    --type(-t)*: string@ack-type-filters   # Include (`TYPE`) or exclude (`noTYPE`) file type
    -T*: string@ack-types                  # Exclude files of this type (same as --type=noTYPE)
    --type-set*: ack-type-def              # Replace type definition with TYPE:FILTER:ARGS
    --type-add*: ack-type-def              # Append TYPE:FILTER:ARGS to type definition
    --type-del*: string@ack-types          # Delete all filter rules for TYPE
    "--<type: string@ack-types>"*          # Search files of this type, as --type=TYPE
    "--no<type: string@ack-types>"*        # Leave out files of this type, as --type=noTYPE
    --noenv                                # Ignore environment and all ackrc files
    --ackrc: path                          # Use custom ackrc file
    --ignore-ack-defaults                  # Ignore built-in type/ignore definitions
    --dump                                 # Dump loaded options and their config sources
    --[no-]filter                          # Force stdin pipe (--filter) or tty (--nofilter) mode
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
