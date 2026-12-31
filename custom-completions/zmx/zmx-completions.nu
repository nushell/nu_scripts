# Completions for zmx, written in the completion language.
#
# zmx (https://github.com/neurosnap/zmx) keeps terminal sessions alive. Sessions complete from
# `zmx list --short`; `attach`, `create` and `run` complete the command they start. Every
# subcommand also takes its short name (`zmx a`, `zmx ls` …).

# The live sessions.
@refresh 2sec
export def zmx-sessions []: nothing -> list<string> {
    try {
        let out = ^zmx list --short | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != "" } else { [] }
    } catch { [] }
}

# One `key=value` session label (`key=` unsets the label).
type zmx-label = [key: string "=" (value: text)?]

# Keep terminal sessions alive.
export extern zmx [
    (
        --version(-v)  # Show version and socket/log directories
        | --help(-h)   # Show help
    )?
]

# Create a session without attaching.
export extern "zmx create(new)" [
    name: string           # New session name
    ...command: string@command  # Command to run instead of a login shell
    --labels: string       # Initial space-separated key=value labels
]

# Attach to a session, creating it if needed.
export extern "zmx attach(a)" [
    name: string@zmx-sessions   # Session name, created if needed
    ...command: string@command  # Command to run instead of a login shell
    --labels: string       # Space-separated key=value labels when creating
]

# Run a command in a session without attaching.
export extern "zmx run(r)" [
    name: string@zmx-sessions   # Target session name
    ...command: string@command  # Command to execute in the session
    -d                          # Detach from the calling terminal; track it with `zmx wait`
    --fish                      # The session runs fish
    --vt                        # Keep the escape sequences in the output
]

# Send raw input to a session's terminal.
export extern "zmx send(s)" [
    name: string@zmx-sessions  # Target session name
    ...text: string       # Raw text to send (no automatic carriage return)
]

# Inject text into a session's display.
export extern "zmx print(p)" [
    name: string@zmx-sessions  # Target session name
    ...text: string       # Text to render into display and scrollback
]

# Write stdin to a file through a session.
export extern "zmx write(wr)" [
    name: string@zmx-sessions  # Target session name
    file_path: path            # Destination path, absolute or relative to session cwd
]

# Detach every client.
export extern "zmx detach(d)" []

# List active sessions.
export extern "zmx list(l ls)" [
    --short     # Print only session names, one per line
]

# Get labels attached to a session.
export extern "zmx get(g)" [
    name: string@zmx-sessions  # Session name (`.` for current session)
    key?: string          # Specific label key to read
]

# Set or clear labels on a live session.
export extern "zmx set" [
    name: string@zmx-sessions  # Session name (`.` for current session)
    ...labels: zmx-label       # Labels as key=value (or key= to remove)
]

# Clear all labels on a live session.
export extern "zmx clear(cl)" [
    name: string@zmx-sessions  # Session name (`.` for current session)
]

# Print tracked environment variables for a session's leader client.
export extern "zmx print-env" [
    name: string@zmx-sessions  # Session name (`.` for current session)
    key?: string@env           # Single environment variable name to query
    --shell(-s)                # Output POSIX export/unset commands for eval
]

# Kill sessions and their attached clients.
export extern "zmx kill(k)" [
    ...sessions: string@zmx-sessions  # Sessions to kill
    --force                           # Force kill and clean stale sockets
]

# Print a session's scrollback.
export extern "zmx history(hi)" [
    name?: string@zmx-sessions     # Session name (defaults to $ZMX_SESSION)
    (
        --vt                       # Include VT escape sequences
        | --html                   # Render output as HTML
    )?
    (
        --screen                   # Output only the active screen
        | --scrollback: int   # Include up to N scrollback rows above the screen
    )?
]

# Wait for sessions' tasks to finish.
export extern "zmx wait(w)" [
    ...sessions: string@zmx-sessions  # Sessions to wait on
]

# Follow sessions' output.
export extern "zmx tail(t)" [
    ...sessions: string@zmx-sessions  # Sessions to follow
]

# Print shell completions.
export extern "zmx completions(c)" [
    shell: string@[bash zsh fish nu yash]  # Target shell
]

# Print the version.
export extern "zmx version(v)" []

# Print help.
export extern "zmx help(h)" []
