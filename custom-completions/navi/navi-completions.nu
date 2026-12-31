# Completions for `navi` (interactive cheatsheet tool for the command line),
# written in the completion language.
#
# Load with `use navi-completions.nu *`.

const NAVI_FINDERS = {
    fzf: "Use fzf as the interactive fuzzy finder (default)"
    skim: "Use skim (`sk`) as the interactive fuzzy finder"
}

const NAVI_FUNCS = {
    "url::open": "Open one or more URLs in the system browser"
    welcome: "Display the built-in interactive welcome cheatsheet"
    "widget::last_command": "Extract the last pipeline command from stdin for shell widgets"
    "map::expand": "Quote and join multi-line selections onto one space-separated line"
    temp: "Run internal cheatsheet parser debug routine"
}

const NAVI_SHELLS = {
    bash: "Output Bash keybinding widget script (default)"
    zsh: "Output Zsh keybinding widget script"
    fish: "Output Fish keybinding widget script"
    elvish: "Output Elvish keybinding widget script"
    nushell: "Output Nushell keybinding widget script"
    powershell: "Output PowerShell keybinding widget script"
}

const NAVI_FEATURED_REPOS = {
    "denisidoro/cheats": "Official community cheatsheet collection"
    "denisidoro/navi-tldr-pages": "tldr-pages converted to navi `.cheat` format"
}

# Colon-separated list of directories containing `.cheat` files (`dir1:dir2:...`).
type navi-cheat-paths = [dir: directory (":" more: directory)*]

# An interactive cheatsheet tool for the command-line and application launchers.
@at-most-one [--tldr --cheatsh]
@example "Print a command from the cheatsheet without executing it" "navi --print"
@example "Autoselect and execute the snippet that best matches a query" "navi -q '<query>' --best-match"
export extern navi [
    --help(-h)                              # Print help information
    --version(-V)                           # Print version information
    --path(-p): navi-cheat-paths            # Colon-separated list of directories containing `.cheat` files
    --print                                 # Print the selected snippet to stdout instead of executing it
    --best-match(-b)                        # Automatically select the single snippet best matching `--query`
    --prevent-interpolation                 # Output raw `<variable>` placeholders without prompting
    --tldr: string                          # Query cheatsheets from tldr-pages for this command
    --cheatsh: string                       # Query cheatsheets from cheat.sh for this topic
    --tag-rules: string                     # Comma-separated tag filter rules (prefix `!` to exclude, e.g. `git,!checkout`)
    --query(-q): string                     # Pre-populate the fuzzy finder search input
    --fzf-overrides: string                 # Extra CLI options passed to fzf/skim during snippet selection
    --fzf-overrides-var: string             # Extra CLI options passed to fzf/skim during variable selection
    --finder: string@$NAVI_FINDERS          # Fuzzy finder application (`fzf` or `skim`)
    --delimiter(-D): string                 # Column delimiter regex for parsing variable values
]

# Invoke built-in helper functions used inside `.cheat` files and shell widgets.
@example "Browse the cheatsheet for `navi` itself" "navi fn welcome"
@example "See all open pull requests of a user on Github" "navi fn url::open 'https://github.com/pulls?&q=author:<user>+is:open+is:pr'"
export extern "navi fn" [
    --help(-h)                              # Print help for fn
    func: string@$NAVI_FUNCS                # Internal helper function name
    ...args: string                         # Arguments forwarded to the helper function
]

# Manage imported git cheatsheet repositories.
export extern "navi repo" [
    --help(-h)                              # Print help for repo
]

# Clone and import `.cheat` files from a Git repository or `user/repo` slug.
export extern "navi repo add" [
    --help(-h)                                      # Print help for repo add
    uri: string@$NAVI_FEATURED_REPOS | string       # Git repository URL or GitHub `user/repo` shorthand
]

# Browse and import featured community cheatsheet repositories.
export extern "navi repo browse" [
    --help(-h)                              # Print help for repo browse
]

# Render a formatted fzf preview pane for a candidate snippet line (internal).
export extern "navi preview" [
    --help(-h)                              # Print help for preview
    line: string                            # Serialized candidate line from finder
]

# Render a formatted fzf preview pane during variable interpolation (internal).
export extern "navi preview-var" [
    --help(-h)                              # Print help for preview-var
    selection: string                       # Currently highlighted suggestion line
    query: string                           # Current variable query string
    variable: string                        # Variable name being populated
]

# Render a variable preview reading EOF-delimited fields from stdin (internal).
export extern "navi preview-var-stdin" [
    --help(-h)                              # Print help for preview-var-stdin
]

# Print shell integration widget source code for interactive Ctrl-G keybindings.
@example "Output shell widget source code (It automatically detects your shell if possible, but can also be specified manually)" "navi widget <shell>"
export extern "navi widget" [
    --help(-h)                              # Print help for widget
    shell?: string@$NAVI_SHELLS             # Target shell
]

# Display default configuration/cheatsheet paths or example files.
export extern "navi info" [
    --help(-h)                              # Print help for info
]

# Print a sample `.cheat` cheatsheet file.
export extern "navi info cheats-example" [
    --help(-h)                              # Print help for cheats-example
]

# Print a sample `config.yaml` configuration file.
export extern "navi info config-example" [
    --help(-h)                              # Print help for config-example
]

# Print the default cheatsheets directory path (deprecated alias for `default-cheats-path`).
export extern "navi info cheats-path" [
    --help(-h)                              # Print help for cheats-path
]

# Print the default configuration file path (deprecated alias for `default-config-path`).
export extern "navi info config-path" [
    --help(-h)                              # Print help for config-path
]

# Print the default cheatsheets directory path.
export extern "navi info default-cheats-path" [
    --help(-h)                              # Print help for default-cheats-path
]

# Print the default `config.yaml` path.
export extern "navi info default-config-path" [
    --help(-h)                              # Print help for default-config-path
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
