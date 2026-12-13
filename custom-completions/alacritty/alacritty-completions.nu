# Completions for Alacritty, a cross-platform OpenGL terminal emulator.

const alacritty_window_ids = {
    "-1": "All windows (or global configuration)"
}

# Common Alacritty TOML configuration keys and preset values for `-o` / `msg config`.
@refresh once
def alacritty-toml-options [] {
    [
        {key: "general.import", value: "[]", description: "Additional TOML config files to import"}
        {key: "general.working_directory", value: "\"None\"", description: "Default shell startup directory"}
        {key: "general.live_config_reload", value: "true", description: "Reload config automatically on change"}
        {key: "general.live_config_reload", value: "false", description: "Disable live config reload"}
        {key: "general.ipc_socket", value: "true", description: "Enable Unix IPC socket"}
        {key: "general.ipc_socket", value: "false", description: "Disable Unix IPC socket"}
        {key: "window.dimensions.columns", value: "120", description: "Initial terminal width in columns"}
        {key: "window.dimensions.lines", value: "40", description: "Initial terminal height in lines"}
        {key: "window.padding.x", value: "4", description: "Horizontal window padding in pixels"}
        {key: "window.padding.y", value: "4", description: "Vertical window padding in pixels"}
        {key: "window.dynamic_padding", value: "true", description: "Spread extra padding evenly around terminal"}
        {key: "window.dynamic_padding", value: "false", description: "Disable dynamic window padding"}
        {key: "window.decorations", value: "\"Full\"", description: "Borders and title bar"}
        {key: "window.decorations", value: "\"None\"", description: "Neither borders nor title bar"}
        {key: "window.decorations", value: "\"Transparent\"", description: "Transparent title bar (macOS)"}
        {key: "window.decorations", value: "\"Buttonless\"", description: "Transparent title bar without buttons (macOS)"}
        {key: "window.decorations_theme_variant", value: "\"Dark\"", description: "Force dark window decorations"}
        {key: "window.decorations_theme_variant", value: "\"Light\"", description: "Force light window decorations"}
        {key: "window.decorations_theme_variant", value: "\"None\"", description: "Follow system theme variant"}
        {key: "window.opacity", value: "0.95", description: "Background opacity from 0.0 to 1.0"}
        {key: "window.blur", value: "true", description: "Request compositor background blur"}
        {key: "window.blur", value: "false", description: "Disable compositor background blur"}
        {key: "window.startup_mode", value: "\"Windowed\"", description: "Regular window on startup"}
        {key: "window.startup_mode", value: "\"Maximized\"", description: "Maximized window on startup"}
        {key: "window.startup_mode", value: "\"Fullscreen\"", description: "Fullscreen window on startup"}
        {key: "window.startup_mode", value: "\"SimpleFullscreen\"", description: "Simple fullscreen without new space (macOS)"}
        {key: "window.title", value: "\"Alacritty\"", description: "Default window title"}
        {key: "window.dynamic_title", value: "true", description: "Allow programs to update window title"}
        {key: "window.dynamic_title", value: "false", description: "Ignore program title updates"}
        {key: "window.class.general", value: "\"Alacritty\"", description: "General window class / Wayland app_id"}
        {key: "window.class.instance", value: "\"Alacritty\"", description: "Window class instance on X11"}
        {key: "window.resize_increments", value: "true", description: "Resize window in discrete cell steps"}
        {key: "window.resize_increments", value: "false", description: "Allow pixel-exact window resizing"}
        {key: "window.option_as_alt", value: "\"OnlyLeft\"", description: "Treat left Option key as Alt (macOS)"}
        {key: "window.option_as_alt", value: "\"OnlyRight\"", description: "Treat right Option key as Alt (macOS)"}
        {key: "window.option_as_alt", value: "\"Both\"", description: "Treat both Option keys as Alt (macOS)"}
        {key: "window.option_as_alt", value: "\"None\"", description: "Keep macOS Option key behavior"}
        {key: "window.level", value: "\"Normal\"", description: "Normal window stacking level"}
        {key: "window.level", value: "\"AlwaysOnTop\"", description: "Keep window above other windows"}
        {key: "scrolling.history", value: "10000", description: "Maximum lines in scrollback buffer"}
        {key: "scrolling.multiplier", value: "3", description: "Lines scrolled per mouse wheel tick"}
        {key: "font.normal.family", value: "\"monospace\"", description: "Primary regular font family"}
        {key: "font.normal.style", value: "\"Regular\"", description: "Primary regular font style"}
        {key: "font.bold.family", value: "\"monospace\"", description: "Bold font family"}
        {key: "font.bold.style", value: "\"Bold\"", description: "Bold font style"}
        {key: "font.italic.family", value: "\"monospace\"", description: "Italic font family"}
        {key: "font.italic.style", value: "\"Italic\"", description: "Italic font style"}
        {key: "font.bold_italic.family", value: "\"monospace\"", description: "Bold italic font family"}
        {key: "font.bold_italic.style", value: "\"Bold Italic\"", description: "Bold italic font style"}
        {key: "font.size", value: "11.25", description: "Font size in points"}
        {key: "font.builtin_box_drawing", value: "true", description: "Use built-in pixel-aligned box drawing glyphs"}
        {key: "font.builtin_box_drawing", value: "false", description: "Render box drawing glyphs from font"}
        {key: "colors.primary.foreground", value: "\"#d8d8d8\"", description: "Default foreground text color"}
        {key: "colors.primary.background", value: "\"#181818\"", description: "Default background color"}
        {key: "colors.transparent_background_colors", value: "true", description: "Apply window.opacity to cell backgrounds"}
        {key: "colors.draw_bold_text_with_bright_colors", value: "true", description: "Render bold text using bright ANSI palette"}
        {key: "bell.animation", value: "\"EaseOutExpo\"", description: "Visual bell animation curve"}
        {key: "bell.animation", value: "\"Linear\"", description: "Linear visual bell animation"}
        {key: "bell.duration", value: "0", description: "Visual bell duration in milliseconds"}
        {key: "bell.color", value: "\"#ffffff\"", description: "Visual bell flash color"}
        {key: "selection.semantic_escape_chars", value: "\",│`|:\\\"' ()[]{}<>\\t\"", description: "Word boundary characters for selection"}
        {key: "selection.save_to_clipboard", value: "true", description: "Copy selections automatically to system clipboard"}
        {key: "selection.save_to_clipboard", value: "false", description: "Do not copy selections to system clipboard"}
        {key: "cursor.style.shape", value: "\"Block\"", description: "Block cursor shape"}
        {key: "cursor.style.shape", value: "\"Underline\"", description: "Underline cursor shape"}
        {key: "cursor.style.shape", value: "\"Beam\"", description: "Vertical beam cursor shape"}
        {key: "cursor.style.blinking", value: "\"Never\"", description: "Prevent cursor blinking"}
        {key: "cursor.style.blinking", value: "\"Off\"", description: "Disable cursor blinking by default"}
        {key: "cursor.style.blinking", value: "\"On\"", description: "Enable cursor blinking by default"}
        {key: "cursor.style.blinking", value: "\"Always\"", description: "Force cursor blinking"}
        {key: "cursor.vi_mode_style", value: "\"None\"", description: "Vi mode cursor style override"}
        {key: "cursor.blink_interval", value: "750", description: "Cursor blink interval in milliseconds"}
        {key: "cursor.blink_timeout", value: "5", description: "Seconds before cursor stops blinking"}
        {key: "cursor.unfocused_hollow", value: "true", description: "Draw hollow block cursor when unfocused"}
        {key: "cursor.thickness", value: "0.15", description: "Relative cursor thickness from 0.0 to 1.0"}
        {key: "terminal.shell.program", value: "\"/bin/sh\"", description: "Default shell executable"}
        {key: "terminal.osc52", value: "\"OnlyCopy\"", description: "Allow OSC 52 clipboard writes only"}
        {key: "terminal.osc52", value: "\"CopyPaste\"", description: "Allow OSC 52 clipboard reads and writes"}
        {key: "terminal.osc52", value: "\"OnlyPaste\"", description: "Allow OSC 52 clipboard reads only"}
        {key: "terminal.osc52", value: "\"Disabled\"", description: "Disable OSC 52 clipboard escapes"}
        {key: "mouse.hide_when_typing", value: "true", description: "Hide mouse pointer while typing"}
        {key: "mouse.hide_when_typing", value: "false", description: "Keep mouse pointer visible while typing"}
        {key: "hints.alphabet", value: "\"jfkdls;ahgurieowpq\"", description: "Characters used for hint labels"}
        {key: "debug.render_timer", value: "true", description: "Display frame render time overlay"}
        {key: "debug.persistent_logging", value: "true", description: "Keep log file after Alacritty exits"}
        {key: "debug.log_level", value: "\"Off\"", description: "Disable all logging"}
        {key: "debug.log_level", value: "\"Error\"", description: "Log error messages only"}
        {key: "debug.log_level", value: "\"Warn\"", description: "Log warnings and errors"}
        {key: "debug.log_level", value: "\"Info\"", description: "Log informational messages"}
        {key: "debug.log_level", value: "\"Debug\"", description: "Log debug messages"}
        {key: "debug.log_level", value: "\"Trace\"", description: "Log verbose trace events"}
        {key: "debug.renderer", value: "\"glsl3\"", description: "Force OpenGL 3.3 GLSL3 renderer"}
        {key: "debug.renderer", value: "\"gles2\"", description: "Force OpenGL ES 2.0 renderer"}
        {key: "debug.renderer", value: "\"gles2pure\"", description: "Force pure OpenGL ES 2.0 renderer"}
        {key: "debug.renderer", value: "\"None\"", description: "Select highest supported renderer automatically"}
        {key: "debug.print_events", value: "true", description: "Log all windowing events to stdout"}
        {key: "debug.highlight_damage", value: "true", description: "Highlight damaged regions each frame"}
        {key: "debug.prefer_egl", value: "true", description: "Prefer EGL over GLX on X11"}
    ]
}

# Window class `<general>` or `<general>,<instance>`.
type alacritty-class = [general: string ("," instance: string)?]

# Runtime IPC window ID (`-1` for all windows/global config, or integer window ID).
type alacritty-window-target = [all: string@$alacritty_window_ids | id: int]

# TOML `key=value` configuration override.
type alacritty-toml-kv = [key: string@alacritty-toml-options.key "=" value: string@alacritty-toml-options.value]

# Window and terminal startup options shared by `alacritty` and `alacritty msg create-window`.
type alacritty-window-opts = (
    --working-directory: directory      # Start the shell in the specified working directory
    --hold                              # Remain open after the child process exits
    --title(-T): string                 # Set the window title
    -t: string                          # Set the window title (short alias of --title)
    --class: alacritty-class            # Set window class/app_id as <general> or <general>,<instance>
    --option(-o)*: ...alacritty-toml-kv # Override TOML configuration key=value options
    --command(-e): ...string@command       # Execute command and arguments instead of the shell
)

# Start the Alacritty GPU terminal emulator.
@at-most-one [--ref-test --daemon]
@at-most-one [-q -v]
@at-most-one [--title -t]
@example "Start the Alacritty daemon (without creating a window)" "alacritty --daemon"
@example "Start the shell in a specific directory (also works with `alacritty msg create-window`)" "alacritty --working-directory <path_to_directory>"
@example "Execute a command in a new Alacritty window (also works with `alacritty msg create-window`)" "alacritty -e <command>"
@example "Use an alternative configuration file (defaults to `$XDG_CONFIG_HOME/alacritty/alacritty.toml`)" "alacritty --config-file <path_to_config_toml>"
export extern alacritty [
    --print-events                      # Print all events to stdout
    --ref-test                          # Generate a reference test
    --embed: string                     # X11 window ID to embed Alacritty within (decimal or 0x hex)
    --config-file: path                 # Alternative TOML configuration file
    --socket: path                      # Path for Unix IPC socket creation
    -q*                                 # Reduce logging verbosity (-q error, -qq off)
    -v*                                 # Increase logging verbosity (-v info, -vv debug, -vvv trace)
    --daemon                            # Do not spawn an initial window
    ...alacritty-window-opts
    --help(-h)                          # Print help information
    --version(-V)                       # Print version information
]


# Send a message to a running Alacritty IPC socket.
export extern "alacritty msg" [
    --socket(-s): path                  # IPC socket connection path override
    --help(-h)                          # Print help information
]

# Create a new window in an existing Alacritty process.
@at-most-one [--title -t]
export extern "alacritty msg create-window" [
    ...alacritty-window-opts
    --help(-h)                          # Print help information
]


# Reset runtime configuration changes on an Alacritty process or window.
export extern "alacritty msg config" [
    --window-id(-w): alacritty-window-target    # Target window ID (-1 for all windows)
    (
        --reset(-r)                             # Clear all runtime configuration changes
        | --help(-h)                            # Print help information
    )
]

# Update runtime TOML configuration options on an Alacritty process or window.
export extern "alacritty msg config" [
    --window-id(-w): alacritty-window-target    # Target window ID (-1 for all windows)
    option: alacritty-toml-kv                   # First TOML key=value configuration option
    ...options: alacritty-toml-kv               # Additional TOML key=value configuration options
    --help(-h)                                  # Print help information
]

# Read the active runtime Alacritty configuration.
export extern "alacritty msg get-config" [
    --window-id(-w): alacritty-window-target    # Target window ID (-1 for global config)
    --help(-h)                                  # Print help information
]

# Migrate legacy configuration files to current TOML format.
export extern "alacritty migrate" [
    --config-file(-c): path             # Path to the configuration file to migrate
    --dry-run(-d)                       # Output migrated TOML config to stdout only
    --skip-imports(-i)                  # Do not recurse over imported files
    --skip-renames                      # Do not move renamed fields to their new location
    --silent(-s)                        # Suppress stdout output
    --help(-h)                          # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
