# Completions for Zed (`zed`), a high-performance multiplayer code editor.

const zed_shells = {
    bash: "Generate Bash completions"
    elvish: "Generate Elvish completions"
    fish: "Generate Fish completions"
    nushell: "Generate Nushell completions"
    powershell: "Generate PowerShell completions"
    zsh: "Generate Zsh completions"
}

# File, directory, or URL with optional 1-based `:line[:column]` coordinates
type zed-path-location = [path: path (":" line: int (":" column: int)?)?]

# Optional `user@` prefix followed by a WSL distribution name
type zed-wsl-target = [(user: string@users "@")? distro: string]

# Open files, projects, or diffs in the Zed code editor
@example "Open specific paths in Zed" "zed <path_to_file_or_directory1> <path_to_file_or_directory2>"
@example "Open a path in foreground and display logs" "zed <path_to_project> --foreground"
@example "Open a path in new window" "zed <path_to_project> -n"
@example "Open a file at the given line number and column" "zed <path_to_file>:<line_number>:<column_number>"
@example "Open a diff tab in Zed for two versions of a file" "zed --diff <path_to_old_file> <path_to_new_file>"
export extern zed [
    --wait(-w)                                                    # Wait for opened paths or window to close
    --add(-a)                                                     # Add files to currently open workspace
    --new(-n)                                                     # Open paths in a new workspace window
    --reuse(-r)                                                   # Reuse existing window, replacing workspace
    --existing(-e)                                                # Open paths in an existing Zed window
    --classic                                                     # New window for folders, reuse for files
    --user-data-dir: directory                                    # Custom directory for user data and extensions
    --version(-v)                                                 # Print Zed version and app path
    --foreground                                                  # Run in foreground and display all logs
    --zed: path                                                   # Custom path to Zed.app or zed binary
    --dev-server-token: string                                    # Run Zed in dev-server mode with token
    --wsl: zed-wsl-target                                         # Open paths via WSL user@distro target
    --system-specs                                                # Print system hardware and OS specifications
    --debug-state                                                 # Print JSON snapshot of running GPUI state
    --dev-container                                               # Open project inside its dev container
    --diff*: (old_path: zed-path-location, new_path: zed-path-location) # Diff pair of file or folder paths
    --completions: string@$zed_shells                             # Generate shell completions for given shell
    --uninstall                                                   # Uninstall Zed from the user system
    --askpass: string                                             # Internal SSH/Git askpass socket helper
    --help(-h)                                                    # Print help information and exit
    --
    ...paths: zed-path-location                                   # Paths or URLs to open (path[:line[:col]] or -)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
