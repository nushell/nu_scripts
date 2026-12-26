# Completions for Rio, a hardware-accelerated GPU terminal emulator.

# Start the Rio GPU terminal emulator.
export extern rio [
    --working-dir(-w): directory    # Start the shell in the specified working directory
    --write-config?: path           # Write default config to a path or the default location
    --enable-log-file               # Write logs to a file inside the config directory
    --title-placeholder: string     # Start window with the specified title template placeholder
    --title: string                 # Set a fixed window title, ignoring shell title updates
    --hold                          # Keep the window open after the command exits
    --app-id: string                # Set Wayland app_id or X11 WM_CLASS
    --command(-e): ...string@command   # Execute command and arguments instead of the shell
    --help(-h)                      # Print help information
    --version(-V)                   # Print version information
]
