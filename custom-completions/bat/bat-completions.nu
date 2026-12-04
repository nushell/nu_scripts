# Completions for bat 0.26 (flags from `bat --help`), in the completion language.
# Load with `use bat-completions.nu *`.

# Run bat for one of its lists, quietly: no pager, no colour, nothing on failure.
def bat-list [flag: string]: nothing -> list<string> {
    let out = try { with-env {BAT_PAGER: cat, PAGER: cat} { ^bat $flag --color=never --paging=never | complete } } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | where $it != ''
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

# The components `--style` accepts.
const BAT_STYLE = [[value description];
    [default "Recommended components (default)"]
    [full "All available components"]
    [auto "Same as default, unless the output is piped"]
    [plain "Disable all components"]
    [changes "Git modification markers"]
    [header "Alias for header-filename"]
    [header-filename "File names before the content"]
    [header-filesize "File sizes before the content"]
    [grid "Vertical/horizontal lines separating the sections"]
    [rule "Horizontal lines between files"]
    [numbers "Line numbers in the side bar"]
    [snip "Lines between ranges with --line-range"]
]

# A `--style` component: on its own it replaces the set; `+x`/`-x` adds to or removes from it.
type bat-style = [("+" | "-")? component: string@$BAT_STYLE]

# A line range: `N:M`, `N:`, `:M`, `N`, or `N:+K` (K lines after N).
type bat-range = [(from: int@none)? (":" ("+")? (to: int@none)?)?]

const BAT_UNICODE_CARET = [[value description]; [unicode "Unicode characters (default)"] [caret "Caret notation (^G, ^J, ..)"]]
const BAT_NO_PRINTING_AS_TEXT = [[value description]; [no-printing "Do not print binary content"] [as-text "Treat binary content as text"]]

# Information about bat instead of printing files.
export extern bat [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
        | --list-languages(-L)  # List the supported languages
        | --list-themes  # List the available themes
        | --diagnostic  # Show diagnostic information for bug reports
        | --acknowledgements  # Show acknowledgements
    )
]

# A cat(1) clone with syntax highlighting and Git integration.
@at-most-one [--plain --number]
export extern bat [
    ...files: path  # Files to print
    --show-all(-A)  # Show non-printable characters
    --nonprintable-notation: string@$BAT_UNICODE_CARET  # How to show non-printable characters
    --binary: string@$BAT_NO_PRINTING_AS_TEXT  # How to treat binary content
    --plain(-p)*  # Only show plain style, no decorations (twice: also disable paging)
    --language(-l): string@bat-languages  # Explicitly set the language for highlighting
    --highlight-line(-H)*: bat-range  # Highlight lines N:M with a different background
    --file-name: string@none  # Name to display for the file
    --diff(-d)  # Only show lines changed against the Git index
    --diff-context: int@none  # Lines of context around changes with --diff
    --tabs: int@none  # Tab width in spaces (0 passes tabs through)
    (
        --wrap: string@[auto never character]  # Text-wrapping mode
        | --chop-long-lines(-S)  # Truncate long lines (alias for --wrap=never)
    )*
    --terminal-width: string@none  # Explicit terminal width (+N/-N for offsets)
    --number(-n)  # Only show line numbers, no other decorations
    --color: string@[auto never always]  # When to use colors
    --italic-text: string@[always never]  # When to use italic text
    --decorations: string@[auto never always]  # When to show the --style decorations
    --force-colorization(-f)  # Alias for --decorations=always --color=always
    --paging: string@[auto never always]  # When to use the pager
    --pager: string@command  # Pager to use
    --map-syntax(-m)*: [glob: string@none ":" syntax: string@bat-languages]  # Map a glob to a syntax (glob:syntax)
    --ignored-suffix*: string@none  # Ignore this extension when detecting syntax
    --theme: string@bat-themes  # Theme for syntax highlighting
    --theme-light: string@bat-themes  # Theme to use with a light terminal background
    --theme-dark: string@bat-themes  # Theme to use with a dark terminal background
    --squeeze-blank(-s)  # Squeeze consecutive empty lines
    --squeeze-limit: int@none  # Most consecutive empty lines to keep
    --strip-ansi: string@[auto always never]  # When to strip ANSI escape sequences from the input
    --style: list<bat-style>  # Components to display
    --line-range(-r)*: bat-range  # Only print lines N:M
    --unbuffered(-u)  # Ignored (output is always unbuffered)
    --completion: string@[bash fish zsh ps1]  # Print the completion script for a shell
    --set-terminal-title  # Set the terminal title to the file names
]
