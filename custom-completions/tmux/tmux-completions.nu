# Completions for tmux, written in the completion language.
#
# Targets are typed: `-t work:2.1` reads `session:window.pane`, and each part completes from the
# running server through one `tmux list-panes -a` query (the window narrows by the session
# written before it, the pane by both). Formats (`-F`, `display-message`, `if-shell -F`) are a
# recursive type: `#{?#{==:#{pane_current_command},vim},a,b}` completes variables, modifiers
# and comparisons at any depth, and styles `#[fg=red,bold]` complete keys, colours and
# attributes. Command lists (`tmux neww -d \; splitw -h`) route each command after `;`, the
# socket chosen with `-L`/`-S` reaches every provider, and tmux's short aliases (`neww`,
# `splitw`, `ls` …) and unique prefixes (`new-w`) work. Flags follow tmux(1) for tmux 3.5.
#
# Every provider runs a read-only `tmux list-*`/`show-*` query and yields nothing when tmux is
# missing or no server is running.

# Run a read-only tmux query on the chosen socket; its output lines, or nothing on any failure.
def tmux-query [socket_name: any, socket_path: any, args: list<string>]: nothing -> list<string> {
    let socket = if $socket_path != null { [-S $socket_path] } else if $socket_name != null { [-L $socket_name] } else { [] }
    try {
        let out = ^tmux ...$socket ...$args | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines | where $it != ""
    } catch { [] }
}

# tmux's commands and their short aliases.
const tmux_aliases = [
    [command alias];
    [attach-session attach] [bind-key bind] [break-pane breakp] [capture-pane capturep]
    [clear-history clearhist] [clear-prompt-history clearphist] [confirm-before confirm]
    [delete-buffer deleteb] [detach-client detach] [display-menu menu] [display-message display]
    [display-panes displayp] [display-popup popup] [find-window findw] [has-session has]
    [if-shell if] [join-pane joinp] [kill-pane killp] [kill-window killw] [last-pane lastp]
    [last-window last] [link-window linkw] [list-buffers lsb] [list-clients lsc]
    [list-commands lscm] [list-keys lsk] [list-panes lsp] [list-sessions ls] [list-windows lsw]
    [load-buffer loadb] [lock-client lockc] [lock-server lock] [lock-session locks]
    [move-pane movep] [move-window movew] [new-session new] [new-window neww]
    [next-layout nextl] [next-window next] [paste-buffer pasteb] [pipe-pane pipep]
    [previous-layout prevl] [previous-window prev] [refresh-client refresh]
    [rename-session rename] [rename-window renamew] [resize-pane resizep]
    [resize-window resizew] [respawn-pane respawnp] [respawn-window respawnw]
    [rotate-window rotatew] [run-shell run] [save-buffer saveb] [select-layout selectl]
    [select-pane selectp] [select-window selectw] [send-keys send] [set-buffer setb]
    [set-environment setenv] [set-option set] [set-window-option setw] [show-buffer showb]
    [show-environment showenv] [show-messages showmsgs] [show-options show]
    [show-prompt-history showphist] [show-window-options showw] [source-file source]
    [split-window splitw] [start-server start] [suspend-client suspendc] [swap-pane swapp]
    [swap-window swapw] [switch-client switchc] [unbind-key unbind] [unlink-window unlinkw]
    [wait-for wait]
]

# Well-known options, their scope, and the values of those with a fixed set of values.
const tmux_known_options = [
    [option description values];
    [aggressive-resize "window: resize to the smallest client looking at it" [on off]]
    [allow-passthrough "pane: let applications pass escape sequences to the terminal" [on off all]]
    [allow-rename "pane: let programs rename the window with escape sequences" [on off]]
    [alternate-screen "pane: allow the alternate screen" [on off]]
    [automatic-rename "window: name the window after its running command" [on off]]
    [base-index "session: index of the first window" []]
    [bell-action "session: which bells to act on" [any none current other]]
    [clock-mode-style "window: 12 or 24 hour clock" [12 24]]
    [default-command "session: command new windows run" []]
    [default-shell "session: shell new windows run" []]
    [default-terminal "server: TERM inside tmux" []]
    [destroy-unattached "session: destroy the session when no client is attached" [on off]]
    [detach-on-destroy "session: detach when the attached session is destroyed" [on off no-detached previous next]]
    [display-panes-time "session: how long display-panes shows (ms)" []]
    [display-time "session: how long messages show (ms)" []]
    [escape-time "server: delay after Escape before it is a key (ms)" []]
    [exit-empty "server: exit when there are no sessions" [on off]]
    [extended-keys "server: extended key sequences" [on off always]]
    [focus-events "server: pass focus events to applications" [on off]]
    [history-limit "session: scrollback lines" []]
    [main-pane-height "window: height of the main pane in main-horizontal" []]
    [main-pane-width "window: width of the main pane in main-vertical" []]
    [mode-keys "window: key style in copy mode" [vi emacs]]
    [mode-style "window: style of copy mode" []]
    [monitor-activity "window: flag windows with activity" [on off]]
    [monitor-bell "window: flag windows with a bell" [on off]]
    [mouse "session: mouse support" [on off]]
    [pane-active-border-style "window: style of the active pane's border" []]
    [pane-base-index "window: index of the first pane" []]
    [pane-border-format "window: text of pane border status lines" []]
    [pane-border-lines "window: border line style" [single double heavy simple number]]
    [pane-border-status "window: pane border status line" [off top bottom]]
    [pane-border-style "window: style of pane borders" []]
    [prefix "session: the prefix key" []]
    [prefix2 "session: a second prefix key" []]
    [remain-on-exit "pane: keep panes whose command exited" [on off failed]]
    [renumber-windows "session: renumber windows when one closes" [on off]]
    [repeat-time "session: how long a repeatable key stays active (ms)" []]
    [set-clipboard "server: copy to the terminal clipboard with OSC 52" [on off external]]
    [set-titles "session: set the terminal title" [on off]]
    [set-titles-string "session: format of the terminal title" []]
    [status "session: show the status line (or its number of lines)" [on off 2 3 4 5]]
    [status-interval "session: seconds between status line updates" []]
    [status-justify "session: alignment of the window list" [left centre right absolute-centre]]
    [status-keys "session: key style in the command prompt" [vi emacs]]
    [status-left "session: content of the left of the status line" []]
    [status-left-length "session: width of status-left" []]
    [status-position "session: where the status line is" [top bottom]]
    [status-right "session: content of the right of the status line" []]
    [status-right-length "session: width of status-right" []]
    [status-style "session: style of the status line" []]
    [synchronize-panes "window: send input to every pane of the window" [on off]]
    [terminal-features "server: features of outer terminals" []]
    [terminal-overrides "server: terminfo overrides of outer terminals" []]
    [update-environment "session: variables copied from the client on attach" []]
    [visual-activity "session: message instead of bell on activity" [on off both]]
    [visual-bell "session: message instead of bell" [on off both]]
    [window-size "window: how the window size is chosen" [largest smallest manual latest]]
    [window-status-current-format "window: status entry of the current window" []]
    [window-status-current-style "window: style of the current window's entry" []]
    [window-status-format "window: status entry of other windows" []]
    [window-status-separator "window: text between window entries" []]
    [window-status-style "window: style of window entries" []]
    [wrap-search "window: searches wrap around the end of the history" [on off]]
]

# The fixed values of options; the `option` column narrows them to the option written before.
@refresh once
def tmux-option-values []: nothing -> table<option: string, value: string, description: string> {
    $tmux_known_options
    | each {|o| $o.values | each {|v| {option: $o.option, value: ($v | into string), description: ($o.description | split row ": " | last | str capitalize)} } }
    | flatten
}

# Format variables (tmux(1), FORMATS).
const tmux_variables = [
    [value description];
    [active_window_index "Index of the active window in the session"]
    [buffer_name "Name of the buffer"] [buffer_sample "Sample of the buffer"]
    [buffer_size "Size of the buffer in bytes"]
    [client_activity "Time the client last had activity"] [client_height "Height of the client"]
    [client_key_table "Current key table"] [client_name "Name of the client"]
    [client_prefix "1 if the prefix key has been pressed"] [client_session "Name of the client's session"]
    [client_termname "Terminal name of the client"] [client_tty "Pseudo terminal of the client"]
    [client_width "Width of the client"]
    [cursor_x "Cursor X position in the pane"] [cursor_y "Cursor Y position in the pane"]
    [history_limit "Maximum window history lines"] [history_size "Size of the history in lines"]
    [host "Hostname of the local host"] [host_short "Hostname without the domain"]
    [pane_active "1 if the pane is active"] [pane_at_bottom "1 if the pane is at the bottom of the window"]
    [pane_at_left "1 if the pane is at the left of the window"] [pane_at_right "1 if the pane is at the right"]
    [pane_at_top "1 if the pane is at the top"] [pane_current_command "Current command if available"]
    [pane_current_path "Current path if available"] [pane_dead "1 if the pane is dead"]
    [pane_dead_status "Exit status of the process in a dead pane"] [pane_height "Height of the pane"]
    [pane_id "Unique pane ID (%N)"] [pane_in_mode "1 if the pane is in a mode"]
    [pane_index "Index of the pane"] [pane_last "1 if the pane was the last active"]
    [pane_marked "1 if this is the marked pane"] [pane_mode "Name of the pane's mode, if any"]
    [pane_pid "PID of the first process in the pane"] [pane_start_command "Command the pane started with"]
    [pane_synchronized "1 if the pane is synchronized"] [pane_title "Title of the pane"]
    [pane_tty "Pseudo terminal of the pane"] [pane_width "Width of the pane"]
    [scroll_position "Scroll position in copy mode"] [selection_present "1 if a selection is in copy mode"]
    [session_attached "Number of clients the session is attached to"] [session_created "Time the session was created"]
    [session_group "Name of the session group"] [session_id "Unique session ID ($N)"]
    [session_last_attached "Time the session was last attached"] [session_name "Name of the session"]
    [session_path "Working directory of the session"] [session_windows "Number of windows in the session"]
    [start_time "Server start time"] [version "Server version"]
    [window_active "1 if the window is active"] [window_activity_flag "1 if the window has activity"]
    [window_bell_flag "1 if the window has a bell"] [window_flags "Window flags with # escaped as ##"]
    [window_height "Height of the window"] [window_id "Unique window ID (@N)"]
    [window_index "Index of the window"] [window_layout "Window layout description"]
    [window_name "Name of the window"] [window_panes "Number of panes in the window"]
    [window_width "Width of the window"] [window_zoomed_flag "1 if the window is zoomed"]
]

# One-letter variables: `#S` is `#{session_name}`.
const tmux_short_variables = [
    [value description];
    [S "Session name"] [W "Window name"] [I "Window index"] [P "Pane index"] [T "Pane title"]
    [D "Pane id"] [F "Window flags"] [H "Hostname"] [h "Hostname without the domain"] ["#" "A literal #"]
]

# Modifiers that take one argument: `#{t:session_created}`.
const tmux_modifiers = [
    [value description];
    [t "Time: format a time variable"] [b "basename of the path"] [d "dirname of the path"]
    [l "Literal: do not expand"] [E "Expand the value as a format again"] [T "Expand with strftime"]
    [q "Escape sh(1) special characters"] [n "Length of the value"] [w "Width of the value"]
    [a "Character with this numeric value"] [c "Colour as an RGB hex code"] [N "1 if a window/session of this name exists"]
    [S "Loop over sessions"] [W "Loop over windows"] [P "Loop over panes"] [L "Loop over clients"]
    ["=10" "Limit to the first 10 characters (negative: last)"] [p10 "Pad to 10 characters"]
    ["s/from/to/" "Substitute a regular expression"]
]

# Comparisons and boolean operators of two arguments: `#{==:a,b}`.
const tmux_comparisons = [
    [value description];
    ["==" "Equal"] ["!=" "Not equal"] ["<" "Less than"] [">" "Greater than"]
    ["<=" "Less than or equal"] [">=" "Greater than or equal"] ["||" "Either is true"]
    ["&&" "Both are true"] [m "Matches the fnmatch(3) pattern"] ["m/r" "Matches the regular expression"]
    [C "Search the pane's content for the text"] ["e|+|" "Add (also - * / m and f for floats)"]
]

# Style attributes and colours: `#[fg=red,bold]`.
const tmux_style_attributes = [
    [value description];
    [bright "Bright (bold)"] [bold "Bold"] [dim "Dim"] [underscore "Underline"] [blink "Blink"]
    [reverse "Reverse video"] [hidden "Hidden"] [italics "Italics"] [overline "Overline"]
    [strikethrough "Strikethrough"] [double-underscore "Double underline"] [curly-underscore "Curly underline"]
    [default "Clear the style"] [push-default "Make this the default"] [pop-default "Restore the default"]
    [nobold "Turn bold off"] [noitalics "Turn italics off"] [noreverse "Turn reverse off"]
    [list=on "Mark the window list"] [range=window "Mark a range for the mouse"] [align=left "Align left"]
    [align=centre "Align centre"] [align=right "Align right"] [fill "Fill the line with this colour"]
]
const tmux_colours = [
    [value description];
    [default "Default colour"] [terminal "Terminal's default colour"] [black "Colour 0"] [red "Colour 1"]
    [green "Colour 2"] [yellow "Colour 3"] [blue "Colour 4"] [magenta "Colour 5"] [cyan "Colour 6"]
    [white "Colour 7"] [brightblack "Colour 8"] [brightred "Colour 9"] [brightgreen "Colour 10"]
    [brightyellow "Colour 11"] [brightblue "Colour 12"] [brightmagenta "Colour 13"]
    [brightcyan "Colour 14"] [brightwhite "Colour 15"] [colour0 "One of 256 colours (0-255)"]
    ["#ffffff" "RGB colour"]
]

# Every pane of the server, one row each, from a single `list-panes -a`.
def tmux-pane-rows [socket_name?: string, socket_path?: string] {
    let fields = [
        session_name session_windows session_attached window_index window_name window_panes
        window_active pane_index pane_id pane_current_command pane_current_path pane_width
        pane_height pane_active
    ]
    let format = $fields | each {|f| $"#{($f)}" } | str join "\t"
    tmux-query $socket_name $socket_path [list-panes -a -F $format]
    | split column "\t" ...$fields
}

# Sessions of the server.
@refresh 2sec
def tmux-sessions [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<session: string, description: string> {
    tmux-pane-rows $socket_name $socket_path
    | uniq-by session_name
    | each {|r|
        let attached = if $r.session_attached != "0" { ", attached" } else { "" }
        let windows = if $r.session_windows == "1" { "1 window" } else { $"($r.session_windows) windows" }
        {session: $r.session_name, description: $"($windows)($attached)"}
    }
}

# Windows of the server by index and by name, with the session they belong to.
@refresh 2sec
def tmux-windows [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<session: string, window: string, description: string> {
    let rows = tmux-pane-rows $socket_name $socket_path | uniq-by session_name window_index
    $rows | each {|r|
        let active = if $r.window_active == "1" { " (active)" } else { "" }
        let panes = if $r.window_panes == "1" { "1 pane" } else { $"($r.window_panes) panes" }
        [
            {session: $r.session_name, window: $r.window_index, description: $"($r.window_name), ($panes)($active)"}
            {session: $r.session_name, window: $r.window_name, description: $"window ($r.window_index), ($panes)($active)"}
        ]
    }
    | flatten
}

# Panes of the server, under both the index and the name of their window.
@refresh 2sec
def tmux-panes [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<session: string, window: string, pane: string, description: string> {
    tmux-pane-rows $socket_name $socket_path
    | each {|r|
        let active = if $r.pane_active == "1" { " (active)" } else { "" }
        let description = $"($r.pane_current_command) in ($r.pane_current_path | str replace $nu.home-dir '~'), ($r.pane_width)x($r.pane_height)($active)"
        [
            {session: $r.session_name, window: $r.window_index, pane: $r.pane_index, description: $description}
            {session: $r.session_name, window: $r.window_name, pane: $r.pane_index, description: $description}
        ]
    }
    | flatten
}

# Attached clients.
@refresh 2sec
def tmux-clients [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<client: string, description: string> {
    tmux-query $socket_name $socket_path [list-clients -F "#{client_name}\tsession #{client_session}, #{client_width}x#{client_height} #{client_termname}"]
    | split column "\t" client description
}

# Paste buffers with a sample of their content.
@refresh 2sec
def tmux-buffers [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<buffer: string, description: string> {
    tmux-query $socket_name $socket_path [list-buffers -F "#{buffer_name}\t#{buffer_size} bytes: #{buffer_sample}"]
    | split column "\t" buffer description
}

# Key tables: the four built-in ones and those the server's bindings use.
@refresh 30sec
def tmux-key-tables [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<table: string, description: string> {
    let builtin = [
        [table description];
        [prefix "Keys after the prefix key"]
        [root "Keys without the prefix"]
        [copy-mode "Copy mode (emacs keys)"]
        [copy-mode-vi "Copy mode (vi keys)"]
    ]
    let live = tmux-query $socket_name $socket_path [list-keys]
    | parse --regex '^bind-key\s+(?:-r\s+)?-T\s+(?<table>\S+)'
    | get table
    | uniq
    | where $it not-in $builtin.table
    | each {|t| {table: $t, description: "Key table of the server's bindings"} }
    $builtin ++ $live
}

# Environment variables of a session or the global environment (`show-environment`).
@refresh 5sec
def tmux-environment [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
    -g                         # Global environment
]: nothing -> table<name: string, description: string> {
    let args = if $g { [show-environment -g] } else { [show-environment] }
    tmux-query $socket_name $socket_path [...$args]
    | where not ($it starts-with "-")
    | parse "{name}={description}"
}

# tmux's commands with their aliases and usage (for bind-key, command-prompt and help).
@refresh once
def tmux-commands []: nothing -> table<command: string, description: string> {
    let live = tmux-query null null [list-commands -F "#{command_list_name}\t#{command_list_alias}\t#{command_list_usage}"]
    | split column "\t" command alias usage
    if ($live | is-not-empty) {
        $live | each {|r|
            let alias = if $r.alias != "" { $"\(($r.alias)\) " } else { "" }
            {command: $r.command, description: $"($alias)($r.usage)"}
        }
    } else {
        $tmux_aliases | each {|r| {command: $r.command, description: $"\(($r.alias)\)"} }
    }
}

# Option names: the live server's, else the well-known ones; with their scope.
@refresh once
def tmux-options [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<option: string, description: string> {
    let scopes = [[flags scope]; [[-s] server] [[-g] session] [[-gw] window] [[-gp] pane]]
    let live = $scopes | each {|s|
        tmux-query $socket_name $socket_path [show-options ...$s.flags]
        | each {|l| $l | split row " " | first }
        | each {|n| {option: $n, description: $"($s.scope) option"} }
    } | flatten
    let known = $tmux_known_options | select option description
    $known ++ ($live | where option not-in $known.option) | uniq-by option
}

# A format: text with `#{…}` expansions, `#[…]` styles and `#S`-style short variables.
type tmux-format = [(text | "#{" tmux-expr "}" | "#[" tmux-style "]" | "#" string@$tmux_short_variables)*]

# What may stand inside `#{…}`: a variable, a nested format, a conditional, a comparison or a modifier.
type tmux-expr = string@$tmux_variables
               | ["#{" tmux-expr "}"]
               | ["?" tmux-expr "," tmux-format "," tmux-format]
               | [string@$tmux_comparisons ":" tmux-expr "," tmux-expr]
               | [string@$tmux_modifiers ":" tmux-expr]

# A style: `fg=colour`, `bg=colour`, `us=colour` and attributes, comma-separated.
type tmux-style = [tmux-style-item ("," tmux-style-item)*]
type tmux-style-item = [string@[fg bg us] "=" string@$tmux_colours] | string@$tmux_style_attributes

# A target session: a session name.
type tmux-target-session = [session: string@tmux-sessions.session]

# A target window: `session:window`, either part optional (`:2` is window 2 of the current session).
type tmux-target-window = [(session: string@tmux-sessions.session)? (":" (window: string@tmux-windows.window)?)?]

# A target pane: `session:window.pane`, every part optional.
# Each part has its own provider; the rows narrow by the parts written around them.
type tmux-target-pane = [(session: string@tmux-sessions.session)? (":" (window: string@tmux-windows.window)? ("." pane: string@tmux-panes.pane)?)?]

# A size in cells or lines, or a percentage of the available space.
type tmux-size = [int ("%")?]

# An environment variable assignment.
type tmux-env = [name: string@env "=" text]

# Client flags of attach-session, new-session and refresh-client -f.
type tmux-client-flags = list<string@[active-pane ignore-size no-detach-on-destroy no-output pause-after read-only wait-exit]>

const tmux_layouts = [
    [value description];
    [even-horizontal "Panes spread out evenly from left to right"]
    [even-vertical "Panes spread out evenly from top to bottom"]
    [main-horizontal "One large pane at the top, the rest below"]
    [main-horizontal-mirrored "One large pane at the bottom, the rest above"]
    [main-vertical "One large pane on the left, the rest on the right"]
    [main-vertical-mirrored "One large pane on the right, the rest on the left"]
    [tiled "Panes spread out as evenly as possible in rows and columns"]
]

const tmux_keys = [
    [value description];
    [Enter "Return key"] [Escape "Escape key"] [Tab "Tab key"] [BTab "Shift-Tab"] [BSpace "Backspace"]
    [Space "Space bar"] [Up "Arrow up"] [Down "Arrow down"] [Left "Arrow left"] [Right "Arrow right"]
    [Home "Home"] [End "End"] [PageUp "Page up (PPage)"] [PageDown "Page down (NPage)"]
    [IC "Insert"] [DC "Delete"] [F1 "Function key 1"] [C-c "Control-c"] [C-d "Control-d"]
    [C-l "Control-l"] [C-z "Control-z"] [M-x "Meta-x"]
]

const tmux_copy_mode_commands = [
    [value description];
    [begin-selection "-X: Start a selection"] [cancel "-X: Leave copy mode"] [clear-selection "-X: Clear the selection"]
    [copy-pipe "-X: Copy the selection and pipe it to a command"] [copy-pipe-and-cancel "-X: Copy, pipe and leave copy mode"]
    [copy-selection "-X: Copy the selection"] [copy-selection-and-cancel "-X: Copy and leave copy mode"]
    [cursor-down "-X: Move the cursor down"] [cursor-up "-X: Move the cursor up"] [halfpage-down "-X: Half a page down"]
    [halfpage-up "-X: Half a page up"] [history-bottom "-X: Go to the bottom of the history"]
    [history-top "-X: Go to the top of the history"] [rectangle-toggle "-X: Toggle rectangle selection"]
    [search-backward "-X: Search backward"] [search-forward "-X: Search forward"] [select-line "-X: Select the line"]
    [select-word "-X: Select the word"]
]

# What send-keys sends: keys, or with -X copy-mode commands.
const tmux_send_keys = ($tmux_keys ++ $tmux_copy_mode_commands)

const tmux_hooks = [
    [value description];
    [after-new-session "After new-session"] [after-new-window "After new-window"]
    [after-split-window "After split-window"] [after-kill-pane "After kill-pane"]
    [alert-activity "Activity in a window"] [alert-bell "A bell in a window"]
    [alert-silence "Silence in a window"] [client-attached "A client attached"]
    [client-detached "A client detached"] [client-focus-in "A client gained focus"]
    [client-focus-out "A client lost focus"] [client-resized "A client was resized"]
    [client-session-changed "A client's session changed"] [pane-died "A pane's program exited (remain-on-exit)"]
    [pane-exited "A pane's program exited"] [pane-focus-in "A pane gained focus"]
    [pane-focus-out "A pane lost focus"] [pane-mode-changed "A pane's mode changed"]
    [session-closed "A session closed"] [session-created "A session was created"]
    [session-renamed "A session was renamed"] [session-window-changed "A session's current window changed"]
    [window-layout-changed "A window's layout changed"] [window-linked "A window was linked"]
    [window-renamed "A window was renamed"] [window-resized "A window was resized"]
    [window-unlinked "A window was unlinked"]
]

# ------------------------------------------------------------------------------ tmux

# Terminal multiplexer. Several commands may be given at once, separated by `\;`.
@prefix
export extern tmux [
    -2                                                    # Assume the terminal supports 256 colours
    (
        -C                                                # Control mode
        | -CC                                             # Control mode with echo disabled (for iTerm2)
    )?
    -c: string@command                                    # Run a shell command with the default shell
    -D                                                    # Do not daemonize the server (foreground)
    -f: path                                              # Alternative configuration file
    (
        --socket-name(-L): string                         # Socket name in the default socket directory
        | -S: path                                        # Full path of the socket
    )?
    -l                                                    # Behave as a login shell
    -N                                                    # Do not start the server even if a command would
    -T: list<string@[256 RGB clipboard ccolour cstyle extkeys focus hyperlinks ignorefkeys margins mouse osc7 overline rectfill sixel strikethrough sync title usstyle]>  # Features of the client terminal
    -u                                                    # Write UTF-8 output to the terminal
    -v*                                                   # Verbose logging (repeat for more)
    ...commands: string@(command --until [";"] --repeat)  # tmux commands, separated by `\;`
]

# Print the version.
export extern tmux [
    -V  # Print the version and exit
]

# -------------------------------------------------------------------------- sessions

# Attach to a session.
@alias [attach a at]
export extern "tmux attach-session" [
    -c: directory            # Working directory of the session
    (
        -d                   # Detach other clients attached to the session
        | -x                 # Detach other clients and SIGHUP their parent process
    )?
    -E                       # Do not apply update-environment
    -f: tmux-client-flags    # Client flags, comma-separated
    -r                       # Read-only client (-f read-only,ignore-size)
    -t: tmux-target-session  # Session to attach to
]

# Create a session.
@alias [new]
export extern "tmux new-session" [
    -A                          # Attach to the session if it already exists
    -c: directory               # Start directory
    (
        -D                      # With -A, detach other clients (like attach -d)
        | -X                    # With -A, detach other clients and SIGHUP them (like attach -x)
    )?
    -d                          # Do not attach to the new session
    -E                          # Do not apply update-environment
    -e*: tmux-env               # Set an environment variable (VAR=value)
    -F: tmux-format             # Format of the -P output
    -f: tmux-client-flags       # Client flags, comma-separated
    -n: string                  # Name of the first window
    -P                          # Print information about the new session
    -s: string                  # Name of the session
    -t: tmux-target-session     # Group the session with this session
    -x: tmux-size               # Width (with -d)
    -y: tmux-size               # Height (with -d)
    ...command: string@command  # Shell command of the first window
]

# Kill a session.
export extern "tmux kill-session" [
    -a                       # Kill every session except the target
    -C                       # Clear alerts (bell, activity, silence) instead
    -t: tmux-target-session  # Session to kill
]

# Rename a session.
@alias [rename]
export extern "tmux rename-session" [
    -t: tmux-target-session  # Session to rename
    new_name: string         # New name of the session
]

# List sessions.
@alias [ls]
export extern "tmux list-sessions" [
    -F: tmux-format               # Output format
    -f: tmux-format               # Filter: only sessions for which it is true
    -O: string@[index name time]  # Sort order
    -r                            # Reverse the sort order
]

# Exit 0 if the session exists.
@alias [has]
export extern "tmux has-session" [
    -t: tmux-target-session  # Session to look for
]

# Switch a client to another session.
@alias [switchc]
export extern "tmux switch-client" [
    -c: string@tmux-clients.client    # Client to switch
    -E                                # Do not apply update-environment
    (
        -l                            # Switch to the last session
        | -n                          # Switch to the next session
        | -p                          # Switch to the previous session
        | -t: tmux-target-pane        # Switch to this session, window or pane
    )?
    -r                                # Toggle read-only and ignore-size
    -T: string@tmux-key-tables.table  # Set the client's key table
    -Z                                # Keep the window zoomed
]

# Detach a client.
@alias [detach]
export extern "tmux detach-client" [
    -a                                    # Detach every client except the target
    -E: string@command                    # Run this shell command to replace the client
    -P                                    # Send SIGHUP to the client's parent process
    (
        -s: tmux-target-session           # Detach every client attached to this session
        | -t: string@tmux-clients.client  # Detach this client
    )?
]

# Lock a session's clients.
@alias [locks]
export extern "tmux lock-session" [
    -t: tmux-target-session  # Session to lock
]

# Lock a client.
@alias [lockc]
export extern "tmux lock-client" [
    -t: string@tmux-clients.client  # Client to lock
]

# Lock every client.
@alias [lock]
export extern "tmux lock-server" []

# Suspend a client.
@alias [suspendc]
export extern "tmux suspend-client" [
    -t: string@tmux-clients.client  # Client to suspend
]

# Refresh or adjust a client.
@alias [refresh]
export extern "tmux refresh-client" [
    -A: string                      # Pane output mode in control mode (%pane:on|off|pause|continue)
    -B: string                      # Subscribe to a format (name:what:format)
    -C: string                      # Size of a control mode client (WxH)
    -c                              # Reset the visible part to follow the cursor
    -D                              # Move the visible part down
    -f: tmux-client-flags           # Client flags, comma-separated
    -L                              # Move the visible part left
    -l                              # Request the clipboard from the terminal
    -R                              # Move the visible part right
    -S                              # Refresh only the status line
    -t: string@tmux-clients.client  # Client to refresh
    -U                              # Move the visible part up
    adjustment?: int                # Cells to move by
]

# ---------------------------------------------------------------------------- windows

# Create a window.
@alias [neww]
export extern "tmux new-window" [
    (
        -a                      # Insert after the target window
        | -b                    # Insert before the target window
    )?
    -c: directory               # Start directory
    -d                          # Do not make the new window current
    -e*: tmux-env               # Set an environment variable (VAR=value)
    -F: tmux-format             # Format of the -P output
    -k                          # Destroy an existing window at the target index
    -n: string                  # Name of the window
    -P                          # Print information about the new window
    -S                          # Select the window if one with this name exists
    -t: tmux-target-window      # Where to create the window
    ...command: string@command  # Shell command to run
]

# Kill a window.
@alias [killw]
export extern "tmux kill-window" [
    -a                      # Kill every window except the target
    -t: tmux-target-window  # Window to kill
]

# Rename a window.
@alias [renamew]
export extern "tmux rename-window" [
    -t: tmux-target-window  # Window to rename
    new_name: string        # New name of the window
]

# Select a window.
@alias [selectw]
export extern "tmux select-window" [
    (
        -l                        # Select the last (previously selected) window
        | -n                      # Select the next window
        | -p                      # Select the previous window
        | -t: tmux-target-window  # Select this window
    )?
    -T                            # Toggle to the last window if it is already selected
]

# Select the next window.
@alias [next]
export extern "tmux next-window" [
    -a                       # Move to the next window with an alert
    -t: tmux-target-session  # Session
]

# Select the previous window.
@alias [prev]
export extern "tmux previous-window" [
    -a                       # Move to the previous window with an alert
    -t: tmux-target-session  # Session
]

# Select the last window.
@alias [last]
export extern "tmux last-window" [
    -t: tmux-target-session  # Session
]

# List windows.
@alias [lsw]
export extern "tmux list-windows" [
    (
        -a                         # List every window of the server
        | -t: tmux-target-session  # List the windows of this session
    )?
    -F: tmux-format                # Output format
    -f: tmux-format                # Filter: only windows for which it is true
    -O: string@[index name time]   # Sort order
    -r                             # Reverse the sort order
]

# Move a window.
@alias [movew]
export extern "tmux move-window" [
    (
        -a                  # Move after the target window
        | -b                # Move before the target window
    )?
    -d                      # Do not make the window current
    -k                      # Kill a window already at the destination
    -r                      # Renumber the windows of the session
    -s: tmux-target-window  # Window to move
    -t: tmux-target-window  # Destination
]

# Link a window into another session.
@alias [linkw]
export extern "tmux link-window" [
    (
        -a                  # Link after the target window
        | -b                # Link before the target window
    )?
    -d                      # Do not make the window current
    -k                      # Kill a window already at the destination
    -s: tmux-target-window  # Window to link
    -t: tmux-target-window  # Destination
]

# Unlink a window.
@alias [unlinkw]
export extern "tmux unlink-window" [
    -k                      # Kill the window if it is linked only once
    -t: tmux-target-window  # Window to unlink
]

# Swap two windows.
@alias [swapw]
export extern "tmux swap-window" [
    -d                      # Do not change the current window
    -s: tmux-target-window  # Source window
    -t: tmux-target-window  # Destination window
]

# Rotate the panes of a window.
@alias [rotatew]
export extern "tmux rotate-window" [
    (
        -D                  # Rotate downward
        | -U                # Rotate upward
    )?
    -t: tmux-target-window  # Window
    -Z                      # Keep the window zoomed
]

# Resize a window.
@alias [resizew]
export extern "tmux resize-window" [
    (
        -A                  # Resize to the largest client
        | -a                # Resize to the smallest client
        | -D                # Resize downward
        | -L                # Resize to the left
        | -R                # Resize to the right
        | -U                # Resize upward
    )?
    -t: tmux-target-window  # Window
    -x: tmux-size           # Width
    -y: tmux-size           # Height
    adjustment?: int        # Cells or lines to resize by
]

# Restart a window's command.
@alias [respawnw]
export extern "tmux respawn-window" [
    -c: directory               # Start directory
    -e*: tmux-env               # Set an environment variable (VAR=value)
    -k                          # Kill the running command first
    -t: tmux-target-window      # Window
    ...command: string@command  # Shell command to run
]

# Search for a window by name, title or content.
@alias [findw]
export extern "tmux find-window" [
    -C                    # Match the visible content
    -i                    # Ignore case
    -N                    # Match the window name
    -r                    # The pattern is a regular expression
    -T                    # Match the pane title
    -t: tmux-target-pane  # Pane for the chooser
    -Z                    # Zoom the pane
    pattern: string       # What to search for
]

# Choose a layout.
@alias [selectl]
export extern "tmux select-layout" [
    (
        -E                         # Spread the current pane and its neighbours out evenly
        | -n                       # Next layout (like next-layout)
        | -o                       # Apply the previous layout again
        | -p                       # Previous layout (like previous-layout)
    )?
    -t: tmux-target-pane           # Pane
    layout?: string@$tmux_layouts  # Layout name, or a layout string
]

# Arrange panes in the next layout.
@alias [nextl]
export extern "tmux next-layout" [
    -t: tmux-target-window  # Window
]

# Arrange panes in the previous layout.
@alias [prevl]
export extern "tmux previous-layout" [
    -t: tmux-target-window  # Window
]

# ------------------------------------------------------------------------------ panes

# Split a pane.
@alias [splitw]
export extern "tmux split-window" [
    -b                          # Create the pane left of or above the target
    -c: directory               # Start directory
    -d                          # Do not make the new pane active
    -e*: tmux-env               # Set an environment variable (VAR=value)
    -F: tmux-format             # Format of the -P output
    -f                          # Span the full window height (-h) or width (-v)
    (
        -h                      # Split side by side (horizontal)
        | -v                    # Split one above the other (vertical, default)
    )?
    -I                          # Create an empty pane and forward stdin to it
    -l: tmux-size               # Size of the new pane
    -P                          # Print information about the new pane
    -t: tmux-target-pane        # Pane to split
    -Z                          # Zoom the new pane
    ...command: string@command  # Shell command to run
]

# Select a pane.
@alias [selectp]
export extern "tmux select-pane" [
    (
        -D                # Select the pane below
        | -L              # Select the pane to the left
        | -l              # Select the last (previously active) pane
        | -R              # Select the pane to the right
        | -U              # Select the pane above
    )?
    (
        -d                # Disable input to the pane
        | -e              # Enable input to the pane
    )?
    (
        -M                # Clear the marked pane
        | -m              # Set the marked pane
    )?
    -T: string            # Set the pane title
    -t: tmux-target-pane  # Pane to select
    -Z                    # Keep the window zoomed
]

# Select the last pane.
@alias [lastp]
export extern "tmux last-pane" [
    (
        -d                  # Disable input to the pane
        | -e                # Enable input to the pane
    )?
    -t: tmux-target-window  # Window
    -Z                      # Keep the window zoomed
]

# Resize a pane.
@alias [resizep]
export extern "tmux resize-pane" [
    (
        -D                # Resize downward
        | -L              # Resize to the left
        | -R              # Resize to the right
        | -U              # Resize upward
    )?
    (
        -M                # Begin mouse resizing
        | -Z              # Toggle zoom
    )?
    -T                    # Trim lines below the cursor moved into history
    -t: tmux-target-pane  # Pane
    -x: tmux-size         # Width
    -y: tmux-size         # Height
    adjustment?: int      # Cells or lines to resize by (default 1)
]

# Kill a pane.
@alias [killp]
export extern "tmux kill-pane" [
    -a                    # Kill every pane except the target
    -t: tmux-target-pane  # Pane to kill
]

# Swap two panes.
@alias [swapp]
export extern "tmux swap-pane" [
    (
        -D                      # Swap with the next pane
        | -U                    # Swap with the previous pane
        | -s: tmux-target-pane  # Swap this pane with the target
    )?
    -d                          # Do not change the active pane
    -t: tmux-target-pane        # Destination pane
    -Z                          # Keep the window zoomed
]

# Move a pane into another window.
@alias [joinp]
export extern "tmux join-pane" [
    -b                    # Join left of or above the target
    -d                    # Do not make the joined pane active
    -f                    # Span the full window height or width
    (
        -h                # Join side by side
        | -v              # Join one above the other
    )?
    -l: tmux-size         # Size of the joined pane
    -s: tmux-target-pane  # Pane to move
    -t: tmux-target-pane  # Pane to join next to
]

# Move a pane (like join-pane).
@alias [movep]
export extern "tmux move-pane" [
    -b                    # Move left of or above the target
    -d                    # Do not make the moved pane active
    -f                    # Span the full window height or width
    (
        -h                # Side by side
        | -v              # One above the other
    )?
    -l: tmux-size         # Size of the moved pane
    -s: tmux-target-pane  # Pane to move
    -t: tmux-target-pane  # Pane to move next to
]

# Break a pane out into a window.
@alias [breakp]
export extern "tmux break-pane" [
    (
        -a                  # Place the new window after the target
        | -b                # Place the new window before the target
    )?
    -d                      # Do not make the new window current
    -F: tmux-format         # Format of the -P output
    -n: string              # Name of the new window
    -P                      # Print information about the new window
    -s: tmux-target-pane    # Pane to break out
    -t: tmux-target-window  # Where to put the window
]

# List panes.
@alias [lsp]
export extern "tmux list-panes" [
    (
        -a                        # List every pane of the server
        | -s                      # List every pane of the target session
    )?
    -F: tmux-format               # Output format
    -f: tmux-format               # Filter: only panes for which it is true
    -O: string@[index name time]  # Sort order
    -r                            # Reverse the sort order
    -t: tmux-target-window        # Window (session with -s)
]

# Restart a pane's command.
@alias [respawnp]
export extern "tmux respawn-pane" [
    -c: directory               # Start directory
    -e*: tmux-env               # Set an environment variable (VAR=value)
    -k                          # Kill the running command first
    -t: tmux-target-pane        # Pane
    ...command: string@command  # Shell command to run
]

# Pipe a pane's output to a shell command.
@alias [pipep]
export extern "tmux pipe-pane" [
    -I                        # Write the command's output to the pane
    -O                        # Send the pane's output to the command (default)
    -o                        # Only open a pipe if none is open (toggle)
    -t: tmux-target-pane      # Pane
    command?: string@command  # Shell command to pipe to
]

# Capture the contents of a pane.
@alias [capturep]
export extern "tmux capture-pane" [
    -a                                  # Use the alternate screen
    (
        -b: string@tmux-buffers.buffer  # Store the capture in this buffer
        | -p                            # Print the capture to stdout
    )?
    -C                                  # Escape non-printable characters as octal
    -E: string                          # End line (`-` for the end of the visible content)
    -e                                  # Include text and background attributes
    -J                                  # Join wrapped lines and keep trailing spaces
    -M                                  # Capture from the copy-mode screen
    -N                                  # Preserve trailing spaces at line ends
    -P                                  # Capture only an incomplete escape sequence
    -q                                  # No error if the alternate screen is absent
    -S: string                          # Start line (negative is history, `-` for the start)
    -T                                  # Ignore trailing positions without characters
    -t: tmux-target-pane                # Pane
]

# Clear a pane's history.
@alias [clearhist]
export extern "tmux clear-history" [
    -H                    # Also remove hyperlinks
    -t: tmux-target-pane  # Pane
]

# Send keys to a pane.
@alias [send]
export extern "tmux send-keys" [
    -c: string@tmux-clients.client   # Client (with -K)
    -F                               # Expand formats in the arguments
    (
        -H                           # Keys are hexadecimal character codes
        | -l                         # Send the keys literally (no key-name lookup)
    )?
    -K                               # Treat keys as key presses from a client
    -M                               # Pass through a mouse event
    -N: int                          # Repeat count
    -R                               # Reset the terminal state
    -X                               # Send a copy-mode command
    -t: tmux-target-pane             # Pane
    ...keys: string@$tmux_send_keys  # Keys or, with -X, copy-mode commands
]

# Send the prefix key.
export extern "tmux send-prefix" [
    -2                    # Send the secondary prefix key
    -t: tmux-target-pane  # Pane
]

# Enter copy mode.
export extern "tmux copy-mode" [
    -d                    # Delete the selection after copying
    -e                    # Leave copy mode when scrolling to the bottom
    -H                    # Hide the position indicator
    -M                    # Begin a mouse drag
    -q                    # Cancel copy mode and any other modes
    -s: tmux-target-pane  # Copy from this pane
    -t: tmux-target-pane  # Pane
    -u                    # Scroll one page up
]

# Show the clock in a pane.
export extern "tmux clock-mode" [
    -t: tmux-target-pane  # Pane
]

# Show the pane numbers.
@alias [displayp]
export extern "tmux display-panes" [
    -b                              # Do not block other commands
    -d: int                         # Time to show the numbers (ms)
    -N                              # Do not close on a key press
    -t: string@tmux-clients.client  # Client
    template?: string               # Command to run for the chosen pane (%% is the pane)
]

# ------------------------------------------------------------------ modes and menus

# Choose a session, window or pane from a tree.
export extern "tmux choose-tree" [
    -F: tmux-format               # Format of each line
    -f: tmux-format               # Filter: only items for which it is true
    -G                            # Include all sessions in groups
    -K: tmux-format               # Format of each shortcut key
    -N                            # Start without the preview
    -O: string@[index name time]  # Sort order
    -r                            # Reverse the sort order
    (
        -s                        # Start with sessions collapsed
        | -w                      # Start with windows collapsed
    )?
    -t: tmux-target-pane          # Pane
    -Z                            # Zoom the pane
    template?: string             # Command to run for the chosen item (%% is the target)
]

# Choose a client.
export extern "tmux choose-client" [
    -F: tmux-format                           # Format of each line
    -f: tmux-format                           # Filter
    -K: tmux-format                           # Format of each shortcut key
    -N                                        # Start without the preview
    -O: string@[name size creation activity]  # Sort order
    -r                                        # Reverse the sort order
    -t: tmux-target-pane                      # Pane
    -Z                                        # Zoom the pane
    template?: string                         # Command to run for the chosen client
]

# Choose a paste buffer.
export extern "tmux choose-buffer" [
    -F: tmux-format              # Format of each line
    -f: tmux-format              # Filter
    -K: tmux-format              # Format of each shortcut key
    -N                           # Start without the preview
    -O: string@[time name size]  # Sort order
    -r                           # Reverse the sort order
    -t: tmux-target-pane         # Pane
    -Z                           # Zoom the pane
    template?: string            # Command to run for the chosen buffer
]

# Browse and change options and key bindings.
export extern "tmux customize-mode" [
    -F: tmux-format       # Format of each line
    -f: tmux-format       # Filter
    -N                    # Start without the preview
    -t: tmux-target-pane  # Pane
    -Z                    # Zoom the pane
]

# Show a message or a format.
@alias [display]
export extern "tmux display-message" [
    -a                              # List every format variable and its value
    -C                              # Do not freeze panes while the message shows
    -c: string@tmux-clients.client  # Client
    -d: int                         # How long to show the message (ms)
    -I                              # Forward stdin to the target pane
    -l                              # Print the message literally (no format expansion)
    -N                              # Ignore key presses; close only after the delay
    -p                              # Print to stdout instead of the status line
    -t: tmux-target-pane            # Pane the formats refer to
    -v                              # Show how the format is parsed
    message?: tmux-format           # Message or format, e.g. '#{pane_current_path}'
]

# Show a popup running a shell command.
@alias [popup]
export extern "tmux display-popup" [
    (
        -B                          # Do not draw a border
        | -b: string@[single rounded double heavy simple padded none]# Border line style
    )?
    -C                              # Close any popup on the client
    -c: string@tmux-clients.client  # Client
    -d: directory                   # Start directory
    -E*                             # Close when the command exits (-EE: only on success)
    -e*: tmux-env                   # Set an environment variable (VAR=value)
    -h: tmux-size                   # Height
    -k                              # Any key dismisses the popup
    -N                              # Do not use the current colours
    -S: tmux-style                  # Border style
    -s: tmux-style                  # Popup style
    -T: tmux-format                 # Title
    -t: tmux-target-pane            # Pane the formats refer to
    -w: tmux-size                   # Width
    -x: string@[C R P M W]          # Horizontal position (or a number)
    -y: string@[C P M S]            # Vertical position (or a number)
    ...command: string@command      # Shell command to run in the popup
]

# Show a menu.
@alias [menu]
export extern "tmux display-menu" [
    -b: string@[single rounded double heavy simple padded none]  # Border style
    -c: string@tmux-clients.client  # Client
    -H: tmux-style                  # Style of the selected item
    -M                              # Use the mouse to select
    -O                              # Keep the menu open when the mouse button is released
    -S: tmux-style                  # Border style
    -s: tmux-style                  # Menu style
    -T: tmux-format                 # Title
    -t: tmux-target-pane            # Pane the formats refer to
    -x: string@[C R P M W]          # Horizontal position (or a number)
    -y: string@[C P M S]            # Vertical position (or a number)
    ...items: string                # name key command, repeated
]

# Open the command prompt.
export extern "tmux command-prompt" [
    -1                                                # Accept only one key
    -b                                                # Do not block
    -F                                                # Expand the template as a format
    -I: string                                        # Initial text of each prompt, comma-separated
    -i                                                # Run the template on every key change
    -k                                                # The key press is the result
    -N                                                # Accept only numeric input
    -p: string                                        # Prompts, comma-separated
    -T: string@[command search target window-target]  # Prompt type
    -t: string@tmux-clients.client                    # Client
    template?: string                                 # Command to run (%% is the input)
]

# Ask for confirmation before running a command.
@alias [confirm]
export extern "tmux confirm-before" [
    -b                              # Do not block
    -c: string@[y n]                # Default answer key
    -p: string                      # Prompt
    -t: string@tmux-clients.client  # Client
    -y                              # Enter means yes
    command: string                 # tmux command to run
]

# ---------------------------------------------------------------- options and keys

# Set an option.
@alias [set]
export extern "tmux set-option" [
    (
        -a                                   # Append to a string or array option
        | -U                                 # Unset a window option and its panes' options
        | -u                                 # Unset the option
    )?
    -F                                       # Expand formats in the value
    -g                                       # Global option
    -o                                       # Do not overwrite an option that is already set
    (
        -p                                   # Pane option
        | -s                                 # Server option
        | -w                                 # Window option
    )?
    -q                                       # No error for unknown or ambiguous options
    -t: tmux-target-pane                     # Session, window or pane
    option: string@tmux-options.option       # Option
    value?: string@tmux-option-values.value  # Value
]

# Set a window option.
@alias [setw]
export extern "tmux set-window-option" [
    (
        -a                                   # Append to a string or array option
        | -u                                 # Unset the option
    )?
    -F                                       # Expand formats in the value
    -g                                       # Global option
    -o                                       # Do not overwrite an option that is already set
    -q                                       # No error for unknown or ambiguous options
    -t: tmux-target-window                   # Window
    option: string@tmux-options.option       # Option
    value?: string@tmux-option-values.value  # Value
]

# Show options.
@alias [show]
export extern "tmux show-options" [
    -A                                   # Include options inherited from a parent
    -g                                   # Global options
    -H                                   # Include hooks
    (
        -p                               # Pane options
        | -s                             # Server options
        | -w                             # Window options
    )?
    -q                                   # No error for unknown options
    -t: tmux-target-pane                 # Session, window or pane
    -v                                   # Show only the value
    option?: string@tmux-options.option  # Show only this option
]

# Show window options.
@alias [showw]
export extern "tmux show-window-options" [
    -g                                   # Global options
    -t: tmux-target-window               # Window
    -v                                   # Show only the value
    option?: string@tmux-options.option  # Show only this option
]

# Set a hook.
export extern "tmux set-hook" [
    -a                        # Append to the hook
    -g                        # Global hook
    -p                        # Pane hook
    -R                        # Run the hook now
    -t: tmux-target-pane      # Session, window or pane
    -u                        # Unset the hook
    -w                        # Window hook
    hook: string@$tmux_hooks  # Hook
    command?: string          # tmux command to run
]

# Show hooks.
export extern "tmux show-hooks" [
    -g                         # Global hooks
    -p                         # Pane hooks
    -t: tmux-target-pane       # Session, window or pane
    -w                         # Window hooks
    hook?: string@$tmux_hooks  # Show only this hook
]

# Set an environment variable.
@alias [setenv]
export extern "tmux set-environment" [
    -F                                  # Expand formats in the value
    -g                                  # Global environment
    -h                                  # Hidden: only used by new processes, not shown
    (
        -r                              # Mark the variable for removal from new processes
        | -u                            # Unset the variable
    )?
    -t: tmux-target-session             # Session
    name: string@tmux-environment.name  # Variable
    value?: string                      # Value
]

# Show environment variables.
@alias [showenv]
export extern "tmux show-environment" [
    -g                                   # Global environment
    -h                                   # Include hidden variables
    -s                                   # Print as sh(1) commands
    -t: tmux-target-session              # Session
    name?: string@tmux-environment.name  # Show only this variable
]

# Bind a key to a command.
@alias [bind]
export extern "tmux bind-key" [
    -N: string                              # Note shown by list-keys -N
    (
        -n                                  # Bind in the root table (no prefix; -T root)
        | -T: string@tmux-key-tables.table  # Bind in this key table
    )?
    -r                                      # The key may repeat
    key: string@$tmux_keys                  # Key, e.g. C-a, M-Left, F1
    command?: string@tmux-commands.command  # tmux command to run
    ...command_arguments: string            # Its arguments
]

# Remove a key binding.
@alias [unbind]
export extern "tmux unbind-key" [
    -a                                      # Remove every binding of the table
    (
        -n                                  # The root table (-T root)
        | -T: string@tmux-key-tables.table  # Unbind in this key table
    )?
    -q                                      # No error for missing bindings
    key?: string@$tmux_keys                 # Key
]

# List key bindings.
@alias [lsk]
export extern "tmux list-keys" [
    -1                                # List only the first matching key
    -a                                # With -N, include keys without notes
    -N                                # List only keys with notes
    -P: string                        # Prefix of each -N line
    -T: string@tmux-key-tables.table  # Table
    key?: string@$tmux_keys           # Only this key
]

# List tmux's commands.
@alias [lscm]
export extern "tmux list-commands" [
    -F: tmux-format                         # Output format
    command?: string@tmux-commands.command  # Only this command
]

# Run the commands of a file.
@alias [source]
export extern "tmux source-file" [
    -F                    # Expand formats in the paths
    -n                    # Parse only; do not run the commands
    -q                    # No error for missing files
    -t: tmux-target-pane  # Target for format expansion
    -v                    # Show the parsed commands
    ...paths: path        # Files (globs allowed)
]

# ---------------------------------------------------------------------------- buffers

# Show a paste buffer.
@alias [showb]
export extern "tmux show-buffer" [
    -b: string@tmux-buffers.buffer  # Buffer
]

# Paste a buffer into a pane.
@alias [pasteb]
export extern "tmux paste-buffer" [
    -b: string@tmux-buffers.buffer  # Buffer
    -d                              # Delete the buffer after pasting
    -p                              # Bracketed paste if the application asked for it
    (
        -r                          # Do not replace LF with CR
        | -s: string                # Separator replacing line endings
    )?
    -S                              # Do not pass control characters (except \n)
    -t: tmux-target-pane            # Pane
]

# List paste buffers.
@alias [lsb]
export extern "tmux list-buffers" [
    -F: tmux-format              # Output format
    -f: tmux-format              # Filter: only buffers for which it is true
    -O: string@[time name size]  # Sort order
    -r                           # Reverse the sort order
]

# Delete a paste buffer.
@alias [deleteb]
export extern "tmux delete-buffer" [
    -b: string@tmux-buffers.buffer  # Buffer
]

# Set a paste buffer's content.
@alias [setb]
export extern "tmux set-buffer" [
    -a                              # Append to the buffer
    -b: string@tmux-buffers.buffer  # Buffer
    -n: string                      # Rename the buffer
    -t: string@tmux-clients.client  # Client (with -w)
    -w                              # Also send to the clipboard with OSC 52
    data?: string                   # Content
]

# Save a paste buffer to a file.
@alias [saveb]
export extern "tmux save-buffer" [
    -a                              # Append to the file
    -b: string@tmux-buffers.buffer  # Buffer
    path: path                      # File (`-` for stdout)
]

# Load a file into a paste buffer.
@alias [loadb]
export extern "tmux load-buffer" [
    -b: string                      # Name of the buffer
    -t: string@tmux-clients.client  # Client (with -w)
    -w                              # Also send to the clipboard with OSC 52
    path: path                      # File (`-` for stdin)
]

# ----------------------------------------------------------------- server and shell

# Kill the server and its clients.
export extern "tmux kill-server" []

# Start the server.
@alias [start]
export extern "tmux start-server" []

# List clients.
@alias [lsc]
export extern "tmux list-clients" [
    -F: tmux-format                           # Output format
    -f: tmux-format                           # Filter: only clients for which it is true
    -O: string@[name size creation activity]  # Sort order
    -r                                        # Reverse the sort order
    -t: tmux-target-session                   # Only clients of this session
]

# Show the server's message log.
@alias [showmsgs]
export extern "tmux show-messages" [
    -J                              # Show job information
    -T                              # Show terminal information
    -t: string@tmux-clients.client  # Client
]

# Show the prompt history.
@alias [showphist]
export extern "tmux show-prompt-history" [
    -T: string@[command search target window-target]  # Prompt type
]

# Clear the prompt history.
@alias [clearphist]
export extern "tmux clear-prompt-history" [
    -T: string@[command search target window-target]  # Prompt type
]

# Allow or deny a user access to the server.
export extern "tmux server-access" [
    (
        -a               # Allow the user access
        | -d             # Deny the user access
    )?
    (
        -r               # Read-only access
        | -w             # Write access
    )?
    -l                   # List the users with access
    user?: string@users  # User
]

# Run a shell command (or, with -C, a tmux command).
@alias [run]
export extern "tmux run-shell" [
    -b                        # Run in the background
    -C                        # Run a tmux command instead of a shell command
    -c: directory             # Start directory
    -d: int                   # Delay in seconds before running
    -E                        # Redirect stderr to stdout
    -t: tmux-target-pane      # Pane for the output
    command?: string@command  # Shell command
]

# Run a command if a shell command (or, with -F, a format) succeeds.
@alias [if]
export extern "tmux if-shell" [
    -b                    # Run the shell command in the background
    -F                    # The condition is a format, not a shell command
    -t: tmux-target-pane  # Pane the formats refer to
    condition: string     # Shell command or (with -F) format
    command: string       # tmux command to run if it succeeds
    else?: string         # tmux command to run otherwise
]

# Wait for, signal, lock or unlock a channel.
@alias [wait]
export extern "tmux wait-for" [
    (
        -L           # Lock the channel
        | -S         # Signal (wake) the channel
        | -U         # Unlock the channel
    )?
    channel: string  # Channel name
]
