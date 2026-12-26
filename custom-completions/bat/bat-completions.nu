# Completions for bat 0.27 (flags from `bat --help`), in the completion language.
# Load with `use bat-completions.nu *`.

# Run bat (batcat on Debian and Ubuntu) for one of its lists, quietly: no pager, no colour,
# nothing on failure.
def bat-list [flag: string]: nothing -> list<string> {
    let quiet = {BAT_PAGER: cat, PAGER: cat}
    for program in [bat batcat] {
        let out = try { with-env $quiet { ^$program $flag --color=never --paging=never | complete } } catch { continue }
        if $out.exit_code == 0 { return ($out.stdout | lines | where $it != '') }
    }
    []
}

# The languages bat can highlight (`bat --list-languages`): the name, described by its extensions.
@refresh once
def bat-languages []: nothing -> table<value: string, description: string> {
    bat-list '--list-languages' | parse '{value}:{description}'
}

# The themes bat knows (`bat --list-themes`).
@refresh once
def bat-themes []: nothing -> table<value: string> {
    bat-list '--list-themes' | wrap value
}

# The special values of `--theme`.
const BAT_THEME_MODES = {
    auto: "A dark or light theme, after the terminal's colors (default)"
    "auto:always": "Same as auto, also when the output is redirected"
    "auto:system": "A dark or light theme, after the system's preference (macOS)"
    dark: "The theme of --theme-dark"
    light: "The theme of --theme-light"
}

# The components `--style` accepts.
const BAT_STYLE = {
    default: "Recommended components (default)"
    full: "All available components"
    auto: "Same as default, unless the output is piped"
    plain: "Disable all components"
    changes: "Git modification markers"
    header: "Alias for header-filename"
    header-filename: "File names before the content"
    header-filesize: "File sizes before the content"
    grid: "Vertical/horizontal lines separating the sections"
    rule: "Horizontal lines between files"
    numbers: "Line numbers in the side bar"
    snip: "Lines between ranges with --line-range"
}

# A `--style` component: on its own it replaces the set; `+x`/`-x` adds to or removes from it.
type bat-style = [("+" | "-")? component: string@$BAT_STYLE]

# A highlighted range: `N:M`, `N:`, `:M`, `N`, or `N:+K` (K lines after N).
type bat-range = [(from: int)? (":" ("+")? (to: int)?)?]

# A printed range: as `bat-range`, also `-N:` (the last N lines), `N:-K` and `N::C` (line N with
# C lines of context).
type bat-line-range = [(("-")? from: int)? (":" (("+" | "-")? to: int)? (":" context: int)?)?]

# A terminal width, or `+N`/`-N` to widen or narrow the detected one.
type bat-width = [("+" | "-")? width: int]

const BAT_UNICODE_CARET = {
    unicode: "Unicode characters (default)"
    caret: "Caret notation (^G, ^J, ..)"
}

const BAT_NO_PRINTING_AS_TEXT = {
    no-printing: "Do not print binary content"
    as-text: "Treat binary content as text"
}

# Information about bat instead of printing files.
@example "Pretty print the contents of one or more files to `stdout`" "bat <path_to_file1> <path_to_file2>"
@example "Concatenate several files into the target file" "bat <path_to_file1> <path_to_file2> o> <path_to_target_file>"
@example "Remove decorations and disable paging" "bat -pp <path_to_file>"
@example "Highlight a specific line or a range of lines with a different background color" "bat -H <10_5_10_10_10_10_5> <path_to_file>"
@example "Show non-printable characters like space, tab, or newline" "bat -A <path_to_file>"
@example "Remove all decorations except line numbers in the output" "bat -n <path_to_file>"
@example "Syntax highlight a JSON file by explicitly setting the language" "bat -l json <path_to_file_json>"
@example "Display all supported languages" "bat -L"
@example "Display a single file on the terminal" "bat <file>"
@example "Display multiple files at once" "bat <file> <file>"
@example "Show and highlight non-printable characters" "bat -A <file>"
@example "Set the language for syntax highlighting" "bat --language <language> <file.<language extension>>"
export extern bat [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
        | --list-languages(-L)  # List the supported languages
        | --list-themes  # List the available themes
        | --config-file  # Print the path of the configuration file
        | --generate-config-file  # Write a default configuration file
        | --config-dir  # Print the configuration directory
        | --cache-dir  # Print the cache directory
        | --diagnostic  # Show diagnostic information for bug reports
        | --acknowledgements  # Show acknowledgements
        | --completion: string@[bash fish zsh ps1]  # Print the completion script for a shell
    )
]

# A cat(1) clone with syntax highlighting and Git integration.
export extern bat [
    ...files: path  # Files to print
    --show-all(-A)  # Show non-printable characters
    --nonprintable-notation: string@$BAT_UNICODE_CARET  # How to show non-printable characters
    --binary: string@$BAT_NO_PRINTING_AS_TEXT  # How to treat binary content
    (
        --plain(-p)  # Only show plain style, no decorations (twice: also disable paging)
        | --number(-n)  # Only show line numbers, no other decorations
        | --number-nonblank(-b)  # Only show line numbers, of the non-blank lines
    )*
    --language(-l): string@bat-languages  # Explicitly set the language for highlighting
    --fallback-syntax: string@bat-languages  # Language to use when none is detected
    --highlight-line(-H)*: bat-range  # Highlight lines N:M with a different background
    --file-name*: string  # Name to display for the file
    --diff(-d)  # Only show lines changed against the Git index
    --diff-context: int  # Lines of context around changes with --diff
    --tabs: int  # Tab width in spaces (0 passes tabs through)
    (
        --wrap: string@[auto never character word]  # Text-wrapping mode
        | --chop-long-lines(-S)  # Truncate long lines (alias for --wrap=never)
    )*
    --terminal-width: bat-width  # Explicit terminal width (+N/-N for offsets)
    --color: string@[auto never always]  # When to use colors
    --italic-text: string@[always never]  # When to use italic text
    --decorations: string@[auto never always]  # When to show the --style decorations
    --force-colorization(-f)  # Alias for --decorations=always --color=always
    --paging: string@[auto never always]  # When to use the pager
    --pager: string@command  # Pager to use, or `builtin` for bat's own
    --map-syntax(-m)*: [glob: string ":" syntax: string@bat-languages]  # Map a glob to a syntax (glob:syntax)
    --ignored-suffix*: string  # Ignore this extension when detecting syntax
    --theme: string@$BAT_THEME_MODES | string@bat-themes  # Theme for syntax highlighting
    --theme-light: string@bat-themes  # Theme to use with a light terminal background
    --theme-dark: string@bat-themes  # Theme to use with a dark terminal background
    --squeeze-blank(-s)  # Squeeze consecutive empty lines
    --squeeze-limit: int  # Most consecutive empty lines to keep
    --strip-ansi: string@[auto always never]  # When to strip ANSI escape sequences from the input
    --sanitize: string@[auto always never]  # When to replace control and bidi characters
    --style: list<bat-style>  # Components to display
    --line-range(-r)*: bat-line-range  # Only print lines N:M
    --unbuffered(-u)  # Ignored (output is always unbuffered)
    --quiet-empty(-E)  # Print nothing when the input is empty
    --set-terminal-title  # Set the terminal title to the file names
]

# Build or clear the cache of syntaxes and themes.
@requires [--source --target --blank --acknowledgements] [--build]
export extern "bat cache" [
    (
        --build(-b)  # Build the cache from the syntaxes and themes in the config directory
        | --clear(-c)  # Remove the cached syntaxes and themes
    )?
    --source: directory  # Load syntaxes and themes from this directory
    --target: directory  # Write the cache to this directory
    --blank  # Build new sets instead of extending the defaults
    --acknowledgements  # Also build acknowledgements.bin
    --help(-h)  # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
