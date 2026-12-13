# Completions for delta (git/diff syntax-highlighting pager), in the completion language.
# Load with `use custom-completions/delta/delta-completions.nu *`.

const DELTA_AUTO_ALWAYS_NEVER = {
    auto: "Detect terminal automatically"
    always: "Always enable"
    never: "Always disable"
}

const DELTA_GREP_OUTPUT = {
    ripgrep: "Grouped by file with line numbers"
    classic: "file:line prefix on every match"
}

const DELTA_LINE_FILL = {
    ansi: "Extend background with ANSI sequences"
    spaces: "Pad background to width with spaces"
}

const DELTA_SHELLS = {
    bash: "Bash completion script"
    elvish: "Elvish completion script"
    fish: "Fish completion script"
    powershell: "PowerShell completion script"
    zsh: "Zsh completion script"
}

def --wrapped delta-run [...args: string]: nothing -> string {
    let out = try {
        with-env {PAGER: cat, DELTA_PAGER: cat, BAT_PAGER: cat} {
            '' | ^delta --no-gitconfig ...$args | complete
        }
    } catch { return '' }
    if $out.exit_code == 0 { $out.stdout | ansi strip } else { '' }
}

# Available syntax-highlighting themes (`delta --show-syntax-themes` / `--list-syntax-themes`).
@refresh once
def delta-syntax-themes []: nothing -> table<name: string, description: string> {
    let shown = delta-run --show-syntax-themes
        | lines
        | where ($it | str starts-with 'Syntax theme: ')
        | each {|line|
            let theme = ($line | str replace 'Syntax theme: ' '' | str trim)
            {name: $theme, description: "Syntax-highlighting theme"}
        }
    let rows = if ($shown | is-not-empty) {
        $shown
    } else {
        delta-run --list-syntax-themes
        | lines
        | where $it != ''
        | each {|line|
            if ($line | str contains "\t") {
                let parts = ($line | split row "\t")
                {name: ($parts | get 1), description: $"($parts | get 0) background theme"}
            } else {
                {name: ($line | str trim), description: "Syntax-highlighting theme"}
            }
        }
    }
    $rows | append [{name: "none", description: "Disable syntax highlighting"}] | uniq-by name
}

# Supported languages and extensions (`delta --list-languages`).
@refresh once
def delta-languages []: nothing -> table<name: string, description: string> {
    delta-run --list-languages
    | lines
    | where {|line| ($line != '') and (not ($line | str starts-with ' ')) }
    | each {|line|
        if ($line | str contains ':') and (not ($line | str contains '  ')) {
            let parts = ($line | split row --number 2 ':')
            {name: ($parts | get 0 | str trim), description: ($parts | get -o 1 | default '' | str trim)}
        } else {
            let m = ($line | parse --regex '^(?<name>\S+(?: \S+)*?)\s{2,}(?<exts>.+)$')
            if ($m | is-not-empty) {
                {name: ($m.0.name | str trim), description: ($m.0.exts | str trim)}
            } else {
                {name: ($line | str trim), description: ''}
            }
        }
    }
    | where name != ''
}

# Built-in switch features and `[delta "<feature>"]` sections from git config.
@refresh 1min --watch [.git/config]
def delta-features [--config: path]: nothing -> table<name: string, description: string> {
    let builtins = [
        [name description];
        [side-by-side "Two-column side-by-side diff layout"]
        [line-numbers "Display old/new line number columns"]
        [navigate "Jump between files and hunks with n/N"]
        [hyperlinks "Render OSC 8 file and commit hyperlinks"]
        [keep-plus-minus-markers "Keep leading +/- diff markers"]
        [diff-highlight "Emulate git contrib diff-highlight"]
        [diff-so-fancy "Emulate diff-so-fancy styling"]
    ]
    let cfg_args = if $config != null { [--file $config] } else { [] }
    let raw = try {
        with-env {GIT_TERMINAL_PROMPT: '0'} {
            '' | ^git config ...$cfg_args --name-only --get-regexp '^delta\.[^.]+\.' | complete
        }
    } catch { {exit_code: 1, stdout: ''} }
    let custom = if $raw.exit_code == 0 {
        $raw.stdout
        | lines
        | parse --regex '^delta\.(?<name>[^.]+)\.'
        | uniq-by name
        | insert description "Configured delta feature"
    } else { [] }
    $builtins | append $custom | uniq-by name
}

# Named colors, special colors, and style attributes accepted in `--*-style` strings.
@refresh once
def delta-style-tokens []: nothing -> table<token: string, description: string> {
    [
        [token description];
        [auto "Automatic color chosen by delta"]
        [normal "Terminal default foreground or background"]
        [raw "Preserve incoming ANSI colors unchanged"]
        [syntax "Syntax-highlight foreground text"]
        [omit "Omit this section from output"]
        [line "Match the line's minus/plus/zero style"]
        [bold "Bold text attribute"]
        [dim "Dim text attribute"]
        [italic "Italic text attribute"]
        [ul "Underline text or decoration"]
        [ol "Overline decoration"]
        [box "Box border decoration"]
        [reverse "Reverse foreground and background"]
        [strike "Strikethrough text attribute"]
        [blink "Blinking text attribute"]
        [hidden "Hidden text attribute"]
        [black "ANSI black"]
        [red "ANSI red"]
        [green "ANSI green"]
        [yellow "ANSI yellow"]
        [blue "ANSI blue"]
        [magenta "ANSI magenta"]
        [purple "Alias for ANSI magenta"]
        [cyan "ANSI cyan"]
        [white "ANSI white"]
        [brightblack "ANSI bright black"]
        [brightred "ANSI bright red"]
        [brightgreen "ANSI bright green"]
        [brightyellow "ANSI bright yellow"]
        [brightblue "ANSI bright blue"]
        [brightmagenta "ANSI bright magenta"]
        [brightcyan "ANSI bright cyan"]
        [brightwhite "ANSI bright white"]
    ]
}

# `--side-by-side[=WHEN]`: `true`, `false`, `<width>`, `hunk`, or `hunk,<width>`.
type delta-side-by-side = [
    "true"
    | "false"
    | "hunk" ("," min_width: int)?
    | min_width: int
]

# `--width`: `variable`, `<cols>`, `-<offset>`, or `<cols>-<offset>`.
type delta-width = [
    "variable"
    | cols: int ("-" offset: int)?
    | "-" offset: int
]

# `--wrap-max-lines`: integer count or `unlimited`.
type delta-wrap-max-lines = ["unlimited" | lines: int]

# `--features`: space-separated feature tokens with optional `+` or `-` prefixes.
type delta-feature-spec = [("+" | "-")? feature: string@delta-features.name]
type delta-feature-list = [first: delta-feature-spec ((" ")* more: delta-feature-spec)*]

# `--*-style` and `--blame-palette`: space-separated color and attribute tokens (or empty string).
type delta-style = [(first: string@delta-style-tokens.token ((" ")* more: string@delta-style-tokens.token)*)?]

# `delta cat` 1-based inclusive line range: `N`, `M:N`, `M:`, `:N`, or `M:+K`.
type delta-line-range = [
    start: int (":" ("+")? (end: int)?)?
    | ":" end: int
]

# Shared delta display, theme, blame, grep, merge, and wrapping flags.
type delta-options = (
    --blame-code-style: string@delta-style-tokens.token # Style for git blame code text
    --blame-format: string # Format string for git blame commit metadata
    --blame-palette: string@delta-style-tokens.token # Space-separated background colors for blame
    --blame-separator-format: string # Separator between blame metadata and code
    --blame-separator-style: string@delta-style-tokens.token # Style for blame separator column
    --blame-timestamp-format: string # Raw git blame input timestamp format
    --blame-timestamp-output-format: string # strftime format for blame output timestamps
    --cat-highlight-line-style: string@delta-style-tokens.token # Style for lines highlighted by delta cat -H
    --color-only # Color lines without structural changes
    --commit-decoration-style: string@delta-style-tokens.token # Decoration style for commit hash header
    --commit-regex: string # Regex identifying commit lines in git output
    --commit-style: string@delta-style-tokens.token # Style for commit hash header line
    --config: path # Load options from file instead of ~/.gitconfig
    --dark # Use default colors for dark terminal backgrounds
    --default-language: string@delta-languages.name # Fallback syntax language when unknown
    --detect-dark-light: string@$DELTA_AUTO_ALWAYS_NEVER # Query terminal background brightness
    --diff-args(-@): string@(argv-of "git diff" --split " ") # Extra arguments passed to git diff for two files
    --diff-highlight[=]: bool # Emulate git contrib diff-highlight
    --diff-so-fancy[=]: bool # Emulate diff-so-fancy appearance
    --diff-stat-align-width: int # Width allocated for paths in diffstat
    --features: delta-feature-spec # Activate or disable named delta features
    --file-added-label: string # Label shown before added file paths
    --file-copied-label: string # Label shown before copied file paths
    --file-decoration-style: string@delta-style-tokens.token # Decoration style for file headers
    --file-modified-label: string # Label shown before modified file paths
    --file-removed-label: string # Label shown before removed file paths
    --file-renamed-label: string # Label shown before renamed file paths
    --file-style: string@delta-style-tokens.token # Style for file header section
    --file-transformation: string # Sed replacement transforming displayed file paths
    --generate-completion: string@$DELTA_SHELLS # Print shell completion script
    --grep-context-line-style: string@delta-style-tokens.token # Style for non-matching grep context lines
    --grep-file-style: string@delta-style-tokens.token # Style for file paths in grep output
    --grep-header-decoration-style: string@delta-style-tokens.token # Decoration style for grep file headers
    --grep-header-file-style: string@delta-style-tokens.token # Style for file path in grep headers
    --grep-line-number-style: string@delta-style-tokens.token # Style for line numbers in grep output
    --grep-match-line-style: string@delta-style-tokens.token # Style for matching lines in grep output
    --grep-match-word-style: string@delta-style-tokens.token # Style for matched substrings in grep output
    --grep-output-type: string@$DELTA_GREP_OUTPUT # Output layout for grep results
    --grep-separator-symbol: string # Separator printed after file and line number
    --hunk-header-decoration-style: string@delta-style-tokens.token # Decoration style for hunk headers
    --hunk-header-file-style: string@delta-style-tokens.token # Style for file path in hunk headers
    --hunk-header-line-number-style: string@delta-style-tokens.token # Style for line number in hunk headers
    --hunk-header-style: string@delta-style-tokens.token # Style for hunk header text
    --hunk-label: string # Prefix label displayed before hunk headers
    --hyperlinks[=]: bool # Render files, lines, and commits as hyperlinks
    --hyperlinks-commit-link-format: string # URL template for commit hash hyperlinks
    --hyperlinks-file-link-format: string # URL template for file and line hyperlinks
    --inline-hint-style: string@delta-style-tokens.token # Style for tab and line-wrap hint symbols
    --inspect-raw-lines: bool # Inspect incoming ANSI colors for color-moved
    --keep-plus-minus-markers[=]: bool # Prefix added and removed lines with +/-
    --light # Use default colors for light terminal backgrounds
    --line-buffer-size: int # Buffered line count for within-line diffing
    --line-fill-method: string@$DELTA_LINE_FILL # Background fill method in side-by-side mode
    --line-numbers(-n)[=]: bool # Display line numbers beside diff output
    --line-numbers-left-format: string # Format template for left line-number column
    --line-numbers-left-style: string@delta-style-tokens.token # Style for left line-number column frame
    --line-numbers-minus-style: string@delta-style-tokens.token # Style for removed-line numbers
    --line-numbers-plus-style: string@delta-style-tokens.token # Style for added-line numbers
    --line-numbers-right-format: string # Format template for right line-number column
    --line-numbers-right-style: string@delta-style-tokens.token # Style for right line-number column frame
    --line-numbers-zero-style: string@delta-style-tokens.token # Style for unchanged-line numbers
    --list-languages # List supported languages and file extensions
    --list-syntax-themes # List available syntax-highlighting themes
    --map-styles: string # Map raw input ANSI styles to delta styles
    --max-line-distance: float # Homologous line distance threshold (0.0-1.0)
    --max-line-length: int # Truncate lines longer than N characters
    --max-syntax-highlighting-length: int # Stop syntax highlighting after N characters
    --merge-conflict-begin-symbol: string # Symbol marking start of merge conflict
    --merge-conflict-end-symbol: string # Symbol marking end of merge conflict
    --merge-conflict-ours-diff-header-decoration-style: string@delta-style-tokens.token # Decoration for 'ours' conflict diff header
    --merge-conflict-ours-diff-header-style: string@delta-style-tokens.token # Style for 'ours' conflict diff header
    --merge-conflict-theirs-diff-header-decoration-style: string@delta-style-tokens.token # Decoration for 'theirs' conflict diff header
    --merge-conflict-theirs-diff-header-style: string@delta-style-tokens.token # Style for 'theirs' conflict diff header
    --minus-emph-style: string@delta-style-tokens.token # Style for emphasized tokens in removed lines
    --minus-empty-line-marker-style: string@delta-style-tokens.token # Style for empty removed-line marker
    --minus-non-emph-style: string@delta-style-tokens.token # Style for unemphasized parts of removed lines
    --minus-style: string@delta-style-tokens.token # Style for removed lines
    --navigate[=]: bool # Enable n/N file and hunk navigation in pager
    --navigate-regex: string # Custom regex for pager navigation stops
    --no-gitconfig # Ignore settings from git config files
    --pager: string@(script sh) # Pager command used to display output
    --paging: string@$DELTA_AUTO_ALWAYS_NEVER # When to pipe output through a pager
    --parse-ansi # Print incoming ANSI sequences in readable form
    --plus-emph-style: string@delta-style-tokens.token # Style for emphasized tokens in added lines
    --plus-empty-line-marker-style: string@delta-style-tokens.token # Style for empty added-line marker
    --plus-non-emph-style: string@delta-style-tokens.token # Style for unemphasized parts of added lines
    --plus-style: string@delta-style-tokens.token # Style for added lines
    --raw # Emit input unaltered without styling
    --relative-paths # Format file paths relative to current directory
    --rgi-alt-editor: string # Editor opened on Alt+Enter in delta rgi
    --rgi-editor: string # Editor opened on Enter in delta rgi
    --rgi-fzf-opts: string # Extra fzf flags appended in delta rgi
    --rgi-preview-raw # Preview raw markdown in delta rgi
    --rgi-preview-window: string # fzf --preview-window spec for delta rgi
    --right-arrow: string # Arrow string shown for renamed or changed paths
    --show-colors # Demo available named ANSI and CSS colors
    --show-config # Print active values of all delta options
    --show-syntax-themes # Demo diffs across available syntax themes
    --show-themes # Demo diffs across available delta themes
    --side-by-side(-s)[=]: delta-side-by-side # Side-by-side layout or minimum width/hunk mode
    --syntax-theme: string@delta-syntax-themes.name # Syntax-highlighting color theme
    --tabs: int # Tab expansion width in spaces (0 keeps tabs)
    --true-color: string@$DELTA_AUTO_ALWAYS_NEVER # Emit 24-bit true-color ANSI sequences
    --24-bit-color: string@$DELTA_AUTO_ALWAYS_NEVER # Deprecated alias for --true-color
    --whitespace-error-style: string@delta-style-tokens.token # Style for trailing whitespace errors
    --width(-w): delta-width # Decoration width in columns or 'variable'
    --word-diff-regex: string # Regex defining a word for within-line diffs
    --wrap-left-symbol: string # End-of-line marker for left-aligned wraps
    --wrap-max-lines: delta-wrap-max-lines # Max wrap lines per input line or 'unlimited'
    --wrap-right-percent: float # Width percentage threshold for right-aligning wraps
    --wrap-right-prefix-symbol: string # Prefix marker before right-aligned wrapped text
    --wrap-right-symbol: string # End-of-line marker for right-aligned wraps
    --zero-style: string@delta-style-tokens.token # Style for unchanged context lines
    --help(-h) # Print help summary or full manual
    --version(-V) # Print version information
)

# Syntax-highlighting pager for git, diff, blame, and grep output.
@example "Compare files or directories" "delta <path_to_old_file_or_directory> <path_to_new_file_or_directory>"
@example "Compare files or directories, showing the line numbers" "delta -n <path_to_old_file_or_directory> <path_to_new_file_or_directory>"
@example "Compare files or directories, showing the differences side by side" "delta -s <path_to_old_file_or_directory> <path_to_new_file_or_directory>"
@example "Compare files or directories, ignoring any Git configuration settings" "delta --no-gitconfig <path_to_old_file_or_directory> <path_to_new_file_or_directory>"
@example "Compare, rendering commit hashes, file names, and line numbers as hyperlinks, according to the hyperlink spec for terminal emulators" "delta --hyperlinks <path_to_old_file_or_directory> <path_to_new_file_or_directory>"
@example "Display the current settings" "delta --show-config"
export extern delta [
    ...delta-options
    minus_file?: path # Patch file to view, or first file to compare
    plus_file?: path # Second file to compare against minus_file
]

# Syntax-highlight files or stdin with delta themes and line ranges.
export extern "delta cat" [
    --lines*: delta-line-range # 1-based line ranges to print (N, M:N, M:+K)
    --highlight-lines(-H)*: delta-line-range # Line ranges to highlight
    --language(-l): string@delta-languages.name # Explicit language for syntax highlighting
    --file-name: string # Display name for headers and syntax detection
    --color: string@$DELTA_AUTO_ALWAYS_NEVER # When to emit colors and decorations
    --help(-h) # Print help for delta cat
    ...files: path # Files to display (or '-' for stdin)
]

# Run git with color enabled and pipe its output through delta.
export extern "delta git" [
    ...args: string@(argv-of git) # Subcommand and arguments forwarded to git
]

# Run ripgrep with --json and format matches through delta.
export extern "delta rg" [
    ...args: string@(argv-of rg) # Pattern and arguments forwarded to rg
]

# Interactive ripgrep and fzf search browser powered by delta.
export extern "delta rgi" [
    ...args: string # Initial query or ripgrep arguments
]

# Interactive terminal Git client (experimental) using delta as renderer.
export extern "delta tui" [
    --config(-c): path # Custom delta-tui config file
    --log # Write debug log file
    --help(-h) # Print help for delta tui
    --version(-V) # Print version information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
