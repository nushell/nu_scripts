# Completions for television (`tv`), written in the completion language.
#
# television is a fast, portable fuzzy finder; channels come from `tv list-channels`, with the
# --cable-dir and --config-file of the line. Checked against television 0.15.9.

# The channels tv knows (`tv list-channels`).
export def tv-channels [
    --cable-dir: directory  # Look for channels in this directory
    --config-file: path     # Use this configuration file
]: nothing -> list<string> {
    let args = (
        (if $config_file != null { [--config-file $config_file] } else { [] })
        ++ (if $cable_dir != null { [--cable-dir $cable_dir] } else { [] })
    )
    try {
        ^tv ...$args list-channels | complete
        | if $in.exit_code == 0 { $in.stdout | lines | str trim | where $it != '' } else { [] }
    } catch { [] }
}

# The channels, as rows, for the line's --cable-dir and --config-file.
@refresh 5min
def tv-channel-rows [--cable-dir: directory, --config-file: path]: nothing -> table<value: string> {
    tv-channels --cable-dir $cable_dir --config-file $config_file | wrap value
}

const tv_shells = {
    bash: "Bash"
    zsh: "Zsh"
    fish: "fish"
    nu: "Nushell"
    power-shell: "PowerShell"
    cmd: "Windows cmd.exe"
}

# A border style.
type tv-border = string@[none plain rounded thick]

# Padding of a panel: `top=1;left=2;bottom=1;right=2`.
type tv-padding = [side: string@[top left bottom right] "=" cells: int (";" side: string@[top left bottom right] "=" cells: int)*]

# Keybindings: `esc="quit";down="select_next_entry"`.
type tv-keybindings = [key: string "=" action: text (";" key: string "=" action: text)*]

# Preview options, which --no-preview leaves out
type tv-preview-flags = (
    --preview-command(-p): string@(script sh)  # Command that renders the preview of the selected entry
    --preview-header: string                   # Template of the preview's header
    --preview-footer: string                   # Template of the preview's footer
    (
        --cache-preview                        # Keep the preview of each entry
        | --no-cache-preview                   # Run the preview command every time
    )?
    --preview-offset: string                   # Template of the line the preview scrolls to
    (
        --hide-preview                         # Start with the preview hidden
        | --show-preview                       # Start with the preview shown
    )?
    --preview-padding: tv-padding              # Padding of the preview
    --preview-word-wrap                        # Wrap long lines in the preview
    --hide-preview-scrollbar                   # Hide the preview's scrollbar
    --preview-size: int                        # Percentage of the screen the preview takes (1-99)
)

# Source, input, UI, behavior and configuration options
type tv-flags = (
    --source-command(-s): string@(script sh)   # Command that produces the entries instead of a channel
    --ansi                                     # Keep the ANSI colours of the entries
    --no-sort                                  # Keep the entries in the source's order
    --source-display: string                   # Template of how entries are displayed
    --source-output: string                    # Template of what is printed for the selected entry
    --source-entry-delimiter: string           # Character between the entries
    (
        --no-preview                           # Don't show the preview at all
        | ...tv-preview-flags
    )?
    --preview-border: tv-border                # Border of the preview
    --input(-i): string                        # Text the input starts with
    --input-header: string                     # Template of the input's header
    --input-prompt: string                     # Prompt before the input
    --input-position: string@[top bottom]      # Where the input goes
    --input-border: tv-border                  # Border of the input
    --input-padding: tv-padding                # Padding of the input
    (
        --no-status-bar                        # Don't show the status bar at all
        | --hide-status-bar                    # Start with the status bar hidden
        | --show-status-bar                    # Start with the status bar shown
    )?
    --results-border: tv-border                # Border of the results
    --results-padding: tv-padding              # Padding of the results
    --layout: string@[landscape portrait]      # Orientation of the layout
    (
        --no-remote                            # Don't show the channel switcher at all
        | --hide-remote                        # Start with the channel switcher hidden
        | --show-remote                        # Start with the channel switcher shown
    )?
    (
        --no-help-panel                        # Don't show the help panel at all
        | --hide-help-panel                    # Start with the help panel hidden
        | --show-help-panel                    # Start with the help panel shown
    )?
    --ui-scale: int                            # Percentage of the screen the UI takes (10-100)
    (
        --height: int                          # Height when not full screen, in lines (6 or more)
        | --inline                             # Use the space left below the prompt
    )?
    --width: int                               # Width when not full screen, in columns (20 or more)
    --tick-rate(-t): int                       # Updates of the UI per second
    (
        --watch: number                        # Run the source command again every this many seconds
        | --select-1                           # Print the only entry at once, if there is only one
        | --take-1                             # Print the first entry once the source has run
        | --take-1-fast                        # Print the first entry as soon as there is one
    )?
    --exact                                    # Match substrings instead of fuzzy matching
    (
        --typo-resistance                      # Tolerate typos in the query
        | --typos                              # Tolerate typos in the query
    )?
    --keybindings(-k): tv-keybindings          # Keybindings to use instead of the configured ones
    --expect: string                           # Keys that also confirm, printed before the entry
    --config-file: path                        # Use this configuration file
    --cable-dir: directory                     # Look for channels in this directory
    --global-history                           # Share the query history across channels
)

# A fast, portable fuzzy finder.
@example "Open a specific channel" "tv <files_env_git-repos>"
@example "Build a picker from commands (source + preview)" "tv --source-command '<source_command>' --preview-command '<preview_command>' --preview-size <70>"
@example "View tldr pages (you need to update channels first and have `tldr` installed)" "tv tldr"
export extern tv [
    channel?: string@tv-channel-rows.value  # Channel to open
    directory?: directory@cwd               # Directory to start in
    ...tv-flags
]

# A fast, portable fuzzy finder, with the channel guessed from a command line.
export extern tv [
    (--autocomplete-prompt: string)  # Command line to guess the channel from
    ...tv-flags
]

# Print help or the version.
export extern tv [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print version
    )
]

# List the available channels.
export extern "tv list-channels" [
    --help(-h)  # Print help
]

# Print the shell integration of a shell.
export extern "tv init" [
    shell: string@$tv_shells  # Shell to integrate with
    --help(-h)                # Print help
]

# Generate shell completion scripts.
export extern "tv completions" [
    shell: string@$tv_shells  # Shell to generate completions for
    --help(-h)                # Print help
]

# Download the latest channel prototypes into the config directory.
export extern "tv update-channels" [
    --force     # Also replace channels that exist or aren't supported
    --help(-h)  # Print help
]

# Print help for tv or a subcommand.
export extern "tv help" [
    subcommand?: string@[list-channels init completions update-channels help]  # Subcommand to describe
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
