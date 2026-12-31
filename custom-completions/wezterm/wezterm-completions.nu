# Completions for WezTerm (`wezterm` and `wezterm-gui`), a GPU-accelerated terminal emulator and multiplexer.

const wezterm_shells = {
    bash: "Bourne Again SHell completion script"
    elvish: "Elvish shell completion script"
    fish: "Friendly Interactive SHell completion script"
    power-shell: "PowerShell completion script"
    zsh: "Z shell completion script"
    fig: "Fig completion specification"
}

const wezterm_tmux_passthru = {
    disable: "Do not wrap escape sequence for tmux"
    enable: "Always wrap escape sequence for tmux"
    detect: "Auto-detect TMUX environment variable (default)"
}

const wezterm_resample_filters = {
    nearest: "Nearest-neighbor interpolation"
    triangle: "Linear triangle filter"
    catmull-rom: "Cubic Catmull-Rom filter (default)"
    gaussian: "Gaussian filter"
    lanczos3: "Lanczos window-3 filter"
}

const wezterm_resample_formats = {
    png: "Encode resampled image as PNG"
    jpeg: "Encode resampled image as JPEG"
    input: "Preserve input image format (default)"
}

const wezterm_cli_formats = {
    table: "Multi-line space-separated table (default)"
    json: "Pretty-printed JSON array"
}

const wezterm_pane_directions = {options: {case_sensitive: false}, completions: {
    Up: "Adjacent pane above"
    Down: "Adjacent pane below"
    Left: "Adjacent pane to the left"
    Right: "Adjacent pane to the right"
    Next: "Next pane in cycle order"
    Prev: "Previous pane in cycle order"
}}

# Common WezTerm Lua configuration keys and values for `--config name=value`.
@refresh once
def wezterm-config-options [] {
    [
        {key: "font_size", value: "12.0", description: "Base font size in points"}
        {key: "line_height", value: "1.0", description: "Line height multiplier"}
        {key: "cell_width", value: "1.0", description: "Cell width multiplier"}
        {key: "color_scheme", value: "'Builtin Solarized Dark'", description: "Named color scheme"}
        {key: "window_background_opacity", value: "0.95", description: "Window background opacity (0.0 to 1.0)"}
        {key: "macos_window_background_blur", value: "20", description: "macOS window background blur radius"}
        {key: "kde_window_background_blur", value: "true", description: "Enable KDE Wayland background blur"}
        {key: "window_decorations", value: "'RESIZE'", description: "Window border without titlebar"}
        {key: "window_decorations", value: "'TITLE | RESIZE'", description: "Full titlebar and resizable border"}
        {key: "window_decorations", value: "'NONE'", description: "Disable window decorations"}
        {key: "enable_tab_bar", value: "true", description: "Show the tab bar"}
        {key: "enable_tab_bar", value: "false", description: "Hide the tab bar"}
        {key: "hide_tab_bar_if_only_one_tab", value: "true", description: "Auto-hide tab bar when single tab"}
        {key: "use_fancy_tab_bar", value: "true", description: "Use native-style fancy tab bar"}
        {key: "use_fancy_tab_bar", value: "false", description: "Use retro terminal-cell tab bar"}
        {key: "tab_bar_at_bottom", value: "true", description: "Place tab bar at the bottom of the window"}
        {key: "enable_scroll_bar", value: "true", description: "Display vertical scrollbar"}
        {key: "scrollback_lines", value: "3500", description: "Number of scrollback lines per pane"}
        {key: "initial_cols", value: "120", description: "Initial terminal width in columns"}
        {key: "initial_rows", value: "36", description: "Initial terminal height in rows"}
        {key: "default_cursor_style", value: "'SteadyBlock'", description: "Steady block cursor"}
        {key: "default_cursor_style", value: "'BlinkingBlock'", description: "Blinking block cursor"}
        {key: "default_cursor_style", value: "'SteadyBar'", description: "Steady vertical bar cursor"}
        {key: "default_cursor_style", value: "'BlinkingBar'", description: "Blinking vertical bar cursor"}
        {key: "default_cursor_style", value: "'SteadyUnderline'", description: "Steady underline cursor"}
        {key: "front_end", value: "'WebGpu'", description: "Use WebGPU rendering backend"}
        {key: "front_end", value: "'OpenGL'", description: "Use OpenGL rendering backend"}
        {key: "front_end", value: "'Software'", description: "Use CPU software rendering backend"}
        {key: "webgpu_power_preference", value: "'HighPerformance'", description: "Prefer discrete GPU in WebGPU"}
        {key: "webgpu_power_preference", value: "'LowPower'", description: "Prefer integrated GPU in WebGPU"}
        {key: "max_fps", value: "120", description: "Maximum frame rate"}
        {key: "animation_fps", value: "60", description: "Cursor and shader animation frame rate"}
        {key: "audible_bell", value: "'Disabled'", description: "Mute terminal bell audio"}
        {key: "audible_bell", value: "'SystemBeep'", description: "Play system bell sound"}
        {key: "check_for_updates", value: "false", description: "Disable automatic update checks"}
        {key: "window_close_confirmation", value: "'AlwaysPrompt'", description: "Confirm before closing windows"}
        {key: "window_close_confirmation", value: "'NeverPrompt'", description: "Close windows without confirmation"}
        {key: "enable_wayland", value: "true", description: "Enable native Wayland backend on Linux"}
        {key: "enable_wayland", value: "false", description: "Force X11/XWayland on Linux"}
        {key: "enable_kitty_graphics", value: "true", description: "Enable Kitty graphics protocol"}
        {key: "enable_kitty_keyboard", value: "true", description: "Enable Kitty keyboard protocol"}
        {key: "term", value: "'wezterm'", description: "TERM environment variable value"}
        {key: "default_workspace", value: "'default'", description: "Initial multiplexer workspace name"}
    ]
}

const wezterm_domain_prefixes = {
    SSH: "Remote SSH domain (SSH:host)"
    SSHMUX: "Remote multiplexed SSH domain (SSHMUX:host)"
    WSL: "Windows Subsystem for Linux domain (WSL:distro)"
}

# Built-in multiplexer domain names for `wezterm connect` and `--domain`.
@refresh once
def wezterm-domain-presets [] {
    [
        {value: "unix", description: "Default local Unix domain multiplexer"}
        {value: "local", description: "Built-in local process domain"}
    ]
}

# Coordinate origins for `--position [origin:]x,y`.
@refresh once
def wezterm-position-origins [] {
    [
        {value: "screen", description: "Global screen coordinates"}
        {value: "main", description: "Relative to the primary monitor"}
        {value: "active", description: "Relative to the active monitor"}
    ]
}

# Common OpenSSH option names for `wezterm ssh -o name=value`.
@refresh once
def wezterm-ssh-options [] {
    [
        {value: "IdentityFile", description: "Private key file for authentication"}
        {value: "Port", description: "Remote SSH port"}
        {value: "User", description: "Remote login username"}
        {value: "ProxyJump", description: "Jump host specification"}
        {value: "ProxyCommand", description: "Command used to connect to server"}
        {value: "ForwardAgent", description: "Forward SSH authentication agent"}
        {value: "StrictHostKeyChecking", description: "Host key verification policy"}
        {value: "UserKnownHostsFile", description: "Path to user known_hosts file"}
        {value: "ConnectTimeout", description: "Connection timeout in seconds"}
        {value: "ServerAliveInterval", description: "Keepalive interval in seconds"}
    ]
}

# Lua `name=value` configuration override.
type wezterm-config-kv = [key: string@wezterm-config-options.key "=" value: string@wezterm-config-options.value]

# OpenSSH `name=value` configuration override.
type wezterm-ssh-option-kv = [key: string@wezterm-ssh-options "=" value: text]

# Remote SSH destination `[user@]host[:port]`.
type wezterm-ssh-target = [(user: string@users "@")? host: string@hosts (":" port: int)?]

# Multiplexer domain target (`SSH:host`, `SSHMUX:host`, `WSL:distro`, or configured domain name).
type wezterm-connect-domain = [
    prefix: string@$wezterm_domain_prefixes ":" target: string@hosts
    | domain: string@wezterm-domain-presets
]

# Initial window position `[origin:]x,y` (e.g. `10,20`, `main:10,20`, `HDMI-1:10,20`).
type wezterm-gui-position = [(origin: string@wezterm-position-origins ":")? x: int "," y: int]

# iTerm2 image dimension (`auto`, `N` cells, `Npx` pixels, or `N%` terminal percentage).
type wezterm-iterm-dim = ["auto" | amount: int ("px" | "%")?]

# Cell coordinate `x,y` for `wezterm imgcat --position`.
type wezterm-xy = [x: int "," y: int]

# Pixel dimensions `WIDTHxHEIGHT` for `wezterm imgcat --resize`.
type wezterm-wxh = [width: int "x" height: int]

# Global configuration flags shared across `wezterm` and `wezterm-gui`.
type wezterm-global-opts = (
    --skip-config(-n)                   # Skip loading wezterm.lua
    --config-file: path                 # Use specific wezterm.lua configuration file
    --config*: wezterm-config-kv        # Override configuration value as name=value
)

# Flags shared by `start` and `blocking-start` on `wezterm` and `wezterm-gui`.
type wezterm-start-flags = (
    --no-auto-connect                   # Do not connect to connect_automatically domains
    (
        --always-new-process            # Spawn a fresh GUI process instead of reusing an instance
        | --new-tab                     # Spawn a new tab in an existing GUI window
    )?
    --cwd: directory                    # Working directory for the spawned program
    -e: ...string@command                  # Treat remaining arguments as the command to execute
    --class: string                     # Override window class / Wayland app_id
    --workspace: string                 # Override initial multiplexer workspace name
    --position: wezterm-gui-position    # Initial window position ([origin:]x,y)
    --domain: wezterm-connect-domain    # Multiplexer domain in which to spawn
    --attach                            # Attach to existing panes in --domain without spawning prog
    --help(-h)                          # Print help information
)

# Wez's GPU-accelerated terminal emulator and multiplexer.
@global [--skip-config --config-file --config]
@at-most-one [--skip-config --config-file]
@example "Specify the configuration file to use (overrides the normal configuration file resolution)" "wezterm --config-file <path_to_config_file>"
@example "Display help" "wezterm help"
export extern wezterm [
    ...wezterm-global-opts
    -e: ...string@command                  # Start GUI running the following command and arguments
    --help(-h)                          # Print help information
    --version(-V)                       # Print version information
]


# Start the WezTerm GUI, optionally running an alternative program.
@requires [--attach] [--domain]
export extern "wezterm start" [
    ...wezterm-start-flags
    ...prog: string@command             # Program and arguments to execute instead of default shell
]

# Start the WezTerm GUI in foreground blocking mode.
@requires [--attach] [--domain]
export extern "wezterm blocking-start" [
    ...wezterm-start-flags
    ...prog: string@command             # Program and arguments to execute instead of default shell
]

# Establish an SSH session directly in WezTerm.
@example "Establish an `ssh` session in a new Wezterm window" "wezterm ssh <user>@<host>:<port>"
export extern "wezterm ssh" [
    destination: wezterm-ssh-target         # Remote system as [username@]host[:port]
    --ssh-option(-o)*: wezterm-ssh-option-kv # Override ssh_config option as name=value
    -v                                      # Enable verbose SSH protocol tracing on stderr
    --class: string                         # Override window class / Wayland app_id
    --position: wezterm-gui-position        # Initial window position ([origin:]x,y)
    --help(-h)                              # Print help information
    ...prog: string@(remote destination)    # Remote command and arguments to execute
]

# Open a serial port terminal session.
export extern "wezterm serial" [
    --baud: int                         # Serial baud rate (default: 9600)
    --class: string                     # Override window class / Wayland app_id
    --position: wezterm-gui-position    # Initial window position ([origin:]x,y)
    --help(-h)                          # Print help information
    port: path                          # Serial device path (e.g. /dev/ttyUSB0 or COM0)
]

# Connect to a WezTerm multiplexer domain.
@example "Connect to the multiplexer (`wezterm-mux-server`)" "wezterm connect <domain_name>"
export extern "wezterm connect" [
    domain_name: wezterm-connect-domain # Multiplexer domain name (e.g. unix, SSH:host, SSHMUX:host)
    --new-tab                           # Spawn a new tab in an existing GUI instance
    --class: string                     # Override window class / Wayland app_id
    --workspace: string                 # Override initial multiplexer workspace name
    --position: wezterm-gui-position    # Initial window position ([origin:]x,y)
    --help(-h)                          # Print help information
    ...prog: string@command             # Program and arguments to execute in the domain
]

# Display information about configured and system fonts.
@requires [--rasterize-ascii] [--text]
export extern "wezterm ls-fonts" [
    (
        --list-system                   # List all fonts available on the system
        | --text: string                # Explain which fonts render the supplied text string
        | --codepoints: string          # Explain fonts for comma-separated hex codepoints
    )?
    --rasterize-ascii                   # Render ASCII block glyphs for --text
    --help(-h)                          # Print help information
]

# Display configured key and mouse assignments.
export extern "wezterm show-keys" [
    --lua                               # Format key bindings as wezterm.lua statements
    --key-table: string                 # Show only the named key table in --lua mode
    --help(-h)                          # Print help information
]

# Render an image inline in the terminal using the iTerm2 image protocol.
@example "Output an image to the terminal" "wezterm imgcat <path_to_image>"
export extern "wezterm imgcat" [
    --width: wezterm-iterm-dim                      # Display width (auto, N, Npx, or N%)
    --height: wezterm-iterm-dim                     # Display height (auto, N, Npx, or N%)
    --no-preserve-aspect-ratio                      # Stretch image without preserving aspect ratio
    --position: wezterm-xy                          # Cursor cell position x,y before drawing
    --no-move-cursor                                # Do not advance cursor after displaying image
    --hold                                          # Wait for Enter/Esc/Ctrl-C/Ctrl-D after display
    --tmux-passthru: string@$wezterm_tmux_passthru  # Control tmux DCS passthrough wrapping
    --max-pixels: int                               # Maximum pixels per image frame before resampling
    --no-resample                                   # Disable automatic downsampling above --max-pixels
    --resample-format: string@$wezterm_resample_formats # Output image encoding when resampling
    --resample-filter: string@$wezterm_resample_filters # Resampling filter algorithm
    --resize: wezterm-wxh                           # Pre-resize image to WIDTHxHEIGHT pixels
    --show-resample-timing                          # Print resampling and encoding timing diagnostics
    --help(-h)                                      # Print help information
    file_name?: path                                # Image file to display (reads stdin if omitted)
]

# Emit an OSC 7 escape sequence advertising the current working directory.
export extern "wezterm set-working-directory" [
    --tmux-passthru: string@$wezterm_tmux_passthru  # Control tmux DCS passthrough wrapping
    --help(-h)                                      # Print help information
    cwd?: directory                                 # Directory to advertise (defaults to current dir)
    host?: string@hosts                             # Hostname to embed in the file:// URL
]

# Record a terminal session as an asciicast v2 file.
export extern "wezterm record" [
    --cwd: directory                    # Initial working directory for the recorded command
    -o: path                            # Output asciicast file path
    --help(-h)                          # Print help information
    ...prog: string@command             # Program and arguments to record
]

# Replay an asciicast terminal session.
@at-most-one [--explain --explain-only]
@at-most-one [--explain --cat]
@example "Replay an asciicast terminal session" "wezterm replay <path_to_cast_file>"
export extern "wezterm replay" [
    --explain                           # Replay and print parsed sent/received escape actions
    --explain-only                      # Print parsed escape actions without replaying timing
    --cat                               # Emit raw output escape sequences immediately without timing
    --help(-h)                          # Print help information
    cast_file: path                     # Path to the asciicast file to replay
]

# Generate shell completion scripts for WezTerm.
export extern "wezterm shell-completion" [
    (
        --shell: string@$wezterm_shells # Target shell for completion generation
        | --help(-h)                    # Print help information
    )
]

# Interact with a running WezTerm GUI or multiplexer server.
@global [--no-auto-start --prefer-mux --class]
export extern "wezterm cli" [
    --no-auto-start                     # Do not automatically start the mux server
    --prefer-mux                        # Prefer background mux server over a running GUI instance
    --class: string                     # Target GUI instance started with the matching --class
    --help(-h)                          # Print help information
]

# List windows, tabs, and panes in the multiplexer.
export extern "wezterm cli list" [
    --format: string@$wezterm_cli_formats   # Output format (table or json)
    --help(-h)                              # Print help information
]

# List connected multiplexer clients.
export extern "wezterm cli list-clients" [
    --format: string@$wezterm_cli_formats   # Output format (table or json)
    --help(-h)                              # Print help information
]

# Start an RPC proxy pipe to the multiplexer server over stdio.
export extern "wezterm cli proxy" [
    --help(-h)                          # Print help information
]

# Obtain TLS credentials for connecting to the multiplexer server.
export extern "wezterm cli tlscreds" [
    --pem                               # Output PEM-encoded client certificate and CA chain
    --help(-h)                          # Print help information
]

# Move an existing pane into a new tab.
export extern "wezterm cli move-pane-to-new-tab" [
    --pane-id: int                      # Source pane ID (defaults to $WEZTERM_PANE)
    (
        --window-id: int                # Target window ID for the new tab
        | --new-window                  # Move pane into a newly created window
    )?
    --workspace: string                 # Workspace name when creating a new window
    --help(-h)                          # Print help information
]

# Split a pane and spawn a command or move an existing pane into the split.
@at-most-one [--move-pane-id --cwd]
@example "Split the current pane and print the new pane's ID to `stdout`" "wezterm cli split-pane --<left_right_top_bottom> --<cells_percent> <n>"
export extern "wezterm cli split-pane" [
    --pane-id: int                      # Pane ID to split (defaults to $WEZTERM_PANE)
    (
        --horizontal                    # Split horizontally (equivalent to --right)
        | --left                        # Split horizontally with new pane on the left
        | --right                       # Split horizontally with new pane on the right
        | --top                         # Split vertically with new pane on the top
        | --bottom                      # Split vertically with new pane on the bottom
    )?
    --top-level                         # Split the entire window rather than only the active pane
    (
        --cells: int                    # Size of the new split in terminal cells
        | --percent: int                # Size of the new split as percentage of available space
    )?
    --cwd: directory                    # Working directory for the spawned program
    --move-pane-id: int                 # Move an existing pane into the split instead of spawning
    --help(-h)                          # Print help information
    ...prog: string@command             # Program and arguments to run in the new split pane
]

# Spawn a command into a new tab or window.
@at-most-one [--window-id --new-window]
@at-most-one [--window-id --workspace]
@requires [--workspace] [--new-window]
export extern "wezterm cli spawn" [
    --pane-id: int                          # Reference pane ID (defaults to $WEZTERM_PANE)
    --domain-name: wezterm-connect-domain   # Multiplexer domain in which to spawn
    --window-id: int                        # Target window ID for the new tab
    --new-window                            # Spawn into a new window instead of a tab
    --cwd: directory                        # Working directory for the spawned program
    --workspace: string                     # Workspace name when spawning a new window
    --help(-h)                              # Print help information
    ...prog: string@command                 # Program and arguments to run in the new pane
]

# Send text to a pane as a paste or raw input.
export extern "wezterm cli send-text" [
    --pane-id: int                      # Target pane ID (defaults to $WEZTERM_PANE)
    --no-paste                          # Write bytes directly instead of using bracketed paste
    --help(-h)                          # Print help information
    text?: string                       # Text to send (reads stdin if omitted)
]

# Retrieve textual contents of a pane and print to stdout.
export extern "wezterm cli get-text" [
    --pane-id: int                      # Target pane ID (defaults to $WEZTERM_PANE)
    --start-line: int                   # Starting line index (0 = top of screen, negative = scrollback)
    --end-line: int                     # Ending line index
    --escapes                           # Include ANSI color and style escape sequences
    --help(-h)                          # Print help information
]

# Activate an adjacent pane in the given direction.
export extern "wezterm cli activate-pane-direction" [
    --pane-id: int                              # Reference pane ID (defaults to $WEZTERM_PANE)
    --help(-h)                                  # Print help information
    direction: string@$wezterm_pane_directions  # Direction to focus
]

# Print the ID of the adjacent pane in the given direction.
export extern "wezterm cli get-pane-direction" [
    --pane-id: int                              # Reference pane ID (defaults to $WEZTERM_PANE)
    --help(-h)                                  # Print help information
    direction: string@$wezterm_pane_directions  # Direction to query
]

# Terminate and close a pane.
@example "Kill a pane" "wezterm cli kill-pane --pane-id <pane_id>"
export extern "wezterm cli kill-pane" [
    --pane-id: int                      # Target pane ID (defaults to $WEZTERM_PANE)
    --help(-h)                          # Print help information
]

# Focus a specific pane by ID.
@example "Activate (focus) a pane" "wezterm cli activate-pane --pane-id <pane_id>"
export extern "wezterm cli activate-pane" [
    --pane-id: int                      # Target pane ID (defaults to $WEZTERM_PANE)
    --help(-h)                          # Print help information
]

# Adjust the size of a pane in the given direction.
export extern "wezterm cli adjust-pane-size" [
    --pane-id: int                              # Target pane ID (defaults to $WEZTERM_PANE)
    --amount: int                               # Number of cells to resize by (default: 1)
    --help(-h)                                  # Print help information
    direction: string@$wezterm_pane_directions  # Resize direction
]

# Focus a tab by ID, 0-based index, or relative offset.
@at-most-one [--tab-id --pane-id]
@requires [--no-wrap] [--tab-relative]
export extern "wezterm cli activate-tab" [
    (
        --tab-id: int                   # Target tab ID
        | --tab-index: int              # Target 0-based tab index (negative counts from right)
        | --tab-relative: int           # Relative tab offset (-1 left, 1 right)
    )
    --no-wrap                           # Clamp relative tab movement instead of wrapping
    --pane-id: int                      # Reference pane ID used to resolve the window
    --help(-h)                          # Print help information
]

# Set the title of a tab.
export extern "wezterm cli set-tab-title" [
    (
        --tab-id: int                   # Target tab ID
        | --pane-id: int                # Reference pane ID whose tab will be renamed
    )?
    --help(-h)                          # Print help information
    title: string                       # New title for the tab
]

# Set the title of a window.
export extern "wezterm cli set-window-title" [
    (
        --window-id: int                # Target window ID
        | --pane-id: int                # Reference pane ID whose window will be renamed
    )?
    --help(-h)                          # Print help information
    title: string                       # New title for the window
]

# Rename an active multiplexer workspace.
export extern "wezterm cli rename-workspace" [
    --workspace: string                 # Existing workspace name to rename
    --pane-id: int                      # Reference pane ID used to resolve current workspace
    --help(-h)                          # Print help information
    new_workspace: string               # New name for the workspace
]

# Zoom, unzoom, or toggle the zoom state of a pane.
export extern "wezterm cli zoom-pane" [
    --pane-id: int                      # Target pane ID (defaults to $WEZTERM_PANE)
    (
        --zoom                          # Zoom the pane (default)
        | --unzoom                      # Unzoom the pane
        | --toggle                      # Toggle the pane zoom state
    )?
    --help(-h)                          # Print help information
]

# WezTerm GUI executable (`wezterm-gui`).
@global [--skip-config --config-file --config]
@at-most-one [--skip-config --config-file]
export extern wezterm-gui [
    ...wezterm-global-opts
    --attach-parent-console             # Attach to parent console on Windows for log output
    -e: ...string@command                  # Start GUI running the following command and arguments
    --help(-h)                          # Print help information
    --version(-V)                       # Print version information
]


# Start the WezTerm GUI, optionally running an alternative program.
@requires [--attach] [--domain]
export extern "wezterm-gui start" [
    ...wezterm-start-flags
    ...prog: string@command             # Program and arguments to execute instead of default shell
]

# Start the WezTerm GUI in foreground blocking mode.
@requires [--attach] [--domain]
export extern "wezterm-gui blocking-start" [
    ...wezterm-start-flags
    ...prog: string@command             # Program and arguments to execute instead of default shell
]

# Establish an SSH session directly in WezTerm GUI.
export extern "wezterm-gui ssh" [
    destination: wezterm-ssh-target         # Remote system as [username@]host[:port]
    --ssh-option(-o)*: wezterm-ssh-option-kv # Override ssh_config option as name=value
    -v                                      # Enable verbose SSH protocol tracing on stderr
    --class: string                         # Override window class / Wayland app_id
    --position: wezterm-gui-position        # Initial window position ([origin:]x,y)
    --help(-h)                              # Print help information
    ...prog: string@(remote destination)    # Remote command and arguments to execute
]

# Open a serial port terminal session in WezTerm GUI.
export extern "wezterm-gui serial" [
    --baud: int                         # Serial baud rate (default: 9600)
    --class: string                     # Override window class / Wayland app_id
    --position: wezterm-gui-position    # Initial window position ([origin:]x,y)
    --help(-h)                          # Print help information
    port: path                          # Serial device path (e.g. /dev/ttyUSB0 or COM0)
]

# Connect to a WezTerm multiplexer domain in WezTerm GUI.
export extern "wezterm-gui connect" [
    domain_name: wezterm-connect-domain # Multiplexer domain name (e.g. unix, SSH:host, SSHMUX:host)
    --new-tab                           # Spawn a new tab in an existing GUI instance
    --class: string                     # Override window class / Wayland app_id
    --workspace: string                 # Override initial multiplexer workspace name
    --position: wezterm-gui-position    # Initial window position ([origin:]x,y)
    --help(-h)                          # Print help information
    ...prog: string@command             # Program and arguments to execute in the domain
]

# Display information about configured and system fonts.
@requires [--rasterize-ascii] [--text]
export extern "wezterm-gui ls-fonts" [
    (
        --list-system                   # List all fonts available on the system
        | --text: string                # Explain which fonts render the supplied text string
        | --codepoints: string          # Explain fonts for comma-separated hex codepoints
    )?
    --rasterize-ascii                   # Render ASCII block glyphs for --text
    --help(-h)                          # Print help information
]

# Display configured key and mouse assignments.
export extern "wezterm-gui show-keys" [
    --lua                               # Format key bindings as wezterm.lua statements
    --key-table: string                 # Show only the named key table in --lua mode
    --help(-h)                          # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
