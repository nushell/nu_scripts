# Completions for Rex, the multiplexer for all work, written in the completion language.
#
# Sessions, windows, blocks, clients, forwards, actions, block methods and API methods complete
# live from the running server's JSON (`rex ls --json`, `rex window ls --json`,
# `rex block ls --json`, …). The choices narrow by what the line already says: `-s SESSION`
# limits windows and blocks to that session (without it, to the default session rex would use,
# else to every session), and `-w WINDOW` limits blocks to that window. `-S SERVER` sends every
# query to that server, and `-C CLIENT` reads that client's actions. The global options
# (-S, -C, --autostart, --timeout, --color, -v) may follow any subcommand, as rex allows.
#
# Every provider runs rex with --autostart=false and a short timeout, so completing never starts
# a server, prompts or hangs; with no server it offers nothing. `rex-sessions`, `rex-windows`
# and `rex-blocks` are also exported, as commands that return those tables.

# Run a read-only rex query on the server the command line names, never starting one: its JSON,
# or null when rex is missing, no server answers, or the query fails.
def --wrapped rex-query [server: any, ...args: string]: nothing -> any {
    let target = if ($server | is-not-empty) { [--server $server] } else { [] }
    try {
        let out = ^rex --autostart=false --timeout 2s --color never ...$target ...$args --json | complete
        if $out.exit_code != 0 { return null }
        $out.stdout | from json
    } catch { null }
}

# The short form of an ID, as rex prints it: `session:01a1…-b982495914e7` is `5914e7`.
def rex-short-id [id: string]: nothing -> string {
    $id | split row ':' | last | str substring (-6..)
}

# Whether WORD names a resource the way rex reads it: its label, its ID (with or without the
# kind), or a suffix of its ID.
def rex-names [word: string, id: string, label: any]: nothing -> bool {
    let bare = $id | split row ':' | last
    (
        $word == $label or $word == $id or $word == $bare
        or (($word | str length) >= 3 and ($bare | str ends-with $word))
    )
}

# The name offered for a resource: its label when it has one that no sibling shares, else its
# short ID (blocks are mostly all called `shell`).
def rex-pick-name [label: any, id: string, labels: list<any>]: nothing -> string {
    if ($label | is-not-empty) and ($labels | where $it == $label | length) == 1 {
        $label
    } else {
        rex-short-id $id
    }
}

# The first sentence of a description, for the menu.
def rex-first-sentence [text: any]: nothing -> string {
    $text | default '' | lines | first | default '' | split row '. ' | first
}

# The sessions to look in, each with its windows: the one -s names, else the default session
# (the one REX_BLOCK is in, or the only one), else every session.
def rex-views [server: any, session: any]: nothing -> list<any> {
    if ($session | is-not-empty) {
        return ([(rex-query $server window ls --session $session)] | compact)
    }
    let default = rex-query $server session inspect
    if $default != null { return [$default] }
    rex-query $server ls
    | get --optional sessions | default []
    | par-each --keep-order {|s| rex-query $server window ls --session $s.session_id }
    | compact
}

# The sessions on the server, the default one marked.
@refresh 2sec
export def rex-sessions [
    --server(-S): string  # The server of `rex -S`
]: nothing -> table<name: string, id: string, description: string> {
    let sessions = rex-query $server ls | get --optional sessions | default []
    let default = rex-query $server session inspect | get --optional session_id
    let labels = $sessions | each {|s| $s.label? }
    $sessions | each {|s|
        let name = rex-pick-name $s.label? $s.session_id $labels
        let label = if $name == $s.label? { '' } else { $"($s.label? | default '') " }
        let mark = if $s.session_id == $default { ' (default)' } else { '' }
        {name: $name, id: $s.session_id, description: $"($label)session …(rex-short-id $s.session_id)($mark)"}
    }
}

# The windows of the session -s names (else the default session, else every session), with
# their position, size and whether they are active.
@refresh 2sec
export def rex-windows [
    --server(-S): string   # The server of `rex -S`
    --session(-s): string  # The session of `-s`
]: nothing -> table<name: string, id: string, description: string> {
    rex-views $server $session | each {|view|
        let windows = $view.windows? | default []
        let labels = $windows | each {|w| $w.label? }
        $windows | enumerate | each {|w|
            let window = $w.item
            let blocks = $window.layers? | default [] | each {|l| $l.blocks? | default [] } | flatten | length
            let name = rex-pick-name $window.label? $window.window_id $labels
            let label = if $name == $window.label? { '' } else { $"($window.label? | default '') " }
            let active = if $window.window_id == $view.active_window_id? { ', active' } else { '' }
            let unit = if $blocks == 1 { 'block' } else { 'blocks' }
            {
                name: $name
                id: $window.window_id
                description: $"#($w.index + 1) ($label)…(rex-short-id $window.window_id): ($blocks) ($unit) in ($view.label? | default 'session')($active)"
            }
        }
    }
    | flatten
}

# The blocks of the session -s names (else the default session, else every session), limited to
# the window -w names, with their label, flavor and where they are.
@refresh 2sec
export def rex-blocks [
    --server(-S): string   # The server of `rex -S`
    --session(-s): string  # The session of `-s`
    --window(-w): string   # The window of `-w`
]: nothing -> table<name: string, id: string, description: string> {
    rex-views $server $session | each {|view|
        let windows = $view.windows? | default [] | enumerate | each {|w|
            {id: $w.item.window_id, label: ($w.item.label? | default ''), position: ($w.index + 1), focused: $w.item.focused_block_id?}
        }
        let chosen = if ($window | is-empty) { $windows } else {
            $windows | where {|w| $window == ($w.position | into string) or (rex-names $window $w.id $w.label) }
        }
        let chosen_ids = $chosen | each {|w| $w.id }
        let blocks = rex-query $server block ls --session $view.session_id | get --optional blocks | default []
        let labels = $blocks | each {|b| $b.label? }
        $blocks
        | where {|b| ($window | is-empty) or ($b.window_id? in $chosen_ids) }
        | each {|b|
            let place = $windows | where id == ($b.window_id? | default '') | get --optional 0
            let location = if $place == null { 'detached' } else { $"in window #($place.position) ($place.label)" }
            let focused = if $place != null and $place.focused == $b.block_id { ', focused' } else { '' }
            let flavor = $b.flavor? | default '' | str replace 'com.superlogical.' ''
            {
                name: (rex-pick-name $b.label? $b.block_id $labels)
                id: $b.block_id
                description: $"($b.label? | default '') …(rex-short-id $b.block_id) \(($flavor)\) ($location)($focused)"
            }
        }
    }
    | flatten
}

# The apps connected to the server (not command-line clients such as these queries).
@refresh 2sec
def rex-clients [
    --server(-S): string  # The server of `rex -S`
]: nothing -> table<name: string, id: string, description: string> {
    let clients = rex-query $server client ls | get --optional clients | default [] | where {|c| $c.info?.kind? != cli }
    let labels = $clients | each {|c| $c.info?.label? }
    $clients | each {|c|
        let info = $c.info? | default {}
        let named = [$info.name? $info.version? $info.kind?] | compact | str join ' '
        let app = if ($named | is-empty) { 'unnamed client' } else { $named }
        let on = if ($info.platform? | is-not-empty) { $" on ($info.platform)" } else { '' }
        {
            name: (rex-pick-name $info.label? $c.client_id $labels)
            id: $c.client_id
            description: $"($app)($on), ($c.principal?.display? | default 'unknown'), …(rex-short-id $c.client_id)"
        }
    }
}

# Your hosts: the other Rex servers you connect to by label.
@refresh 10sec
def rex-hosts []: nothing -> table<name: string, description: string> {
    rex-query null hosts list
    | get --optional hosts | default []
    | where {|h| ($h.host?.label? | is-not-empty) }
    | each {|h| {name: $h.host.label, description: ($h.host.endpoints? | default [] | str join ', ')} }
}

# The hosts recorded as having Rex's terminfo entry.
@refresh --watch [~/.config/rex/terminfo-hosts]
def rex-terminfo-hosts []: nothing -> list<string> {
    rex-query null terminfo host ls
    | get --optional hosts | default []
    | each {|h| if ($h | describe) == string { $h } else { $h.host? | default ($h.name? | default '') } }
    | where $it != ''
}

# The block flavors the server can create.
@refresh 1min
def rex-block-types [
    --server(-S): string  # The server of `rex -S`
]: nothing -> table<flavor: string, description: string> {
    rex-query $server block types
    | get --optional creators | default []
    | each {|c| $c.flavors? | default [] | each {|f| {flavor: $f.flavor, description: $"($f.title? | default ''): ($f.description? | default '')"} } }
    | flatten
}

# The actions a client (-C) or the server offers: init.lua actions, client actions, and block
# actions and methods.
@refresh 10sec
def rex-actions [
    --server(-S): string  # The server of `rex -S`
    --client(-C): string  # The client of `rex -C`
]: nothing -> table<name: string, description: string> {
    let client = if ($client | is-not-empty) { [--client $client] } else { [] }
    rex-query $server ...$client actions
    | get --optional actions | default []
    | each {|a|
        let about = $a.title? | default ($a.description? | default $a.kind?)
        let category = if ($a.category? | is-not-empty) { $" [($a.category)]" } else { '' }
        {name: $a.name, description: $"($about)($category)"}
    }
}

# The argument schema of the action being run, from `rex actions`.
def rex-action-schema [server: any, client: any, action: any]: nothing -> record {
    if ($action | is-empty) { return {} }
    let client = if ($client | is-not-empty) { [--client $client] } else { [] }
    rex-query $server ...$client actions
    | get --optional actions | default []
    | where name == $action
    | get --optional 0.args.properties
    | default {}
}

# The arguments an action takes (KEY= of KEY=VALUE).
@refresh 10sec
def rex-action-keys [
    action?: string       # The action being run
    --server(-S): string  # The server of `rex -S`
    --client(-C): string  # The client of `rex -C`
]: nothing -> table<key: string, description: string> {
    rex-action-schema $server $client $action | items {|key, spec|
        {key: $key, description: ($spec.description? | default ($spec.type? | default 'value' | into string))}
    }
}

# The values an action's arguments accept: their enum, or true and false.
@refresh 10sec
def rex-action-values [
    action?: string       # The action being run
    --server(-S): string  # The server of `rex -S`
    --client(-C): string  # The client of `rex -C`
]: nothing -> table<key: string, value: string> {
    rex-action-schema $server $client $action | items {|key, spec|
        let values = if ($spec.enum? | is-not-empty) { $spec.enum } else if $spec.type? == boolean { [true false] } else { [] }
        $values | each {|v| {key: $key, value: ($v | into string)} }
    }
    | flatten
}

# The methods of a block (default: the focused one), from `rex block inspect`.
@refresh 30sec
def rex-block-methods [
    --server(-S): string   # The server of `rex -S`
    --session(-s): string  # The session of `-s`
    --window(-w): string   # The window of `-w`
    --block(-b): string    # The block of `-b`
]: nothing -> table<method: string, description: string> {
    let scope = (
        (if ($session | is-not-empty) { [--session $session] } else { [] })
        ++ (if ($window | is-not-empty) { [--window $window] } else { [] })
        ++ (if ($block | is-not-empty) { [$block] } else { [] })
    )
    rex-query $server block inspect ...$scope
    | get --optional api.methods | default {}
    | items {|method, spec| {method: $method, description: (rex-first-sentence $spec.description?)} }
}

# The methods of the server's control API.
@refresh 1min
def rex-api-methods [
    --server(-S): string  # The server of `rex -S`
]: nothing -> table<method: string, description: string> {
    rex-query $server api list
    | get --optional methods | default []
    | each {|m| {method: $m.name, description: (rex-first-sentence $m.description?)} }
}

# The forwards of the session -s names, or of every session.
@refresh 2sec
def rex-forwards [
    --server(-S): string   # The server of `rex -S`
    --session(-s): string  # The session of `-s`
]: nothing -> table<name: string, description: string> {
    let scope = if ($session | is-not-empty) { [--session $session] } else { [--all] }
    rex-query $server forward ls ...$scope
    | get --optional forwards | default []
    | each {|f|
        let arrow = if $f.direction? == remote { 'server -> client' } else { 'client -> server' }
        {
            name: (rex-short-id $f.block_id)
            description: $"($f.listen? | default '-') to ($f.connect? | default '-') \(($arrow), ($f.state? | default '?'), ($f.client_label? | default 'no client')\)"
        }
    }
}

# Where `rex focus` can move: by position, or through the layout order.
const rex_directions = [
    [name description];
    [left "The block to the left"]
    [right "The block to the right"]
    [up "The block above"]
    [down "The block below"]
    [next "The next block in layout order"]
    [prev "The previous block in layout order"]
]

# Where a new or moved block goes relative to its anchor.
const rex_placements = [
    [name description];
    [right "To the right of the anchor"]
    [left "To the left of the anchor"]
    [above "Above the anchor"]
    [below "Below the anchor"]
]

# Key names of Rex's key binding syntax.
const rex_key_names = [
    [name description];
    [enter "Return"] [tab "Tab"] [escape "Escape"] [backspace "Backspace"] [delete "Forward delete"]
    [space "Space"] [up "Arrow up"] [down "Arrow down"] [left "Arrow left"] [right "Arrow right"]
    [home "Home"] [end "End"] [pageup "Page up"] [pagedown "Page down"] [insert "Insert"]
    [f1 "F1"] [f2 "F2"] [f3 "F3"] [f4 "F4"] [f5 "F5"] [f6 "F6"] [f7 "F7"] [f8 "F8"] [f9 "F9"]
    [f10 "F10"] [f11 "F11"] [f12 "F12"]
]

# A key press: modifiers joined with +, then a key, as in ctrl+c or shift+left. A bracketed name
# such as [Slash] selects a physical key.
type rex-key = [(string@[ctrl shift alt cmd super] "+")* key: string@$rex_key_names.name]

# What `rex focus` takes: a direction, or a block or window by ID, label or ID suffix (a positive
# integer is a window's position).
type rex-focus-target = string@$rex_directions.name | string@rex-windows.name | string@rex-blocks.name

# Steps through the window order for `rex window focus`.
const rex_window_steps = [
    [name description];
    [next "The next window"]
    [prev "The previous window"]
]

# What `rex window focus` takes: a window, or the next or previous one.
type rex-window-step = string@$rex_window_steps.name | string@rex-windows.name

# What `rex wait` waits for: a block, a window or a session.
type rex-wait-target = string@rex-blocks.name | string@rex-windows.name | string@rex-sessions.name

# What `rex do` runs: an action, or the path of a Lua script (- reads stdin).
type rex-do-target = string@rex-actions.name | path

# One KEY=VALUE argument of an action or script.
type rex-action-argument = [key: string@rex-action-keys.key "=" value: string@rex-action-values.value]

# A path for `rex cp`: on this machine, or on the server (`:docs/`, `HOST:/var/www/`).
type rex-cp-path = [(host: string@rex-hosts.name)? ":" text] | path

# --- rex ---------------------------------------------------------------------------------------

# The multiplexer for all work.
@global [-S -C --autostart --timeout --color -v -h]
export extern rex [
    --server(-S): string@rex-hosts.name    # Connect to SERVER: a host's label, or a server address (one with a port is always an address)
    --client(-C): string@rex-clients.name  # Act on CLIENT, given as a label or ID
    --autostart[=]: string@[true false]    # Start a missing local server (default true)
    --timeout: string@[2s 5s 10s 30s 1m]   # Limit each connection and non-streaming request to DURATION (default 10s)
    --color: string@[auto always never]    # When to color the output (default auto)
    --verbose(-v)*                         # Increase diagnostic verbosity (repeatable)
    --help(-h)                             # Show help for rex
]

# --- Common commands ---------------------------------------------------------------------------

# Create a session with one window that holds one terminal, and print the session's ID.
export extern "rex new" [
    label?: string@none                         # Label of the new session
    --cwd(-c): directory                        # Start the terminal in this directory
    --keep-open                                 # Keep the terminal open after its command exits
    --shell: string@[none bash zsh fish nu sh]  # Run COMMAND through this shell's login environment (none starts it directly)
    --interactive                               # Also read the shell's interactive startup files, such as ~/.zshrc
    --env*: string@env                          # Set NAME=VALUE, or copy NAME from this shell (saved with the terminal, not for secrets)
    --window: string@none                       # Label the first window
    --json                                      # Output the created session as JSON
    --
    ...command: string@command                  # The command to run instead of your shell (after --)
]

# List sessions.
@alias [list]
export extern "rex ls" [
    --json                           # Output sessions as JSON
    --quiet(-q)                      # Print IDs only, one per line
    --short[=]: string@[true false]  # Show short IDs (default true; --short=false shows full IDs)
]

# Run a command in a new terminal block (by default in a new window).
export extern "rex run" [
    --split: string@$rex_placements.name        # Place the new block beside the anchor, in this direction, instead of in a new window
    --ratio: int                                # Give the new block this percentage of the split (default 50)
    --block(-b): string@rex-blocks.name         # Use this block as the split anchor (default: the focused block)
    --session(-s): string@rex-sessions.name     # Use this session
    --window(-w): string@rex-windows.name       # Use this window
    --cwd(-c): directory                        # Start the terminal in this directory
    --keep-open                                 # Keep the terminal open after its command exits
    --shell: string@[none bash zsh fish nu sh]  # Run COMMAND through this shell's login environment (none starts it directly)
    --interactive                               # Also read the shell's interactive startup files, such as ~/.zshrc
    --env*: string@env                          # Set NAME=VALUE, or copy NAME from this shell (saved with the terminal, not for secrets)
    --label: string@none                        # Label the new block
    --focus[=]: string@[true false]             # Focus the new block (default true)
    --json                                      # Output the creation result as JSON
    --wait                                      # Wait, and return the command's exit status
    --
    ...command: string@command                  # The command to run (after --)
]

# Split the focused block, and run a shell or command in the new block.
export extern "rex split" [
    --split: string@$rex_placements.name        # Place the new block in this direction from the anchor (default right)
    --ratio: int                                # Give the new block this percentage of the split (default 50)
    --block(-b): string@rex-blocks.name         # Use this block as the split anchor (default: the focused block)
    --session(-s): string@rex-sessions.name     # Use this session
    --window(-w): string@rex-windows.name       # Use this window
    --cwd(-c): directory                        # Start the terminal in this directory
    --keep-open                                 # Keep the terminal open after its command exits
    --shell: string@[none bash zsh fish nu sh]  # Run COMMAND through this shell's login environment (none starts it directly)
    --interactive                               # Also read the shell's interactive startup files, such as ~/.zshrc
    --env*: string@env                          # Set NAME=VALUE, or copy NAME from this shell (saved with the terminal, not for secrets)
    --label: string@none                        # Label the new block
    --focus[=]: string@[true false]             # Focus the new block (default true)
    --json                                      # Output the creation result as JSON
    --wait                                      # Wait, and return the command's exit status
    --
    ...command: string@command                  # The command to run instead of your shell (after --)
]

# Perform an action (from init.lua, a client, or a block) or run a Lua script.
export extern "rex do" [
    action?: rex-do-target                   # The action, or the Lua script to run (- reads stdin)
    ...parameters: rex-action-argument       # Arguments as KEY=VALUE, typed against the action's schema
    --args: string@none                      # Pass the arguments as a JSON object (@FILE, or - for stdin)
    --session(-s): string@rex-sessions.name  # Use this session
    --block(-b): string@rex-blocks.name      # Apply the action to this block (default: the focused block)
    --origin: string@[key palette api cli]   # Report this origin (default cli)
    --eval(-e): string@none                  # Run this code as a Lua script
    --action(-a): string@none                # Run this action, which the script defines
    --all                                    # Listen for events from every session
    --for: string@none                       # Stop listening for events after this duration
    --fail-fast                              # Exit at the first rex.on handler that fails
    --json                                   # Print the result as JSON
]

# Send input to a terminal, exactly as given (no newline is added).
export extern "rex send" [
    text?: string@none                       # The text to send (default: what stdin holds)
    --block(-b): string@rex-blocks.name      # Send to this block (default: REX_BLOCK, else the focused block)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# Send key presses to a terminal.
export extern "rex send-key" [
    ...keys: rex-key                         # Keys to press, like enter, ctrl+c or shift+left
    --block(-b): string@rex-blocks.name      # Send to this block (default: REX_BLOCK, else the focused block)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    --action: string@[press release repeat]  # Send only this action for each key, instead of a press and a release
]

# Print the screen and scrollback of a terminal block.
export extern "rex capture" [
    --block(-b): string@rex-blocks.name      # Capture this block (default: REX_BLOCK, else the focused block)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    --format: string@[text html vt]          # Output format: plain text, styled HTML, or VT sequences (default text)
    --trim                                   # Remove trailing blank lines
    --unwrap                                 # Join soft-wrapped lines
]

# End sessions and every program running in them.
export extern "rex kill" [
    ...sessions: string@rex-sessions.name  # Sessions to end, by label, ID or ID suffix
]

# Open URLs and files on the computer where the Rex client is running.
export extern "rex open" [
    ...targets: path  # URLs and files to open
]

# Copy files and directories between this machine and a server.
export extern "rex cp" [
    ...paths: rex-cp-path                    # Sources, then the destination; a path on the server starts with : or HOST:
    --recursive(-r)                          # Copy directories and everything in them
    --progress                               # Show how far the copy has got, on standard error
    --session(-s): string@rex-sessions.name  # Keep the copy's block in this session
]

# Forward TCP ports and Unix sockets.
@alias [fwd]
export extern "rex forward" []

# Forward ports and sockets until interrupted, like ssh -L and ssh -R.
export extern "rex forward new" [
    --local(-L)*: string@none                # Listen here and connect from the server: [bind:]port:host:hostport, or sockets
    --remote(-R)*: string@none               # Listen on the server and connect from here: [bind:]port:host:hostport, or sockets
    --session(-s): string@rex-sessions.name  # Keep the forwards' blocks in this session
]

# Forward a local port to a target the server can reach, and open it.
export extern "rex forward open" [
    target: string@rex-blocks.name           # A URL, [host:]port, or a terminal block whose program listens on a port
    --bind(-b): string@["127.0.0.1" "*"]     # Listen on this address (* means every interface; default 127.0.0.1)
    --port(-p): int                          # Listen on this port (0 picks a free port)
    --session(-s): string@rex-sessions.name  # Keep the forward's block in this session (or look for the block there)
    --url-only                               # Print the URL without opening it
]

# Forward a port on the server to a target this machine can reach.
export extern "rex forward share" [
    target: string@none                      # A URL or [host:]port on this machine's side
    --bind(-b): string@["127.0.0.1" "*"]     # Listen on this server address (* means every interface; default 127.0.0.1)
    --port(-p): int                          # Listen on this port (0 picks a free port)
    --session(-s): string@rex-sessions.name  # Keep the forward's block in this session
]

# Forward this machine's SSH agent to the terminals in a session, like ssh -A.
export extern "rex forward ssh-agent" [
    --agent: path                            # Forward the agent on this socket instead of the one SSH_AUTH_SOCK names
    --session(-s): string@rex-sessions.name  # Forward the agent to the terminals in this session
]

# List the forwards in a session.
@alias [list]
export extern "rex forward ls" [
    --session(-s): string@rex-sessions.name  # Use this session
    --all(-A)                                # List forwards in every session
    --json                                   # Output forwards as JSON
    --quiet(-q)                              # Print IDs only, one per line
    --short[=]: string@[true false]          # Show short IDs (default true; --short=false shows full IDs)
]

# Close forwards.
export extern "rex forward close" [
    ...forwards: string@rex-forwards.name    # Forwards to close, by ID
    --session(-s): string@rex-sessions.name  # Use this session
    (
        --orphaned                           # Close every orphaned forward in the session
        | --all                              # Close every forward in the session
    )?
]

# --- Layout ------------------------------------------------------------------------------------

# Focus a block or window, or move focus in a direction.
export extern "rex focus" [
    target: rex-focus-target                 # left, right, up, down, next or prev; or a block or window (a number is a window's position)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    --wrap                                   # Continue from the other side at the edge
]

# Zoom a block to fill its window (toggles without --on or --off).
export extern "rex zoom" [
    block?: string@rex-blocks.name           # The block to zoom (default: REX_BLOCK, else the focused block)
    --block(-b): string@rex-blocks.name      # The block to zoom
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    (
        --on                                 # Enable zoom
        | --off                              # Disable zoom
    )?
]

# Move a block next to an anchor block.
export extern "rex move" [
    (block: string@rex-blocks.name)?         # The block to move (default: REX_BLOCK, else the focused block)
    direction: string@$rex_placements.name   # Where to put it relative to the anchor
    anchor: string@rex-blocks.name           # The block to move it next to
    --ratio: int                             # Give the moved block this percentage of the split, 1 to 99 (default 50)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# Swap the layout positions of two visible blocks.
export extern "rex swap" [
    block: string@rex-blocks.name            # One block
    other: string@rex-blocks.name            # The block to swap it with
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# Resize a block.
export extern "rex resize" [
    block?: string@rex-blocks.name  # The block to resize (default: the focused block)
]

# --- Resources: sessions -----------------------------------------------------------------------

# Manage sessions.
export extern "rex session" []

# Create a session with one window that holds one terminal, and print the session's ID.
export extern "rex session new" [
    label?: string@none                         # Label of the new session
    --cwd(-c): directory                        # Start the terminal in this directory
    --keep-open                                 # Keep the terminal open after its command exits
    --shell: string@[none bash zsh fish nu sh]  # Run COMMAND through this shell's login environment (none starts it directly)
    --interactive                               # Also read the shell's interactive startup files, such as ~/.zshrc
    --env*: string@env                          # Set NAME=VALUE, or copy NAME from this shell (saved with the terminal, not for secrets)
    --window: string@none                       # Label the first window
    --json                                      # Output the created session as JSON
    --
    ...command: string@command                  # The command to run instead of your shell (after --)
]

# List sessions.
@alias [list]
export extern "rex session ls" [
    --json                           # Output sessions as JSON
    --quiet(-q)                      # Print IDs only, one per line
    --short[=]: string@[true false]  # Show short IDs (default true; --short=false shows full IDs)
]

# Show a session and the clients attached to it.
export extern "rex session inspect" [
    session?: string@rex-sessions.name  # The session (default: the default session)
    --json                              # Output session information as JSON
]

# Change a session's label.
export extern "rex session rename" [
    (session: string@rex-sessions.name)?  # The session to rename (default: the default session)
    label: string@none                    # The new label
]

# Move a session to a new place in the session order.
export extern "rex session move" [
    session?: string@rex-sessions.name       # The session to move (default: the default session)
    (
        --before: string@rex-sessions.name   # Move it immediately before this session
        | --after: string@rex-sessions.name  # Move it immediately after this session
        | --index: int                       # Move it to this one-based position
    )
]

# End sessions and every program running in them.
export extern "rex session kill" [
    ...sessions: string@rex-sessions.name  # Sessions to end, by label, ID or ID suffix
]

# --- Resources: windows ------------------------------------------------------------------------

# Manage windows.
export extern "rex window" []

# Create a window in a session; it becomes the active window.
export extern "rex window new" [
    label?: string@none                         # Label of the new window
    --session(-s): string@rex-sessions.name     # Create it in this session
    --cwd(-c): directory                        # Start the terminal in this directory
    --keep-open                                 # Keep the terminal open after its command exits
    --shell: string@[none bash zsh fish nu sh]  # Run COMMAND through this shell's login environment (none starts it directly)
    --interactive                               # Also read the shell's interactive startup files, such as ~/.zshrc
    --env*: string@env                          # Set NAME=VALUE, or copy NAME from this shell (saved with the terminal, not for secrets)
    --focus[=]: string@[true false]             # Make the new window active (default true)
    --json                                      # Output the created window as JSON
    --
    ...command: string@command                  # The command to run instead of your shell (after --)
]

# List windows.
@alias [list]
export extern "rex window ls" [
    --session(-s): string@rex-sessions.name  # Use this session
    --all(-A)                                # List windows in every session
    --json                                   # Output windows as JSON
    --quiet(-q)                              # Print IDs only, one per line
    --short[=]: string@[true false]          # Show short IDs (default true; --short=false shows full IDs)
]

# Show the details of a window.
export extern "rex window inspect" [
    window?: string@rex-windows.name         # The window (default: the active window)
    --session(-s): string@rex-sessions.name  # Use this session
    --json                                   # Output window information as JSON
]

# Focus a window by ID, label, position or ID suffix, or the next or previous one.
export extern "rex window focus" [
    window?: rex-window-step                 # The window, or next or prev
    --session(-s): string@rex-sessions.name  # Use this session
    --wrap                                   # Wrap next and prev at the ends
]

# Move a window within its session's window order, or to another session.
export extern "rex window move" [
    window?: string@rex-windows.name         # The window to move (default: the active window)
    (
        --before: string@rex-windows.name    # Move it immediately before this window
        | --after: string@rex-windows.name   # Move it immediately after this window
        | --index: int                       # Move it to this one-based position
        | --to: string@rex-sessions.name     # Move it to this session, keeping its blocks running
    )
    --focus                                  # With --to, make the window active in its new session
    --session(-s): string@rex-sessions.name  # Use this session
]

# Change a window's label.
export extern "rex window rename" [
    (window: string@rex-windows.name)?       # The window to rename (default: the active window)
    label: string@none                       # The new label
    --session(-s): string@rex-sessions.name  # Use this session
]

# Close windows.
export extern "rex window close" [
    ...windows: string@rex-windows.name      # Windows to close, by label, ID, ID suffix or position
    --session(-s): string@rex-sessions.name  # Use this session
]

# --- Resources: blocks -------------------------------------------------------------------------

# Manage blocks.
export extern "rex block" []

# Create a block.
export extern "rex block new" [
    flavor: string@rex-block-types.flavor  # The kind of block to create
]

# List blocks.
@alias [list]
export extern "rex block ls" [
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    --all(-A)                                # List blocks in every session
    --json                                   # Output blocks as JSON
    --quiet(-q)                              # Print IDs only, one per line
    --short[=]: string@[true false]          # Show short IDs (default true; --short=false shows full IDs)
]

# Show the details of a block, including the methods it has.
export extern "rex block inspect" [
    block?: string@rex-blocks.name           # The block (default: the focused block)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    --json                                   # Output block information as JSON
]

# Focus a block by ID, label or ID suffix.
export extern "rex block focus" [
    block?: string@rex-blocks.name           # The block to focus
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# List the block types the server can create.
export extern "rex block types" [
    --json  # Output block types as JSON
]

# Send input to a terminal, exactly as given (no newline is added).
export extern "rex block send" [
    text?: string@none                       # The text to send (default: what stdin holds)
    --block(-b): string@rex-blocks.name      # Send to this block (default: REX_BLOCK, else the focused block)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# Send key presses to a terminal.
export extern "rex block send-key" [
    ...keys: rex-key                         # Keys to press, like enter, ctrl+c or shift+left
    --block(-b): string@rex-blocks.name      # Send to this block (default: REX_BLOCK, else the focused block)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    --action: string@[press release repeat]  # Send only this action for each key, instead of a press and a release
]

# Print the screen and scrollback of a terminal block.
export extern "rex block capture" [
    --block(-b): string@rex-blocks.name      # Capture this block (default: REX_BLOCK, else the focused block)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    --format: string@[text html vt]          # Output format: plain text, styled HTML, or VT sequences (default text)
    --trim                                   # Remove trailing blank lines
    --unwrap                                 # Join soft-wrapped lines
]

# Zoom a block to fill its window (toggles without --on or --off).
export extern "rex block zoom" [
    block?: string@rex-blocks.name           # The block to zoom (default: REX_BLOCK, else the focused block)
    --block(-b): string@rex-blocks.name      # The block to zoom
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    (
        --on                                 # Enable zoom
        | --off                              # Disable zoom
    )?
]

# Move a block next to an anchor block.
export extern "rex block move" [
    (block: string@rex-blocks.name)?         # The block to move (default: REX_BLOCK, else the focused block)
    direction: string@$rex_placements.name   # Where to put it relative to the anchor
    anchor: string@rex-blocks.name           # The block to move it next to
    --ratio: int                             # Give the moved block this percentage of the split, 1 to 99 (default 50)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# Swap the layout positions of two visible blocks.
export extern "rex block swap" [
    block: string@rex-blocks.name            # One block
    other: string@rex-blocks.name            # The block to swap it with
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# Stream a block's data.
export extern "rex block stream" [
    block: string@rex-blocks.name  # The block to stream from
    data_ref?: string@none         # The data reference to stream, from a reply of the block
]

# Call a method exposed by a block.
export extern "rex block call" [
    method: string@rex-block-methods.method  # The method to call
    input?: string@none                      # Its arguments, as a JSON object
    --block(-b): string@rex-blocks.name      # Call it on this block (default: the focused block)
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# Change a block's label.
export extern "rex block rename" [
    (block: string@rex-blocks.name)?         # The block to rename (default: the focused block)
    label: string@none                       # The new label
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# Close blocks.
export extern "rex block close" [
    ...blocks: string@rex-blocks.name        # Blocks to close, by label, ID or ID suffix
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
]

# --- Resources: clients ------------------------------------------------------------------------

# Inspect the clients connected to the server.
export extern "rex client" []

# List the clients connected to the server.
@alias [list]
export extern "rex client ls" [
    --session(-s): string@rex-sessions.name  # Use this session
    --all                                    # Include command-line clients
    --json                                   # Output clients as JSON
    --quiet(-q)                              # Print IDs only, one per line
    --short[=]: string@[true false]          # Show short IDs (default true; --short=false shows full IDs)
]

# Show one client and the actions it offers.
export extern "rex client inspect" [
    client?: string@rex-clients.name  # The client (default: the one -C or REX_CLIENT names)
    --json                            # Output the client and its actions as JSON
]

# --- Automation --------------------------------------------------------------------------------

# Stream server events as they occur.
export extern "rex events" [
    --session(-s): string@rex-sessions.name  # Use this session
    --all                                    # Follow every server event, including clients joining, leaving and changing
    --json                                   # Output events as newline-delimited JSON
]

# Wait for a block, window or session to end.
export extern "rex wait" [
    target: rex-wait-target                  # The block, window or session to wait for
    --session(-s): string@rex-sessions.name  # Use this session
    --window(-w): string@rex-windows.name    # Use this window
    --for: string@none                       # Give up after this duration, like 30s
    --json                                   # Output the terminating payload as JSON
]

# Inspect and call methods exposed by the server's control API.
export extern "rex api" []

# Call one method of the server's control API.
export extern "rex api call" [
    method: string@rex-api-methods.method    # The method to call
    input?: string@none                      # Its arguments, as a JSON object
    --session(-s): string@rex-sessions.name  # Use this session
]

# List the methods of the server's control API.
@alias [ls]
export extern "rex api list" [
    --quiet(-q)  # Print method names only
    --json       # Output the API help document as JSON
]

# Describe one method of the server's control API.
export extern "rex api describe" [
    method: string@rex-api-methods.method  # The method to describe
    --json                                 # Output the method description as JSON
]

# List the actions that a client (-C) or the server offers.
export extern "rex actions" [
    --json  # Output actions as JSON
]

# --- Server ------------------------------------------------------------------------------------

# Manage the Rex server.
export extern "rex server" []

# Run a Rex server in the foreground until it is stopped.
export extern "rex server run" [
    --listen: string@none                          # Listen on this endpoint (default: the local Rex Unix socket)
    --extra-listen*: string@none                   # Also listen on a unix, http, tailnet, tailnet-serve or login-server endpoint
    --socket-mode: string@[0600 0660]              # Unix socket permissions, owner and group bits only (default 0600)
    --allow-anonymous                              # Admit anonymous callers on plain TCP listeners (every connection gets full access)
    --tailnet-allow-identified                     # Admit every identified caller through the host's tailscaled (default: the node's owner)
    --tailscaled-socket: path                      # Use the tailscaled LocalAPI socket at this path
    --tailscale-allow-tailnet-members              # Allow any tailnet member that the ACLs permit to reach Rex
    --exit-empty                                   # Stop when no sessions or control connections remain
    --websocket-origin-pattern*: string@none       # Allow browser WebSockets from this cross-origin pattern
    --block-dir*: directory                        # Discover executable block plugins in this directory
    --block-plugin-reload                          # Reload block plugins after their sources change
    --state-dir: directory                         # Store persistent server state below this directory
    --restore[=]: string@[true false]              # Restore the saved sessions (false starts without them and saves nothing)
    --no-fs                                        # Leave out the fs block, so that rex cp cannot copy to or from this machine
    --config: path                                 # Read this config file (default: REX_CONFIG, else rex/init.lua)
    --max-sessions: int                            # Refuse new sessions once the server holds this many (0 for no limit; default 64)
    --max-blocks: int                              # Refuse new blocks once the server holds this many (0 for no limit; default 1024)
    --max-windows: int                             # Refuse new windows once a session holds this many (0 for no limit; default 64)
    --max-panes: int                               # Refuse new panes once a window holds this many (0 for no limit; default 64)
    --tailscale                                    # Also serve the API over the tailnet as an embedded tsnet node
    --tailscale-hostname: string@none              # Tailnet device name for --tailscale (default rex)
    --tailscale-control-url: string@none           # Register the tailnet node with this control server, such as Headscale
    --tailscale-auth-key-file: path                # Enroll --tailscale with the one-time auth key in this file (- for stdin)
    --tailscale-advertise-tag*: string@none        # Advertise this ACL tag (tag:name) when --tailscale enrolls the node
    --log-format: string@[text json]               # Write server logs in this format (default text)
    --log-level: string@[debug info warn error]    # Log at this level and above (default info)
    --log-max-size: string@[0 10MiB 50MiB 100MiB]  # Empty the log file on stderr before it grows past this size (0 disables)
]

# Start a persistent server in the background.
export extern "rex server start" [
    --extra-listen*: string@none                   # Also listen on a unix, http, tailnet, tailnet-serve or login-server endpoint
    --socket-mode: string@[0600 0660]              # Unix socket permissions, owner and group bits only (default 0600)
    --allow-anonymous                              # Admit anonymous callers on plain TCP listeners (every connection gets full access)
    --tailnet-allow-identified                     # Admit every identified caller through the host's tailscaled (default: the node's owner)
    --tailscaled-socket: path                      # Use the tailscaled LocalAPI socket at this path
    --websocket-origin-pattern*: string@none       # Allow browser WebSockets from this cross-origin pattern
    --block-dir*: directory                        # Discover executable block plugins in this directory
    --block-plugin-reload                          # Reload block plugins after their sources change
    --state-dir: directory                         # Store persistent server state below this directory
    --restore[=]: string@[true false]              # Restore the saved sessions (false starts without them and saves nothing)
    --config: path                                 # Read this config file (default: REX_CONFIG, else rex/init.lua)
    --max-sessions: int                            # Refuse new sessions once the server holds this many (0 for no limit; default 64)
    --max-blocks: int                              # Refuse new blocks once the server holds this many (0 for no limit; default 1024)
    --max-windows: int                             # Refuse new windows once a session holds this many (0 for no limit; default 64)
    --max-panes: int                               # Refuse new panes once a window holds this many (0 for no limit; default 64)
    --tailscale-allow-tailnet-members              # Allow any tailnet member that the ACLs permit to reach Rex
    --tailscale                                    # Also serve the API over the tailnet as an embedded tsnet node
    --tailscale-hostname: string@none              # Tailnet device name for --tailscale (default rex)
    --tailscale-control-url: string@none           # Register the tailnet node with this control server, such as Headscale
    --tailscale-auth-key-file: path                # Enroll --tailscale with the one-time auth key in this file
    --tailscale-advertise-tag*: string@none        # Advertise this ACL tag (tag:name) when --tailscale enrolls the node
    --log-format: string@[text json]               # Write server logs in this format (default text)
    --log-level: string@[debug info warn error]    # Log at this level and above (default info)
    --log-max-size: string@[0 10MiB 50MiB 100MiB]  # Keep the detached log below this size by clearing old contents (0 disables; default 50MiB)
    --env*: string@env                             # Pass this environment variable (NAME or NAME=VALUE) to a new server
    --elevated                                     # Keep the administrator rights of an elevated terminal (Windows only)
    --json                                         # Output server information as JSON
]

# Show the server's status.
export extern "rex server status" [
    --json  # Output server information as JSON
]

# Show the logs of a server launched by rex server start.
export extern "rex server logs" [
    --follow                # Follow the log until the server stops
    --state-dir: directory  # Read server logs below this directory
    --lines(-n): int        # Show the newest N lines (default 200)
    --all                   # Show the entire available log
]

# Manage the server's Tailscale node.
export extern "rex server tailscale" []

# Serve the API over the tailnet.
export extern "rex server tailscale on" [
    --hostname: string@none        # Tailnet device name when this call starts the node
    --allow-tailnet-members        # Allow any caller the tailnet admits, instead of only this node's owner
    --auth-key-file: path          # Enroll a new node with the one-time auth key in this file (- for stdin)
    --advertise-tag*: string@none  # Advertise this ACL tag (tag:name) when this call enrolls a new node
    --control-url: string@none     # Register a node this call starts with this control server, such as Headscale
    --json                         # Output the resulting state as JSON
]

# Stop serving the API over the tailnet.
export extern "rex server tailscale off" [
    --json  # Output the resulting state as JSON
]

# Sign out of Tailscale and stop tailnet serving.
export extern "rex server tailscale logout" [
    --json  # Output the resulting state as JSON
]

# Request a Tailscale sign-in link for the enabled node.
export extern "rex server tailscale login" [
    --json  # Output the resulting state as JSON
]

# Rename the enabled Tailscale node.
export extern "rex server tailscale rename" [
    name: string@none  # The new name: one DNS label of 1 to 63 letters, digits or hyphens
    --json             # Output the resulting state as JSON
]

# Show the server's tailnet address as a QR code to scan with Rex on another device.
export extern "rex server tailscale pair" [
    --json  # Output the address as JSON
]

# Stop the server.
export extern "rex server stop" [
    --discard               # Delete the saved sessions once the server has stopped
    --if-idle               # Stop only if the server has no sessions and no other connected clients
    --state-dir: directory  # Find the saved sessions for --discard below this directory
]

# Start your server at boot and keep it running, here or on another machine over ssh.
export extern "rex server install" [
    destination?: string@none                    # ssh://[USER@]HOST[:PORT] to install on another machine
    --user                                       # Start the server when you sign in and stop it when you sign out, instead of at boot
    --json                                       # Output what the command did as JSON
    --package                                    # Over ssh, install the Rex package for the whole machine through sudo
    --label: string@none                         # Over ssh, add the machine to your hosts with this label (default: its host name)
    --channel: string@[stable preview snapshot]  # Over ssh, install from this release channel
    --yes                                        # Over ssh, answer yes to every question
    --
    ...server_flags: string@none                 # Options for the server, as for rex server run (after --)
]

# Undo rex server install.
export extern "rex server uninstall" [
    destination?: string@none  # ssh://[USER@]HOST[:PORT] to uninstall from another machine
    --user                     # Undo a rex server install --user
    --json                     # Output what the command did as JSON
    --yes                      # Over ssh, answer yes to every question
]

# Work with Rex's config file, init.lua.
export extern "rex config" []

# Load the config file and report what it found.
export extern "rex config check" [
    path?: path  # The config file to check (default: your init.lua)
    --json       # Output the result as JSON
]

# Make the server read the config file again.
export extern "rex config reload" [
    --json  # Output the result as JSON
]

# Show what each key does, as the server resolves it.
export extern "rex keymap" [
    --request: path  # Send the client.keymap request in this file (- reads stdin)
    --json           # Output the response as JSON
]

# Run the multi-account login server.
export extern "rex login-server" [
    --listen: string@none             # Listen on this root-only Unix endpoint
    --extra-listen*: string@none      # Also listen on a unix, http, tailnet or tailnet-serve endpoint
    --allow-anonymous                 # Admit anonymous callers on plain TCP listeners (every connection gets full access)
    --tailscaled-socket: path         # Use the tailscaled LocalAPI socket at this path
    --accounts: path                  # Map callers to accounts with this HuJSON file (default /etc/rex/accounts.jsonc)
    --runtime-root: directory         # Keep the socket and accounts/ below this directory
    --pam[=]: string@[true false]     # Open PAM sessions and run PAM account checks (default true)
    --pam-service: string@none        # Use the PAM policy of this service (default rex-login-server)
    --log-format: string@[text json]  # Write server logs in this format (default text)
]

# Configure your home server, the source of truth for your hosts, shortcuts and settings.
export extern "rex home" [
    --json  # Output the home and your identity as JSON
]

# Follow another server as your home, for hosts and shortcuts.
export extern "rex home set" [
    endpoint: string@rex-hosts.name  # The home server's endpoint, in the forms --server takes
    --label: string@none             # Call the home this name in output
]

# Follow this machine as your home again.
export extern "rex home unset" []

# List and change the hosts you connect to.
export extern "rex hosts" [
    --json  # Output the hosts as JSON
]

# List your hosts.
export extern "rex hosts list" [
    --json  # Output the hosts as JSON
]

# Add a host, reached at each endpoint in turn.
export extern "rex hosts add" [
    label: string@none         # The host's label
    ...endpoints: string@none  # Where to reach it, in the forms --server takes (like ssh://user@host)
    --icon: string@none        # Show this icon next to the host
]

# Change a host.
export extern "rex hosts edit" [
    label: string@rex-hosts.name  # The host to change (case is ignored)
    --label: string@none          # Rename the host
    --endpoint*: string@none      # Reach the host here (replaces all its endpoints)
    --icon: string@none           # Show this icon next to the host (empty removes it)
]

# Remove a host.
export extern "rex hosts remove" [
    label: string@rex-hosts.name  # The host to remove (case is ignored)
]

# Check which hosts can be reached from here.
export extern "rex hosts check" [
    ...labels: string@rex-hosts.name  # Only check these hosts (default: all)
    --json                            # Output the results as JSON
]

# Show your identity, server and Rex location.
export extern "rex whoami" [
    --json  # Output identity, server and location as JSON
]

# --- Other -------------------------------------------------------------------------------------

# Generate shell completion.
export extern "rex completion" []

# Generate Bash completion.
export extern "rex completion bash" [
    --no-descriptions  # Leave out completion descriptions
]

# Generate Zsh completion.
export extern "rex completion zsh" [
    --no-descriptions  # Leave out completion descriptions
]

# Generate Fish completion.
export extern "rex completion fish" [
    --no-descriptions  # Leave out completion descriptions
]

# Generate PowerShell completion.
export extern "rex completion powershell" [
    --no-descriptions  # Leave out completion descriptions
]

# Generate Nushell completion.
export extern "rex completion nu" []

# Set up and report Rex's terminal type, xterm-rex.
export extern "rex terminfo" []

# Report the TERM a new terminal would be given, and why.
export extern "rex terminfo status" [
    --json  # Output the report as JSON
]

# Install Rex's terminfo entry and ssh guard.
export extern "rex terminfo setup" [
    --entry-only  # Install the entry alone, for a program that adds the guard later
    --dry-run     # Report what would change without writing anything
    --system      # Install the entry and the guard for every account on this machine
    --json        # Output what the run did as JSON
]

# Remove the ssh guard, leaving the terminfo entry installed.
export extern "rex terminfo remove" [
    --dry-run  # Report what would change without writing anything
    --system   # Remove the guard that every account on this machine shares
    --json     # Output what the run did as JSON
]

# Print the terminfo source.
export extern "rex terminfo show" []

# Install Rex's terminfo entry on other machines.
export extern "rex terminfo host" []

# Install Rex's terminfo entry on a remote host over ssh, and record it.
export extern "rex terminfo host install" [
    destination: string@hosts    # The host to install on, as ssh takes it
    --
    ...ssh_options: string@none  # Options for ssh (after --)
]

# Forget that a host has Rex's terminfo entry.
export extern "rex terminfo host forget" [
    host: string@rex-terminfo-hosts  # The host to forget
]

# List the hosts recorded as having Rex's terminfo entry.
@alias [list]
export extern "rex terminfo host ls" [
    --json  # Output the list as JSON
]

# Set up agents such as Claude Code and Codex to use Rex.
export extern "rex skill" []

# Report whether Rex's skill and hooks are installed.
export extern "rex skill status" [
    --project  # Report on the current repository instead of your account
    --json     # Print the report as JSON
]

# Install Rex's skill and hooks into agents.
export extern "rex skill setup" [
    --agent*: string@[claude codex opencode pi]  # Use only this agent
    --project                                    # Set up the current repository instead of your account
    --dry-run                                    # Report what would change without changing anything
    --force                                      # Replace a skill named rex that Rex did not install
    --session-naming                             # Tell agents to name the session after their task
    --json                                       # Print the result as JSON
]

# Remove Rex's skill and hooks from agents.
export extern "rex skill remove" [
    --agent*: string@[claude codex opencode pi]  # Use only this agent
    --project                                    # Remove from the current repository instead of your account
    --dry-run                                    # Report what would change without changing anything
    --json                                       # Print the result as JSON
]

# Print the guide that Rex's skill gives agents.
export extern "rex skill show" []

# Show help about any command.
export extern "rex help" [
    ...command: string@none  # The command to explain, like window new
]

# Print version information.
export extern "rex version" [
    --json  # Output version information as JSON
]
