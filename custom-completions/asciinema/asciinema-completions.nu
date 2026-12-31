# Completions for asciinema v3 (terminal session recorder, streamer, and player).
# Load with `use custom-completions/asciinema/asciinema-completions.nu *`.

const ASCIINEMA_FORMATS = {
    "asciicast-v3": "Full-featured asciicast v3 format with relative timing (default)"
    "asciicast-v2": "Legacy asciicast v2 newline-delimited JSON format"
    raw: "Raw terminal output including control sequences without timing"
    txt: "Human-readable plain text stripped of control sequences"
}

const ASCIINEMA_VISIBILITY = {
    public: "Listed publicly on profile and search results"
    unlisted: "Accessible only via direct recording/stream URL"
    private: "Accessible only to the authenticated owner"
}

# Terminal window size override in `COLSxROWS`, `COLSx`, or `xROWS` format.
type asciinema-window-size = [
    cols: int "x" (rows: int)?
    | "x" rows: int
]

# Local HTTP server bind address in `IP:PORT` format.
type asciinema-bind-addr = [
    host: string@hosts ":" port: int
]

# Record, stream, convert, and play back terminal sessions.
@prefix
@global [--quiet]
@example "Make a new recording and save it to a local file (finish it with `<Ctrl d>` or type `exit`)" "asciinema r <path_to_recording_cast>"
@example "Replay a terminal recording from a local file" "asciinema p <path_to_recording_cast>"
@example "Replay a terminal recording hosted on <https://asciinema.org>" "asciinema p https://asciinema.org/a/<cast_id>"
@example "Make a new recording, limiting any idle time to at most 2.5 seconds" "asciinema r -i 2.5"
@example "Print the full output of a locally saved recording" "asciinema ca <path_to_recording_cast>"
@example "Upload a locally saved terminal session to asciinema.org" "asciinema u <path_to_recording_cast>"
@example "Stream the current terminal on a local webpage" "asciinema st --local"
export extern asciinema [
    --quiet(-q)                                         # Suppress diagnostic messages and progress
    --help(-h)                                          # Print help information
    --version(-V)                                       # Print version information
]

# Record a terminal session to a file.
export extern "asciinema record(rec)" [
    --output-format(-f): string@$ASCIINEMA_FORMATS      # Output file format (default: asciicast-v3)
    --command(-c): string@(script sh)                   # Command to execute in recorded session
    --capture-input(-I --stdin)                         # Record keyboard input alongside output
    --capture-env: list<string@env>                     # Comma-separated env vars to capture
    (
        --append(-a)                                    # Append to an existing recording file
        | --overwrite                                   # Overwrite output file if it already exists
    )?
    --title(-t): string                                 # Recording title stored in metadata
    --idle-time-limit(-i): number                       # Cap recorded pauses to N seconds
    --headless                                          # Record without terminal I/O
    --window-size: asciinema-window-size                # Override terminal window size (COLSxROWS)
    --return                                            # Exit with the recorded command's status code
    --log-file: path                                    # Write internal diagnostic events to file
    --help(-h)                                          # Print help information
    cast_file: path                                     # Destination recording file (.cast, .txt, .zst)
]

# Play back a recorded terminal session from a local file, URL, or '-'.
export extern "asciinema play" [
    --speed(-s): number                                 # Playback speed multiplier (e.g. 2.0)
    --loop(-l)                                          # Loop playback continuously until interrupted
    --idle-time-limit(-i): number                       # Cap playback pauses to N seconds
    --pause-on-markers(-m)                              # Pause automatically at marker events
    --resize(-r)                                        # Resize terminal window to match recording
    --help(-h)                                          # Print help information
    cast_file: path | string                            # Local cast file, HTTP(S) URL, or '-'
]

# Stream a terminal session in real time via local HTTP or remote server.
export extern "asciinema stream" [
    (
        --local(-l)?: asciinema-bind-addr               # Stream via local HTTP server (optional IP:PORT)
        | --remote(-r)?: string                         # Stream via remote server (optional ID or ws:// URL)
    )+
    --command(-c): string@(script sh)                   # Command to execute in streamed session
    --capture-input(-I)                                 # Capture keyboard input in stream
    --capture-env: list<string@env>                     # Comma-separated env vars to capture
    --title(-t): string                                 # Stream title shown to viewers
    --description: string                               # Stream description (Markdown supported)
    --visibility: string@$ASCIINEMA_VISIBILITY          # Stream visibility on remote server
    --audio-url: string                                 # Live audio stream URL for synced playback
    --headless                                          # Stream without local terminal I/O
    --window-size: asciinema-window-size                # Override terminal window size (COLSxROWS)
    --return                                            # Exit with the streamed command's status code
    --log-file: path                                    # Write internal diagnostic events to file
    --server-url: string                                # Self-hosted asciinema server base URL
    --help(-h)                                          # Print help information
]

# Record and stream a terminal session simultaneously.
export extern "asciinema session" [
    (
        --output-file(-o): path                         # Save session recording to file path
        | --stream-local(-l)?: asciinema-bind-addr      # Stream via local HTTP server (optional IP:PORT)
        | --stream-remote(-r)?: string                  # Stream via remote server (optional ID or ws:// URL)
    )+
    --output-format(-f): string@$ASCIINEMA_FORMATS      # Output file format when --output-file is set
    --command(-c): string@(script sh)                   # Command to execute in session
    --capture-input(-I)                                 # Capture keyboard input in session
    --capture-env: list<string@env>                     # Comma-separated env vars to capture
    (
        --append(-a)                                    # Append to an existing output file
        | --overwrite                                   # Overwrite existing output file
    )?
    --title(-t): string                                 # Session title for metadata and viewers
    --description: string                               # Session description (Markdown supported)
    --visibility: string@$ASCIINEMA_VISIBILITY          # Stream visibility on remote server
    --audio-url: string                                 # Live audio stream URL for synced playback
    --idle-time-limit(-i): number                       # Cap recorded pauses to N seconds
    --headless                                          # Run session without local terminal I/O
    --window-size: asciinema-window-size                # Override terminal window size (COLSxROWS)
    --return                                            # Exit with the session command's status code
    --log-file: path                                    # Write internal diagnostic events to file
    --server-url: string                                # Self-hosted asciinema server base URL
    --help(-h)                                          # Print help information
]

# Concatenate two or more asciicast recordings sequentially.
export extern "asciinema cat" [
    --help(-h)                                          # Print help information
    first_cast: path | string                           # First recording file or URL
    second_cast: path | string                          # Second recording file or URL
    ...more_casts: path | string                        # Additional recording files or URLs
]

# Convert a recording between asciicast versions, raw output, or plain text.
export extern "asciinema convert" [
    --output-format(-f): string@$ASCIINEMA_FORMATS      # Target output format (default: asciicast-v3)
    --overwrite                                         # Overwrite destination file if it exists
    --help(-h)                                          # Print help information
    input: path | string                                # Input recording path, HTTP(S) URL, or '-'
    output: path                                        # Output file path or '-' for stdout
]

# Upload a local asciicast recording to an asciinema server.
export extern "asciinema upload" [
    --title(-t): string                                 # Override recording title on server
    --description: string                               # Recording description (Markdown supported)
    --visibility: string@$ASCIINEMA_VISIBILITY          # Recording visibility on server
    --audio-url: string                                 # Audio file URL for synced playback
    --server-url: string                                # Self-hosted asciinema server base URL
    --help(-h)                                          # Print help information
    cast_file: path                                     # Local asciicast recording file to upload
]

# Authenticate this CLI with an asciinema server account.
export extern "asciinema auth" [
    --server-url: string                                # Self-hosted asciinema server base URL
    --help(-h)                                          # Print help information
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
