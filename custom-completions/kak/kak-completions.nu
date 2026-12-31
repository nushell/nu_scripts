# Completions for Kakoune (`kak`), a selection-oriented modal code editor.

const kak_ui_types = {
    terminal: "Interactive NCurses terminal user interface"
    dummy: "Headless non-interactive dummy user interface"
    json: "Machine-readable JSON-RPC user interface over stdio"
}

const kak_debug_flags = {
    hooks: "Log hook executions to *debug* buffer"
    shell: "Log %sh{...} shell expansions to *debug* buffer"
    profile: "Log profiling timings to *debug* buffer"
    keys: "Log processed keystrokes to *debug* buffer"
    commands: "Log executed commands to *debug* buffer"
}

# Pipe-separated bitmask of Kakoune debug categories
type kak-debug-mask = [flag: string@$kak_debug_flags ("|" more: string@$kak_debug_flags)*]

# Line and optional column coordinate for `+<line>[:<col>]`
type kak-line-col = [":" | line: int (":" col: int)?]

# Active Kakoune sessions discovered from the runtime socket directory via `ls`
def kak-sessions []: nothing -> table<value: string, description: string> {
    let dir = if ($env.XDG_RUNTIME_DIR? | default "") != "" {
        $env.XDG_RUNTIME_DIR | path join kakoune
    } else {
        $"/tmp/kakoune-($env.USER? | default '')"
    }
    try {
        %ls -a $dir
        | where { ($in.name | path basename) !~ '^\.' }
        | each {|entry|
            {
                value: ($entry.name | path basename)
                description: "Kakoune session socket"
            }
        }
    } catch {
        []
    }
}

# Edit files or manage client/server sessions in Kakoune
@requires [-d] [-s]
@requires [-q -i] [-f]
@at-most-one [-s -c -C]
@at-most-one [-p -c]
@at-most-one [-p -n]
@at-most-one [-p -s]
@at-most-one [-p -d]
@at-most-one [-p -e]
@at-most-one [-p -E]
@at-most-one [-p -ro]
@at-most-one [-c -n]
@at-most-one [-c -d]
@at-most-one [-c -E]
@at-most-one [-c -ro]
@at-most-one [-f -ro]
@example "Open a file and enter normal mode, to execute commands" "kak <path_to_file>"
export extern kak [
    -n                                  # Do not source kakrc files on startup
    -l                                  # List existing sessions and exit
    -clear                              # Remove dead session sockets and exit
    -ro                                 # Start in read-only mode
    -ui: string@$kak_ui_types           # Select user interface backend
    -e: string                          # Execute command on client initialization
    -E: string                          # Execute command on server initialization
    -f: string                          # Filter mode: execute keys on each buffer
    -i: string                          # Backup suffix for files modified by -f
    -q                                  # Suppress key errors in -f filter mode
    -d                                  # Run as headless daemon session (needs -s)
    -s: string                          # Set session name for new server
    -c: string@kak-sessions.value       # Connect client to existing session
    -C: string@kak-sessions.value       # Connect to session, creating it if absent
    -p: string@kak-sessions.value       # Send stdin as commands to given session
    -debug: kak-debug-mask              # Initial pipe-separated debug option flags
    -version                            # Display Kakoune version and exit
    -help                               # Display help message and exit
    --help                              # Display help message and exit
    +                                   # Place cursor at end of first buffer
    "+<coord>": kak-line-col            # Place cursor at line and optional column
    --
    ...files: path                      # Files to edit
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
