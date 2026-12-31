# Completions for clipse, written in the completion language.
#
# clipse (https://github.com/savedra1/clipse) is a configurable TUI clipboard manager written in
# Go using the standard library `flag` parser: options end at the first positional argument
# (`@options-first`), every flag accepts both `-flag` and `--flag`, and `clipse` rejects calls with
# more than one flag (`flag.NFlag() > 1`).

const CLIPSE_OUTPUT_FORMATS = {
    raw: "Go-quoted string literal per entry, separated by newlines"
    unescaped: "Raw unescaped entry text, separated by newlines"
}

const CLIPSE_DURATION_UNITS = {
    s: "Seconds (e.g. 30s)"
    m: "Minutes (e.g. 5m)"
    h: "Hours (e.g. 1h)"
    ms: "Milliseconds (e.g. 500ms)"
}

# Go duration accepted by `-pause` / `--pause` (such as `5m`, `30s`, or `1h30m`).
type clipse-duration = [(amount: int unit: string@$CLIPSE_DURATION_UNITS)+]

# Launch the clipse TUI or run a single clipboard management action.
@options-first
export extern clipse [
    (
        -help                                        # Show help message
        | --help                                     # Show help message
        | -h                                         # Show help message
        | --h                                        # Show help message
        | -v                                         # Show app version
        | --v                                        # Show app version
        | -p                                         # Print the current clipboard content
        | --p                                        # Print the current clipboard content
        | -listen                                    # Start background clipboard monitor daemon
        | --listen                                   # Start background clipboard monitor daemon
        | -listen-shell                              # Run clipboard monitor in the current shell
        | --listen-shell                             # Run clipboard monitor in the current shell
        | -listen-darwin                             # Run Darwin clipboard monitor in the current shell
        | --listen-darwin                            # Run Darwin clipboard monitor in the current shell
        | -listen-x11                                # Run X11 clipboard monitor in the current shell
        | --listen-x11                               # Run X11 clipboard monitor in the current shell
        | -kill                                      # Kill any existing background clipse processes
        | --kill                                     # Kill any existing background clipse processes
        | -clear                                     # Clear clipboard history except pinned items
        | --clear                                    # Clear clipboard history except pinned items
        | -clear-all                                 # Clear all clipboard history including pinned items
        | --clear-all                                # Clear all clipboard history including pinned items
        | -clear-images                              # Remove all images including pinned images
        | --clear-images                             # Remove all images including pinned images
        | -clear-text                                # Remove all text entries including pinned text
        | --clear-text                               # Remove all text entries including pinned text
        | -clean                                     # Sanitize text values and remove orphaned images
        | --clean                                    # Sanitize text values and remove orphaned images
        | -wl-store                                  # Store stdin data directly via wl-clipboard
        | --wl-store                                 # Store stdin data directly via wl-clipboard
        | -enable-real-time                          # Launch the TUI with real-time clipboard updates
        | --enable-real-time                         # Launch the TUI with real-time clipboard updates
        | -output-all: string@$CLIPSE_OUTPUT_FORMATS   # Print all clipboard text entries in a format
        | --output-all: string@$CLIPSE_OUTPUT_FORMATS  # Print all clipboard text entries in a format
        | -auto-paste                                # Send a synthetic paste key event
        | --auto-paste                               # Send a synthetic paste key event
        | -pause: clipse-duration                    # Pause clipboard monitoring for a duration
        | --pause: clipse-duration                   # Pause clipboard monitoring for a duration
    )?
]

# Add text to clipboard history (`-a`) or copy text to the system clipboard (`-c`).
@options-first
export extern clipse [
    (
        -a    # Add the argument (or stdin) to clipboard history
        | --a # Add the argument (or stdin) to clipboard history
        | -c  # Copy the argument (or stdin) to the system clipboard
        | --c # Copy the argument (or stdin) to the system clipboard
    )
    text?: string     # Text to add or copy (reads stdin when omitted)
    ...extra: string  # Trailing words ignored by Go flag after os.Args[2]
]
