# Completions for zmx, written in the completion language.
#
# zmx (https://github.com/neurosnap/zmx) keeps terminal sessions alive. Sessions complete from
# `zmx list --short`; `attach` and `run` complete the command they start. Every subcommand also
# takes its short name (`zmx a`, `zmx ls` …).

# The live sessions.
@refresh 2sec
export def zmx-sessions []: nothing -> list<string> {
    try {
        let out = ^zmx list --short | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

# Keep terminal sessions alive.
export extern zmx [
    (
        --version(-v)  # Print the version
        | --help(-h)   # Print help
    )?
]

# Attach to a session, creating it if needed.
@alias [a]
export extern "zmx attach" [
    name: string@zmx-sessions   # Session name, created if needed
    ...command: string@command  # Command to run instead of a login shell
]

# Run a command in a session without attaching.
@alias [r]
export extern "zmx run" [
    name: string@zmx-sessions   # Session name
    -d                          # Detach from the calling terminal; track it with `zmx wait`
    --fish                      # The session runs fish
    ...command: string@command  # Command to run
]

# Send raw input to a session's terminal.
@alias [s]
export extern "zmx send" [
    name: string@zmx-sessions  # Session name
    ...text: string@none       # Raw text to send, without a carriage return
]

# Inject text into a session's display.
@alias [p]
export extern "zmx print" [
    name: string@zmx-sessions  # Session name
    ...text: string@none       # Text to inject into the display and scrollback
]

# Write stdin to a file through a session.
@alias [wr]
export extern "zmx write" [
    name: string@zmx-sessions  # Session name
    file_path: path            # Destination, absolute or relative to the session cwd
]

# Detach every client.
@alias [d]
export extern "zmx detach" []

# List active sessions.
@alias [l ls]
export extern "zmx list" [
    --short  # Print only session names, one per line
]

# Kill sessions and their attached clients.
@alias [k]
export extern "zmx kill" [
    ...name: string@zmx-sessions  # Sessions to kill
    --force                       # Force kill
]

# Print a session's scrollback.
@alias [hi]
export extern "zmx history" [
    name: string@zmx-sessions  # Session name
    (
        --vt                   # Output with escape sequences
        | --html               # Output as HTML
    )?
]

# Wait for sessions' tasks to finish.
@alias [w]
export extern "zmx wait" [
    ...sessions: string@zmx-sessions  # Sessions to wait on
]

# Follow sessions' output.
@alias [t]
export extern "zmx tail" [
    ...sessions: string@zmx-sessions  # Sessions to follow
]

# Print shell completions.
@alias [c]
export extern "zmx completions" [
    shell: string@[bash zsh fish nu]  # Shell to generate completions for
]

# Print the version.
@alias [v]
export extern "zmx version" []

# Print help.
@alias [h]
export extern "zmx help" []
