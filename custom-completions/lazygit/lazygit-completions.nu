# Completions for lazygit (terminal UI for Git), in the completion language.
# Load with `use custom-completions/lazygit/lazygit-completions.nu *`.

const LAZYGIT_PANELS = {
    status: "Focus working-tree status and files panel"
    branch: "Focus local and remote branches panel"
    log: "Focus commit log panel"
    stash: "Focus stash entries panel"
}

const LAZYGIT_SCREEN_MODES = {
    normal: "Default split panel layout"
    half: "Half-screen focused panel"
    full: "Full-screen focused panel"
}

# Terminal UI for Git commands (`lazygit`).
@at-most-one [--path --work-tree]
@at-most-one [--path --git-dir]
@example "Open Lazygit for a specific Git repository" "lazygit -p <path_to_repository>"
@example "Start Lazygit with focus on a specific panel" "lazygit <status_branch_log_stash>"
@example "Print the default Lazygit configuration" "lazygit -c"
@example "Tail the Lazygit logs (useful with debug mode in another terminal)" "lazygit -l"
@example "Run Lazygit in debug mode" "lazygit -d"
@example "Print the configuration directory" "lazygit -cd"
export extern lazygit [
    --path(-p): directory@cwd # Path of git repository to open
    --filter(-f): path # Filter commits, reflog, and stash by path
    --git-dir(-g): directory # Git repository metadata directory (.git)
    --work-tree(-w): directory # Git working tree directory
    --config(-c) # Print default YAML configuration and exit
    (
        --print-config-dir # Print lazygit configuration directory
        | -cd # Print lazygit configuration directory
    )?
    (
        --use-config-dir: directory # Override configuration directory
        | -ucd: directory # Override configuration directory
    )?
    (
        --use-config-file: list<path> # Comma-separated custom config file(s)
        | -ucf: list<path> # Comma-separated custom config file(s)
    )?
    --base-config-file: list<path> # Comma-separated base config file(s)
    --override-config-file: list<path> # Comma-separated overriding config file(s)
    (
        --screen-mode: string@$LAZYGIT_SCREEN_MODES # Initial focused panel size mode
        | -sm: string@$LAZYGIT_SCREEN_MODES # Initial focused panel size mode
    )?
    --debug(-d) # Run in debug mode with logging enabled
    --logs(-l) # Tail lazygit debug logs
    --profile # Start pprof HTTP profiler on port 6060
    --version(-v) # Print build and git version information
    --help(-h) # Print help message
    git_arg?: string@$LAZYGIT_PANELS # Initial Git panel to focus on startup
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
