# Completions for television (`tv`), written in the completion language.
#
# television is a fast, portable fuzzy finder; channels come from `tv list-channels`.

# The channels tv knows (`tv list-channels`).
@refresh 5min
export def tv-channels []: nothing -> list<string> {
    try {
        ^tv list-channels | complete
        | if $in.exit_code == 0 { $in.stdout | lines | str trim | where $it != '' } else { [] }
    } catch { [] }
}

const tv_shells = [
    [value description];
    [bash "Bash"]
    [zsh "Zsh"]
    [fish "fish"]
    [nu "Nushell"]
    [powershell "PowerShell"]
    [cmd "Windows cmd.exe"]
]

# A fast, portable fuzzy finder.
export extern tv [
    channel?: string@tv-channels  # Channel to open
    --preview(-p): string         # Command that renders the preview of the selected entry
    --source-command(-s): string  # Command that produces the entries instead of a channel
    --preview-command: string     # Command that produces the preview of the selected entry
    --preview-size: int           # Percentage of the screen the preview takes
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

# Initialize shell integration.
export extern "tv init" [
    shell?: string@$tv_shells  # Shell to integrate with
    --help(-h)                 # Print help
]

# Generate shell completion scripts.
export extern "tv completions" [
    shell: string@[bash zsh fish nu powershell elvish]  # Shell to generate completions for
    --help(-h)                                          # Print help
]

# Download the latest channel prototypes into the config directory.
export extern "tv update-channels" [
    --help(-h)  # Print help
]

# Print help for tv or a subcommand.
export extern "tv help" [
    subcommand?: string@[list-channels init completions update-channels help]  # Subcommand to describe
]
