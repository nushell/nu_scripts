# Completions for AeroSpace (`aerospace`), the i3-like tiling window manager for macOS, in the
# completion language. Windows, workspaces, monitors and apps come from its `--json` output.
# Load with `use aerospace-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Run aerospace quietly and parse its JSON output; nothing when it is missing or not running.
def aerospace-json [args: list<string>]: nothing -> list<any> {
    try {
        let r = ^aerospace ...$args --json | complete
        if $r.exit_code == 0 { $r.stdout | from json } else { [] }
    } catch { [] }
}

# Run aerospace quietly: its output lines, or none.
def aerospace-lines [args: list<string>]: nothing -> list<string> {
    try {
        let r = ^aerospace ...$args | complete
        if $r.exit_code == 0 { $r.stdout | lines | where $it != "" } else { [] }
    } catch { [] }
}

# The config files aerospace reads.
const AEROSPACE_CONFIGS = [~/.aerospace.toml ~/.config/aerospace/aerospace.toml]

# Every window, with its app, title and workspace.
@refresh 2sec
export def aerospace-windows []: nothing -> table<window_id: string, description: string, app: string, title: string> {
    aerospace-json [list-windows --all --format '%{window-id}%{app-name}%{window-title}%{workspace}']
    | each {|w| {
        window_id: ($w.window-id | into string)
        description: $"($w.app-name): ($w.window-title) [($w.workspace? | default '')]"
        app: $w.app-name
        title: $w.window-title
    } }
}

# Every workspace, with its monitor and whether it is visible.
@refresh 5sec
export def aerospace-workspaces []: nothing -> table<workspace: string, description: string> {
    aerospace-json [list-workspaces --all --format '%{workspace}%{monitor-name}%{workspace-is-visible}']
    | each {|w| {
        workspace: ($w.workspace | into string)
        description: ([($w.monitor-name? | default "") (if ($w.workspace-is-visible? | default false) { "(visible)" } else { "" })] | where $it != "" | str join " ")
    } }
}

# Workspace names plus the relative targets `workspace` / `move-node-to-workspace` accept.
@refresh 5sec
export def aerospace-workspace-targets []: nothing -> table<workspace: string, description: string> {
    [[workspace description]; [next "Next workspace"] [prev "Previous workspace"]] ++ (aerospace-workspaces)
}

# Monitors by id and name, after the directions and relative targets a monitor argument accepts.
@refresh 30sec
export def aerospace-monitors []: nothing -> table<monitor: string, description: string> {
    let fixed = [[monitor description];
        [left "Monitor to the left"] [down "Monitor below"] [up "Monitor above"] [right "Monitor to the right"]
        [next "Next monitor"] [prev "Previous monitor"] [main "The main monitor"] [secondary "The non-main monitor"]
        [all "Every monitor"] [focused "The focused monitor"] [mouse "The monitor with the mouse"]
    ]
    let monitors = aerospace-json [list-monitors --format '%{monitor-id}%{monitor-name}%{monitor-is-main}']
    $fixed
    ++ ($monitors | each {|m| {monitor: ($m.monitor-id | into string), description: ($m.monitor-name + (if ($m.monitor-is-main? | default false) { " (main)" } else { "" }))} })
    ++ ($monitors | each {|m| {monitor: $m.monitor-name, description: $"monitor ($m.monitor-id)"} })
}

# Running apps that may have a user interface.
@refresh 5sec
export def aerospace-apps []: nothing -> table<bundle_id: string, description: string, pid: string> {
    aerospace-json [list-apps]
    | each {|a| {bundle_id: ($a.app-bundle-id? | default ""), description: $a.app-name, pid: ($a.app-pid | into string)} }
    | where bundle_id != ""
}

# Binding modes of the config.
@refresh --watch $AEROSPACE_CONFIGS
export def aerospace-modes []: nothing -> list<string> {
    aerospace-lines [list-modes]
}

# Every config key, for `config --get`.
@refresh --watch $AEROSPACE_CONFIGS
export def aerospace-config-keys []: nothing -> list<string> {
    aerospace-lines [config --all-keys]
}

# The key bindings of a mode (`--mode`, default `main`), with the commands they run.
@refresh --watch $AEROSPACE_CONFIGS
export def aerospace-bindings [
    --mode: string  # The binding mode (bound from the line)
]: nothing -> table<binding: string, description: string> {
    let mode = $mode | default main
    try {
        let r = ^aerospace config --get $"mode.($mode).binding" --json | complete
        if $r.exit_code != 0 { return [] }
        $r.stdout | from json | transpose binding description
        | update description {|b| if ($b.description | describe) =~ '^list' { $b.description | str join "; " } else { $b.description | into string } }
    } catch { [] }
}

# The variables of a `--format` string, `%{name}`.
const AEROSPACE_FORMAT_VARS = {
    window-id: "Window id"
    window-title: "Window title"
    window-is-fullscreen: "Whether the window is fullscreen"
    window-layout: "Layout of the window's parent container"
    app-bundle-id: "Application bundle id"
    app-name: "Application name"
    app-pid: "Application process id"
    app-exec-path: "Application executable path"
    app-bundle-path: "Application bundle path"
    workspace: "Workspace name"
    workspace-is-focused: "Whether the workspace is focused"
    workspace-is-visible: "Whether the workspace is visible"
    workspace-root-container-layout: "Layout of the workspace's root container"
    monitor-id: "Monitor sequence number"
    monitor-appkit-nsscreen-screens-id: "Monitor index in NSScreen.screens"
    monitor-name: "Monitor name"
    monitor-is-main: "Whether the monitor is the main one"
    right-padding: "Pad the line so columns align"
    newline: "A newline"
    tab: "A tab"
}

# A `--format` string such as `%{window-id} | %{app-name}`.
type aerospace-format = [(text | "%{" var: string@$AEROSPACE_FORMAT_VARS "}")*]

const AEROSPACE_DIRECTIONS = [left down up right]

const AEROSPACE_MOUSE_POSITIONS = {
    monitor-lazy-center: "Center of the focused monitor, unless the mouse is already on it"
    monitor-force-center: "Center of the focused monitor"
    window-lazy-center: "Center of the focused window, unless the mouse is already on it"
    window-force-center: "Center of the focused window"
}

# --- aerospace ------------------------------------------------------------------------------------

# Print help or the version instead of running a command.
export extern aerospace [
    (
        --help(-h)  # Print help
        | --version(-v)  # Print the current version
    )
]

# AeroSpace, an i3-like tiling window manager for macOS.
export extern aerospace []

# --- Commands -------------------------------------------------------------------------------------

# Balance sizes of all windows in the current workspace
export extern "aerospace balance-sizes" [
    --workspace: string@aerospace-workspaces  # Act on this workspace instead of the focused one
    --help(-h)  # Print help
]

# Close the focused window
export extern "aerospace close" [
    --quit-if-last-window  # Quit the app instead of closing it if this is its last window
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# On the focused workspace, close all windows but the current one
export extern "aerospace close-all-windows-but-current" [
    --quit-if-last-window  # Quit the apps instead of closing them if it is their last window
    --help(-h)  # Print help
]

# Query AeroSpace config options
export extern "aerospace config" [
    (
        --get: string@aerospace-config-keys  # Print the value of this key
        | --major-keys  # Print the major keys
        | --all-keys  # Print all keys, recursively
        | --config-path  # Print the absolute path of the loaded config
    )?
    --json  # Print the value of --get as JSON
    --keys  # Print the keys of the --get value, if it is a table
    --help(-h)  # Print help
]

# Interactive command to record Accessibility API debug information for bug reports
export extern "aerospace debug-windows" [
    --window-id: string@aerospace-windows.window_id  # Print this window's debug information right away (non-interactive)
    --help(-h)  # Print help
]

# Temporarily disable window management
export extern "aerospace enable" [
    state: string@[toggle on off]  # Turn window management on, off, or toggle it
    --fail-if-noop  # Exit with non-zero code if the state is already the requested one
    --help(-h)  # Print help
]

# Run /bin/bash -c '<bash-script>' without waiting for it; its output and exit code are ignored
export extern "aerospace exec-and-forget" [
    ...command: string@command  # Shell command to run with /bin/bash -c
]

# Flatten the tree of the focused workspace
export extern "aerospace flatten-workspace-tree" [
    --workspace: string@aerospace-workspaces  # Act on this workspace instead of the focused one
    --help(-h)  # Print help
]

# Focus a window: the nearest one in a direction, or one by id or tree index
@example "Focus a window in a direction" "aerospace focus <left_down_up_right>"
export extern "aerospace focus" [
    --ignore-floating  # Don't consider floating windows when looking for the nearest one
    --boundaries: string@[workspace all-monitors-outer-frame]  # Where the search for a window in the direction stops
    --boundaries-action: string@[stop fail wrap-around-the-workspace wrap-around-all-monitors]  # What to do at the boundary
    (
        --window-id: string@aerospace-windows.window_id  # Focus this window
        | --dfs-index: int  # Focus the window at this depth-first index of the workspace tree
        | direction: string@$AEROSPACE_DIRECTIONS  # Focus the nearest window in this direction
    )
    --help(-h)  # Print help
]

# Switch back and forth between the current and the previously focused window or empty workspace
export extern "aerospace focus-back-and-forth" [
    --help(-h)  # Print help
]

# Focus a monitor by relative direction, by order, or by name pattern
export extern "aerospace focus-monitor" [
    target: string@aerospace-monitors.monitor  # The monitor to focus
    --wrap-around  # Jump between the first and last monitors with next/prev
    --help(-h)  # Print help
]

# Toggle the fullscreen mode for the focused window
export extern "aerospace fullscreen" [
    state?: string@[on off]  # Turn fullscreen on or off [default: toggle]
    --no-outer-gaps  # Remove the outer gaps when in fullscreen mode
    --fail-if-noop  # Exit with non-zero code if the window is already in the requested state
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Put the focused window and the nearest node in a direction under a common parent container
export extern "aerospace join-with" [
    direction: string@$AEROSPACE_DIRECTIONS  # Where the node to join is
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Change the layout of the focused window (cycle through several to toggle)
@example "Change the focused window's layout" "aerospace layout <tiling_floating>"
export extern "aerospace layout" [
    ...layouts: string@[h_tiles v_tiles h_accordion v_accordion tiles accordion horizontal vertical tiling floating]  # Layouts to switch between
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Print the running applications that appear in the Dock and may have a user interface
@at-most-one [--count --format]
@at-most-one [--count --json]
export extern "aerospace list-apps" [
    --[no-]macos-native-hidden  # Only print the hidden applications (or, negated, the others)
    --format: aerospace-format  # Output format, e.g. '%{app-pid} | %{app-name}'
    --count  # Print only the number of apps
    --json  # Print JSON (the fields --format names, if given)
    --help(-h)  # Print help
]

# List the environment variables that exec-* commands and callbacks are run with
export extern "aerospace list-exec-env-vars" [
    --help(-h)  # Print help
]

# Print the binding modes of the config
export extern "aerospace list-modes" [
    --current  # Only print the active mode
    --count  # Print only the number of modes
    --json  # Print JSON
    --help(-h)  # Print help
]

# Print the monitors that satisfy the conditions
@at-most-one [--count --format]
@at-most-one [--count --json]
export extern "aerospace list-monitors" [
    --[no-]focused  # Only print the focused monitor (or, negated, the others)
    --[no-]mouse  # Only print the monitor with the mouse (or, negated, the others)
    --format: aerospace-format  # Output format, e.g. '%{monitor-id} | %{monitor-name}'
    --count  # Print only the number of monitors
    --json  # Print JSON (the fields --format names, if given)
    --help(-h)  # Print help
]

# Print the windows that satisfy the conditions
@at-most-one [--count --format]
@at-most-one [--count --json]
@example "List all windows" "aerospace list-windows --all"
export extern "aerospace list-windows" [
    (
        --all  # All windows (alias for --monitor all)
        | --focused  # The focused window (an error if no window has focus)
        | --workspace: list<string@aerospace-workspace-targets.workspace>  # Windows on these workspaces (also focused, visible)
        | --monitor: list<string@aerospace-monitors.monitor>  # Windows on these monitors
    )
    --pid: int@processes  # Only the windows of the application with this pid
    --app-bundle-id: string@aerospace-apps.bundle_id  # Only the windows of the application with this bundle id
    --format: aerospace-format  # Output format, e.g. '%{window-id} | %{app-name}'
    --count  # Print only the number of windows
    --json  # Print JSON (the fields --format names, if given)
    --help(-h)  # Print help
]

# Print the workspaces that satisfy the conditions
@at-most-one [--count --format]
@at-most-one [--count --json]
@example "List all workspaces" "aerospace list-workspaces --all"
export extern "aerospace list-workspaces" [
    (
        --all  # All workspaces (alias for --monitor all)
        | --focused  # The focused workspace (alias for --monitor focused --visible)
        | --monitor: list<string@aerospace-monitors.monitor>  # Workspaces on these monitors
    )
    --[no-]visible  # Only the visible workspaces (or, negated, the others)
    --[no-]empty  # Only the empty workspaces (or, negated, the others)
    --format: aerospace-format  # Output format, e.g. '%{workspace} | %{monitor-name}'
    --count  # Print only the number of workspaces
    --json  # Print JSON (the fields --format names, if given)
    --help(-h)  # Print help
]

# Toggle macOS native fullscreen for the focused window
export extern "aerospace macos-native-fullscreen" [
    state?: string@[on off]  # Turn fullscreen on or off [default: toggle]
    --fail-if-noop  # Exit with non-zero code if the window is already in the requested state
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Minimize the focused window
export extern "aerospace macos-native-minimize" [
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Activate a binding mode
export extern "aerospace mode" [
    mode: string@aerospace-modes  # The binding mode to activate
    --help(-h)  # Print help
]

# Move the focused window in a direction
@example "Move the focused window in a direction" "aerospace move <left_down_up_right>"
export extern "aerospace move" [
    direction: string@$AEROSPACE_DIRECTIONS  # Where to move the window
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Move the mouse to the requested position
export extern "aerospace move-mouse" [
    position: string@$AEROSPACE_MOUSE_POSITIONS  # Where to move the mouse
    --fail-if-noop  # Exit with non-zero code if the mouse is already there
    --help(-h)  # Print help
]

# Move a window to a monitor targeted by relative direction, by order, or by name pattern
export extern "aerospace move-node-to-monitor" [
    target: string@aerospace-monitors.monitor  # The monitor to move the window to
    --wrap-around  # Jump between the first and last monitors with next/prev
    --fail-if-noop  # Exit with non-zero code if the window is already on that monitor
    --focus-follows-window  # Focus the window after moving it
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Move the focused window to a workspace
@example "Move the focused window to a workspace" "aerospace move-node-to-workspace <workspace>"
export extern "aerospace move-node-to-workspace" [
    workspace: string@aerospace-workspace-targets  # The workspace to move the window to
    --wrap-around  # Jump between the first and last workspaces with next/prev
    --fail-if-noop  # Exit with non-zero code if the window is already on that workspace
    --focus-follows-window  # Focus the window after moving it
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Move a workspace to a monitor targeted by relative direction, by order, or by name pattern
export extern "aerospace move-workspace-to-monitor" [
    target: string@aerospace-monitors.monitor  # The monitor to move the workspace to
    --wrap-around  # Jump between the first and last monitors with next/prev
    --workspace: string@aerospace-workspaces  # Act on this workspace instead of the focused one
    --help(-h)  # Print help
]

# Reload the config
export extern "aerospace reload-config" [
    --no-gui  # Report errors on stdout only, without a window
    --dry-run  # Validate the config and show any errors, without reloading it
    --help(-h)  # Print help
]

# Resize the focused window
export extern "aerospace resize" [
    dimension: string@[smart smart-opposite width height]  # Which dimension to resize
    amount: string  # A size, or +N / -N to grow or shrink by
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Split the focused window (i3 compatibility; prefer join-with)
export extern "aerospace split" [
    orientation: string@[horizontal vertical opposite]  # How to split
    --window-id: string@aerospace-windows.window_id  # Act on this window instead of the focused one
    --help(-h)  # Print help
]

# Move a workspace to the focused monitor and focus it (like Xmonad)
export extern "aerospace summon-workspace" [
    workspace: string@aerospace-workspaces  # The workspace to summon
    --fail-if-noop  # Exit with non-zero code if the workspace is already focused
    --help(-h)  # Print help
]

# Trigger a key binding as if the user pressed it
export extern "aerospace trigger-binding" [
    binding: string@aerospace-bindings.binding  # The binding, e.g. alt-1
    --mode: string@aerospace-modes  # The mode to search the binding in
    --help(-h)  # Print help
]

# Change the volume
export extern "aerospace volume" [
    action: string@[up down mute-toggle mute-off mute-on set]  # What to do
    level?: int  # The level for `set`, 0 to 100
    --help(-h)  # Print help
]

# Focus a workspace, or the next or previous workspace in the list
@example "Switch to a workspace" "aerospace workspace <workspace>"
export extern "aerospace workspace" [
    workspace: string@aerospace-workspace-targets  # The workspace to focus
    --wrap-around  # Jump between the first and last workspaces with next/prev
    (
        --auto-back-and-forth  # Go back and forth when switching to the focused workspace
        | --fail-if-noop  # Exit with non-zero code when switching to the focused workspace
    )?
    --help(-h)  # Print help
]

# Switch back and forth between the focused workspace and the previously focused one
export extern "aerospace workspace-back-and-forth" [
    --help(-h)  # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
