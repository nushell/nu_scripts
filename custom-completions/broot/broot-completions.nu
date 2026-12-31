# Completions for broot (and its br shell wrapper) v1.62.
# Load with `use broot-completions.nu *`.

const BROOT_COLORS = {
    auto: "Use styles and colors on a terminal"
    yes: "Always enable styles and colors"
    no: "Disable styles and colors"
}

const BROOT_INSTALL_STATES = {
    undefined: "Initial state before any installation prompt"
    refused: "Mark br shell function installation as refused"
    installed: "Mark br shell function as installed"
}

const BROOT_SHELLS = {
    bash: "Print br shell function for Bash"
    zsh: "Print br shell function for Zsh"
    fish: "Print br shell function for Fish"
    nushell: "Print br shell function for Nushell"
    powershell: "Print br shell function for PowerShell"
}

# Semicolon-separated list of configuration file paths.
type broot-conf-paths = [first: path (";" rest: path)*]

# Shared launch flags for broot and br.
type broot-flags = (
    --help  # Print help information
    --version  # Print version information
    --conf: broot-conf-paths  # Semicolon-separated config file paths
    (
        --dates(-d)  # Show last modified dates
        | --no-dates(-D)  # Hide last modified dates
    )?
    (
        --only-folders(-f)  # Only show directories
        | --no-only-folders(-F)  # Show directories and files alike
    )?
    --show-root-fs  # Show filesystem information on top
    --max-depth: int  # Limit tree display depth
    --show-git-info(-g)*  # Show git statuses (repeat for status-only filter)
    --no-show-git-info(-G)*  # Reduce git status detail (undoes one -g)
    --git-status  # Only show files with an interesting git status
    (
        --hidden(-h)  # Show hidden files
        | --no-hidden(-H)  # Hide hidden files
    )?
    (
        --git-ignored(-i)  # Show git-ignored files
        | --no-git-ignored(-I)  # Hide git-ignored files
    )?
    (
        --permissions(-p)  # Show file permissions
        | --no-permissions(-P)  # Hide file permissions
    )?
    (
        --sizes(-s)  # Show file and directory sizes
        | --no-sizes(-S)  # Hide sizes
    )?
    (
        --tree  # Show tree hierarchy when allowed by sort mode
        | --no-tree  # Do not show tree hierarchy
    )?
    (
        --sort-by-count  # Sort by file count (one tree level)
        | --sort-by-date  # Sort by modification date (one tree level)
        | --sort-by-size  # Sort by size (one tree level)
        | --sort-by-type  # Sort by type, directories first
        | --sort-by-type-dirs-first  # Sort by type, directories first
        | --sort-by-type-dirs-last  # Sort by type, directories last
        | --no-sort  # Do not sort entries
    )?
    (
        --whale-spotting(-w)  # Sort by size and show hidden and ignored files
        | --no-whale-spotting(-W)  # Disable sorting, hidden files, and git-ignored files
    )?
    (
        --trim-root(-t)  # Trim root level and hide scrollbar
        | --no-trim-root(-T)  # Keep root level untrimmed and show scrollbar
    )?
    --outcmd: path  # File where produced shell command is written
    --verb-output: path  # Output file for :write_output verbs
    --cmd(-c): string  # Semicolon-separated broot commands to run
    --color: string@$BROOT_COLORS  # Style and color mode
    --height: int  # Explicit terminal height in rows
    --install  # Install or reinstall the br shell function
    --set-install-state: string@$BROOT_INSTALL_STATES  # Set br shell installation state
    --print-shell-function: string@$BROOT_SHELLS  # Print br wrapper script for shell
    --listen: string  # Socket name to listen on for remote commands
    --listen-auto  # Listen on a randomly generated socket
    --get-root  # Query current root from remote broot instance
    --write-default-conf: directory  # Write default config files into directory
    --send: string  # Socket name to send commands to
)

# Interactive tree file browser and launcher.
@example "Install or reinstall the `br` shell function" "broot --install"
@example "Start displaying the size of files and directories" "broot -s"
@example "Start sorting by size, showing ignored and hidden files" "broot -w"
@example "Start displaying permissions" "broot -p"
@example "Start displaying directories only" "broot -f"
@example "Start displaying hidden files and directories" "broot -h"
export extern broot [
    ...broot-flags
    root?: path  # Initial root directory or file
]

# Shell wrapper for broot supporting cd and parent-shell commands.
export extern br [
    ...broot-flags
    root?: path  # Initial root directory or file
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
