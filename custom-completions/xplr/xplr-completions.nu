# Completions for xplr v1.2, a hackable TUI file explorer.
# Load with `use xplr-completions.nu *`.

# Common unit ExternalMsg actions accepted by --on-load, -m, and -M.
@refresh once
def xplr-messages []: nothing -> table<value: string, description: string> {
    [
        {value: "ExplorePwd", description: "Explore current working directory synchronously"}
        {value: "ExplorePwdAsync", description: "Explore current working directory asynchronously"}
        {value: "ExploreParentsAsync", description: "Explore working directory and parent directories"}
        {value: "Refresh", description: "Refresh UI state"}
        {value: "ClearScreen", description: "Clear terminal screen"}
        {value: "FocusFirst", description: "Focus first entry"}
        {value: "FocusLast", description: "Focus last entry"}
        {value: "FocusNext", description: "Focus next entry"}
        {value: "FocusPrevious", description: "Focus previous entry"}
        {value: "Enter", description: "Enter focused directory"}
        {value: "Back", description: "Go up to parent directory"}
        {value: "Select", description: "Select focused entry"}
        {value: "SelectAll", description: "Select all visible entries"}
        {value: "UnSelect", description: "Unselect focused entry"}
        {value: "UnSelectAll", description: "Unselect all visible entries"}
        {value: "ToggleSelection", description: "Toggle selection on focused entry"}
        {value: "ClearSelection", description: "Clear all selected entries"}
        {value: "ClearNodeFilters", description: "Remove all active node filters"}
        {value: "ClearNodeSorters", description: "Remove all active node sorters"}
        {value: "PrintResultAndQuit", description: "Print selection or focused path and quit"}
        {value: "PrintPwdAndQuit", description: "Print present working directory and quit"}
        {value: "Quit", description: "Quit xplr without printing output"}
    ]
}

# Target path or `-` to read newline/NUL-delimited paths from stdin.
type xplr-target = ["-" | item: path]

# Hackable, minimal, fast TUI file explorer.
@example "Open a directory" "xplr <path_to_directory>"
@example "Focus on a file" "xplr <path_to_file>"
@example "Focus on a directory" "xplr --force-focus <path_to_directory>"
@example "Open a directory with specific files or directories selected" "xplr <path_to_directory> <path_to_selected_file_or_directory1> <path_to_selected_file_or_directory2>"
export extern xplr [
    --config(-c): path  # Custom Lua configuration file (init.lua)
    --extra-config(-C)*: ...path  # Additional Lua config files loaded after init.lua
    --vroot: directory  # Restrict navigation to virtual root directory
    --on-load*: ...string@xplr-messages.value  # External YAML/JSON messages sent on startup
    --pipe-msg-in(-m): ...string@xplr-messages.value  # Format and append message (FORMAT [ARG]...) to $XPLR_PIPE_MSG_IN
    --print-msg-in(-M): ...string@xplr-messages.value  # Format and print message (FORMAT [ARG]...) safely to stdout
    --force-focus  # Focus first path instead of entering it when it is a directory
    --print-pwd-as-result  # Print final working directory as result on exit
    --read-only  # Enable read-only mode
    --read0  # Read stdin paths (`-`) separated by NUL bytes
    --write0  # Separate printed output paths with NUL bytes
    --null(-0)  # Use NUL byte separator for both stdin (`--read0`) and stdout (`--write0`)
    --version(-V)  # Print version information
    --help(-h)  # Print help information
    ...paths: xplr-target  # Initial path (directory or focused file), extra selected paths, or `-` for stdin
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
