# Completions for Yazi (yazi and ya CLI) v26.9, a blazing fast terminal file manager.
# Load with `use yazi-completions.nu *`.

# Built-in Yazi DDS event kinds for --local-events, --remote-events, ya pub, and ya sub.
@refresh once
def yazi-dds-events []: nothing -> table<value: string, description: string> {
    [
        {value: "cd", description: "Active tab changed working directory"}
        {value: "hover", description: "Hovered file changed"}
        {value: "rename", description: "File or directory renamed"}
        {value: "move", description: "Files moved across directories"}
        {value: "trash", description: "Files moved to system trash"}
        {value: "delete", description: "Files permanently deleted"}
        {value: "bulk", description: "Bulk rename completed"}
        {value: "tab", description: "Active tab switched"}
        {value: "yank", description: "Yank/cut register updated"}
        {value: "duplicate", description: "Entries duplicated"}
        {value: "mount", description: "Mount state changed"}
        {value: "bye", description: "Yazi client instance exiting"}
    ]
}

# Common manager actions for ya emit, ya emit-to, and ya exec.
@refresh once
def yazi-actions []: nothing -> table<value: string, description: string> {
    [
        {value: "arrow", description: "Move cursor by offset or page"}
        {value: "leave", description: "Navigate to parent directory"}
        {value: "enter", description: "Enter hovered directory"}
        {value: "back", description: "Go back in directory history"}
        {value: "forward", description: "Go forward in directory history"}
        {value: "cd", description: "Change active directory"}
        {value: "reveal", description: "Reveal specific file path"}
        {value: "toggle", description: "Toggle selection on entry"}
        {value: "toggle_all", description: "Toggle or set selection on all entries"}
        {value: "visual_mode", description: "Enter visual selection mode"}
        {value: "open", description: "Open selected or hovered files"}
        {value: "yank", description: "Copy or cut selected files"}
        {value: "unyank", description: "Clear yanked files"}
        {value: "paste", description: "Paste yanked files"}
        {value: "link", description: "Symlink yanked files"}
        {value: "remove", description: "Trash or permanently delete files"}
        {value: "create", description: "Create a new file or directory"}
        {value: "rename", description: "Rename hovered or selected files"}
        {value: "copy", description: "Copy file path or name to clipboard"}
        {value: "shell", description: "Run shell command"}
        {value: "hidden", description: "Show, hide, or toggle hidden files"}
        {value: "linemode", description: "Set file list line mode"}
        {value: "search", description: "Search files via fd or rg"}
        {value: "filter", description: "Filter visible entries"}
        {value: "find", description: "Interactive find in current directory"}
        {value: "sort", description: "Change sort method and order"}
        {value: "tab_create", description: "Open a new tab"}
        {value: "tab_close", description: "Close a tab by index"}
        {value: "tab_switch", description: "Switch active tab"}
        {value: "plugin", description: "Invoke a Lua plugin"}
        {value: "close", description: "Close current tab or quit Yazi"}
        {value: "quit", description: "Quit Yazi instance"}
    ]
}

def yazi-package-toml-path []: nothing -> string {
    let custom = ($env.YAZI_CONFIG_HOME? | default "")
    if ($custom | is-not-empty) {
        return ($custom | path expand | path join "package.toml")
    }
    let xdg = ($env.XDG_CONFIG_HOME? | default "")
    if ($xdg | is-not-empty) {
        return ($xdg | path expand | path join "yazi" "package.toml")
    }
    "~/.config/yazi/package.toml" | path expand
}

# Installed Yazi plugins and flavors read from ~/.config/yazi/package.toml.
@refresh --watch [~/.config/yazi/package.toml]
def yazi-installed-packages []: nothing -> table<value: string, description: string> {
    let toml_path = (yazi-package-toml-path)
    if not ($toml_path | path exists) {
        return []
    }
    let doc = (try { open $toml_path } catch { return [] })
    let plugins = (
        $doc.plugin?.deps?
        | default []
        | each {|d|
            let u = ($d.use? | default "")
            let rev = ($d.rev? | default "")
            let desc = if ($rev | is-not-empty) { $"Installed plugin [rev ($rev)]" } else { "Installed plugin" }
            {value: $u, description: $desc}
        }
        | where ($it.value | is-not-empty)
    )
    let flavors = (
        $doc.flavor?.deps?
        | default []
        | each {|d|
            let u = ($d.use? | default "")
            let rev = ($d.rev? | default "")
            let desc = if ($rev | is-not-empty) { $"Installed flavor [rev ($rev)]" } else { "Installed flavor" }
            {value: $u, description: $desc}
        }
        | where ($it.value | is-not-empty)
    )
    $plugins | append $flavors
}

# Yazi package identifier in `owner/repo` or `owner/repo:subpkg` form.
type yazi-pkg-id = [owner: string "/" repo: string (":" child: string)?]

# Shared message body flags for `ya pub` and `ya pub-to`.
type ya-pub-flags = (
    (
        --str: string  # Send message with a string payload
        | --json: string  # Send message with a raw JSON payload
        | --list: ...string  # Send message with a list of string items
    )?
    --help(-h)  # Print help information
)

# Blazing fast terminal file manager written in Rust, based on async I/O.
@example "Print debug information" "yazi --debug"
@example "Write the current working directory on exit to the file" "yazi --cwd-file <path_to_cwd_file>"
@example "Clear the cache directory" "yazi --clear-cache"
export extern yazi [
    --cwd-file: path  # Write final current working directory on exit to file
    --chooser-file: path  # Write selected file paths on open to file
    --clear-cache  # Clear Yazi preview and temporary cache directory
    --client-id: int  # Use an explicit globally unique numeric client ID
    --local-events: list<string@yazi-dds-events.value>  # Comma-separated local DDS events to report to stdout
    --remote-events: list<string@yazi-dds-events.value>  # Comma-separated remote DDS events to report to stdout
    --debug  # Print debug environment and diagnostic information
    --version(-V)  # Print version information
    --help(-h)  # Print help information
    ...entries: path  # Initial directory or file entries (up to 9 tabs)
]

# Companion CLI for Yazi DDS messaging, remote control, and package management.
export extern ya [
    --version(-V)  # Print version information
    --help(-h)  # Print help information
]

# Emit an action to be executed by the current Yazi instance.
@options-first
@example "Emit a command to be executed by the current instance" "ya emit <command> <arguments>"
export extern "ya emit" [
    --help(-h)  # Print help information
    name: string@yazi-actions.value  # Manager action name
    ...args: string  # Action positional and flag arguments
]

# Emit an action to be executed by a specific Yazi instance ID.
@options-first
@example "Emit commands to a specific remote instance" "ya emit-to <receiver> <command> <arguments>"
export extern "ya emit-to" [
    --help(-h)  # Print help information
    receiver: int  # Target Yazi client ID
    name: string@yazi-actions.value  # Manager action name
    ...args: string  # Action positional and flag arguments
]

# Execute an action on the current Yazi instance and print its result.
@options-first
export extern "ya exec" [
    --help(-h)  # Print help information
    name: string@yazi-actions.value  # Manager action name
    ...args: string  # Action positional and flag arguments
]

# Manage Yazi plugins and flavors declared in package.toml.
export extern "ya pkg" [
    --help(-h)  # Print help information
]

# Add one or more Yazi plugins or flavors (`owner/repo` or `owner/repo:name`).
@example "Add a package" "ya pkg add <package>"
export extern "ya pkg add" [
    --help(-h)  # Print help information
    pkg: yazi-pkg-id  # Package repository spec (`owner/repo[:child]`)
    ...pkgs: yazi-pkg-id  # Additional package repository specs
]

# Delete one or more installed Yazi plugins or flavors.
@example "Delete a package" "ya pkg delete <package>"
export extern "ya pkg delete" [
    --discard  # Discard local modifications in package directories while deleting
    --help(-h)  # Print help information
    pkg: string@yazi-installed-packages.value  # Installed package to delete
    ...pkgs: string@yazi-installed-packages.value  # Additional installed packages to delete
]

# Install all plugins and flavors locked in package.toml.
export extern "ya pkg install" [
    --discard  # Discard local modifications in package directories while installing
    --help(-h)  # Print help information
]

# List all plugins and flavors declared in package.toml.
export extern "ya pkg list" [
    --help(-h)  # Print help information
]

# Upgrade installed plugins and flavors (or all packages when none are specified).
export extern "ya pkg upgrade" [
    --discard  # Discard local modifications in package directories while upgrading
    --help(-h)  # Print help information
    ...pkgs: string@yazi-installed-packages.value  # Specific installed packages to upgrade
]

# Publish a DDS message to the current Yazi instance.
@example "Publish a message to the current instance with string body" "ya pub --str <string_message>"
export extern "ya pub" [
    kind: string@yazi-dds-events.value  # DDS message kind
    ...ya-pub-flags
]

# Publish a DDS message to a target Yazi instance ID (0 broadcasts to all).
export extern "ya pub-to" [
    receiver: int  # Target Yazi client ID (0 for broadcast)
    kind: string@yazi-dds-events.value  # DDS message kind
    ...ya-pub-flags
]

# Subscribe to comma-separated DDS message kinds from remote Yazi instances.
@example "Subscribe to a specific kind of message from a remote instance" "ya sub <message_kind>"
export extern "ya sub" [
    --help(-h)  # Print help information
    kinds: list<string@yazi-dds-events.value>  # Comma-separated DDS message kinds
]

# Manage Yazi preview cache directory.
export extern "ya cache" [
    --help(-h)  # Print help information
]

# Clear the Yazi preview cache directory.
export extern "ya cache clear" [
    --help(-h)  # Print help information
]

# Print Yazi environment, terminal, and configuration diagnostics.
export extern "ya env" [
    --help(-h)  # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
