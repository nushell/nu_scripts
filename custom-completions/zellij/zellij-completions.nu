# Completions for zellij, the terminal workspace, written in the completion language.
#
# Sessions, tabs and layouts come from zellij itself; `zellij -s NAME action …` and the
# --layout-dir/--config-dir options reach the providers. `zellij-sessions` stays a
# user-facing command. Checked against zellij 0.46.1.

# --- Sources --------------------------------------------------------------------------------------

const zellij_directions = {
    right: "To the right"
    left: "To the left"
    up: "Above"
    down: "Below"
}

const zellij_modes = {
    normal: "Keys go to the pane"
    locked: "Only the unlock key reaches zellij"
    pane: "Manage panes"
    tab: "Manage tabs"
    resize: "Resize panes"
    move: "Move panes"
    scroll: "Scroll the pane"
    search: "Search the scrollback"
    enter-search: "Type a search term"
    rename-tab: "Rename the tab"
    rename-pane: "Rename the pane"
    rename-session: "Rename the session"
    session: "Detach, or open the session manager"
    prompt: "The prompt mode"
    tmux: "tmux-style prefix keys"
}

const zellij_shells = {
    bash: "Bourne Again SHell"
    elvish: "Elvish shell"
    fish: "Friendly Interactive SHell"
    powershell: "PowerShell"
    zsh: "Z shell"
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
    [no-plugins "One pane, without plugins"]
]

# The keybinding presets zellij ships with.
const zellij_builtin_keybind_presets = [
    [value description];
    [default "The default modal keybindings"]
    [unlock-first "Unlock first, then press the mode's key"]
]

# The themes zellij ships with.
const zellij_builtin_themes = [
    [value description];
    [ansi "built-in"] [ao "built-in"] [atelier-sulphurpool "built-in"] [ayu-dark "built-in"]
    [ayu-light "built-in"] [ayu-mirage "built-in"] [blade-runner "built-in"]
    [catppuccin-frappe "built-in"] [catppuccin-latte "built-in"] [catppuccin-macchiato "built-in"]
    [catppuccin-mocha "built-in"] [classic "built-in"] [dayfox "built-in"] [default "built-in"]
    [default-light "built-in"] [dracula "built-in"] [flexoki-dark "built-in"]
    [gruber-darker "built-in"] [gruvbox-dark "built-in"] [gruvbox-light "built-in"]
    [iceberg-dark "built-in"] [iceberg-light "built-in"] [kanagawa "built-in"] [lucario "built-in"]
    [menace "built-in"] [molokai-dark "built-in"] [nightfox "built-in"] [night-owl "built-in"]
    [nord "built-in"] [onedark "built-in"] [one-half-dark "built-in"] [pencil-light "built-in"]
    [retro-wave "built-in"] [solarized-dark "built-in"] [solarized-light "built-in"]
    [terafox "built-in"] [tokyo-night "built-in"] [tokyo-night-dark "built-in"]
    [tokyo-night-light "built-in"] [tokyo-night-storm "built-in"] [vesper "built-in"]
]

# The plugins zellij ships with, by their `zellij:` names.
const zellij_builtin_plugins = {
    about: "About this version"
    bars: "The tab, status and compact bars"
    configuration: "Change the configuration"
    context-menu: "The right-click menu"
    layout-manager: "Manage the layouts"
    multiple-select: "Select several panes"
    plugin-manager: "Load and unload plugins"
    prompt: "Prompts and popups"
    session-manager: "Switch, create and resurrect sessions"
    share: "Share the session over the web"
    strider: "File explorer"
}

const zellij_popup_placements = {
    pane: "Over the calling pane"
    center: "Centered on the screen"
    mouse: "At the last mouse position"
    cursor: "Just below the terminal cursor"
    top-left: "Top-left corner of screen"
    top-right: "Top-right corner of screen"
    bottom-left: "Bottom-left corner of screen"
    bottom-right: "Bottom-right corner of screen"
}

const zellij_event_types = {
    pane_opened: "A pane was opened"
    pane_closed: "A pane was closed"
    pane_focused: "A client focused a pane"
    pane_renamed: "A pane title changed"
    pane_moved: "A pane moved across tabs"
    pane_floating_changed: "A pane toggled floating or embedded"
    pane_fullscreen_changed: "A pane toggled fullscreen"
    pane_exited: "A pane command exited"
    pane_cwd_changed: "A pane working directory changed"
    pane_command_changed: "A pane foreground command changed"
    tab_created: "A new tab was created"
    tab_closed: "A tab was closed"
    tab_renamed: "A tab title changed"
    tab_moved: "A tab changed position"
    tab_focused: "A client switched tabs"
    mode_changed: "A client switched input mode"
    client_attached: "A client attached to session"
    client_detached: "A client detached from session"
    session_renamed: "The session was renamed"
    session_ending: "The session is shutting down"
}

const zellij_commands = {
    options: "Change the behaviour of zellij"
    setup: "Set up zellij and check its configuration"
    web: "Serve terminal sessions over the web"
    action: "Send actions to a session"
    subscribe: "Subscribe to pane render updates"
    events: "Stream session events as JSON lines"
    prompt: "Show interactive UI popup prompt"
    terminal: "Open session in standalone window"
    list-sessions: "List the sessions"
    list-aliases: "List the plugin aliases"
    attach: "Attach to a session"
    watch: "Watch a session read-only"
    kill-session: "Kill a session"
    delete-session: "Delete a session"
    kill-all-sessions: "Kill every session"
    delete-all-sessions: "Delete every session"
    run: "Run a command in a new pane"
    plugin: "Load a plugin"
    edit: "Edit a file in a new pane"
    pipe: "Send data to plugins, launching them if needed"
    help: "Print help for a subcommand"
}

const zellij_actions = [
    apply-floating-swap-layout
    apply-tiled-swap-layout
    are-floating-panes-visible
    change-floating-pane-coordinates
    clear
    close-pane
    close-tab
    close-tab-by-id
    current-tab-info
    detach
    dismiss-info-popups
    dump-layout
    dump-screen
    edit
    edit-scrollback
    focus-last-pane
    focus-next-pane
    focus-pane-id
    focus-previous-pane
    go-to-next-attention
    go-to-next-session
    go-to-next-tab
    go-to-previous-session
    go-to-previous-tab
    go-to-tab
    go-to-tab-by-id
    go-to-tab-name
    half-page-scroll-down
    half-page-scroll-up
    hide-bars
    hide-floating-panes
    ignore-pane-output
    launch-or-focus-plugin
    launch-plugin
    list-clients
    list-panes
    list-tabs
    mark-all-seen
    mark-pane-seen
    move-focus
    move-focus-or-tab
    move-pane
    move-pane-backwards
    move-tab
    mute-pane
    mute-session
    mute-tab
    new-pane
    new-tab
    next-swap-layout
    open-context-menu
    override-layout
    page-scroll-down
    page-scroll-up
    paste
    pipe
    previous-swap-layout
    query-tab-names
    rename-pane
    rename-session
    rename-tab
    rename-tab-by-id
    resize
    save-session
    scroll-down
    scroll-to-bottom
    scroll-to-top
    scroll-up
    send-keys
    set-dark-theme
    set-light-theme
    set-pane-border-style
    set-pane-borderless
    set-pane-color
    set-pane-frame-style
    set-resurrect-command
    show-bars
    show-floating-panes
    stack-panes
    start-or-reload-plugin
    switch-mode
    switch-session
    toggle-active-sync-tab
    toggle-bars
    toggle-floating-panes
    toggle-fullscreen
    toggle-mirror-resize
    toggle-no-ui-fullscreen
    toggle-pane-borderless
    toggle-pane-embed-or-floating
    toggle-pane-frames
    toggle-pane-pinned
    toggle-session
    toggle-stack-list-orientation
    toggle-theme
    toggle-tray-icon
    undo-rename-pane
    undo-rename-tab
    watch-pane
    write
    write-chars
]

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
    let res = try { ^zellij ...$target action query-tab-names | complete } catch { return [] }
    if $res.exit_code == 0 { $res.stdout | lines | where $it != '' } else { [] }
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

# By name: the .kdl files of `dirs` (swap layouts left out), then the built-in ones. Listing a
# directory is traced, so a new file shows at once.
def kdl-files-in [dirs: list<path>, builtins: table<value: string, description: string>]: nothing -> table<value: string, description: string> {
    let files = $dirs
    | each { path expand }
    | where {|d| $d | path exists }
    | each {|d| try { %ls $d | where name =~ '\.kdl$' and name !~ '\.swap\.kdl$' | get name } catch { [] } }
    | flatten
    | each {|f| {value: ($f | path basename | str replace --regex '\.kdl$' ''), description: $f} }
    $files ++ ($builtins | where value not-in $files.value)
}

# Layouts by name, from `layouts` in the configuration directory.
def zellij-layouts [--config-dir: path]: nothing -> table<value: string, description: string> {
    kdl-files-in (zellij-config-dirs $config_dir | each { path join layouts }) $zellij_builtin_layouts
}

# Layouts by name, from --layout-dir where the command has one.
def zellij-layouts-in [--layout-dir: path, --config-dir: path]: nothing -> table<value: string, description: string> {
    if $layout_dir != null { kdl-files-in [$layout_dir] $zellij_builtin_layouts } else { zellij-layouts --config-dir $config_dir }
}

# Themes by name, from --theme-dir or `themes` in the configuration directory.
def zellij-themes [--theme-dir: path, --config-dir: path]: nothing -> table<value: string, description: string> {
    let dirs = if $theme_dir != null { [$theme_dir] } else { zellij-config-dirs $config_dir | each { path join themes } }
    kdl-files-in $dirs $zellij_builtin_themes
}

# Keybinding presets by name, from --keybinds-dir or `keybinds` in the configuration directory.
def zellij-keybind-presets [--keybinds-dir: path, --config-dir: path]: nothing -> table<value: string, description: string> {
    let dirs = if $keybinds_dir != null { [$keybinds_dir] } else { zellij-config-dirs $config_dir | each { path join keybinds } }
    kdl-files-in $dirs $zellij_builtin_keybind_presets
}

# The plugin aliases of the configuration (`zellij list-aliases`), else the usual ones.
@refresh 1min --watch ["~/.config/zellij/config.kdl" "~/Library/Application Support/org.Zellij-Contributors.Zellij/config.kdl"]
def zellij-plugin-aliases []: nothing -> table<value: string, description: string> {
    let listed = try { ^zellij list-aliases | complete } catch { null }
    let names = if $listed != null and $listed.exit_code == 0 {
        $listed.stdout | lines | str trim | where $it != ''
    } else {
        []
    }
    if ($names | is-empty) {
        [tab-bar status-bar strider compact-bar session-manager welcome-screen filepicker configuration plugin-manager about context-menu prompt]
        | each {|n| {value: $n, description: 'plugin alias'} }
    } else {
        $names | each {|n| {value: $n, description: 'plugin alias'} }
    }
}

# zellij's short names for subcommands with subcommands of their own, expanded before routing
# (`zellij ac new-pane`); the others are each extern's @alias.
@refresh once
def zellij-short-names []: nothing -> table<name: string, expansion: string> {
    [[name expansion]; [ac action]]
}

# A direction.
type zellij-direction = string@$zellij_directions

# A position of a floating pane: cells, or a percentage of the screen.
type zellij-coord = [coord: int ("%")?]

# A size of a floating pane: cells, or a percentage of the screen.
type zellij-size = [size: int ("%")?]

# A pane: `terminal_N`, `plugin_N`, or `N` for `terminal_N`.
type zellij-pane-id = ["terminal_" id: int]
                    | ["plugin_" id: int]
                    | [id: int]

# Configuration of a plugin or arguments of a pipe: key=value pairs separated by commas.
type zellij-kv-list = list<[key: string "=" (value: text)?]>

# A plugin: an alias of the configuration, a built-in `zellij:` plugin, a `file:` path to a .wasm
# file, or an http(s) URL.
type zellij-plugin-url = [alias: string@zellij-plugin-aliases]
                       | ["zellij:" plugin: string@$zellij_builtin_plugins]
                       | ["file:" file: path]
                       | ["https://" url: text]
                       | ["http://" url: text]

# A layout: its name, an http(s) URL, or a .kdl file.
type zellij-layout = [layout: string@zellij-layouts]
                   | ["https://" url: text]
                   | ["http://" url: text]
                   | [file: path]

# A layout, looked for in --layout-dir where the command has one.
type zellij-layout-in = [layout: string@zellij-layouts-in]
                      | ["https://" url: text]
                      | ["http://" url: text]
                      | [file: path]

# A keybinding preset: its name, or a .kdl file.
type zellij-keybind-preset = [preset: string@zellij-keybind-presets]
                           | [file: path]

# A session: its name, or the http(s) URL of a session on a web server.
type zellij-session-or-url = [session: string@zellij-session-list.value]
                           | ["https://" url: text]
                           | ["http://" url: text]

# A bar, or the plugin of one.
type zellij-bar = [bar: string@[all tab-bar status-bar compact-bar]]
                | [plugin: zellij-plugin-url]

# A bar hidden at start, or `none`.
type zellij-bar-or-none = [bar: string@[none all tab-bar status-bar compact-bar]]
                        | [plugin: zellij-plugin-url]

# One part of a border style: `double`, `top:double` or `rounded:true`.
type zellij-border-part = [side: string@[all top right bottom left] (":" | "=") style: string@[single double heavy dashed heavy_dashed]]
                        | ["rounded" ((":" | "=") rounded: bool)?]
                        | [style: string@[single double heavy dashed heavy_dashed]]

# A border style: parts separated by commas.
type zellij-border-style = list<zellij-border-part>

# The runtime options of `zellij options`, `zellij attach options` and `zellij terminal options`
type zellij-options-flags = (
    --advanced-mouse-actions: bool                   # Enable mouse hover and pane grouping
    --attach-to-session: bool                        # Attach to the session named by --session-name if it exists
    --auto-layout: bool                              # Use swap layouts automatically
    --bars-hidden-on-start: list<zellij-bar-or-none> # Bars hidden when session starts
    --client-async-worker-tasks: int            # Remote client background worker threads
    (
        --copy-clipboard: string@[system primary]    # Clipboard OSC 52 copies to
        | --copy-command: string                # Command to copy with instead of OSC 52
    )?
    --copy-on-select: bool                           # Copy text when it is selected
    --context-menu-enabled: bool                     # Open context menu on right-click
    --dangerously-enable-paste-buffer-read: bool     # Allow reading terminal paste buffer
    --default-cwd: directory                         # Directory new panes start in
    --default-layout: zellij-layout-in               # Layout new sessions start with
    --default-mode: string@$zellij_modes             # Input mode new sessions start in
    --default-shell: path                            # Shell new panes run
    --disable-session-metadata: bool                 # Don't write session metadata (no session manager, no resurrection)
    --explicit-theme-hue: string@[dark light]        # Pin dark or light theme appearance
    --focus-follows-mouse: bool                      # Focus panes on mouse hover
    --grapheme-clusters: bool                        # Measure width by Unicode grapheme clusters
    --hidden-bars-notification: bool                 # Notify briefly when bars are hidden
    --host-notification-protocol: string@[auto osc9 osc99 bell off]  # Host terminal notification protocol
    --keybinds-dir: directory                        # Directory to look for keybind presets
    --keybinds-preset: zellij-keybind-preset         # Keybinding preset name or file
    --keybinds-primary: string                  # Primary leader key for preset
    --keybinds-secondary: string                # Secondary leader key for preset
    --keybinds-unlock: string                   # Unlock key for preset
    --layout-dir: directory                          # Look for layouts in this directory
    --live-view-release-key: string             # Extra key to release live pane view
    --mirror-resizes-source-pane: bool               # Let focused mirror resize source pane
    --mirror-session: bool                           # Let every client of the session see the same view
    --mode-hints-when-bars-hidden: bool              # Show mode key hints while bars hidden
    --mouse-click-through: bool                      # Forward focus click into target pane
    --mouse-hover-effects: bool                      # Highlight frames on mouse hover
    --mouse-hover-tips: bool                         # Show shortcut tips on mouse hover
    --mouse-mode: bool                               # Handle mouse events
    --mouse-scroll-resize: bool                      # Resize panes with Ctrl+ScrollWheel
    --nested-session-handling: string@[ask fullscreen descend never]  # Nested zellij session policy
    --on-force-close: string@[quit detach]           # What to do when the terminal closes
    --on-quit: string@[ask_quit ask_detach quit detach]  # Behaviour of the quit action
    --osc8-hyperlinks: bool                          # Enable OSC 8 terminal hyperlinks
    --osc133-command-selection: bool                 # Select command output on triple-click
    --pane-frame-style: string@[full titles none]    # Pane border frame drawing style
    --pane-frames: bool                              # Draw frames around panes
    --post-command-discovery-hook: string       # Hook transforming serialized commands
    --scroll-buffer-size: int                   # Lines of scrollback per pane
    --scroll-mode-sync: bool                         # Enter and exit scroll mode on scroll
    --scrollback-editor: path                        # Editor to open the scrollback in
    --scrollback-lines-to-serialize: int        # Lines of scrollback to save with the session (0: all)
    --serialization-interval: int               # Seconds between session saves
    --serialize-pane-viewport: bool                  # Save each pane's viewport with the session
    --session-indicator: bool                        # Show other-sessions indicator in bar
    --session-name: string                      # Name of the session to create
    --session-serialization: bool                    # Save sessions so they can be resurrected
    --show-release-notes: bool                       # Show the release notes after an upgrade
    --show-setup-screen: bool                        # Offer desktop setup screen at startup
    --show-startup-tips: bool                        # Show tips at startup
    --simplified-ui: bool                            # Draw the UI without special fonts
    --stacked-pane-list: bool                        # Show pane list inside stacks
    --stacked-pane-list-orientation: string@[vertical horizontal]  # Stack title list orientation
    --stacked-resize: bool                           # Stack panes when resizing beyond the edge
    --styled-underlines: bool                        # Support styled underlines
    --support-kitty-graphics-protocol: bool          # Enable Kitty graphics image protocol
    --support-kitty-keyboard-protocol: bool          # Use the kitty keyboard protocol when the terminal has it
    --swap-layout-notification: bool                 # Show notification on swap layout change
    --theme: string@zellij-themes                    # Theme to use
    --theme-dark: string@zellij-themes               # Theme when terminal reports dark palette
    --theme-dir: directory                           # Look for themes in this directory
    --theme-light: string@zellij-themes              # Theme when terminal reports light palette
    --visual-bell: bool                              # Show visual bell flash indicator
    --web-server: bool                               # Ensure local web server starts with session
    --web-sharing: string@[on off disabled]          # Allow sharing new sessions via web server
    --word-separators: string                   # Word delimiter characters for double-click
)

# Options of the prompts that ask for an answer
type zellij-prompt-answer-flags = (
    --default: string                    # Default answer and timeout fallback
    --json                                    # Emit JSON result and exit reason
    (
        --at-mouse                            # Open popup at mouse pointer
        | --at-cursor                         # Open popup below terminal cursor
        | --at-center                         # Open popup centered on screen
    )?
    --capture-all-keys                        # Send bound zellij keys to prompt
    --outside-click: string@[block close]     # Action when clicking outside popup
)

# --- zellij ---------------------------------------------------------------------------------------

# A terminal workspace with batteries included.
@expand zellij-short-names
@example "Start a new named session" "zellij -s <name>"
export extern zellij [
    --session(-s): string@zellij-session-list.value(state: running)  # Name of a new session, or the session to send actions to
    (
        --layout(-l): zellij-layout                # Layout by name or path: a new tab inside a session, else a new session
        | --new-session-with-layout(-n): zellij-layout  # Start a new session with this layout, even inside one
        | --layout-string: string             # Raw KDL layout string
    )?
    --config(-c): path                             # Use this configuration file
    --config-dir: directory                        # Use this configuration directory
    --data-dir: directory                          # Look for plugins in this directory
    --max-panes: int                          # Most panes on screen; opening more closes old ones
    --debug(-d)                                    # Write debug information
]

# Print help or the version.
@expand zellij-short-names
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

# --- zellij options & setup & web -----------------------------------------------------------------

# Change the behaviour of zellij.
export extern "zellij options" [
    ...zellij-options-flags
    --help(-h)  # Print help
]

# Set up zellij and check its configuration.
export extern "zellij setup" [
    (
        --check                                          # Check the configuration and show the directories in use
        | --dump-config                                  # Print the default configuration
        | --dump-layout: string@zellij-layouts           # Print a layout
        | --dump-swap-layout: string@zellij-layouts      # Print a layout's swap layouts
        | --dump-keybinds: zellij-keybind-preset         # Dump keybinding preset KDL to stdout
        | --dump-plugins?: directory                     # Write the built-in plugins to a directory
        | --generate-auto-start: string@[bash fish zsh]  # Print code that starts zellij with a shell
        | --generate-completion: string@$zellij_shells   # Print completions for a shell
    )?
    --clean     # Ignore the configuration file and use the defaults
    --help(-h)  # Print help
]

# Install desktop integration or save keybinding preset.
@requires [--replace-existing] [--copy-to-permanent-folder]
export extern "zellij setup" [
    --install-desktop-entry                    # Install desktop launcher and icons
    --uninstall-desktop-entry                  # Remove installed desktop launcher
    --copy-to-permanent-folder                 # Copy zellij binary to permanent folder
    --replace-existing                         # Overwrite existing file at destination
    --make-default-terminal                    # Register zellij as default terminal
    --keybinding-preset: zellij-keybind-preset # Save keybinding preset to config
    --help(-h)                                 # Print help
]

# Stop the web server, or manage its login tokens.
export extern "zellij web" [
    (
        --stop                        # Stop the server
        | --create-token              # Create a login token, shown only once
        | --create-read-only-token    # Create a login token that can only watch sessions
        | --revoke-token: string # Revoke the login token of this name
        | --revoke-all-tokens         # Revoke every login token
        | --list-tokens               # List the login tokens' names and creation dates
    )
]

# Show whether the web server is running.
@requires [--timeout] [--status]
export extern "zellij web" [
    --status                       # Show whether the server is running
    --timeout: int                 # Seconds to wait for the answer (default 30)
    --ip: string                   # Address of the server (default 127.0.0.1)
    --port: int                    # Port of the server (default 8082)
    --server-startup-timeout: int  # Seconds to wait for the server to start (Windows)
    --token-name: string           # Name of the login token
    --help(-h)                       # Print help
]

# Serve terminal sessions over the web.
export extern "zellij web" [
    --start                        # Start the server (the default)
    --daemonize(-d)                # Run the server in the background
    --server-startup-timeout: int  # Seconds to wait for the server to start (Windows)
    --token-name: string           # Name of the login token
    --ip: string                   # Address to listen on (default 127.0.0.1)
    --port: int                    # Port to listen on (default 8082)
    --cert: path                     # TLS certificate, needed unless listening on 127.0.0.1
    --key: path                      # TLS key, needed unless listening on 127.0.0.1
    --help(-h)                       # Print help
]

# --- zellij subscribe, events, prompt & terminal ---------------------------------------------------

# Subscribe to pane render updates (viewport and scrollback).
export extern "zellij subscribe" [
    (--pane-id(-p)*: ...zellij-pane-id)  # Panes to subscribe to
    --scrollback(-s)?: int               # Include the scrollback: all of it, or this many lines
    --format(-f): string@[raw json]      # Output format (default raw)
    --ansi                               # Keep the ANSI styling
    --help(-h)                           # Print help
]

# Stream session events (panes, tabs, focus, modes, clients) as JSON lines.
export extern "zellij events" [
    --type(-t)*: ...string@$zellij_event_types  # Only events of these types
    --pane-id(-p)*: ...zellij-pane-id           # Only events about these panes
    --tab-id*: ...int                           # Only events about these tabs (stable ids)
    --no-initial-state                          # Leave out the initial snapshot
    --help(-h)                                  # Print help
]

# Show an interactive UI prompt in the session and print the answer.
@global [--title --timeout]
export extern "zellij prompt" [
    --title: string    # Title shown at top of popup
    --timeout: string  # Popup timeout duration (e.g. 30s)
    --help(-h)              # Print help
]

# Ask a yes/no confirmation question.
export extern "zellij prompt confirm" [
    message?: string  # Question text to display
    --yes: string     # Confirm button label
    --no: string      # Cancel button label
    ...zellij-prompt-answer-flags
    --help(-h)             # Print help
]

# Choose one or more items from arguments or stdin.
export extern "zellij prompt choose" [
    ...items: string                           # Candidate items to choose from
    --item*: [value: string "=" label: text]   # Explicit value=Label item pair
    --multi                                         # Allow selecting multiple items
    --labels                                        # Parse stdin lines as value<TAB>label
    --null(-0)                                      # Use NUL-separated input and output
    --selected*: string                        # Pre-select item value
    ...zellij-prompt-answer-flags
    --help(-h)                                      # Print help
]

# Ask for a single line of text input.
export extern "zellij prompt input" [
    message?: string      # Input field label
    --placeholder: string # Placeholder shown while empty
    --validate: string    # Regex pattern answer must match
    --required                 # Reject empty input
    ...zellij-prompt-answer-flags
    --help(-h)                 # Print help
]

# Ask for an integer value.
export extern "zellij prompt number" [
    message?: string  # Number field label
    --min: int        # Minimum allowed integer
    --max: int        # Maximum allowed integer
    --step: int       # Arrow-key increment step
    ...zellij-prompt-answer-flags
    --help(-h)             # Print help
]

# Ask for an on/off boolean toggle.
export extern "zellij prompt toggle" [
    message?: string  # Toggle label
    ...zellij-prompt-answer-flags
    --help(-h)             # Print help
]

# Choose one option from a dropdown list.
export extern "zellij prompt select" [
    message?: string   # Dropdown field label
    ...options: string # Dropdown choices
    ...zellij-prompt-answer-flags
    --help(-h)              # Print help
]

# Show a popup menu and print the chosen item.
export extern "zellij prompt menu" [
    ...items: string                           # Menu items
    --item*: [value: string "=" label: text]   # Explicit value=Label menu entry
    ...zellij-prompt-answer-flags
    --help(-h)                                      # Print help
]

# Show a multi-field JSON form and print one JSON object.
export extern "zellij prompt form" [
    --spec: path  # JSON form specification file
    ...zellij-prompt-answer-flags
    --help(-h)    # Print help
]

# Show a non-focusing notification popup and return immediately.
export extern "zellij prompt notify" [
    message?: string                      # Notification message text
    --at: string@$zellij_popup_placements      # Screen placement for notice
    --no-pane-name                             # Omit sender pane name line
    --no-tab-name                              # Omit sender tab name line
    --help(-h)                                 # Print help
]

# Print help for a prompt element.
export extern "zellij prompt help" [
    element?: string@[confirm choose input number toggle select menu form notify]  # Prompt element to describe
]

# Open a session directly in the standalone Zellij terminal window.
@at-most-one [--watch --create]
@at-most-one [--watch --force-run-commands]
@at-most-one [--watch --index]
@at-most-one [--inbox --sessions]
@at-most-one [--inbox --standalone]
@at-most-one [--inbox --watch]
@at-most-one [--sessions --standalone]
@at-most-one [--sessions --watch]
@at-most-one [-e --watch]
@at-most-one [-e --inbox]
@at-most-one [-e --sessions]
export extern "zellij terminal" [
    --create(-c)                                              # Create session if missing
    --index: int                                         # Attach to session by creation index
    --force-run-commands(-f)                                  # Run resurrected commands immediately
    --token(-t): string                                  # Auth token for remote session
    --remember(-r)                                            # Save remote auth for 4 weeks
    --forget                                                  # Clear saved remote session auth
    --ca-cert: path                                           # Custom PEM CA certificate file
    --insecure                                                # Skip TLS certificate verification
    --watch                                                   # Follow first client read-only
    --startup-mode: string@[windowed maximized fullscreen remember]  # Initial window display mode
    --standalone                                              # Run separate window without tray app
    --socket-dir: directory                                   # Custom session socket directory
    --inbox                                                   # Toggle desktop app inbox panel
    --sessions                                                # Toggle desktop app sessions panel
    -e: ...string@command                                        # Run this command (and the rest of the line) in the first pane
    --working-directory: directory                            # Initial working directory
    --hold                                                    # Keep -e command pane open after exit
    --help(-h)                                                # Print help
    session_name?: zellij-session-or-url  # The session to attach to, create or resurrect
]

# Open a session in the standalone Zellij terminal window with an initial command after `--`.
export extern "zellij terminal" [
    --create(-c)                                              # Create session if missing
    --index: int                                         # Attach to session by creation index
    --force-run-commands(-f)                                  # Run resurrected commands immediately
    --token(-t): string                                  # Auth token for remote session
    --remember(-r)                                            # Save remote auth for 4 weeks
    --forget                                                  # Clear saved remote session auth
    --ca-cert: path                                           # Custom PEM CA certificate file
    --insecure                                                # Skip TLS certificate verification
    --close-on-exit                                           # Close initial command pane on exit
    --start-suspended                                         # Wait for ENTER before initial command
    --startup-mode: string@[windowed maximized fullscreen remember]  # Initial window display mode
    --standalone                                              # Run separate window without tray app
    --socket-dir: directory                                   # Custom session socket directory
    --working-directory: directory                            # Initial working directory
    --hold                                                    # Keep command pane open after exit
    --help(-h)                                                # Print help
    session_name?: zellij-session-or-url                      # Session name or remote URL
    --
    ...initial_command: string                           # Initial command for first pane
]

# Open the session with these runtime options.
export extern "zellij terminal options" [
    ...zellij-options-flags
    --help(-h)  # Print help
]

# --- zellij sessions, run, plugin, edit & pipe ---------------------------------------------------

# List the sessions.
@example "List existing sessions" "zellij ls"
export extern "zellij list-sessions(ls)" [
    --no-formatting(-n)  # Don't colour the output
    --short(-s)          # Print only the session names
    --reverse(-r)        # List the oldest session first
    --help(-h)           # Print help
]

# List the plugin aliases.
export extern "zellij list-aliases(la)" [
    --help(-h)  # Print help
]

# Attach to a session.
export extern "zellij attach(a)" [
    (
        --create(-c)             # Create the session if it does not exist
        | --create-background(-b)  # Create the session detached, in the background
    )?
    --index: int            # Attach to the session at this position, oldest first
    --force-run-commands(-f)     # Run a resurrected session's commands at once
    --token(-t): string     # Auth token for remote session URL
    --remember(-r)               # Save remote session auth for 4 weeks
    --forget                     # Delete saved remote auth before connecting
    --ca-cert: path              # Custom CA certificate PEM file
    --insecure                   # Skip TLS certificate validation
    --help(-h)                   # Print help
    session_name?: zellij-session-or-url  # The session to attach to or resurrect
]

# Attach to or create a session running an initial command after `--`.
export extern "zellij attach(a)" [
    (
        --create(-c)             # Create the session if it does not exist
        | --create-background(-b)  # Create the session detached, in the background
    )?
    --index: int            # Attach to the session at this position, oldest first
    --force-run-commands(-f)     # Run a resurrected session's commands at once
    --token(-t): string     # Auth token for remote session URL
    --remember(-r)               # Save remote session auth for 4 weeks
    --forget                     # Delete saved remote auth before connecting
    --ca-cert: path              # Custom CA certificate PEM file
    --insecure                   # Skip TLS certificate validation
    --close-on-exit              # Close initial command pane when it exits
    --start-suspended            # Wait for ENTER before initial command
    --help(-h)                   # Print help
    session_name?: zellij-session-or-url  # The session to attach to or resurrect
    --
    ...initial_command: string       # Command for first pane on creation
]

# Attach with these runtime options for the session.
export extern "zellij attach options" [
    ...zellij-options-flags
    --help(-h)  # Print help
]

# Watch an active session read-only.
export extern "zellij watch(w)" [
    session_name?: string@zellij-session-list.value(state: running)  # The running session to watch
    --help(-h)                                            # Print help
]

# Kill a session.
export extern "zellij kill-session(k)" [
    target_session?: string@zellij-session-list.value(state: running)  # The running session to kill
    --help(-h)                                              # Print help
]

# Delete a session that has exited.
export extern "zellij delete-session(d)" [
    --force(-f)                                                # Kill the session first if it is running
    target_session?: string@zellij-deletable  # The session to delete
    --help(-h)                                                 # Print help
]

# Kill every session.
export extern "zellij kill-all-sessions(ka)" [
    --yes(-y)   # Don't ask for confirmation
    --help(-h)  # Print help
]

# Delete every exited session.
export extern "zellij delete-all-sessions(da)" [
    --yes(-y)    # Don't ask for confirmation
    --force(-f)  # Kill the running sessions first
    --help(-h)   # Print help
]

# Run a command in a new pane.
@at-most-one [--floating --direction --in-place]
@at-most-one [--floating --direction --stacked]
@at-most-one [--tab-id --near-current-pane]
@at-most-one [--tab-id --in-place]
@requires [--x --y --width --height --pinned] [--floating]
@requires [--close-replaced-pane] [--in-place]
export extern "zellij run(r)" [
    --direction(-d): zellij-direction      # Where to open the new pane
    --cwd: directory                       # Directory the command runs in
    --floating(-f)                         # Open a floating pane
    --in-place(-i)                         # Replace the focused pane, until the command exits
    --close-replaced-pane                  # Close replaced pane instead of suspending
    --name(-n): string                # Name of the pane
    --close-on-exit(-c)                    # Close the pane when the command exits
    --start-suspended(-s)                  # Wait for ENTER before running the command
    --notify                               # Notify when command finishes or quiets
    --x(-x): zellij-coord                  # Floating pane X coordinate
    --y(-y): zellij-coord                  # Floating pane Y coordinate
    --width: zellij-size                   # Width of the floating pane, in cells or a percentage
    --height: zellij-size                  # Height of the floating pane, in cells or a percentage
    --pinned: bool                         # Keep the floating pane on top
    --stacked                              # Add pane to stack
    (
        --blocking                         # Block until command exits and pane closes
        | --block-until-exit-success       # Block until exit 0 or pane closes
        | --block-until-exit-failure       # Block until non-zero exit or pane closes
        | --block-until-exit               # Block until command exits or pane closes
    )?
    --near-current-pane                    # Place near calling pane, not client focus
    --no-focus                             # Do not move client focus to new pane
    --borderless(-b): bool                 # Start pane without border frame
    --tab-id: int                     # Target tab by stable ID
    --border-style: zellij-border-style    # Override border line style
    --help(-h)                             # Print help
    --
    ...command: string@command             # The command to run
]

# Load a plugin.
@at-most-one [--floating --in-place]
@at-most-one [--tab-id --in-place]
@requires [--x --y --width --height --pinned] [--floating]
@requires [--close-replaced-pane] [--in-place]
export extern "zellij plugin(p)" [
    --configuration(-c): zellij-kv-list    # Plugin configuration, key=value pairs separated by commas
    --floating(-f)                         # Open the plugin in a floating pane
    --in-place(-i)                         # Replace the focused pane with the plugin
    --close-replaced-pane                  # Close replaced pane instead of suspending
    --skip-plugin-cache(-s)                # Load the plugin anew, not from the cache
    --x(-x): zellij-coord                  # Floating pane X coordinate
    --y(-y): zellij-coord                  # Floating pane Y coordinate
    --width: zellij-size                   # Width of the floating pane, in cells or a percentage
    --height: zellij-size                  # Height of the floating pane, in cells or a percentage
    --pinned: bool                         # Keep the floating pane on top
    --no-focus                             # Open plugin without changing focus
    --borderless(-b): bool                 # Start plugin pane without border
    --tab-id: int                     # Target tab by stable ID
    --border-style: zellij-border-style    # Override border line style
    --help(-h)                             # Print help
    url: zellij-plugin-url                 # The plugin: an alias, zellij:name, file:path.wasm or a URL
]

# Edit a file in a new pane with $EDITOR or $VISUAL.
@at-most-one [--floating --direction --in-place]
@at-most-one [--tab-id --near-current-pane]
@at-most-one [--tab-id --in-place]
@requires [--x --y --width --height --pinned] [--floating]
@requires [--close-replaced-pane] [--in-place]
export extern "zellij edit(e)" [
    file: path                             # The file to edit
    --line-number(-l): int            # Open the file at this line
    --direction(-d): zellij-direction      # Where to open the new pane
    --in-place(-i)                         # Replace the focused pane, until the editor exits
    --close-replaced-pane                  # Close replaced pane instead of suspending
    --floating(-f)                         # Open a floating pane
    --cwd: directory                       # Directory the editor runs in
    --x(-x): zellij-coord                  # Floating pane X coordinate
    --y(-y): zellij-coord                  # Floating pane Y coordinate
    --width: zellij-size                   # Width of the floating pane, in cells or a percentage
    --height: zellij-size                  # Height of the floating pane, in cells or a percentage
    --pinned: bool                         # Pin floating pane always on top
    --near-current-pane                    # Place near calling pane, not client focus
    --no-focus                             # Open editor without changing focus
    --borderless(-b): bool                 # Start editor pane without border
    --tab-id: int                     # Target tab by stable ID
    --border-style: zellij-border-style    # Override border line style
    --help(-h)                             # Print help
]

# Send data to plugins, launching them if they are not running.
export extern "zellij pipe" [
    payload?: string                         # The data to send; standard input when absent
    --name(-n): string                       # Name of the pipe
    --args(-a): zellij-kv-list                    # Arguments for the pipe, key=value pairs separated by commas
    --plugin(-p): zellij-plugin-url               # Send to this plugin, launching it if it isn't running
    --plugin-configuration(-c): zellij-kv-list    # Configuration of the plugin, key=value pairs separated by commas
    --help(-h)                                    # Print help
]

# --- zellij action --------------------------------------------------------------------------------

# Send actions to a session: the one -s names, else the one this shell runs in.
export extern "zellij action(ac)" [
    --help(-h)  # Print help
]

# Print help for an action.
export extern "zellij action help" [
    action?: string@$zellij_actions  # The action to describe
]

# Apply a named floating swap layout without changing focus.
export extern "zellij action apply-floating-swap-layout" [
    name: string      # Floating swap layout name
    --tab-id(-t): int # Target tab by stable ID
    --help(-h)             # Print help
]

# Apply a named tiled swap layout without changing focus.
export extern "zellij action apply-tiled-swap-layout" [
    name: string      # Tiled swap layout name
    --tab-id(-t): int # Target tab by stable ID
    --help(-h)             # Print help
]

# Check whether floating panes are visible in a tab.
export extern "zellij action are-floating-panes-visible" [
    --tab-id(-t): int # Target tab by stable ID
    --help(-h)             # Print help
]

# Update position, size, pin, or border of a floating pane.
export extern "zellij action change-floating-pane-coordinates" [
    (--pane-id(-p): zellij-pane-id)  # The pane
    --x(-x): zellij-coord                  # Floating pane X coordinate
    --y(-y): zellij-coord                  # Floating pane Y coordinate
    --width: zellij-size                   # Floating pane width
    --height: zellij-size                  # Floating pane height
    --pinned: bool                         # Pin floating pane on top
    --borderless(-b): bool                 # Remove or restore pane border
    --border-style: zellij-border-style    # Override border line style
    --help(-h)                             # Print help
]

# Remove the contents of the focused pane.
export extern "zellij action clear" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Close the focused pane.
export extern "zellij action close-pane" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Close the focused tab.
export extern "zellij action close-tab" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Close a tab by its stable numeric ID.
export extern "zellij action close-tab-by-id" [
    id: int  # Stable tab ID to close
    --help(-h)    # Print help
]

# Print active tab name and ID (or full JSON).
export extern "zellij action current-tab-info" [
    --json(-j)  # Output full tab info as JSON
    --help(-h)  # Print help
]

# Detach from the session.
export extern "zellij action detach" [
    --help(-h)  # Print help
]

# Dismiss non-focusing information popups.
export extern "zellij action dismiss-info-popups" [
    --help(-h)  # Print help
]

# Print the session's layout.
export extern "zellij action dump-layout" [
    --help(-h)  # Print help
]

# Write the focused pane's contents to a file.
export extern "zellij action dump-screen" [
    --path: path                   # Destination file (stdout if omitted)
    --full(-f)                     # Include the whole scrollback
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --ansi(-a)                     # Preserve ANSI escape sequences
    --help(-h)                     # Print help
]

# Open a file in a new pane with $EDITOR.
@at-most-one [--floating --direction --in-place]
@at-most-one [--tab-id --near-current-pane]
@at-most-one [--tab-id --in-place]
@requires [--x --y --width --height --pinned] [--floating]
@requires [--close-replaced-pane] [--in-place]
export extern "zellij action edit" [
    file: path                             # The file to edit
    --direction(-d): zellij-direction      # Where to open the new pane
    --line-number(-l): int            # Open the file at this line
    --floating(-f)                         # Open a floating pane
    --in-place(-i)                         # Replace the focused pane, until the editor exits
    --close-replaced-pane                  # Close replaced pane instead of suspending
    --cwd: directory                       # Directory the editor runs in
    --x(-x): zellij-coord                  # Floating pane X coordinate
    --y(-y): zellij-coord                  # Floating pane Y coordinate
    --width: zellij-size                   # Width of the floating pane, in cells or a percentage
    --height: zellij-size                  # Height of the floating pane, in cells or a percentage
    --pinned: bool                         # Pin floating pane always on top
    --near-current-pane                    # Place near calling pane, not client focus
    --no-focus                             # Open editor without changing focus
    --borderless(-b): bool                 # Start editor pane without border
    --tab-id: int                     # Target tab by stable ID
    --border-style: zellij-border-style    # Override border line style
    --help(-h)                             # Print help
]

# Open the focused pane's scrollback in $EDITOR.
export extern "zellij action edit-scrollback" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --ansi(-a)                     # Preserve ANSI escape sequences
    --help(-h)                     # Print help
]

# Focus the previously focused pane.
export extern "zellij action focus-last-pane" [
    --help(-h)  # Print help
]

# Focus the next pane.
export extern "zellij action focus-next-pane" [
    --help(-h)  # Print help
]

# Focus a specific pane by ID.
export extern "zellij action focus-pane-id" [
    pane_id: zellij-pane-id  # Target pane ID to focus
    --help(-h)               # Print help
]

# Focus the previous pane.
export extern "zellij action focus-previous-pane" [
    --help(-h)  # Print help
]

# Jump to the next pane needing attention across sessions.
export extern "zellij action go-to-next-attention" [
    --help(-h)  # Print help
]

# Go forward in client session history.
export extern "zellij action go-to-next-session" [
    --help(-h)  # Print help
]

# Go to the next tab.
export extern "zellij action go-to-next-tab" [
    --help(-h)  # Print help
]

# Go back in client session history.
export extern "zellij action go-to-previous-session" [
    --help(-h)  # Print help
]

# Go to the previous tab.
export extern "zellij action go-to-previous-tab" [
    --help(-h)  # Print help
]

# Go to the tab at a position.
export extern "zellij action go-to-tab" [
    index: int@zellij-tab-indexes  # Position of the tab, starting at 1
    --help(-h)                     # Print help
]

# Switch to tab by stable numeric ID.
export extern "zellij action go-to-tab-by-id" [
    id: int  # Stable tab ID
    --help(-h)    # Print help
]

# Go to the tab of a name.
export extern "zellij action go-to-tab-name" [
    name: string@zellij-tab-names  # Name of the tab
    --create(-c)                   # Create the tab if there is none of that name
    --help(-h)                     # Print help
]

# Scroll down half a page in the focused pane.
export extern "zellij action half-page-scroll-down" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Scroll up half a page in the focused pane.
export extern "zellij action half-page-scroll-up" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Hide named UI bars (or all bars if none named).
export extern "zellij action hide-bars" [
    ...bars: zellij-bar  # Bars or plugins to hide
    --help(-h)           # Print help
]

# Hide all floating panes in a tab.
export extern "zellij action hide-floating-panes" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Toggle ignoring new output notifications for a pane.
export extern "zellij action ignore-pane-output" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Launch a plugin, or focus it if it is already running.
@at-most-one [--floating --in-place]
@at-most-one [--tab-id --in-place]
@requires [--close-replaced-pane] [--in-place]
export extern "zellij action launch-or-focus-plugin" [
    url: zellij-plugin-url                 # The plugin
    --floating(-f)                         # Open the plugin in a floating pane
    --in-place(-i)                         # Replace focused pane temporarily
    --close-replaced-pane                  # Close replaced pane instead of suspending
    --move-to-focused-tab(-m)              # Move the plugin to the focused tab if it is elsewhere
    --configuration(-c): zellij-kv-list    # Plugin configuration, key=value pairs separated by commas
    --skip-plugin-cache(-s)                # Load the plugin anew, not from the cache
    --tab-id: int                     # Target tab by stable ID
    --help(-h)                             # Print help
]

# Launch a new instance of a plugin.
@at-most-one [--floating --in-place]
@at-most-one [--tab-id --in-place]
@requires [--close-replaced-pane] [--in-place]
export extern "zellij action launch-plugin" [
    url: zellij-plugin-url                 # The plugin
    --floating(-f)                         # Open the plugin in a floating pane
    --in-place(-i)                         # Replace focused pane temporarily
    --close-replaced-pane                  # Close replaced pane instead of suspending
    --configuration(-c): zellij-kv-list    # Plugin configuration, key=value pairs separated by commas
    --skip-plugin-cache(-s)                # Load the plugin anew, not from the cache
    --no-focus                             # Open plugin without changing focus
    --tab-id: int                     # Target tab by stable ID
    --help(-h)                             # Print help
]

# List the clients attached to the session.
export extern "zellij action list-clients" [
    --help(-h)  # Print help
]

# List all panes in the session as table or JSON.
export extern "zellij action list-panes" [
    --tab(-t)       # Include tab name, position, and ID
    --command(-c)   # Include running command details
    --state(-s)     # Include pane focus/float/exit state
    --geometry(-g)  # Include pane position and size
    --all(-a)       # Include all available pane fields
    --json(-j)      # Output pane list as JSON
    --help(-h)      # Print help
]

# List all tabs in the session as table or JSON.
export extern "zellij action list-tabs" [
    --state(-s)       # Include active/fullscreen/sync state
    --dimensions(-d)  # Include viewport and display dimensions
    --panes(-p)       # Include pane counts per tab
    --layout(-l)      # Include swap layout name and dirty state
    --all(-a)         # Include all available tab fields
    --json(-j)        # Output tab list as JSON
    --help(-h)        # Print help
]

# Mark all panes across running sessions as seen.
export extern "zellij action mark-all-seen" [
    --this-session  # Mark only panes in current session
    --help(-h)      # Print help
]

# Mark a pane as seen, clearing unread attention events.
export extern "zellij action mark-pane-seen" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Move the focus to the pane in a direction.
export extern "zellij action move-focus" [
    direction: zellij-direction  # Where to move the focus
    --help(-h)                   # Print help
]

# Move the focus to the pane in a direction, or to the next tab at the screen's edge.
export extern "zellij action move-focus-or-tab" [
    direction: zellij-direction  # Where to move the focus
    --help(-h)                   # Print help
]

# Move the focused pane in a direction, or rotate it forwards.
export extern "zellij action move-pane" [
    direction?: zellij-direction   # Where to move the pane (default: rotate forwards)
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Rotate the focused pane backwards.
export extern "zellij action move-pane-backwards" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Move the focused tab.
export extern "zellij action move-tab" [
    direction: string@[left right]  # Which way to move the tab
    --tab-id(-t): int          # Target tab by stable ID
    --help(-h)                      # Print help
]

# Toggle attention mute status for a pane.
export extern "zellij action mute-pane" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Toggle attention mute status for the entire session.
export extern "zellij action mute-session" [
    --help(-h)  # Print help
]

# Toggle attention mute status for all panes in a tab.
export extern "zellij action mute-tab" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Open a new pane, running a command or a plugin.
@at-most-one [--floating --direction --in-place]
@at-most-one [--floating --direction --stacked]
@at-most-one [--plugin --direction]
@at-most-one [--pane-id --near-current-pane]
@at-most-one [--tab-id --near-current-pane]
@at-most-one [--tab-id --in-place]
@requires [--x --y --width --height --pinned] [--floating]
@requires [--close-replaced-pane --pane-id] [--in-place]
export extern "zellij action new-pane" [
    --direction(-d): zellij-direction      # Where to open the new pane
    --plugin(-p): zellij-plugin-url        # Load this plugin in the pane
    --cwd: directory                       # Directory the pane starts in
    --floating(-f)                         # Open a floating pane
    --in-place(-i)                         # Replace the focused pane
    --close-replaced-pane                  # Close replaced pane instead of suspending
    --pane-id: zellij-pane-id              # Pane ID to replace with --in-place
    --name(-n): string                # Name of the pane
    --close-on-exit(-c)                    # Close the pane when its command exits
    --start-suspended(-s)                  # Wait for ENTER before running the command
    --notify                               # Notify when command finishes or quiets
    --configuration: zellij-kv-list        # Plugin configuration, key=value pairs separated by commas
    --skip-plugin-cache                    # Load the plugin anew, not from the cache
    --x(-x): zellij-coord                  # Floating pane X coordinate
    --y(-y): zellij-coord                  # Floating pane Y coordinate
    --width: zellij-size                   # Width of the floating pane, in cells or a percentage
    --height: zellij-size                  # Height of the floating pane, in cells or a percentage
    --pinned: bool                         # Pin floating pane always on top
    --stacked                              # Add pane to stack
    (
        --blocking(-b)                     # Block until command exits and pane closes
        | --block-until-exit-success       # Block until exit 0 or pane closes
        | --block-until-exit-failure       # Block until non-zero exit or pane closes
        | --block-until-exit               # Block until command exits or pane closes
    )?
    --near-current-pane                    # Place near calling pane, not client focus
    --no-focus                             # Open pane without changing focus
    --borderless: bool                     # Start pane without border frame
    --tab-id: int                     # Target tab by stable ID
    --border-style: zellij-border-style    # Override border line style
    --help(-h)                             # Print help
    --
    ...command: string@command             # The command to run in the pane
]

# Open a new tab.
@requires [--layout-dir] [--layout]
@at-most-one [--initial-plugin --close-on-exit]
@at-most-one [--initial-plugin --start-suspended]
@at-most-one [--initial-plugin --block-until-exit-success]
@at-most-one [--initial-plugin --block-until-exit-failure]
@at-most-one [--initial-plugin --block-until-exit]
export extern "zellij action new-tab" [
    (
        --layout(-l): zellij-layout-in     # Layout of the new tab
        | --layout-string: string     # Raw KDL layout string
    )?
    --layout-dir: directory                # Look for layouts in this directory
    --name(-n): string                # Name of the new tab
    --cwd(-c): directory                   # Directory the tab's panes start in
    --initial-plugin: zellij-plugin-url    # Initial plugin to load in tab
    --close-on-exit                        # Close command pane on exit
    --start-suspended                      # Wait for ENTER before initial command
    (
        --block-until-exit-success         # Block until exit 0 or pane closes
        | --block-until-exit-failure       # Block until non-zero exit or pane closes
        | --block-until-exit               # Block until command exits or pane closes
    )?
    --no-focus                             # Create tab without switching focus
    --help(-h)                             # Print help
    --
    ...initial_command: string@command     # Optional initial command for tab
]

# Switch to the next swap layout.
export extern "zellij action next-swap-layout" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Open the right-click context menu for the focused pane.
export extern "zellij action open-context-menu" [
    --help(-h)  # Print help
]

# Override layout of the active tab or session from a layout file or name.
export extern "zellij action override-layout" [
    layout: zellij-layout-in               # Layout name, URL, or file path
    --layout-dir: directory                # Directory to look for layouts
    --retain-existing-terminal-panes       # Keep extra terminal panes
    --retain-existing-plugin-panes         # Keep extra plugin panes
    --apply-only-to-active-tab             # Override active tab only
    --help(-h)                             # Print help
]

# Override layout of the active tab or session from a raw KDL string.
export extern "zellij action override-layout" [
    --layout-string: string           # Raw KDL layout string
    --layout-dir: directory                # Directory to look for layouts
    --retain-existing-terminal-panes       # Keep extra terminal panes
    --retain-existing-plugin-panes         # Keep extra plugin panes
    --apply-only-to-active-tab             # Override active tab only
    --help(-h)                             # Print help
]

# Scroll down a page in the focused pane.
export extern "zellij action page-scroll-down" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Scroll up a page in the focused pane.
export extern "zellij action page-scroll-up" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Paste text into a pane using bracketed paste mode.
export extern "zellij action paste" [
    chars: string             # Text string to paste
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Send data to plugins, launching them if they are not running.
@requires [--popup-no-focus --popup-capture-all-keys --popup-outside-click] [--popup]
@at-most-one [--popup-no-focus --popup-capture-all-keys]
@at-most-one [--popup-no-focus --popup-outside-click]
export extern "zellij action pipe" [
    payload?: string                              # The data to send; standard input when absent
    --name(-n): string                            # Name of the pipe
    --args(-a): zellij-kv-list                         # Arguments for the pipe, key=value pairs separated by commas
    --plugin(-p): zellij-plugin-url                    # Send to this plugin, launching it if it isn't running
    --plugin-configuration(-c): zellij-kv-list         # Configuration of the plugin, key=value pairs separated by commas
    --force-launch-plugin(-l)                          # Launch a new instance of the plugin even if one is running
    --skip-plugin-cache(-s)                            # Load the plugin anew, not from the cache
    (
        --floating-plugin(-f): bool                    # Launch the plugin floating
        | --in-place-plugin(-i): bool                  # Launch the plugin in place of the focused pane
        | --popup: string@$zellij_popup_placements     # Launch plugin as positioned popup
    )?
    --plugin-cwd(-w): directory                        # Directory the launched plugin runs in
    --plugin-title(-t): string                    # Title of the launched plugin's pane
    --popup-no-focus                                   # Do not focus popup for keyboard input
    --popup-capture-all-keys                           # Forward bound zellij keys to popup
    --popup-outside-click: string@[block close]        # Action when clicking outside popup
    --help(-h)                                         # Print help
]

# Switch to the previous swap layout.
export extern "zellij action previous-swap-layout" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Print the names of the tabs.
export extern "zellij action query-tab-names" [
    --help(-h)  # Print help
]

# Rename the focused pane.
export extern "zellij action rename-pane" [
    name: string              # The new name
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Rename the session.
export extern "zellij action rename-session" [
    name: string  # The new name
    --help(-h)         # Print help
]

# Rename the focused tab.
export extern "zellij action rename-tab" [
    name: string       # The new name
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Rename a tab by its stable numeric ID.
export extern "zellij action rename-tab-by-id" [
    id: int       # Stable tab ID
    name: string  # New tab title
    --help(-h)         # Print help
]

# Grow or shrink the focused pane at a border.
export extern "zellij action resize" [
    resize: string@[increase decrease "+" "-"]  # Grow or shrink
    direction?: zellij-direction                # The border to move (default: all of them)
    --pane-id(-p): zellij-pane-id               # Target pane ID
    --help(-h)                                  # Print help
]

# Save current session state to disk immediately.
export extern "zellij action save-session" [
    --help(-h)  # Print help
]

# Scroll down in the focused pane.
export extern "zellij action scroll-down" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Scroll down to the bottom of the focused pane.
export extern "zellij action scroll-to-bottom" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Scroll up to the top of the focused pane.
export extern "zellij action scroll-to-top" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Scroll up in the focused pane.
export extern "zellij action scroll-up" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Send key chords to a pane (e.g. "Ctrl a", "F1").
export extern "zellij action send-keys" [
    ...keys: string           # Key chords to send
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Switch session theme to configured dark theme.
export extern "zellij action set-dark-theme" [
    --help(-h)  # Print help
]

# Switch session theme to configured light theme.
export extern "zellij action set-light-theme" [
    --help(-h)  # Print help
]

# Change border line style of an existing pane.
export extern "zellij action set-pane-border-style" [
    (--pane-id(-p): zellij-pane-id)  # The pane
    --border-style: zellij-border-style    # New border line style
    --help(-h)                             # Print help
]

# Set whether a pane is borderless or bordered.
export extern "zellij action set-pane-borderless" [
    (--pane-id(-p): zellij-pane-id)  # The pane
    --borderless(-b)               # Make pane borderless (bordered if omitted)
    --help(-h)                     # Print help
]

# Set or reset foreground and background colors of a pane.
@at-most-one [--reset --fg]
@at-most-one [--reset --bg]
export extern "zellij action set-pane-color" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --fg: string              # Foreground color (e.g. #00e000)
    --bg: string              # Background color (e.g. #001a3a)
    --reset                        # Reset pane colors to defaults
    --help(-h)                     # Print help
]

# Set UI pane frame drawing style.
export extern "zellij action set-pane-frame-style" [
    style: string@[full titles none]  # Frame style to apply
    --help(-h)                        # Print help
]

# Clear custom resurrection command for a terminal pane.
export extern "zellij action set-resurrect-command" [
    --pane-id(-p): zellij-pane-id  # Target terminal pane ID
    --clear                        # Clear saved resurrect command
    --help(-h)                     # Print help
]

# Set custom command used when resurrecting a terminal pane.
export extern "zellij action set-resurrect-command" [
    --pane-id(-p): zellij-pane-id  # Target terminal pane ID
    --cwd: directory               # Working directory on resurrection
    --help(-h)                     # Print help
    --
    ...command: string@command     # Command and arguments for resurrection
]

# Show all hidden UI bars.
export extern "zellij action show-bars" [
    --help(-h)  # Print help
]

# Show all floating panes in a tab.
export extern "zellij action show-floating-panes" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Stack multiple panes together by pane ID.
export extern "zellij action stack-panes" [
    --help(-h)                    # Print help
    --
    ...pane_ids: zellij-pane-id   # Space-separated pane IDs to stack
]

# Start a plugin, or reload it if it is running.
export extern "zellij action start-or-reload-plugin" [
    url: zellij-plugin-url                 # The plugin
    --configuration(-c): zellij-kv-list    # Plugin configuration, key=value pairs separated by commas
    --help(-h)                             # Print help
]

# Switch the input mode of every client of the session.
export extern "zellij action switch-mode" [
    input_mode: string@$zellij_modes  # The mode
    --help(-h)                        # Print help
]

# Switch attached client to another session.
@requires [--layout-dir] [--layout]
export extern "zellij action switch-session" [
    name: string@zellij-session-list.value  # The session to switch to
    --tab-position: int              # 1-based tab position to focus
    --pane-id: zellij-pane-id             # Pane ID to focus on switch
    (
        --layout(-l): zellij-layout-in    # Layout to apply on switch
        | --layout-string: string    # Raw KDL layout string
    )?
    --layout-dir: directory               # Directory to look for layouts
    --cwd(-c): directory                  # Working directory when switching
    --close-current                       # Close current idle session after switch
    --help(-h)                            # Print help
]

# Send what is typed to every pane of the tab, or stop.
export extern "zellij action toggle-active-sync-tab" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Show hidden bars, or hide named bars (all if none named).
export extern "zellij action toggle-bars" [
    ...bars: zellij-bar  # Bars or plugins to toggle
    --help(-h)           # Print help
]

# Show or hide the floating panes of the tab, opening one if there is none.
export extern "zellij action toggle-floating-panes" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Make the focused pane fill the tab, or restore the layout.
export extern "zellij action toggle-fullscreen" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Toggle whether focused live-view mirror resizes source pane.
export extern "zellij action toggle-mirror-resize" [
    --help(-h)  # Print help
]

# Toggle full-display fullscreen (hiding UI bars too).
export extern "zellij action toggle-no-ui-fullscreen" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Toggle borderless state of a pane.
export extern "zellij action toggle-pane-borderless" [
    (--pane-id(-p): zellij-pane-id)  # The pane
    --help(-h)                     # Print help
]

# Embed the focused pane if it floats, or float it if it is embedded.
export extern "zellij action toggle-pane-embed-or-floating" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Show or hide the frames around panes.
export extern "zellij action toggle-pane-frames" [
    --help(-h)  # Print help
]

# Pin the focused floating pane on top, or unpin it.
export extern "zellij action toggle-pane-pinned" [
    --pane-id(-p): zellij-pane-id  # Target floating pane ID
    --help(-h)                     # Print help
]

# Switch back to previous session in client history.
export extern "zellij action toggle-session" [
    --help(-h)  # Print help
]

# Switch stack title list between vertical and horizontal orientation.
export extern "zellij action toggle-stack-list-orientation" [
    --pane-id(-p): zellij-pane-id  # Pane ID inside target stack
    --help(-h)                     # Print help
]

# Toggle between configured dark and light themes.
export extern "zellij action toggle-theme" [
    --help(-h)  # Print help
]

# Toggle desktop app tray/menu-bar icon visibility.
export extern "zellij action toggle-tray-icon" [
    --help(-h)  # Print help
]

# Remove the name given to the focused pane.
export extern "zellij action undo-rename-pane" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Remove the name given to the focused tab.
export extern "zellij action undo-rename-tab" [
    --tab-id(-t): int  # Target tab by stable ID
    --help(-h)              # Print help
]

# Toggle watching a pane for command completion or output silence.
export extern "zellij action watch-pane" [
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Write bytes to the focused pane.
export extern "zellij action write" [
    ...bytes: int             # The bytes, as numbers (13 is ENTER)
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Write characters to the focused pane.
export extern "zellij action write-chars" [
    chars: string             # The characters
    --pane-id(-p): zellij-pane-id  # Target pane ID
    --help(-h)                     # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
