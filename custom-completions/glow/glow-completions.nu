# Completions for glow, written in the completion language.
#
# glow renders markdown in the terminal; styles, paging and widths are typed. Original author: DWTW.

const glow_styles = [
    [value description];
    [auto "Pick dark or light from the terminal background"]
    [dark "Dark background"]
    [light "Light background"]
    [notty "Plain output for non-terminals"]
    [pink "Pink accents"]
    [dracula "Dracula palette"]
    [tokyo-night "Tokyo Night palette"]
    [ascii "ASCII only"]
]

# Render markdown on the CLI, with pizzazz!
export extern glow [
    --all(-a)                         # Show system files and directories (TUI)
    --config: path                    # Use this config file
    --local(-l)                       # Show local files only
    --line-numbers(-n)                # Show line numbers (TUI)
    (--pager(-p) | --tui(-t))?        # Display with a pager, or in the TUI
    --preserve-new-lines              # Preserve newlines in the output
    --style(-s): string@$glow_styles  # Style name, or a path to a JSON style
    --width(-w): int                  # Word-wrap at this width
    source?: path                     # Markdown file, directory, URL, or `-` for stdin
]

# Print help or the version.
export extern glow [
    (--help(-h) | --version(-v))  # Show help, or the version
]

# Edit the glow config file.
export extern "glow config" [
    --config: path  # Use this config file
    --help(-h)      # Show help for config
]

# Help about any command.
export extern "glow help" [
    --config: path                                   # Use this config file
    --help(-h)                                       # Show help for help
    command?: string@[completion config help stash]  # Command to show help for
]

# Generate the autocompletion script for a shell.
export extern "glow completion" [
    --help(-h)                                 # Show help for completion
    shell?: string@[bash fish powershell zsh]  # Target shell
]

# Stash a markdown document.
export extern "glow stash" [
    --config: path  # Use this config file
    --help(-h)      # Show help for stash
    --memo: string  # Memo or note for the stash
    file?: path     # Markdown file to stash
]
