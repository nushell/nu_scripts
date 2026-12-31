# Completions for glow, written in the completion language.
#
# glow renders markdown in the terminal; styles, paging and widths are typed. Original author: DWTW.
# Checked against glow 3.1.

const glow_styles = {
    auto: "Pick dark or light from the terminal background"
    dark: "Dark background"
    light: "Light background"
    notty: "Plain output for non-terminals"
    pink: "Pink accents"
    dracula: "Dracula palette"
    tokyo-night: "Tokyo Night palette"
    ascii: "ASCII only"
}

# What to render: a file or directory, `-` for stdin, a URL, or a GitHub or GitLab repository.
type glow-source = string@["-"]
                 | ["https://" url: text]
                 | ["http://" url: text]
                 | ["github.com/" repo: text]
                 | ["gitlab.com/" repo: text]
                 | path

# Render markdown on the CLI, with pizzazz!
@global [--config]
@example "Render a Markdown file to the terminal" "glow <path_to_file>"
@example "View a Markdown file using a paginator" "glow -p <path_to_file>"
@example "View a file from a URL" "glow <https_example_com_file_md>"
@example "View a GitHub/GitLab README" "glow <github_com_owner_repository>"
export extern glow [
    --all(-a)                 # Show system files and directories (TUI)
    --config: path            # Use this config file
    --images[=]: bool         # Render images when the terminal supports it (default true)
    --image-max-rows: int     # Most terminal rows an image may take (0: no limit)
    --line-numbers(-l)        # Show line numbers (TUI)
    --mouse(-m)               # Scroll with the mouse wheel (TUI)
    (--pager(-p) | --tui(-t))?  # Display with a pager, or in the TUI
    --preserve-new-lines(-n)  # Preserve newlines in the output
    --style(-s): string@$glow_styles | path  # Style name, or a path to a JSON style
    --width(-w): int          # Word-wrap at this width (0: don't wrap)
    source?: glow-source      # Markdown file, directory, URL, or `-` for stdin
]

# Print help or the version.
export extern glow [
    (--help(-h) | --version(-v))  # Show help, or the version
]

# Edit the glow config file.
export extern "glow config" [
    --help(-h)  # Show help for config
]

# Print the man page.
export extern "glow man" [
    --help(-h)  # Show help for man
]

# Generate the autocompletion script for a shell.
export extern "glow completion" [
    --no-descriptions                          # Leave out the descriptions
    --help(-h)                                 # Show help for completion
    shell?: string@[bash fish powershell zsh]  # Target shell
]

# Help about any command.
export extern "glow help" [
    --help(-h)                                     # Show help for help
    command?: string@[completion config help man]  # Command to show help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
