# Completions for zellij, the terminal workspace, written in the completion language.
#
# Sessions, tabs and layouts come from zellij itself; `zellij -s NAME action …` and the
# --layout-dir/--config-dir options reach the providers. `zellij-sessions` stays a
# user-facing command.


# The sessions, one row each: `name`, whether it has `exited` (and can only be resurrected),
# and zellij's `details` (when it was created, `current`, `EXITED`).
@example "The sessions still running" { zellij-sessions | where not exited | get name }
@example "The exited sessions that can be resurrected" { zellij-sessions | where exited | select name details }
export def zellij-sessions []: nothing -> table<name: string, exited: bool, details: string> {
    ^zellij list-sessions --no-formatting | session-rows
}

# The rows of `zellij list-sessions --no-formatting` output.
def session-rows []: string -> table<name: string, exited: bool, details: string> {
    lines
    | parse --regex '^(?<name>\S+)\s*(?<details>.*)$'
    | each {|row| {name: $row.name, exited: ($row.details | str contains 'EXITED'), details: $row.details} }
}

# Every session, running or exited, with its state and zellij's details; none when zellij
# fails or has no sessions.
@refresh 5sec
def zellij-session-list []: nothing -> table<value: string, state: string, description: string> {
    let listed = try { ^zellij list-sessions --no-formatting | complete } catch { return [] }
    if $listed.exit_code != 0 { return [] }
    $listed.stdout | session-rows | each {|s|
        {value: $s.name, state: (if $s.exited { 'exited' } else { 'running' }), description: $s.details}
    }
}

# The sessions `delete-session` can remove: the exited ones, or every one with --force.
@refresh 5sec
def zellij-deletable [--force]: nothing -> table<value: string, description: string> {
    zellij-session-list | where {|s| $force or $s.state == exited } | select value description
}

# The tab names of a session: the one -s names, else the one this shell runs in. Empty outside
# zellij without -s.
def zellij-tab-names-of [session?: string]: nothing -> list<string> {
    let target = if $session != null { [--session $session] } else if 'ZELLIJ' in $env { [] } else { return [] }
    let result = try { ^zellij ...$target action query-tab-names | complete } catch { return [] }
    if $result.exit_code == 0 { $result.stdout | lines | where $it != '' } else { [] }
}

# The tabs of the session, by name.
@refresh 5sec
def zellij-tab-names [--session: string]: nothing -> table<value: string, description: string> {
    zellij-tab-names-of $session | enumerate | each {|t| {value: $t.item, description: $'tab ($t.index + 1)'} }
}

# The tabs of the session, by their position starting at 1.
@refresh 5sec
def zellij-tab-indexes [--session: string]: nothing -> table<value: string, description: string> {
    zellij-tab-names-of $session | enumerate | each {|t| {value: ($t.index + 1 | into string), description: $t.item} }
}

# The layouts zellij ships with.
const zellij_builtin_layouts = [
    [value description];
    [default "Tab bar, status bar and one pane"]
    [compact "One-line compact bar"]
    [classic "The bars of zellij before 0.41"]
    [strider "A file explorer pane beside the editor"]
    [disable-status-bar "Tab bar, no status bar"]
    [welcome "The session manager's welcome screen"]
]

# zellij's configuration directory: --config-dir, ZELLIJ_CONFIG_DIR, or the default ones.
def zellij-config-dirs [config_dir?: path]: nothing -> list<path> {
    if $config_dir != null {
        [$config_dir]
    } else if 'ZELLIJ_CONFIG_DIR' in $env {
        [$env.ZELLIJ_CONFIG_DIR]
    } else {
        [
            ($env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join .config) | path join zellij)
            ($nu.home-dir | path join Library 'Application Support' org.Zellij-Contributors.Zellij)
        ]
    }
}

# Layouts by name: the .kdl files of `dirs` (swap layouts left out), then the built-in ones.
# Listing a directory is traced, so a new layout file shows at once.
def layouts-in [dirs: list<path>]: nothing -> table<value: string, description: string> {
    let files = $dirs
    | each { path expand }
    | where {|d| $d | path exists }
    | each {|d| try { ls $d | where name =~ '\.kdl$' and name !~ '\.swap\.kdl$' | get name } catch { [] } }
    | flatten
    | each {|f| {value: ($f | path basename | str replace --regex '\.kdl$' ''), description: $f} }
    $files ++ ($zellij_builtin_layouts | where value not-in $files.value)
}

# Layouts by name, from `layouts` in the configuration directory.
@refresh once
def zellij-layouts [--config-dir: path]: nothing -> table<value: string, description: string> {
    layouts-in (zellij-config-dirs $config_dir | each { path join layouts })
}

# Layouts by name, from --layout-dir where the command has one.
@refresh once
def zellij-layouts-in [--layout-dir: path, --config-dir: path]: nothing -> table<value: string, description: string> {
    if $layout_dir != null { layouts-in [$layout_dir] } else { zellij-layouts --config-dir $config_dir }
}

# The plugins zellij ships with, by their `zellij:` names.
const zellij_builtin_plugins = [
    [value description];
    [tab-bar "The tab bar"]
    [status-bar "The status bar"]
    [compact-bar "The one-line compact bar"]
    [strider "File explorer"]
    [session-manager "Switch, create and resurrect sessions"]
    [welcome-screen "The welcome screen"]
    [filepicker "Pick a file"]
    [configuration "Change the configuration"]
    [plugin-manager "Load and unload plugins"]
    [about "About this version"]
    [share "Share the session over the web"]
]

# The plugin aliases of the configuration (`zellij list-aliases`), else the usual ones.
@refresh 1min --watch [~/.config/zellij/config.kdl "~/Library/Application Support/org.Zellij-Contributors.Zellij/config.kdl"]
def zellij-plugin-aliases []: nothing -> table<value: string, description: string> {
    let listed = try { ^zellij list-aliases | complete } catch { null }
    let names = if $listed != null and $listed.exit_code == 0 { $listed.stdout | lines | str trim | where $it != '' } else { [] }
    if ($names | is-empty) {
        [tab-bar status-bar strider compact-bar session-manager welcome-screen filepicker configuration plugin-manager about]
        | each {|n| {value: $n, description: 'plugin alias'} }
    } else {
        $names | each {|n| {value: $n, description: 'plugin alias'} }
    }
}

# A plugin: an alias of the configuration, a built-in `zellij:` plugin, a `file:` path to a
# .wasm file, or an http(s) URL.
type zellij-plugin = [string@zellij-plugin-aliases]
                                      | ["zellij:" string@$zellij_builtin_plugins]
                                      | ["file:" file: path]
                                      | ["https://" text]
                                      | ["http://" text]

# zellij's short names for subcommands with subcommands of their own, expanded before routing
# (`zellij ac new-pane`); the others are each extern's @alias.
@refresh once
def zellij-short-names []: nothing -> table<name: string, expansion: string> {
    [[name expansion]; [ac action]]
}

const zellij_directions = [
    [value description];
    [right "To the right"]
    [left "To the left"]
    [up "Above"]
    [down "Below"]
]

const zellij_modes = [
    [value description];
    [normal "Keys go to the pane"]
    [locked "Only the unlock key reaches zellij"]
    [pane "Manage panes"]
    [tab "Manage tabs"]
    [resize "Resize panes"]
    [move "Move panes"]
    [search "Search the scrollback"]
    [enter-search "Type a search term"]
    [scroll "Scroll the pane"]
    [session "Detach, or open the session manager"]
    [rename-tab "Rename the tab"]
    [rename-pane "Rename the pane"]
    [prompt "The prompt mode"]
    [tmux "tmux-style prefix keys"]
]

# A size or position of a floating pane: cells, or a percentage of the screen.
type zellij-size = [int ("%")?]

const zellij_shells = [bash elvish fish nushell powershell zsh]

const zellij_commands = [
    [value description];
    [options "Change the behaviour of zellij"]
    [setup "Set up zellij and check its configuration"]
    [web "Serve terminal sessions over the web"]
    [list-sessions "List the sessions"]
    [list-aliases "List the plugin aliases"]
    [attach "Attach to a session"]
    [kill-session "Kill a session"]
    [delete-session "Delete a session"]
    [kill-all-sessions "Kill every session"]
    [delete-all-sessions "Delete every session"]
    [action "Send actions to a session"]
    [run "Run a command in a new pane"]
    [plugin "Load a plugin"]
    [edit "Edit a file in a new pane"]
    [convert-config "Convert a YAML configuration to KDL"]
    [convert-layout "Convert a YAML layout to KDL"]
    [convert-theme "Convert a YAML theme to KDL"]
    [pipe "Send data to plugins, launching them if needed"]
    [help "Print help for a subcommand"]
]


# A terminal workspace with batteries included.
@expand zellij-short-names
export extern zellij [
    --session(-s): string@zellij-session-list.value(state: running)  # Name of a new session, or the session to send actions to
    (
        --layout(-l): string@zellij-layouts  # Layout by name or path: a new tab inside a session, else a new session
        | --new-session-with-layout(-n): string@zellij-layouts  # Start a new session with this layout, even inside one
    )?
    --config(-c): path                       # Use this configuration file
    --config-dir: directory                  # Use this configuration directory
    --data-dir: directory                    # Look for plugins in this directory
    --max-panes: int                         # Most panes on screen; opening more closes old ones
    --debug(-d)                              # Write debug information
]

# Print help or the version.
export extern zellij [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Print help for a subcommand.
export extern "zellij help" [
    command?: string@$zellij_commands  # The subcommand to describe
]

# Change the behaviour of zellij.
export extern "zellij options" [
    --attach-to-session: bool                   # Attach to the session named by --session-name if it exists
    --auto-layout: bool                         # Use swap layouts automatically
    --copy-clipboard: string@[system primary]   # Clipboard OSC 52 copies to
    --copy-command: string@none                 # Command to copy with instead of OSC 52
    --copy-on-select: bool                      # Copy text when it is selected
    --default-cwd: directory                    # Directory new panes start in
    --default-layout: string@zellij-layouts-in  # Layout new sessions start with
    --default-mode: string@[normal locked]      # Input mode new sessions start in
    --default-shell: path                       # Shell new panes run
    (
        --disable-mouse-mode                    # Ignore mouse events
        | --mouse-mode: bool                    # Handle mouse events
    )?
    --disable-session-metadata: bool            # Don't write session metadata (no session manager, no resurrection)
    --layout-dir: directory                     # Look for layouts in this directory
    --mirror-session: bool                      # Let every client of the session see the same view
    --on-force-close: string@[quit detach]      # What to do when the terminal closes
    --pane-frames: bool                         # Draw frames around panes
    --scroll-buffer-size: int                   # Lines of scrollback per pane
    --scrollback-editor: path                   # Editor to open the scrollback in
    --scrollback-lines-to-serialize: int        # Lines of scrollback to save with the session (0: all)
    --serialization-interval: int               # Seconds between session saves
    --serialize-pane-viewport: bool             # Save each pane's viewport with the session
    --session-name: string@none                 # Name of the session to create
    --session-serialization: bool               # Save sessions so they can be resurrected
    --show-release-notes: bool                  # Show the release notes after an upgrade
    --show-startup-tips: bool                   # Show tips at startup
    --simplified-ui: bool                       # Draw the UI without special fonts
    --stacked-resize: bool                      # Stack panes when resizing beyond the edge
    --styled-underlines: bool                   # Support styled underlines
    --support-kitty-keyboard-protocol: bool     # Use the kitty keyboard protocol when the terminal has it
    --theme: string@none                        # Theme to use
    --theme-dir: directory                      # Look for themes in this directory
    --help(-h)                                  # Print help
]

# Set up zellij and check its configuration.
export extern "zellij setup" [
    (
        --check                                         # Check the configuration and show the directories in use
        | --dump-config                                 # Print the default configuration
        | --dump-layout: string@zellij-layouts          # Print a layout
        | --dump-swap-layout: string@zellij-layouts     # Print a layout's swap layouts
        | --dump-plugins: directory                     # Write the built-in plugins to a directory
        | --generate-auto-start: string@$zellij_shells  # Print code that starts zellij with a shell
        | --generate-completion: string@$zellij_shells  # Print completions for a shell
    )?
    --clean                                             # Ignore the configuration file and use the defaults
    --help(-h)                                          # Print help
]

# Serve terminal sessions over the web.
export extern "zellij web" [
    (
        --start                        # Start the server (the default)
        | --stop                       # Stop the server
        | --status                     # Show whether the server is running
        | --create-token               # Create a login token, shown only once
        | --revoke-token: string@none  # Revoke the login token of this name
        | --revoke-all-tokens          # Revoke every login token
        | --list-tokens                # List the login tokens' names and creation dates
    )?
    --daemonize(-d)                    # Run the server in the background
    --ip: string@none                  # Address to listen on (default 127.0.0.1)
    --port: int                        # Port to listen on (default 8082)
    --cert: path                       # TLS certificate, needed unless listening on 127.0.0.1
    --key: path                        # TLS key, needed unless listening on 127.0.0.1
    --help(-h)                         # Print help
]

# List the sessions.
@alias [ls]
export extern "zellij list-sessions" [
    (
        --no-formatting(-n)  # Don't colour the output
        | --short(-s)        # Print only the session names
    )?
    --reverse(-r)            # List the oldest session first
    --help(-h)               # Print help
]

# List the plugin aliases.
@alias [la]
export extern "zellij list-aliases" [
    --help(-h)  # Print help
]

# Attach to a session.
@alias [a]
export extern "zellij attach" [
    (
        --create(-c)                           # Create the session if it does not exist
        | --create-background(-b)              # Create the session detached, in the background
    )?
    --index: int                               # Attach to the session at this position, oldest first
    --force-run-commands(-f)                   # Run a resurrected session's commands at once
    --help(-h)                                 # Print help
    session_name?: string@zellij-session-list  # The session to attach to or resurrect
]

# Kill a session.
@alias [k]
export extern "zellij kill-session" [
    --help(-h)  # Print help
    target_session?: string@zellij-session-list.value(state: running)  # The running session to kill
]

# Delete a session that has exited.
@alias [d]
export extern "zellij delete-session" [
    --force(-f)                               # Kill the session first if it is running
    --help(-h)                                # Print help
    target_session?: string@zellij-deletable  # The session to delete
]

# Kill every session.
@alias [ka]
export extern "zellij kill-all-sessions" [
    --yes(-y)   # Don't ask for confirmation
    --help(-h)  # Print help
]

# Delete every exited session.
@alias [da]
export extern "zellij delete-all-sessions" [
    --force(-f)  # Kill the running sessions first
    --yes(-y)    # Don't ask for confirmation
    --help(-h)   # Print help
]

# Run a command in a new pane.
@alias [r]
export extern "zellij run" [
    (
        --floating(-f)                                # Open a floating pane
        --width: zellij-size                          # Width of the floating pane, in cells or a percentage
        --height: zellij-size                         # Height of the floating pane, in cells or a percentage
        -x: zellij-size                               # Column of the floating pane, in cells or a percentage
        -y: zellij-size                               # Row of the floating pane, in cells or a percentage
        --pinned: bool                                # Keep the floating pane on top
        | --in-place(-i)                              # Replace the focused pane, until the command exits
        | --direction(-d): string@$zellij_directions  # Where to open the new pane
    )?
    --close-on-exit(-c)                               # Close the pane when the command exits
    --cwd: directory                                  # Directory the command runs in
    --name(-n): string@none                           # Name of the pane
    --start-suspended(-s)                             # Wait for ENTER before running the command
    --help(-h)                                        # Print help
    ...command: string@command                        # The command to run
]

# Load a plugin.
@alias [p]
export extern "zellij plugin" [
    (
        --floating(-f)                # Open the plugin in a floating pane
        --width: zellij-size          # Width of the floating pane, in cells or a percentage
        --height: zellij-size         # Height of the floating pane, in cells or a percentage
        -x: zellij-size               # Column of the floating pane, in cells or a percentage
        -y: zellij-size               # Row of the floating pane, in cells or a percentage
        --pinned: bool                # Keep the floating pane on top
        | --in-place(-i)              # Replace the focused pane with the plugin
    )?
    --configuration(-c): string@none  # Plugin configuration, key=value pairs separated by commas
    --skip-plugin-cache(-s)           # Load the plugin anew, not from the cache
    --help(-h)                        # Print help
    url: zellij-plugin                # The plugin: an alias, zellij:name, file:path.wasm or a URL
]

# Edit a file in a new pane with $EDITOR or $VISUAL.
@alias [e]
export extern "zellij edit" [
    (
        --floating(-f)                                # Open a floating pane
        --width: zellij-size                          # Width of the floating pane, in cells or a percentage
        --height: zellij-size                         # Height of the floating pane, in cells or a percentage
        -x: zellij-size                               # Column of the floating pane, in cells or a percentage
        -y: zellij-size                               # Row of the floating pane, in cells or a percentage
        | --in-place(-i)                              # Replace the focused pane, until the editor exits
        | --direction(-d): string@$zellij_directions  # Where to open the new pane
    )?
    --line-number(-l): int                            # Open the file at this line
    --cwd: directory                                  # Directory the editor runs in
    --help(-h)                                        # Print help
    file: path                                        # The file to edit
]

# Convert a YAML configuration file to KDL.
export extern "zellij convert-config" [
    --help(-h)             # Print help
    old_config_file: path  # The YAML file to convert
]

# Convert a YAML layout file to KDL.
export extern "zellij convert-layout" [
    --help(-h)             # Print help
    old_layout_file: path  # The YAML file to convert
]

# Convert a YAML theme file to KDL.
export extern "zellij convert-theme" [
    --help(-h)            # Print help
    old_theme_file: path  # The YAML file to convert
]

# Send data to plugins, launching them if they are not running.
export extern "zellij pipe" [
    --name(-n): string@none                  # Name of the pipe
    --args(-a): string@none                  # Arguments for the pipe, key=value pairs separated by commas
    --plugin(-p): zellij-plugin              # Send to this plugin, launching it if it isn't running
    --plugin-configuration(-c): string@none  # Configuration of the plugin, key=value pairs separated by commas
    --force-launch-plugin(-l)                # Launch a new instance of the plugin even if one is running
    --skip-plugin-cache(-s)                  # Load the plugin anew, not from the cache
    --floating-plugin(-f): bool              # Launch the plugin floating
    --in-place-plugin(-i): bool              # Launch the plugin in place of the focused pane
    --plugin-cwd(-w): directory              # Directory the launched plugin runs in
    --plugin-title(-t): string@none          # Title of the launched plugin's pane
    --help(-h)                               # Print help
    payload?: string@none                    # The data to send; standard input when absent
]


# Send actions to a session: the one -s names, else the one this shell runs in.
export extern "zellij action" [
    --help(-h)  # Print help
]

# Close the focused pane.
export extern "zellij action close-pane" []

# Close the focused tab.
export extern "zellij action close-tab" []

# Detach from the session.
export extern "zellij action detach" []

# Remove the contents of the focused pane.
export extern "zellij action clear" []

# Print the session's layout.
export extern "zellij action dump-layout" []

# Write the focused pane's contents to a file.
export extern "zellij action dump-screen" [
    --full(-f)  # Include the whole scrollback
    path: path  # The file to write
]

# Open the focused pane's scrollback in $EDITOR.
export extern "zellij action edit-scrollback" []

# Open a file in a new pane with $EDITOR.
export extern "zellij action edit" [
    (
        --floating(-f)                                # Open a floating pane
        --width: zellij-size                          # Width of the floating pane, in cells or a percentage
        --height: zellij-size                         # Height of the floating pane, in cells or a percentage
        -x: zellij-size                               # Column of the floating pane, in cells or a percentage
        -y: zellij-size                               # Row of the floating pane, in cells or a percentage
        | --in-place(-i)                              # Replace the focused pane, until the editor exits
        | --direction(-d): string@$zellij_directions  # Where to open the new pane
    )?
    --line-number(-l): int                            # Open the file at this line
    --cwd: directory                                  # Directory the editor runs in
    file: path                                        # The file to edit
]

# Focus the next pane.
export extern "zellij action focus-next-pane" []

# Focus the previous pane.
export extern "zellij action focus-previous-pane" []

# Go to the next tab.
export extern "zellij action go-to-next-tab" []

# Go to the previous tab.
export extern "zellij action go-to-previous-tab" []

# Go to the tab at a position.
export extern "zellij action go-to-tab" [
    index: int@zellij-tab-indexes  # Position of the tab, starting at 1
]

# Go to the tab of a name.
export extern "zellij action go-to-tab-name" [
    --create(-c)                   # Create the tab if there is none of that name
    name: string@zellij-tab-names  # Name of the tab
]

# Scroll down half a page in the focused pane.
export extern "zellij action half-page-scroll-down" []

# Scroll up half a page in the focused pane.
export extern "zellij action half-page-scroll-up" []

# Launch a plugin, or focus it if it is already running.
export extern "zellij action launch-or-focus-plugin" [
    (--floating(-f) | --in-place(-i))?  # Open floating, or in place of the focused pane
    --move-to-focused-tab(-m)           # Move the plugin to the focused tab if it is elsewhere
    --configuration(-c): string@none    # Plugin configuration, key=value pairs separated by commas
    --skip-plugin-cache(-s)             # Load the plugin anew, not from the cache
    url: zellij-plugin                  # The plugin
]

# Launch a new instance of a plugin.
export extern "zellij action launch-plugin" [
    (--floating(-f) | --in-place(-i))?  # Open floating, or in place of the focused pane
    --configuration(-c): string@none    # Plugin configuration, key=value pairs separated by commas
    --skip-plugin-cache(-s)             # Load the plugin anew, not from the cache
    url: zellij-plugin                  # The plugin
]

# List the clients attached to the session.
export extern "zellij action list-clients" []

# Move the focus to the pane in a direction.
export extern "zellij action move-focus" [
    direction: string@$zellij_directions  # Where to move the focus
]

# Move the focus to the pane in a direction, or to the next tab at the screen's edge.
export extern "zellij action move-focus-or-tab" [
    direction: string@$zellij_directions  # Where to move the focus
]

# Move the focused pane in a direction, or rotate it forwards.
export extern "zellij action move-pane" [
    direction?: string@$zellij_directions  # Where to move the pane (default: rotate forwards)
]

# Rotate the focused pane backwards.
export extern "zellij action move-pane-backwards" []

# Move the focused tab.
export extern "zellij action move-tab" [
    direction: string@[left right]  # Which way to move the tab
]

# Open a new pane, running a command or a plugin.
export extern "zellij action new-pane" [
    (
        --floating(-f)                                # Open a floating pane
        --width: zellij-size                          # Width of the floating pane, in cells or a percentage
        --height: zellij-size                         # Height of the floating pane, in cells or a percentage
        -x: zellij-size                               # Column of the floating pane, in cells or a percentage
        -y: zellij-size                               # Row of the floating pane, in cells or a percentage
        | --in-place(-i)                              # Replace the focused pane
        | --direction(-d): string@$zellij_directions  # Where to open the new pane
    )?
    (
        --plugin(-p): zellij-plugin                   # Load this plugin in the pane
        --configuration: string@none                  # Plugin configuration, key=value pairs separated by commas
        --skip-plugin-cache                           # Load the plugin anew, not from the cache
        | --close-on-exit(-c)                         # Close the pane when its command exits
        --start-suspended(-s)                         # Wait for ENTER before running the command
    )?
    --cwd: directory                                  # Directory the pane starts in
    --name(-n): string@none                           # Name of the pane
    ...command: string@command                        # The command to run in the pane
]

# Open a new tab.
export extern "zellij action new-tab" [
    --layout(-l): string@zellij-layouts-in  # Layout of the new tab
    --layout-dir: directory                 # Look for layouts in this directory
    --name(-n): string@none                 # Name of the new tab
    --cwd(-c): directory                    # Directory the tab's panes start in
    --help(-h)                              # Print help
]

# Switch to the next swap layout.
export extern "zellij action next-swap-layout" []

# Scroll down a page in the focused pane.
export extern "zellij action page-scroll-down" []

# Scroll up a page in the focused pane.
export extern "zellij action page-scroll-up" []

# Send data to plugins, launching them if they are not running.
export extern "zellij action pipe" [
    --name(-n): string@none                  # Name of the pipe
    --args(-a): string@none                  # Arguments for the pipe, key=value pairs separated by commas
    --plugin(-p): zellij-plugin              # Send to this plugin, launching it if it isn't running
    --plugin-configuration(-c): string@none  # Configuration of the plugin, key=value pairs separated by commas
    --force-launch-plugin(-l)                # Launch a new instance of the plugin even if one is running
    --skip-plugin-cache(-s)                  # Load the plugin anew, not from the cache
    --floating-plugin(-f): bool              # Launch the plugin floating
    --in-place-plugin(-i): bool              # Launch the plugin in place of the focused pane
    --plugin-cwd(-w): directory              # Directory the launched plugin runs in
    --plugin-title(-t): string@none          # Title of the launched plugin's pane
    payload?: string@none                    # The data to send; standard input when absent
]

# Switch to the previous swap layout.
export extern "zellij action previous-swap-layout" []

# Print the names of the tabs.
export extern "zellij action query-tab-names" []

# Rename the focused pane.
export extern "zellij action rename-pane" [
    name: string@none  # The new name
]

# Rename the session.
export extern "zellij action rename-session" [
    name: string@none  # The new name
]

# Rename the focused tab.
export extern "zellij action rename-tab" [
    name: string@none  # The new name
]

# Grow or shrink the focused pane at a border.
export extern "zellij action resize" [
    resize: string@[increase decrease "+" "-"]  # Grow or shrink
    direction?: string@$zellij_directions       # The border to move (default: all of them)
]

# Scroll down to the bottom of the focused pane.
export extern "zellij action scroll-to-bottom" []

# Scroll up to the top of the focused pane.
export extern "zellij action scroll-to-top" []

# Scroll down in the focused pane.
export extern "zellij action scroll-down" []

# Scroll up in the focused pane.
export extern "zellij action scroll-up" []

# Start a plugin, or reload it if it is running.
export extern "zellij action start-or-reload-plugin" [
    --configuration(-c): string@none  # Plugin configuration, key=value pairs separated by commas
    url: zellij-plugin                # The plugin
]

# Switch the input mode of every client of the session.
export extern "zellij action switch-mode" [
    input_mode: string@$zellij_modes  # The mode
]

# Send what is typed to every pane of the tab, or stop.
export extern "zellij action toggle-active-sync-tab" []

# Show or hide the floating panes of the tab, opening one if there is none.
export extern "zellij action toggle-floating-panes" []

# Make the focused pane fill the tab, or restore the layout.
export extern "zellij action toggle-fullscreen" []

# Embed the focused pane if it floats, or float it if it is embedded.
export extern "zellij action toggle-pane-embed-or-floating" []

# Show or hide the frames around panes.
export extern "zellij action toggle-pane-frames" []

# Pin the focused floating pane on top, or unpin it.
export extern "zellij action toggle-pane-pinned" []

# Remove the name given to the focused pane.
export extern "zellij action undo-rename-pane" []

# Remove the name given to the focused tab.
export extern "zellij action undo-rename-tab" []

# Write bytes to the focused pane.
export extern "zellij action write" [
    ...bytes: int  # The bytes, as numbers (13 is ENTER)
]

# Write characters to the focused pane.
export extern "zellij action write-chars" [
    chars: string@none  # The characters
]

# Print help for an action.
export extern "zellij action help" [
    action?: string@[close-pane close-tab detach clear dump-layout dump-screen edit-scrollback edit focus-next-pane focus-previous-pane go-to-next-tab go-to-previous-tab go-to-tab go-to-tab-name half-page-scroll-down half-page-scroll-up launch-or-focus-plugin launch-plugin list-clients move-focus move-focus-or-tab move-pane move-pane-backwards move-tab new-pane new-tab next-swap-layout page-scroll-down page-scroll-up pipe previous-swap-layout query-tab-names rename-pane rename-session rename-tab resize scroll-to-bottom scroll-to-top scroll-down scroll-up start-or-reload-plugin switch-mode toggle-active-sync-tab toggle-floating-panes toggle-fullscreen toggle-pane-embed-or-floating toggle-pane-frames toggle-pane-pinned undo-rename-pane undo-rename-tab write write-chars]  # The action to describe
]
