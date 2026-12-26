# Completions for tmux, written in the completion language.
#
# Targets are typed: `-t work:2.1` reads `session:window.pane`, and each part completes from the
# running server through one `tmux list-panes -a` query (the window narrows by the session
# written before it, the pane by both), beside tmux's own tokens (`{last}`, `@1`, `%2`, `=name`).
# Formats (`-F`, `display-message`, `if-shell -F`) are a recursive type:
# `#{?#{==:#{pane_current_command},vim},a,b}` completes variables, modifiers and comparisons at
# any depth, and styles `#[fg=red,bold]` complete keys, colours and attributes. Command lists
# (`tmux neww -d ';' splitw -h`) route each command after `;`, the socket chosen with `-L`/`-S`
# reaches every provider, and tmux's short aliases (`neww`, `splitw`, `ls` …) and unique prefixes
# (`new-w`) work. Commands, flags, options, hooks, formats and keys follow tmux 3.8a; like tmux,
# each command reads its flags only before its first argument.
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
    [move-pane movep] [move-window movew] [new-pane newp] [new-session new] [new-window neww]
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

# --- Data ----------------------------------------------------------------------------------------

# The options of tmux 3.8a: their scope (`pane` options are also window options), the values of
# those with a fixed set, and what each does.
const tmux_options = [
    [option scope values description];
    [backspace server [] "The key to send for backspace"]
    [buffer-limit server [] "The maximum number of automatic buffers"]
    [clear-on-attach server [on off] "Use the alternate screen and clear it when a client attaches"]
    [command-alias server [] "Array of command aliases"]
    [codepoint-widths server [] "Array of override widths for Unicode codepoints"]
    [copy-command server [] "Shell command run when text is copied"]
    [cursor-colour pane [] "Colour of the cursor"]
    [cursor-style pane [default blinking-block block blinking-underline underline blinking-bar bar] "Style of the cursor"]
    [default-client-command server [] "Default command to run when tmux is run without a command"]
    [default-terminal server [] "Default for the 'TERM' environment variable"]
    [editor server [] "Editor run to edit files"]
    [escape-time server [] "Time to wait before assuming a key is Escape"]
    [exit-empty server [on off] "Whether the server should exit if there are no sessions"]
    [exit-unattached server [on off] "Whether the server should exit if there are no attached clients"]
    [extended-keys server [off on always] "Whether to request extended key sequences from terminals that support it"]
    [extended-keys-format server [csi-u xterm] "The format of emitted extended key sequences"]
    [focus-events server [on off] "Whether to send focus events to applications"]
    [get-clipboard server [off buffer request both] "What to do when an application asks for the clipboard"]
    [history-file server [] "Location of the command prompt history file"]
    [input-buffer-size server [] "Number of bytes accepted in a single input before dropping"]
    [menu-style window [] "Default style of menu"]
    [menu-selected-style window [] "Default style of selected menu item"]
    [menu-border-style window [] "Default style of menu borders"]
    [menu-border-lines window [single double heavy simple rounded padded none] "Type of characters used to draw menu border lines"]
    [message-limit server [] "Maximum number of server messages to keep"]
    [prefix-timeout server [] "The timeout for the prefix key if no subsequent key is pressed"]
    [prompt-history-limit server [] "Maximum number of commands to keep in history"]
    [set-clipboard server [off external on] "Set the terminal clipboard, and let applications create buffers"]
    [terminal-overrides server [] "List of terminal capabilities overrides"]
    [terminal-features server [] "List of terminal features, used if they cannot be automatically detected"]
    [theme server [detect terminal light dark] "Detect the terminal theme, or force light or dark"]
    [dark-theme-black server [] "Dark theme colour for black"]
    [dark-theme-white server [] "Dark theme colour for white"]
    [dark-theme-light-grey server [] "Dark theme colour for light grey"]
    [dark-theme-dark-grey server [] "Dark theme colour for dark grey"]
    [dark-theme-green server [] "Dark theme colour for green"]
    [dark-theme-yellow server [] "Dark theme colour for yellow"]
    [dark-theme-red server [] "Dark theme colour for red"]
    [dark-theme-blue server [] "Dark theme colour for blue"]
    [dark-theme-cyan server [] "Dark theme colour for cyan"]
    [dark-theme-magenta server [] "Dark theme colour for magenta"]
    [light-theme-black server [] "Light theme colour for black"]
    [light-theme-white server [] "Light theme colour for white"]
    [light-theme-light-grey server [] "Light theme colour for light grey"]
    [light-theme-dark-grey server [] "Light theme colour for dark grey"]
    [light-theme-green server [] "Light theme colour for green"]
    [light-theme-yellow server [] "Light theme colour for yellow"]
    [light-theme-red server [] "Light theme colour for red"]
    [light-theme-blue server [] "Light theme colour for blue"]
    [light-theme-cyan server [] "Light theme colour for cyan"]
    [light-theme-magenta server [] "Light theme colour for magenta"]
    [user-keys server [] "User key assignments"]
    [variation-selector-always-wide server [on off] "Treat VS16 as always making a character wide"]
    [activity-action session [none any current other] "Action to take on an activity alert"]
    [assume-paste-time session [] "Maximum time between input to assume it is pasting rather than typing"]
    [base-index session [] "Default index of the first window in each session"]
    [bell-action session [none any current other] "Action to take on a bell alert"]
    [default-command session [] "Default command to run in new panes"]
    [default-shell session [] "Location of default shell"]
    [default-size session [] "Initial size of new sessions"]
    [destroy-unattached session [off on keep-last keep-group] "Destroy sessions with no attached clients"]
    [detach-on-destroy session [off on no-detached previous next] "Detach, or switch to another session, when a session is destroyed"]
    [display-time session [] "Time for which status line messages should appear"]
    [focus-follows-mouse session [on off] "Whether moving the mouse into a pane selects it"]
    [history-limit session [] "Maximum number of lines to keep in the history for each pane"]
    [initial-repeat-time session [] "Time a -r key binding repeats for the first time (ms)"]
    [key-table session [] "Default key table"]
    [lock-after-time session [] "Time after which a client is locked if not used"]
    [lock-command session [] "Shell command to run to lock a client"]
    [message-command-style session [] "Style of the vi command mode of the command prompt"]
    [message-format session [] "Format string for the prompt and message area"]
    [message-line session ["0" "1" "2" "3" "4"] "Position (line) of messages and the command prompt"]
    [message-style session [] "Style of messages and the command prompt"]
    [mouse session [on off] "Whether the mouse is recognised and mouse key bindings are executed"]
    [prefix session [] "The prefix key"]
    [prefix2 session [] "A second prefix key"]
    [renumber-windows session [on off] "Whether windows are automatically renumbered rather than leaving gaps"]
    [repeat-time session [] "Time a -r key binding repeats for (ms)"]
    [set-titles session [on off] "Whether to set the terminal title, if supported"]
    [set-titles-string session [] "Format of the terminal title to set"]
    [silence-action session [none any current other] "Action to take on a silence alert"]
    [status session [off on "2" "3" "4" "5"] "Number of lines in the status line"]
    [status-bg session [] "Background colour of the status line"]
    [status-fg session [] "Foreground colour of the status line"]
    [status-format session [] "Formats for the status lines"]
    [status-interval session [] "Number of seconds between status line updates"]
    [status-justify session [left centre right absolute-centre] "Position of the window list in the status line"]
    [status-keys session [emacs vi] "Key set to use at the command prompt"]
    [status-left session [] "Contents of the left side of the status line"]
    [status-left-length session [] "Maximum width of the left side of the status line"]
    [status-left-style session [] "Style of the left side of the status line"]
    [status-position session [top bottom] "Position of the status line"]
    [status-right session [] "Contents of the right side of the status line"]
    [status-right-length session [] "Maximum width of the right side of the status line"]
    [status-right-style session [] "Style of the right side of the status line"]
    [status-style session [] "Style of the status line"]
    [pane-status-current-style window [] "Style of the current pane in the status line"]
    [pane-status-style window [] "Style of panes in the status line, except the current pane"]
    [prompt-cursor-colour session [] "Colour of the cursor when in the command prompt"]
    [prompt-command-cursor-colour session [] "Cursor colour of the vi command mode of the prompt"]
    [prompt-cursor-style session [default blinking-block block blinking-underline underline blinking-bar bar] "Style of the cursor when in the command prompt"]
    [prompt-command-cursor-style session [default blinking-block block blinking-underline underline blinking-bar bar] "Cursor style of the vi command mode of the prompt"]
    [session-status-current-style window [] "Style of the current session in the status line"]
    [session-status-style window [] "Style of sessions in the status line, except the current session"]
    [update-environment session [] "Variables copied from the client when it attaches"]
    [visual-activity session [off on both] "Show activity alerts as a message, a bell, both or nothing"]
    [visual-bell session [off on both] "Show bells as a message, a bell, both or nothing"]
    [visual-silence session [off on both] "Show silence alerts as a message, a bell, both or nothing"]
    [word-separators session [] "Characters that separate words"]
    [aggressive-resize window [on off] "Size the window by the clients looking at it, not the whole session"]
    [allow-passthrough pane [off on all] "Let applications bypass tmux with escape sequences"]
    [allow-rename pane [on off] "Let applications rename the window with escape sequences"]
    [allow-set-title pane [on off] "Let applications set the pane title with escape sequences"]
    [alternate-screen pane [on off] "Whether applications are allowed to use the alternate screen"]
    [automatic-rename window [on off] "Whether windows are automatically renamed"]
    [automatic-rename-format window [] "Format used to automatically rename windows"]
    [clock-mode-colour window [] "Colour of the clock in clock mode"]
    [clock-mode-style window ["12" "24" "12-with-seconds" "24-with-seconds"] "Time format of the clock in clock mode"]
    [display-panes-active-colour window [] "Colour of the active pane for 'display-panes'"]
    [display-panes-border-style window [] "Style of the pane borders in 'display-panes'"]
    [display-panes-colour window [] "Colour of not active panes for 'display-panes'"]
    [display-panes-format window [] "Format of text shown by 'display-panes', expanded for each pane"]
    [display-panes-time window [] "Time for which 'display-panes' should show pane numbers"]
    [copy-mode-match-style window [] "Style of search matches in copy mode"]
    [copy-mode-current-match-style window [] "Style of the current search match in copy mode"]
    [copy-mode-mark-style window [] "Style of the marked line in copy mode"]
    [copy-mode-position-format pane [] "Format of the position indicator in copy mode"]
    [copy-mode-position-style window [] "Style of position indicator in copy mode"]
    [copy-mode-selection-style window [] "Style of selection in copy mode"]
    [copy-mode-current-line-number-style window [] "Style of current line number in copy mode"]
    [copy-mode-current-line-style window [] "Style of the line containing the cursor in copy mode"]
    [copy-mode-line-number-style window [] "Style of line numbers in copy mode"]
    [copy-mode-line-numbers window [off default absolute relative hybrid] "Line number mode in copy mode"]
    [fill-character window [] "Format used to fill unused parts of window"]
    [main-pane-height window [] "Height of the main pane in the 'main-horizontal' layout"]
    [main-pane-width window [] "Width of the main pane in the 'main-vertical' layout"]
    [mode-keys window [emacs vi] "Key set used in copy mode"]
    [mode-style window [] "Style of indicators and highlighting in modes"]
    [monitor-activity window [on off] "Whether an alert is triggered by activity"]
    [monitor-bell window [on off] "Whether an alert is triggered by a bell"]
    [monitor-silence window [] "Time after which an alert is triggered by silence"]
    [other-pane-height window [] "Height of the other panes in the 'main-horizontal' layout"]
    [other-pane-width window [] "Height of the other panes in the 'main-vertical' layout"]
    [pane-active-border-style pane [] "Style of the active pane border"]
    [pane-base-index window [] "Index of the first pane in each window"]
    [pane-border-format pane [] "Format of text in the pane status lines"]
    [pane-border-indicators window [off colour arrows both] "Mark the active pane by colour, arrows, or both"]
    [pane-border-lines pane [single double heavy simple number spaces none] "Type of characters used to draw pane border lines"]
    [pane-border-status pane [off top bottom top-floating bottom-floating] "Position of the pane status lines"]
    [pane-border-style pane [] "Style of the pane status lines"]
    [pane-colours pane [] "The default colour palette for colours zero to 255"]
    [pane-scrollbars window [off modal on auto-hide] "Pane scrollbar state: off, on, modal, or auto-hide"]
    [pane-scrollbars-timeout window [] "Time before modal and auto-hide pane scrollbars disappear"]
    [pane-scrollbars-style pane [] "Style of the pane scrollbar"]
    [pane-scrollbars-position window [right left] "Pane scrollbar position"]
    [popup-style window [] "Default style of popups"]
    [popup-border-style window [] "Default style of popup borders"]
    [popup-border-lines window [single double heavy simple rounded padded none] "Type of characters used to draw popup border lines"]
    [remain-on-exit pane [off on failed key failed-key] "Keep panes whose program exited"]
    [remain-on-exit-format pane [] "Message shown in a pane whose program exited"]
    [scroll-on-clear pane [on off] "Scroll the screen into history when it is cleared"]
    [switch-mode-match-style pane [] "Style of matched characters in switch mode"]
    [synchronize-panes pane [on off] "Whether typing should be sent to all panes simultaneously"]
    [tiled-layout-max-columns window [] "Maximum number of columns in the 'tiled' layout"]
    [tree-mode-border-style window [] "Style of borders in tree mode"]
    [tree-mode-preview-format pane [] "Format of the preview indicator in tree mode"]
    [tree-mode-preview-style window [] "Style of preview indicator in tree mode"]
    [tree-mode-selection-style window [] "Style of the selected line in tree mode"]
    [window-active-style pane [] "Default style of the active pane"]
    [window-pane-current-status-format window [] "Format of the current window pane in the status line"]
    [window-pane-status-format window [] "Format of window panes in the status line, except the current pane"]
    [window-size window [largest smallest manual latest] "How window size is calculated"]
    [window-style pane [] "Default style of panes that are not the active pane"]
    [window-status-activity-style window [] "Style of windows in the status line with an activity alert"]
    [window-status-bell-style window [] "Style of windows in the status line with a bell alert"]
    [window-status-current-format window [] "Format of the current window in the status line"]
    [window-status-current-style window [] "Style of the current window in the status line"]
    [window-status-format window [] "Format of windows in the status line, except the current window"]
    [window-status-last-style window [] "Style of the last window in the status line"]
    [window-status-separator window [] "Separator between windows in the status line"]
    [window-status-style window [] "Style of windows in the status line, except the current and last windows"]
    [wrap-search window [on off] "Whether searching in copy mode should wrap at the top or bottom"]
    [xterm-keys window [on off] "Whether xterm-style function key sequences should be sent"]
]

# Hooks: `after-<command>` runs after a command, the others on an event.
const tmux_hooks = {
    after-bind-key: "After bind-key"
    after-capture-pane: "After capture-pane"
    after-copy-mode: "After copy-mode"
    after-display-message: "After display-message"
    after-display-panes: "After display-panes"
    after-kill-pane: "After kill-pane"
    after-list-buffers: "After list-buffers"
    after-list-clients: "After list-clients"
    after-list-keys: "After list-keys"
    after-list-panes: "After list-panes"
    after-list-sessions: "After list-sessions"
    after-list-windows: "After list-windows"
    after-load-buffer: "After load-buffer"
    after-lock-server: "After lock-server"
    after-new-session: "After new-session"
    after-new-window: "After new-window"
    after-paste-buffer: "After paste-buffer"
    after-pipe-pane: "After pipe-pane"
    after-refresh-client: "After refresh-client"
    after-rename-session: "After rename-session"
    after-rename-window: "After rename-window"
    after-resize-pane: "After resize-pane"
    after-resize-window: "After resize-window"
    after-save-buffer: "After save-buffer"
    after-select-layout: "After select-layout"
    after-select-pane: "After select-pane"
    after-select-window: "After select-window"
    after-send-keys: "After send-keys"
    after-set-buffer: "After set-buffer"
    after-set-environment: "After set-environment"
    after-set-hook: "After set-hook"
    after-set-option: "After set-option"
    after-show-environment: "After show-environment"
    after-show-messages: "After show-messages"
    after-show-options: "After show-options"
    after-split-window: "After split-window"
    after-swap-window: "After swap-window"
    after-unbind-key: "After unbind-key"
    alert-activity: "Run when a window has activity"
    alert-bell: "Run when a window has received a bell"
    alert-silence: "Run when a window has been silent"
    client-active: "Run when a client becomes the latest active client of its session"
    client-attached: "Run when a client is attached"
    client-created: "Run when a client is created"
    client-closed: "Run when a client is closed"
    client-detached: "Run when a client is detached"
    client-focus-in: "Run when focus enters a client"
    client-focus-out: "Run when focus exits a client"
    client-resized: "Run when a client is resized"
    client-session-changed: "Run when a client's attached session is changed"
    client-light-theme: "Run when a client switches to a light theme"
    client-dark-theme: "Run when a client switches to a dark theme"
    command-error: "Run when a command fails"
    marked-pane-changed: "Run when the marked pane is set or cleared"
    pane-activity: "Run when there is new output in a pane"
    pane-bell: "Run when a pane receives a bell"
    pane-command-finished: "Run when an OSC 133 command finishes in a pane"
    pane-command-started: "Run when an OSC 133 command starts in a pane"
    pane-created: "Run when a pane is created or respawned"
    pane-died: "Run when the program running in a pane exits, but remain-on-exit is on so the pane has not closed"
    pane-exited: "Run when the program running in a pane exits"
    pane-focus-in: "Run when the focus enters a pane, if the focus-events option is on"
    pane-focus-out: "Run when the focus exits a pane, if the focus-events option is on"
    pane-mode-changed: "Run when a pane changes mode"
    pane-mode-entered: "Run when a pane enters a mode"
    pane-mode-exited: "Run when a pane exits a mode"
    pane-moved: "Run when a pane is moved to another window"
    pane-prompt-closed: "Run when a prompt in a pane is closed"
    pane-prompt-opened: "Run when a prompt is opened in a pane"
    pane-resized: "Run when a pane is resized"
    pane-set-clipboard: "Run when the terminal clipboard is set using the xterm escape sequence"
    pane-shell-prompt: "Run when an OSC 133 shell prompt starts in a pane"
    pane-title-changed: "Run when a pane title is changed"
    session-closed: "Run when a session is closed"
    session-created: "Run when a new session is created"
    session-added-to-group: "Run when a session is added to a session group"
    session-renamed: "Run when a session is renamed"
    session-removed-from-group: "Run when a session is removed from a session group"
    session-window-changed: "Run when a session changes its active window"
    window-created: "Run when a window is created"
    window-closed: "Run when a window is closed"
    window-layout-changed: "Run when a window layout is changed"
    window-linked: "Run when a window is linked into a session"
    window-pane-changed: "Run when a window changes its active pane"
    window-renamed: "Run when a window is renamed"
    window-resized: "Run when a window is resized"
    window-unzoomed: "Run when a window is unzoomed"
    window-zoomed: "Run when a window is zoomed"
    window-unlinked: "Run when a window is unlinked from a session"
}

# The commands of copy mode (`send-keys -X`).
const tmux_copy_mode_commands = {
    append-selection: "Append the selection to the top paste buffer"
    append-selection-and-cancel: "Append the selection to the top paste buffer and exit copy mode"
    back-to-indentation: "Move the cursor back to the indentation"
    begin-selection: "Begin selection"
    bottom-line: "Move to the bottom line"
    cancel: "Exit copy mode"
    clear-selection: "Clear the current selection"
    copy-end-of-line: "Copy from the cursor position to the end of the line"
    copy-end-of-line-and-cancel: "Copy from the cursor position and exit copy mode"
    copy-pipe-end-of-line: "Copy from the cursor position to the end of the line and pipe the text to is used to name the new paste buffer"
    copy-pipe-end-of-line-and-cancel: "Same as but also exit copy mode"
    copy-line: "Copy the entire line"
    copy-line-and-cancel: "Copy the entire line and exit copy mode"
    copy-pipe-line: "Copy the entire line and pipe the text to is used to name the new paste buffer"
    copy-pipe-line-and-cancel: "Same as but also exit copy mode"
    copy-pipe-no-clear: "Same as but do not clear the selection"
    copy-pipe: "Copy the selection, clear it and pipe its text to is used to name the new paste buffer"
    copy-pipe-and-cancel: "Same as but also exit copy mode"
    copy-selection-no-clear: "Same as but do not clear the selection"
    copy-selection: "Copies the current selection"
    copy-selection-and-cancel: "Copy the current selection and exit copy mode"
    cursor-down: "Move the cursor down"
    cursor-down-and-cancel: "Same as but also exit copy mode if reaching the bottom"
    cursor-left: "Move the cursor left"
    cursor-right: "Move the cursor right"
    cursor-up: "Move the cursor up"
    cursor-centre-vertical: "Moves the cursor to the vertical centre of the pane"
    cursor-centre-horizontal: "Moves the cursor to the horizontal centre of the pane"
    end-of-line: "Move the cursor to the end of the line"
    goto-line: "Move the cursor to a specific line"
    halfpage-down: "Scroll down by half a page"
    halfpage-down-and-cancel: "Same as but also exit copy mode if reaching the bottom"
    halfpage-up: "Scroll up by half a page"
    history-bottom: "Scroll to the bottom of the history"
    history-top: "Scroll to the top of the history"
    jump-again: "Repeat the last jump"
    jump-backward: "Jump backwards to the specified text"
    jump-forward: "Jump forward to the specified text"
    jump-reverse: "Repeat the last jump in the reverse direction (forward becomes backward and backward becomes forward)"
    jump-to-backward: "Jump backwards, but one character less, placing the cursor on the character after the target"
    jump-to-forward: "Jump forward, but one character less, placing the cursor on the character before the target"
    jump-to-mark: "Jump to the last mark"
    line-numbers-on: "Show line numbers in copy mode"
    line-numbers-off: "Hide line numbers in copy mode"
    line-numbers-toggle: "Toggle line numbers in copy mode"
    next-prompt: "Move to the next prompt"
    previous-prompt: "Move to the previous prompt"
    middle-line: "Move to the middle line"
    next-matching-bracket: "Move to the next matching bracket"
    next-paragraph: "Move to the next paragraph"
    next-space: "Same as but treat all non-whitespace characters as part of a word"
    next-space-end: "Same as but treat all non-whitespace characters as part of a word"
    next-word: "Move to the next word"
    next-word-end: "Move to the end of the next word"
    other-end: "Switch at which end of the selection the cursor sits"
    page-down: "Scroll down by one page"
    page-down-and-cancel: "Same as but also exit copy mode if reaching the bottom"
    page-up: "Scroll up by one page"
    pipe-no-clear: "Same as but do not clear the selection"
    pipe: "Pipe the selected text to and clear the selection"
    pipe-and-cancel: "Same as but also exit copy mode"
    previous-matching-bracket: "Move to the previous matching bracket"
    previous-paragraph: "Move to the previous paragraph"
    previous-space: "Same as but treat all non-whitespace characters as part of a word"
    previous-word: "Move to the previous word"
    recentre-top-bottom: "Cycles the current line between centre, top, and bottom"
    rectangle-on: "Turn on rectangle selection mode"
    rectangle-off: "Turn off rectangle selection mode"
    rectangle-toggle: "Toggle rectangle selection mode"
    refresh-on: "Turn on automatic refresh of the content from the pane, so that new output appears while in copy mode"
    refresh-off: "Turn off automatic refresh of the content from the pane"
    refresh-now: "Refresh the content from the pane once"
    refresh-toggle: "Toggle automatic refresh of the content from the pane"
    scroll-bottom: "Scroll up until the current line is at the bottom while keeping the cursor on that line"
    scroll-down: "Scroll down"
    scroll-down-and-cancel: "Same as but also exit copy mode if the cursor reaches the bottom"
    scroll-exit-on: "Turn on exiting copy mode when scrolling to the end of the buffer, unless a selection is present"
    scroll-exit-off: "Turn off exiting copy mode when scrolling to the end of the buffer"
    scroll-exit-toggle: "Toggle exiting copy mode when scrolling to the end of the buffer"
    scroll-middle: "Scroll so that the current line becomes the middle one while keeping the cursor on that line"
    scroll-to-mouse: "Scroll pane in copy-mode when bound to a mouse drag event"
    scroll-top: "Scroll down until the current line is at the top while keeping the cursor on that line"
    scroll-up: "Scroll up"
    search-again: "Repeat the last search"
    search-backward: "Search backwards for the specified text"
    search-backward-text: "Search backwards for the specified plain text"
    search-backward-incremental: "Search backwards incrementally for the specified text"
    search-forward: "Search forward for the specified text"
    search-forward-text: "Search forward for the specified plain text"
    search-forward-incremental: "Search forward incrementally for the specified text"
    search-reverse: "Repeat the last search in the reverse direction (forward becomes backward and backward becomes forward)"
    select-line: "Select the current line"
    select-word: "Select the current word"
    selection-mode: "Change the selection mode"
    set-mark: "Mark the current line"
    start-of-line: "Move the cursor to the start of the line"
    stop-selection: "Stop selecting without clearing the current selection"
    toggle-position: "Toggle the visibility of the position indicator in the top right"
    top-line: "Move to the top line"
}

# Format variables: `#{session_name}`.
const tmux_variables = {
    active_window_index: "Index of active window in session"
    alternate_on: "1 if pane is in alternate screen"
    alternate_saved_x: "Saved cursor X in alternate screen"
    alternate_saved_y: "Saved cursor Y in alternate screen"
    bracket_paste_flag: "Pane bracketed paste flag"
    buffer_created: "Time buffer created"
    buffer_full: "Full buffer content"
    buffer_name: "Name of buffer"
    buffer_sample: "Sample of start of buffer"
    buffer_size: "Size of the specified buffer in bytes"
    client_activity: "Time client last had activity"
    client_cell_height: "Height of each client cell in pixels"
    client_cell_width: "Width of each client cell in pixels"
    client_colours: "Number of colours client supports"
    client_control_mode: "1 if client is in control mode"
    client_created: "Time client created"
    client_discarded: "Bytes discarded when client behind"
    client_flags: "List of client flags"
    client_height: "Height of client"
    client_key_table: "Current key table"
    client_last_session: "Name of the client's last session"
    client_name: "Name of client"
    client_pid: "PID of client process"
    client_prefix: "1 if prefix key has been pressed"
    client_readonly: "1 if client is read-only"
    client_session: "Name of the client's session"
    client_termfeatures: "Terminal features of client, if any"
    client_termname: "Terminal name of client"
    client_termtype: "Terminal type of client, if available"
    client_tty: "Pseudo terminal of client"
    client_uid: "UID of client process"
    client_user: "User of client process"
    client_utf8: "1 if client supports UTF\\-8"
    client_width: "Width of client"
    client_written: "Bytes written to client"
    command: "Name of command in use, if any"
    command_list_alias: "Command alias if listing commands"
    command_list_name: "Command name if listing commands"
    command_list_usage: "Command usage if listing commands"
    config_files: "List of configuration files loaded"
    cursor_blinking: "1 if the cursor is blinking"
    copy_cursor_hyperlink: "Hyperlink under cursor in copy mode"
    copy_cursor_line: "Line the cursor is on in copy mode"
    copy_cursor_word: "Word under cursor in copy mode"
    copy_cursor_x: "Cursor X position in copy mode"
    copy_cursor_y: "Cursor Y position in copy mode"
    copy_line_numbers: "1 if line numbers are shown in copy mode"
    copy_position: "Position shown in the copy mode indicator"
    copy_position_limit: "Limit shown in the copy mode indicator"
    current_file: "Current configuration file"
    cursor_character: "Character at cursor in pane"
    cursor_colour: "Cursor colour in pane"
    cursor_flag: "Pane cursor flag"
    cursor_shape: "Cursor shape in pane"
    cursor_very_visible: "1 if the cursor is in very visible mode"
    cursor_x: "Cursor X position in pane"
    cursor_y: "Cursor Y position in pane"
    history_added: "Number of lines scrolled into pane history"
    history_bytes: "Number of bytes in window history"
    history_collected: "Number of oldest pane history lines discarded at the history limit"
    history_generation: "Generation incremented when pane history is cleared or reflowed"
    history_limit: "Maximum window history lines"
    history_size: "Size of history in lines"
    hook: "Name of running hook, if any"
    hook_client: "Name of client where hook was run, if any"
    hook_fire_count: "Number of times hook has fired"
    hook_fire_time: "Time hook last fired"
    hook_last: "Previous value for a monitor hook"
    hook_monitor_format: "Format for a monitor hook"
    hook_monitor_target: "Target for a monitor hook"
    hook_pane: "ID of pane where hook was run, if any"
    hook_session: "ID of session where hook was run, if any"
    hook_session_name: "Name of session where hook was run, if any"
    hook_value: "New value for a monitor hook"
    hook_window: "ID of window where hook was run, if any"
    hook_window_index: "Index of window where hook was run, if any"
    hook_window_name: "Name of window where hook was run, if any"
    host: "Hostname of local host"
    host_short: "Hostname of local host (no domain name)"
    insert_flag: "Pane insert flag"
    key_string: "String representation of the key binding"
    key_repeat: "1 if key binding is repeatable"
    key_note: "Note of the key binding"
    key_prefix: "Global key prefix"
    key_table: "Table name of the key binding"
    key_command: "Command of the key binding"
    key_has_repeat: "1 if list contain a repeatable key"
    key_string_width: "Maximum key_string width in list"
    key_table_width: "Maximum key_table width in list"
    keypad_cursor_flag: "Pane keypad cursor flag"
    keypad_flag: "Pane keypad flag"
    last_window_index: "Index of last window in session"
    line: "Line number in the list"
    loop_index: "Index of item in the W:, P:, S:, or L: loop"
    loop_last_flag: "1 if last window, pane, session, client in the W:, P:, S:, or L: loop"
    mouse_all_flag: "Pane mouse all flag"
    mouse_any_flag: "Pane mouse any flag"
    mouse_button_flag: "Pane mouse button flag"
    mouse_hyperlink: "Hyperlink under mouse, if any"
    mouse_line: "Line under mouse, if any"
    mouse_sgr_flag: "Pane mouse SGR flag"
    mouse_standard_flag: "Pane mouse standard flag"
    mouse_status_line: "Status line on which mouse event took place"
    mouse_status_range: "Range type or argument of mouse event on status line"
    mouse_utf8_flag: "Pane mouse UTF\\-8 flag"
    mouse_word: "Word under mouse, if any"
    mouse_x: "Mouse X position, if any"
    mouse_y: "Mouse Y position, if any"
    next_session_id: "Unique session ID for next new session"
    next_window_active: "1 if next window in W: loop is active"
    next_window_index: "Index of next window in W: loop"
    option_array_key: "Array key, if option is an array item"
    option_has_array_key: "1 if option array key is present"
    option_has_value: "1 if option value is present"
    option_is_array: "1 if option is an array"
    option_is_hook: "1 if option is a hook"
    option_is_parent: "1 if option is inherited"
    option_is_string: "1 if option is a string"
    option_is_user: "1 if option is a user option"
    option_name: "Name of option"
    option_value: "Value of option"
    option_value_only: "1 if only option values will be shown"
    origin_flag: "Pane origin flag"
    pane_active: "1 if active pane"
    pane_at_bottom: "1 if pane is at the bottom of window"
    pane_at_left: "1 if pane is at the left of window"
    pane_at_right: "1 if pane is at the right of window"
    pane_at_top: "1 if pane is at the top of window"
    pane_bg: "Pane background colour"
    pane_bottom: "Bottom of pane"
    pane_command_duration: "Current or most recent OSC 133 command duration in seconds"
    pane_command_end_time: "Time most recent OSC 133 command ended"
    pane_command_running: "1 if an OSC 133 command is running"
    pane_command_start_time: "Time current or most recent OSC 133 command started"
    pane_command_status: "Exit status from most recent OSC 133 command"
    pane_current_command: "Current command if available"
    pane_current_path: "Current path if available"
    pane_dead: "1 if pane is dead"
    pane_dead_signal: "Exit signal of process in dead pane"
    pane_dead_status: "Exit status of process in dead pane"
    pane_dead_time: "Exit time of process in dead pane"
    pane_fg: "Pane foreground colour"
    pane_flags: "Pane flags"
    pane_floating_flag: "1 if pane is floating"
    pane_format: "1 if format is for a pane"
    pane_height: "Height of pane"
    pane_id: "Unique pane ID"
    pane_in_mode: "Number of modes pane is in"
    pane_index: "Index of pane"
    pane_input_off: "1 if input to pane is disabled"
    pane_key_mode: "Extended key reporting mode in this pane"
    pane_last: "1 if last pane"
    pane_last_output_time: "Time pane last produced output"
    pane_last_prompt_time: "Time most recent OSC 133 prompt began"
    pane_left: "Left of pane"
    pane_marked: "1 if this is the marked pane"
    pane_marked_set: "1 if a marked pane is set"
    pane_modal_flag: "1 if pane is modal"
    pane_mode: "Name of pane mode, if any"
    pane_output_generation: "Generation incremented when pane output is processed"
    pane_path: "Path of pane (can be set by application)"
    pane_pid: "PID of first process in pane"
    pane_pipe: "1 if pane is being piped"
    pane_pipe_pid: "PID of pipe process, if any"
    pane_private_modes: "List of enabled DECSET private modes"
    pane_pb_state: "Pane progress bar state, one of hidden, normal, error, indeterminate, paused (can be set by application)"
    pane_pb_progress: "Pane progress bar progress percentage (can be set by application)"
    pane_right: "Right of pane"
    pane_search_string: "Last search string in copy mode"
    pane_start_command: "Command pane started with"
    pane_start_command_list: "Command pane started with, quoted"
    pane_start_path: "Path pane started with"
    pane_synchronized: "1 if pane is synchronized"
    pane_tabs: "Pane tab positions"
    pane_title: "Title of pane (can be set by application)"
    pane_top: "Top of pane"
    pane_tty: "Pseudo terminal of pane"
    pane_unseen_changes: "1 if there were changes in pane while in mode"
    pane_unzoomed_height: "Height of pane when not zoomed"
    pane_unzoomed_width: "Width of pane when not zoomed"
    pane_width: "Width of pane"
    pane_x: "X position of pane"
    pane_y: "Y position of pane"
    pane_z: "Z position of pane"
    pane_zoomed_flag: "1 if pane is zoomed"
    pid: "Server PID"
    prev_window_active: "1 if previous window in W: loop is active"
    prev_window_index: "Index of previous window in W: loop"
    rectangle_toggle: "1 if rectangle selection is activated"
    refresh_active: "1 if copy mode refresh is active"
    scroll_position: "Scroll position in copy mode"
    scroll_region_lower: "Bottom of scroll region in pane"
    scroll_region_upper: "Top of scroll region in pane"
    search_count: "Count of search results"
    search_count_partial: "1 if search count is partial count"
    search_match: "Search match if any"
    search_present: "1 if search started in copy mode"
    selection_active: "1 if selection started and changes with the cursor in copy mode"
    selection_end_x: "X position of the end of the selection"
    selection_end_y: "Y position of the end of the selection"
    selection_mode: "Selection mode"
    selection_present: "1 if selection started in copy mode"
    selection_start_x: "X position of the start of the selection"
    selection_start_y: "Y position of the start of the selection"
    server_sessions: "Number of sessions"
    session_active: "1 if session active"
    session_activity: "Time of session last activity"
    session_activity_flag: "1 if any window in session has activity"
    session_alerts: "List of window indexes with alerts"
    session_attached: "Number of clients session is attached to"
    session_attached_list: "List of clients session is attached to"
    session_bell_flag: "1 if any window in session has bell"
    session_created: "Time session created"
    session_format: "1 if format is for a session"
    session_group: "Name of session group"
    session_group_attached: "Number of clients sessions in group are attached to"
    session_group_attached_list: "List of clients sessions in group are attached to"
    session_group_list: "List of sessions in group"
    session_group_many_attached: "1 if multiple clients attached to sessions in group"
    session_group_size: "Size of session group"
    session_grouped: "1 if session in a group"
    session_id: "Unique session ID"
    session_last_attached: "Time session last attached"
    session_many_attached: "1 if multiple clients attached"
    session_marked: "1 if this session contains the marked pane"
    session_name: "Name of session"
    session_path: "Working directory of session"
    session_silence_flag: "1 if any window in session has silence alert"
    session_stack: "Window indexes in most recent order"
    session_windows: "Number of windows in session"
    socket_path: "Server socket path"
    sixel_support: "1 if server has support for SIXEL"
    start_time: "Server start time"
    synchronized_output_flag: "1 if pane has synchronized output enabled"
    uid: "Server UID"
    user: "Server user"
    version: "Server version"
    window_active: "1 if window active"
    window_active_clients: "Number of clients viewing this window"
    window_active_clients_list: "List of clients viewing this window"
    window_active_sessions: "Number of sessions on which this window is active"
    window_active_sessions_list: "List of sessions on which this window is active"
    window_activity: "Time of window last activity"
    window_activity_flag: "1 if window has activity"
    window_bell_flag: "1 if window has bell"
    window_bigger: "1 if window is larger than client"
    window_cell_height: "Height of each cell in pixels"
    window_cell_width: "Width of each cell in pixels"
    window_end_flag: "1 if window has the highest index"
    window_flags: "Window flags with # escaped as ##"
    window_format: "1 if format is for a window"
    window_height: "Height of window"
    window_id: "Unique window ID"
    window_index: "Index of window"
    window_last_flag: "1 if window is the last used"
    window_layout: "Window layout description, ignoring zoomed window panes"
    window_linked: "1 if window is linked across sessions"
    window_linked_sessions: "Number of sessions this window is linked to"
    window_linked_sessions_list: "List of sessions this window is linked to"
    window_manual_height: "Manual height of window, if set"
    window_manual_width: "Manual width of window, if set"
    window_marked_flag: "1 if window contains the marked pane"
    window_modal_pane: "Modal pane in window, if any"
    window_name: "Name of window"
    window_offset_x: "X offset into window if larger than client"
    window_offset_y: "Y offset into window if larger than client"
    window_panes: "Number of panes in window"
    window_raw_flags: "Window flags with nothing escaped"
    window_silence_flag: "1 if window has silence alert"
    window_stack_index: "Index in session most recent stack"
    window_start_flag: "1 if window has the lowest index"
    window_visible_layout: "Window layout description, respecting zoomed window panes"
    window_width: "Width of window"
    window_zoomed_flag: "1 if window is zoomed"
    wrap_flag: "Pane wrap flag"
}

# One-letter variables: `#S` is `#{session_name}`.
const tmux_short_variables = {
    H: "Hostname of local host (#{host})"
    h: "Hostname of local host (no domain name) (#{host_short})"
    D: "Unique pane ID (#{pane_id})"
    P: "Index of pane (#{pane_index})"
    T: "Title of pane (can be set by application) (#{pane_title})"
    S: "Name of session (#{session_name})"
    F: "Window flags with # escaped as ## (#{window_flags})"
    I: "Index of window (#{window_index})"
    W: "Name of window (#{window_name})"
    "#": "A literal #"
    ",": "A literal ,"
    "}": "A literal }"
}

# Key names; a key may be prefixed by `C-`, `M-` and `S-`.
const tmux_keys = {
    F1: "Function key 1"
    F2: "Function key 2"
    F3: "Function key 3"
    F4: "Function key 4"
    F5: "Function key 5"
    F6: "Function key 6"
    F7: "Function key 7"
    F8: "Function key 8"
    F9: "Function key 9"
    F10: "Function key 10"
    F11: "Function key 11"
    F12: "Function key 12"
    IC: "Insert"
    Insert: "Insert"
    DC: "Delete"
    Delete: "Delete"
    Home: "Home"
    End: "End"
    NPage: "Page down"
    PageDown: "Page down"
    PgDn: "Page down"
    PPage: "Page up"
    PageUp: "Page up"
    PgUp: "Page up"
    BTab: "Shift-Tab"
    Space: "Space bar"
    BSpace: "Backspace"
    Tab: "Tab"
    Enter: "Return"
    Escape: "Escape"
    Up: "Arrow up"
    Down: "Arrow down"
    Left: "Arrow left"
    Right: "Arrow right"
    "KP/": "Keypad /"
    "KP*": "Keypad *"
    KP-: "Keypad -"
    KP7: "Keypad 7"
    KP8: "Keypad 8"
    KP9: "Keypad 9"
    "KP+": "Keypad +"
    KP4: "Keypad 4"
    KP5: "Keypad 5"
    KP6: "Keypad 6"
    KP1: "Keypad 1"
    KP2: "Keypad 2"
    KP3: "Keypad 3"
    KPEnter: "Keypad Enter"
    KP0: "Keypad 0"
    "KP.": "Keypad ."
    Any: "Any key (in a key table)"
    None: "No key"
}

# Mouse events; a mouse key is an event and where it happened: `MouseDown1Pane`.
const tmux_mouse_events = {
    MouseDown1: "Button 1 pressed"
    MouseDown2: "Button 2 pressed"
    MouseDown3: "Button 3 pressed"
    MouseDown6: "Button 6 pressed"
    MouseDown7: "Button 7 pressed"
    MouseDown8: "Button 8 pressed"
    MouseDown9: "Button 9 pressed"
    MouseDown10: "Button 10 pressed"
    MouseDown11: "Button 11 pressed"
    MouseUp1: "Button 1 released"
    MouseUp2: "Button 2 released"
    MouseUp3: "Button 3 released"
    MouseUp6: "Button 6 released"
    MouseUp7: "Button 7 released"
    MouseUp8: "Button 8 released"
    MouseUp9: "Button 9 released"
    MouseUp10: "Button 10 released"
    MouseUp11: "Button 11 released"
    MouseDrag1: "Dragging with button 1"
    MouseDrag2: "Dragging with button 2"
    MouseDrag3: "Dragging with button 3"
    MouseDrag6: "Dragging with button 6"
    MouseDrag7: "Dragging with button 7"
    MouseDrag8: "Dragging with button 8"
    MouseDrag9: "Dragging with button 9"
    MouseDrag10: "Dragging with button 10"
    MouseDrag11: "Dragging with button 11"
    MouseDragEnd1: "Drag with button 1 ended"
    MouseDragEnd2: "Drag with button 2 ended"
    MouseDragEnd3: "Drag with button 3 ended"
    MouseDragEnd6: "Drag with button 6 ended"
    MouseDragEnd7: "Drag with button 7 ended"
    MouseDragEnd8: "Drag with button 8 ended"
    MouseDragEnd9: "Drag with button 9 ended"
    MouseDragEnd10: "Drag with button 10 ended"
    MouseDragEnd11: "Drag with button 11 ended"
    WheelUp: "Wheel up"
    WheelDown: "Wheel down"
    SecondClick1: "Second click of button 1"
    SecondClick2: "Second click of button 2"
    SecondClick3: "Second click of button 3"
    SecondClick6: "Second click of button 6"
    SecondClick7: "Second click of button 7"
    SecondClick8: "Second click of button 8"
    SecondClick9: "Second click of button 9"
    SecondClick10: "Second click of button 10"
    SecondClick11: "Second click of button 11"
    DoubleClick1: "Double click of button 1"
    DoubleClick2: "Double click of button 2"
    DoubleClick3: "Double click of button 3"
    DoubleClick6: "Double click of button 6"
    DoubleClick7: "Double click of button 7"
    DoubleClick8: "Double click of button 8"
    DoubleClick9: "Double click of button 9"
    DoubleClick10: "Double click of button 10"
    DoubleClick11: "Double click of button 11"
    TripleClick1: "Triple click of button 1"
    TripleClick2: "Triple click of button 2"
    TripleClick3: "Triple click of button 3"
    TripleClick6: "Triple click of button 6"
    TripleClick7: "Triple click of button 7"
    TripleClick8: "Triple click of button 8"
    TripleClick9: "Triple click of button 9"
    TripleClick10: "Triple click of button 10"
    TripleClick11: "Triple click of button 11"
}

# Where a mouse event happened.
const tmux_mouse_locations = {
    Pane: "In a pane"
    Status: "On the status line"
    StatusLeft: "On the left of the status line"
    StatusRight: "On the right of the status line"
    StatusDefault: "On the status line, outside any range"
    ScrollbarUp: "Above the scrollbar slider"
    ScrollbarSlider: "On the scrollbar slider"
    ScrollbarDown: "Below the scrollbar slider"
    Empty: "Where there is no pane"
    Border: "On a pane border"
    Control0: "In control range 0"
    Control1: "In control range 1"
    Control2: "In control range 2"
    Control3: "In control range 3"
    Control4: "In control range 4"
    Control5: "In control range 5"
    Control6: "In control range 6"
    Control7: "In control range 7"
    Control8: "In control range 8"
    Control9: "In control range 9"
}

# Terminal features, for `-T` and `terminal-features`.
const tmux_terminal_features = {
    "256": "256 colours"
    appesc: "Application escape mode"
    bpaste: "Bracketed paste"
    ccolour: "Set the cursor colour"
    clipboard: "Set the clipboard with OSC 52"
    hyperlinks: "OSC 8 hyperlinks"
    cstyle: "Set the cursor style"
    extkeys: "Extended keys"
    focus: "Focus reporting"
    ignorefkeys: "Ignore the function keys of terminfo"
    margins: "Left and right margins (DECSLRM)"
    mouse: "Mouse"
    osc7: "Working directory with OSC 7"
    overline: "Overline"
    progressbar: "Progress bar with OSC 9;4"
    rectfill: "Fill rectangles (DECFRA)"
    RGB: "RGB colours"
    sixel: "SIXEL images"
    strikethrough: "Strikethrough"
    sync: "Synchronized updates"
    title: "Set the window title"
    usstyle: "Underscore styles and colours"
    utf8: "UTF-8"
}

# Modifiers of `#{…}`: `#{t:session_created}`, `#{=10:pane_title}`.
const tmux_modifiers = {
    t: "Format a time"
    "t/p": "Format a time compactly"
    "t/r": "A time relative to now"
    "t/d": "Seconds since a time"
    "t/f/%Y-%m-%d": "Format a time with strftime"
    b: "basename of a path"
    d: "dirname of a path"
    l: "Literal: do not expand"
    E: "Expand the result as a format again"
    T: "Expand, with strftime(3) specifiers"
    q: "Escape sh(1) special characters"
    "q/h": "Escape # characters"
    n: "Length of the value"
    w: "Width of the value"
    a: "Character of this number"
    c: "Colour as a hex RGB code"
    "I/f": "1 if the client has a terminal feature"
    "I/c": "1 if the client has a terminfo capability"
    "I/e": "A variable of the client's environment"
    N: "1 if a window of this name exists"
    "N/s": "1 if a session of this name exists"
    S: "Loop over the sessions"
    W: "Loop over the windows"
    P: "Loop over the panes"
    L: "Loop over the clients"
    O: "Loop over the options"
    V: "Loop over the environment"
    A: "Cycle through the arguments on each redraw"
    "!": "1 if the value is empty or 0"
    "!!": "1 if the value is not empty or 0"
    "=10": "The first 10 characters (negative: the last)"
    p10: "Pad to 10 characters (negative: on the left)"
    "s/from/to/": "Substitute a regular expression"
}

# Comparisons and operators of two arguments: `#{==:a,b}`, `#{e|+|:1,2}`.
const tmux_comparisons = {
    "==": "Equal"
    "!=": "Not equal"
    "<": "Less than"
    ">": "Greater than"
    "<=": "Less than or equal"
    ">=": "Greater than or equal"
    "||": "Either is true"
    "&&": "Both are true"
    m: "Matches the fnmatch(3) pattern"
    "m/r": "Matches the regular expression"
    "m/z": "Matches the fuzzy pattern"
    C: "Line of the pane's content with the text"
    R: "Repeat the first argument"
    "e|+|": "Add (also - * / m, f for floats)"
    "e|==|": "Numerically equal (also != < > <= >=)"
}

# Style attributes and keywords: `#[bold]`, `#[push-default]`; `no` turns an attribute off.
const tmux_style_attributes = {
    bright: "Bright (bold)"
    bold: "Bold"
    dim: "Dim"
    underscore: "Underline"
    double-underscore: "Double underline"
    curly-underscore: "Curly underline"
    dotted-underscore: "Dotted underline"
    dashed-underscore: "Dashed underline"
    blink: "Blink"
    reverse: "Reverse video"
    hidden: "Hidden"
    italics: "Italics"
    overline: "Overline"
    strikethrough: "Strikethrough"
    acs: "Line-drawing characters"
    nobold: "Turn bold off"
    noitalics: "Turn italics off"
    noreverse: "Turn reverse off"
    noattr: "Do not change the attributes"
    none: "No attributes"
    default: "The default style"
    push-default: "Make this the default"
    pop-default: "Restore the default"
    set-default: "Set the default"
    ignore: "Ignore styles in the text"
    noignore: "Stop ignoring styles"
    nolist: "End the window list"
    norange: "End the range"
    noalign: "Default alignment"
    nolink: "End the hyperlink"
}

# Colours: names, `colour0`-`colour255`, `#rrggbb` and the theme colours.
const tmux_colours = {
    default: "The default colour"
    terminal: "The terminal's default colour"
    black: "Colour 0"
    red: "Colour 1"
    green: "Colour 2"
    yellow: "Colour 3"
    blue: "Colour 4"
    magenta: "Colour 5"
    cyan: "Colour 6"
    white: "Colour 7"
    brightblack: "Colour 8"
    brightred: "Colour 9"
    brightgreen: "Colour 10"
    brightyellow: "Colour 11"
    brightblue: "Colour 12"
    brightmagenta: "Colour 13"
    brightcyan: "Colour 14"
    brightwhite: "Colour 15"
    themeblack: "Black of the theme"
    themewhite: "White of the theme"
    themelightgrey: "Light grey of the theme"
    themedarkgrey: "Dark grey of the theme"
    themered: "Red of the theme"
    themegreen: "Green of the theme"
    themeyellow: "Yellow of the theme"
    themeblue: "Blue of the theme"
    themecyan: "Cyan of the theme"
    thememagenta: "Magenta of the theme"
    colour: "One of 256 colours (colour0-colour255)"
    "#": "RGB colour (#rrggbb)"
}

# Special sessions of a target, written in braces: `{last}`.
const tmux_session_tokens = {
    last: "The previous session"
    next: "The next session"
    previous: "The previous session by index"
    current: "The current session (@)"
    marked: "The session of the marked pane (~)"
    mouse: "The session of the mouse event (=)"
}

# Special windows of a target, written in braces: `{last}`.
const tmux_window_tokens = {
    start: "The lowest-numbered window (^)"
    end: "The highest-numbered window ($)"
    last: "The last window (!)"
    next: "The next window (+)"
    previous: "The previous window (-)"
    current: "The current window (@)"
    marked: "The window of the marked pane (~)"
    mouse: "The window of the mouse event (=)"
}

# Special panes of a target, written in braces: `{top}`.
const tmux_pane_tokens = {
    last: "The last pane (!)"
    next: "The next pane (+)"
    previous: "The previous pane (-)"
    top: "The top pane"
    bottom: "The bottom pane"
    left: "The leftmost pane"
    right: "The rightmost pane"
    top-left: "The top-left pane"
    top-right: "The top-right pane"
    bottom-left: "The bottom-left pane"
    bottom-right: "The bottom-right pane"
    up-of: "The pane above the active pane"
    down-of: "The pane below the active pane"
    left-of: "The pane left of the active pane"
    right-of: "The pane right of the active pane"
    marked: "The marked pane (~)"
    current: "The current pane (@)"
    mouse: "The pane of the mouse event (=)"
}

# Client flags (`attach -f`, `refresh-client -f`); `!` turns one off.
const tmux_client_flags = {
    active-pane: "The client has its own active pane"
    ignore-size: "The client does not affect the size of windows"
    no-detach-on-destroy: "Do not detach when the session is destroyed"
    no-output: "No pane output (control mode)"
    "pause-after=": "Pause output that is this many seconds behind (control mode)"
    read-only: "The client may not change anything"
    wait-exit: "Wait for an empty line before exiting (control mode)"
}

# Layouts of `select-layout`.
const tmux_layouts = {
    even-horizontal: "Panes spread out evenly from left to right"
    even-vertical: "Panes spread out evenly from top to bottom"
    main-horizontal: "One large pane at the top, the rest below"
    main-horizontal-mirrored: "One large pane at the bottom, the rest above"
    main-vertical: "One large pane on the left, the rest on the right"
    main-vertical-mirrored: "One large pane on the right, the rest on the left"
    tiled: "Panes spread out as evenly as possible in rows and columns"
}

# Positions of a popup or menu: `-x`.
const tmux_popup_x = {
    C: "The centre of the terminal"
    R: "The right of the terminal"
    P: "The left of the pane"
    M: "The mouse position"
    L: "The position of the last menu"
    W: "The window position on the status line"
}

# Positions of a popup or menu: `-y`.
const tmux_popup_y = {
    C: "The centre of the terminal"
    P: "The bottom of the pane"
    M: "The mouse position"
    L: "The position of the last menu"
    S: "The line next to the status line"
    W: "The window position on the status line"
}

# Border lines of popups and menus.
const tmux_border_lines = {
    single: "Single lines"
    double: "Double lines"
    heavy: "Heavy lines"
    simple: "ASCII lines"
    rounded: "Single lines with rounded corners"
    padded: "Spaces"
    none: "No border"
}

# Border lines of panes.
const tmux_pane_border_lines = {
    single: "Single lines"
    double: "Double lines"
    heavy: "Heavy lines"
    simple: "ASCII lines"
    number: "The pane number"
    spaces: "Spaces"
    none: "No border"
}

# Prompt types of the prompt history.
const tmux_prompt_types = {
    command: "Commands"
    search: "Searches"
    target: "Targets"
    window-target: "Window targets"
}

# Output states of a pane in control mode (`refresh-client -A`).
const tmux_pane_states = {
    on: "Send the pane's output"
    off: "Do not send the pane's output"
    continue: "Resume paused output"
    pause: "Pause output"
}

# Positions of a floating pane (`move-pane -P`).
const tmux_float_positions = {
    top-left: "Top left"
    top-centre: "Top, centred horizontally"
    top-right: "Top right"
    centre-left: "Left, centred vertically"
    centre: "Centre"
    centre-right: "Right, centred vertically"
    bottom-left: "Bottom left"
    bottom-centre: "Bottom, centred horizontally"
    bottom-right: "Bottom right"
    top-left-centre: "Centre of the top-left quarter"
    top-right-centre: "Centre of the top-right quarter"
    bottom-left-centre: "Centre of the bottom-left quarter"
    bottom-right-centre: "Centre of the bottom-right quarter"
    front: "In front of the other floating panes"
    back: "Behind the other floating panes"
    forward: "One floating pane forward"
    backward: "One floating pane backward"
    forward-loop: "Forward, or to the back if at the front"
    backward-loop: "Backward, or to the front if at the back"
}

# --- Providers -----------------------------------------------------------------------------------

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
    | uniq-by session window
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
    | uniq-by session window pane
}

# Panes of the server by their unique id (`%3`).
@refresh 2sec
def tmux-pane-ids [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<pane_id: string, description: string> {
    tmux-pane-rows $socket_name $socket_path
    | each {|r| {pane_id: $r.pane_id, description: $"($r.session_name):($r.window_index).($r.pane_index), ($r.pane_current_command)"} }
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
    | parse --regex '^bind-key\s+(?:(?:-r|-N\s+(?:"[^"]*"|\x27[^\x27]*\x27|\S+))\s+)*-T\s+(?<table>\S+)'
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

# The user options (`@name`) set on the server, for the scopes asked for.
def tmux-user-options [socket_name: any, socket_path: any, queries: list<record<flags: list<string>, scope: string>>] {
    $queries
    | each {|q|
        tmux-query $socket_name $socket_path [show-options -q ...$q.flags]
        | each {|line| $line | split row " " | first | str replace --regex '\[.*\]$' '' }
        | where ($it starts-with "@")
        | each {|o| {option: $o, description: $"($q.scope): user option"} }
    }
    | flatten
    | uniq-by option
}

# Option names of the given scopes, with the user options the server has.
def tmux-option-names [socket_name: any, socket_path: any, scopes: list<string>] {
    let queries = [
        {flags: [-s], scope: server} {flags: [-g], scope: session} {flags: [-gw], scope: window} {flags: [-gp], scope: pane}
    ] | where scope in $scopes
    let known = $tmux_options | where scope in $scopes | each {|o| {option: $o.option, description: $"($o.scope): ($o.description)"} }
    $known ++ (tmux-user-options $socket_name $socket_path $queries | where option not-in $known.option)
}

# Option names of the scope the line asks for (`-s` server, `-w` window, `-p` pane, otherwise all).
@refresh 5sec
def tmux-options [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
    -s                         # Server options
    -w                         # Window options
    -p                         # Pane options
]: nothing -> table<option: string, description: string> {
    let scopes = if $s { [server] } else if $w { [window pane] } else if $p { [pane] } else { [server session window pane] }
    tmux-option-names $socket_name $socket_path $scopes
}

# Window and pane option names (`set-window-option`, `show-window-options`).
@refresh 5sec
def tmux-window-options [
    --socket-name(-L): string  # The socket of `tmux -L`
    --socket-path(-S): path    # The socket of `tmux -S`
]: nothing -> table<option: string, description: string> {
    tmux-option-names $socket_name $socket_path [window pane]
}

# The fixed values of options; the `option` column narrows them to the option written before.
@refresh once
def tmux-option-values []: nothing -> table<option: string, value: string, description: string> {
    $tmux_options
    | each {|o| $o.values | each {|v| {option: $o.option, value: $v, description: $o.description} } }
    | flatten
}

# --- Grammar --------------------------------------------------------------------------------------

# A colour: a name, `colour0`-`colour255`, `#rrggbb` or a number.
type tmux-colour = string@$tmux_colours | [("colour" | "color") int] | ["#" string] | int

# One item of a style: `fg=red`, `align=centre`, `bold`.
type tmux-style-item = [string@[fg bg us fill] "=" tmux-colour]
                     | ["align=" string@[left centre right absolute-centre]]
                     | ["list=" string@[on focus left-marker right-marker]]
                     | ["range=" (string@[left right] | "control|" int | "window|" int | "pane|%" int | "session|$" int | "user|" string)]
                     | ["width=" int ("%")?]
                     | ["pad=" int]
                     | ["link=" string]
                     | string@$tmux_style_attributes
                     | ["no" string@$tmux_style_attributes]

# A style: items separated by commas or spaces.
type tmux-style = [(tmux-style-item (("," | " ")+ tmux-style-item)*)?]

# A modifier of `#{…}`, as `t`, `=10` or `s/a/b/`.
type tmux-modifier = string@$tmux_modifiers
                   | string@$tmux_comparisons
                   | ["t/f/" text]
                   | [string@[S W P L O V I C m q c N] "/" text]
                   | ["=" ("-")? int ("/" text)?]
                   | ["p" ("-")? int]
                   | ["s" (
                         "/" from: text "/" (to: text)? ("/" (string@[i])?)?
                         | "|" from: text "|" (to: text)? ("|" (string@[i])?)?
                         | ":" from: text ":" (to: text)? (":" (string@[i])?)?
                         | "," from: text "," (to: text)? ("," (string@[i])?)?
                     )]
                   | ["e" (
                         "|" op: text "|" (flags: text ("|" (precision: int ("|")?)?)?)?
                         | "/" op: text "/" (flags: text ("/" (precision: int ("/")?)?)?)?
                     )]

# A variable or a nested format, as an argument of a modifier.
type tmux-argument = string@$tmux_variables | tmux-format

# What may stand inside `#{…}`: a variable, a conditional, a modifier, or a nested format.
type tmux-expr = string@$tmux_variables
               | ["#{" tmux-expr "}"]
               | ["?" tmux-argument ("," tmux-format)*]
               | [tmux-modifier (";" tmux-modifier)* ":" tmux-argument ("," tmux-format)*]
               | ["@" string]

# A format: text with `#{…}` expansions, `#[…]` styles, `#(…)` commands and `#S`-style variables.
type tmux-format = [(text | "#{" tmux-expr "}" | "#[" tmux-style "]" | "#(" text ")" | "#" string@$tmux_short_variables)*]

# The session of a target: a name (`=name` matches exactly), `$1`, or `{last}`-style tokens.
type tmux-target-session = [
    ("{" string@$tmux_session_tokens "}" | "$" int | ("=")? session: string@tmux-sessions.session)
    (":")?
]

# The window of a target: `session:window`, either part optional. A window is an index or name
# (`=name` matches exactly), `@1`, `!`, `^`, `$`, `+2` or `{last}`. The parts are written out in
# each target, as joins don't reach into a nested type.
type tmux-target-window = [
    (("{" string@$tmux_session_tokens "}" | "$" int | ("=")? session: string@tmux-sessions.session)? ":")?
    ("{" string@$tmux_window_tokens "}" | string@["!" "^" "$"] | "@" (int)? | ("+" | "-") (int)? | ("=")? window: string@tmux-windows.window)?
]

# The pane of a target: `session:window.pane`, every part optional, or a pane id (`%1`) or token
# by itself. A pane is an index, `%1`, `!`, `+1` or `{top}`.
type tmux-target-pane = [
    (
        (("{" string@$tmux_session_tokens "}" | "$" int | ("=")? session: string@tmux-sessions.session)? ":")?
        ("{" string@$tmux_window_tokens "}" | string@["!" "^" "$"] | "@" (int)? | ("+" | "-") (int)? | ("=")? window: string@tmux-windows.window)?
        ("." ("{" string@$tmux_pane_tokens "}" | "!" | "%" int | ("+" | "-") (int)? | pane: string@tmux-panes.pane)?)?
        | pane_id: string@tmux-pane-ids.pane_id
        | "{" string@$tmux_pane_tokens "}"
    )
]

# A client: its tty.
type tmux-target-client = [client: string@tmux-clients.client]

# A paste buffer.
type tmux-buffer = string@tmux-buffers.buffer

# A size in cells or lines, or a percentage of the available space.
type tmux-size = [int ("%")?]

# An environment variable assignment.
type tmux-env = [name: string@env "=" (value: text)?]

# Client flags, comma-separated.
type tmux-client-flags = list<[("!")? (string@$tmux_client_flags | ["pause-after=" int])]>

# Terminal features, comma-separated, as `RGB,sync`.
type tmux-terminal-features = list<string@$tmux_terminal_features>

# A layout: a name, or a layout string as `list-windows` prints it.
type tmux-layout = string@$tmux_layouts | [checksum: string "," width: int "x" height: int "," body: text]

# A key: a name with `C-`, `M-` and `S-` modifiers, a mouse key (`MouseDown1Pane`), `User0`, `^X`,
# a character, or a code point.
type tmux-key = [
    ("C-" | "M-" | "S-")*
    (
        string@$tmux_keys
        | event: string@$tmux_mouse_events location: string@$tmux_mouse_locations
        | "User" int
        | "^" string
        | "0x" string
        | string
    )
]

# A hook, or one entry of a hook (`after-new-window[1]`).
type tmux-hook = [string@$tmux_hooks ("[" int "]")?]

# The position of a popup or menu.
type tmux-popup-x = string@$tmux_popup_x | [("-")? int ("%")?] | tmux-format
type tmux-popup-y = string@$tmux_popup_y | [("-")? int ("%")?] | tmux-format

# A line of a pane: 0 is the first visible line, negative lines are history, `-` the start or end.
type tmux-line = string@["-"] | [("-")? int]

# The output state of a pane in control mode: `%1:pause`.
type tmux-pane-state = [pane_id: string@tmux-pane-ids.pane_id ":" state: string@$tmux_pane_states]

# A subscription of a control mode client: `name:what:format`.
type tmux-subscription = [name: string ":" (string@["%*" "@*"] | pane_id: string@tmux-pane-ids.pane_id | "@" int)? ":" format: tmux-format]

# The size of a control mode client, or of one of its windows: `80x24`, `@1:80x24`.
type tmux-control-size = [("@" window: int ":")? width: int ("x" | ",") height: int]

# ------------------------------------------------------------------------------ tmux

# Terminal multiplexer. Several commands may be given at once, separated by `';'`.
@prefix
@example "Start a shared session" "tmux -S /tmp/your_shared_session"
export extern tmux [
    -2                                                    # Assume the terminal supports 256 colours
    (
        -C                                                # Control mode
        | -CC                                             # Control mode with echo disabled (for iTerm2)
    )?
    -c: string@(script sh)                                # Run a shell command with the default shell
    -D                                                    # Do not daemonize the server (foreground)
    -f*: path                                             # Alternative configuration file
    (
        --socket-name(-L): string                         # Socket name in the default socket directory
        | --socket-path(-S): path                         # Full path of the socket
    )?
    -l                                                    # Behave as a login shell
    -N                                                    # Do not start the server even if a command would
    -T*: tmux-terminal-features                           # Features of the client terminal
    -u                                                    # Write UTF-8 output to the terminal
    -v*                                                   # Verbose logging (repeat for more)
    ...commands: string@(command --until [";"] --repeat)  # tmux commands, separated by `';'`
]

# Print usage or version information and exit.
export extern tmux [
    (
        -h    # Print usage information and exit
        | -V  # Print tmux version and exit
    )
]

# -------------------------------------------------------------------------- sessions

# Attach to an existing session.
@example "Attach to a named session (target can be omitted to attach to the most recently used session)" "tmux a -t <name>"
@example "Attach to a named session" "tmux attach-session -t name"
@example "Detach an already attached session (great if you are moving devices with different screen resolutions)" "tmux attach -d"
export extern "tmux attach-session(attach a at)" [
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

# Create a new session.
@options-first
@example "Start a new named session" "tmux new -s <name>"
@example "Start a new named session" "tmux new-session -s name"
export extern "tmux new-session(new)" [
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
    ...command: string@(script sh)  # Shell command of the first window
]

# Destroy one or more sessions.
@requires [-f] [-a]
@example "Kill a session by target name" "tmux kill-session -t <name>"
export extern "tmux kill-session" [
    (
        -a                   # Kill every session except the target
        | -C                 # Clear alerts (bell, activity, silence) instead
        | -g                 # Kill all sessions in group
    )?
    -f: tmux-format          # Filter sessions killed with -a
    -t: tmux-target-session  # Session to kill
]

# Rename a session.
@options-first
export extern "tmux rename-session(rename)" [
    -t: tmux-target-session  # Session to rename
    new_name: string         # New name of the session
]

# List sessions managed by the server.
@example "List existing sessions" "tmux ls"
export extern "tmux list-sessions(ls)" [
    -F: tmux-format                            # Output format
    -f: tmux-format                            # Filter: only sessions for which it is true
    -O: string@[index name creation activity]  # Sort order
    -r                                         # Reverse the sort order
]

# Check whether a session exists.
export extern "tmux has-session(has)" [
    -t: tmux-target-session  # Session to look for
]

# Switch a client to another session.
export extern "tmux switch-client(switchc)" [
    -c: tmux-target-client                    # Client to switch
    -E                                        # Do not apply update-environment
    -F                                        # Expand formats in target
    (
        -l                                    # Switch to the last session
        | -n                                  # Switch to the next session
        | -p                                  # Switch to the previous session
        | -t: tmux-target-pane                # Switch to this session, window or pane
    )?
    -O: string@[name size creation activity]  # Sort order for -n and -p
    -r                                        # Toggle read-only and ignore-size
    -T: string@tmux-key-tables.table          # Set the client's key table
    -Z                                        # Keep the window zoomed
]

# Detach one or more clients.
export extern "tmux detach-client(detach)" [
    -a                       # Detach every client except the target
    -E: string@(script sh)   # Run this shell command to replace the client
    -P                       # Send SIGHUP to the client's parent process
    -s: tmux-target-session  # Detach every client attached to this session
    -t: tmux-target-client   # Detach this client
]

# Lock all clients attached to a session.
export extern "tmux lock-session(locks)" [
    -t: tmux-target-session  # Session to lock
]

# Lock a single client.
export extern "tmux lock-client(lockc)" [
    -t: tmux-target-client  # Client to lock
]

# Lock every client on the server.
export extern "tmux lock-server(lock)" []

# Suspend a client process.
export extern "tmux suspend-client(suspendc)" [
    -t: tmux-target-client  # Client to suspend
]

# Refresh or resize a client.
@options-first
export extern "tmux refresh-client(refresh)" [
    -A*: tmux-pane-state    # Pane output mode in control mode (%pane:on|off|pause|continue)
    -B*: tmux-subscription  # Subscribe to a format (name:what:format)
    -C: tmux-control-size   # Size of a control mode client (WxH)
    (
        -c                  # Reset the visible part to follow the cursor
        | -D                # Move the visible part down
        | -L                # Move the visible part left
        | -R                # Move the visible part right
        | -U                # Move the visible part up
    )?
    -F: tmux-client-flags   # Same as -f
    -f: tmux-client-flags   # Client flags, comma-separated
    -l                      # Request the clipboard from the terminal
    -r: [pane_id: string@tmux-pane-ids.pane_id ":" report: text]  # Colour report of a pane (control mode)
    -S                      # Refresh only the status line
    -t: tmux-target-client  # Client to refresh
    adjustment?: int        # Cells to move by
]

# --------------------------------------------------------------------------- windows

# Create a new window.
@options-first
export extern "tmux new-window(neww)" [
    (
        -a                      # Insert after the target window
        | -b                    # Insert before the target window
    )?
    -c: directory               # Start directory
    -d                          # Do not make the new window current
    -E                          # Create empty pane without command
    -e*: tmux-env               # Set an environment variable (VAR=value)
    -F: tmux-format             # Format of the -P output
    -k                          # Destroy an existing window at the target index
    -n: string                  # Name of the window
    -P                          # Print information about the new window
    -S                          # Select the window if one with this name exists
    -t: tmux-target-window      # Where to create the window
    ...command: string@(script sh)  # Shell command to run
]

# Destroy one or more windows.
@requires [-f] [-a]
export extern "tmux kill-window(killw)" [
    -a                      # Kill every window except the target
    -f: tmux-format         # Filter windows killed with -a
    -t: tmux-target-window  # Window to kill
]

# Rename a window.
@options-first
export extern "tmux rename-window(renamew)" [
    -t: tmux-target-window  # Window to rename
    new_name: string        # New name of the window
]

# Select a window.
export extern "tmux select-window(selectw)" [
    (
        -l                        # Select the last (previously selected) window
        | -n                      # Select the next window
        | -p                      # Select the previous window
        | -t: tmux-target-window  # Select this window
    )?
    -T                            # Toggle to the last window if it is already selected
]

# Select the next window in a session.
export extern "tmux next-window(next)" [
    -a                       # Move to the next window with an alert
    -t: tmux-target-session  # Session
]

# Select the previous window in a session.
export extern "tmux previous-window(prev)" [
    -a                       # Move to the previous window with an alert
    -t: tmux-target-session  # Session
]

# Select the previously active window.
export extern "tmux last-window(last)" [
    -t: tmux-target-session  # Session
]

# List windows on the server or in a session.
export extern "tmux list-windows(lsw)" [
    (
        -a                                          # List every window of the server
        | -t: tmux-target-session                   # List the windows of this session
    )?
    -F: tmux-format                                 # Output format
    -f: tmux-format                                 # Filter: only windows for which it is true
    -O: string@[index name size creation activity]  # Sort order
    -r                                              # Reverse the sort order
]

# Move a window to another location or renumber session windows.
export extern "tmux move-window(movew)" [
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
export extern "tmux link-window(linkw)" [
    (
        -a                  # Link after the target window
        | -b                # Link before the target window
    )?
    -d                      # Do not make the window current
    -k                      # Kill a window already at the destination
    -s: tmux-target-window  # Window to link
    -t: tmux-target-window  # Destination
]

# Unlink a window from a session.
export extern "tmux unlink-window(unlinkw)" [
    -k                      # Kill the window if it is linked only once
    -t: tmux-target-window  # Window to unlink
]

# Swap two windows.
export extern "tmux swap-window(swapw)" [
    -d                      # Do not change the current window
    -s: tmux-target-window  # Source window
    -t: tmux-target-window  # Destination window
]

# Rotate panes within a window.
export extern "tmux rotate-window(rotatew)" [
    (
        -D                  # Rotate downward
        | -U                # Rotate upward
    )?
    -t: tmux-target-window  # Window
    -Z                      # Keep the window zoomed
]

# Resize a window.
@options-first
export extern "tmux resize-window(resizew)" [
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

# Restart every pane in a window.
@options-first
export extern "tmux respawn-window(respawnw)" [
    -c: directory               # Start directory
    -E                          # Create empty pane without command
    -e*: tmux-env               # Set an environment variable (VAR=value)
    -k                          # Kill the running command first
    -t: tmux-target-window      # Window
    ...command: string@(script sh)  # Shell command to run
]

# Search windows by content, name, or title.
@options-first
export extern "tmux find-window(findw)" [
    -C                    # Match the visible content
    -i                    # Ignore case
    -N                    # Match the window name
    -r                    # The pattern is a regular expression
    -T                    # Match the pane title
    -t: tmux-target-pane  # Pane for the chooser
    -Z                    # Zoom the pane
    pattern: string       # What to search for
]

# Choose or apply a window layout.
@options-first
export extern "tmux select-layout(selectl)" [
    (
        -E                # Spread the current pane and its neighbours out evenly
        | -n              # Next layout (like next-layout)
        | -o              # Apply the previous layout again
        | -p              # Previous layout (like previous-layout)
    )?
    -t: tmux-target-pane  # Pane
    layout?: tmux-layout  # Layout name, or a layout string
]

# Switch to the next preset layout.
export extern "tmux next-layout(nextl)" [
    -t: tmux-target-window  # Window
]

# Switch to the previous preset layout.
export extern "tmux previous-layout(prevl)" [
    -t: tmux-target-window  # Window
]

# ----------------------------------------------------------------------------- panes

# Create a new pane by splitting a target pane.
@options-first
export extern "tmux split-window(splitw split-pane splitp)" [
    -B: string@$tmux_pane_border_lines  # Floating pane border line style
    -b                                  # Create the pane left of or above the target
    -c: directory                       # Start directory
    -d                                  # Do not make the new pane active
    -E                                  # Create empty pane without command
    -e*: tmux-env                       # Set an environment variable (VAR=value)
    -F: tmux-format                     # Format of the -P output
    -f                                  # Span the full window height (-h) or width (-v)
    (
        -h                              # Split side by side (horizontal)
        | -v                            # Split one above the other (vertical, default)
    )?
    -I                                  # Create an empty pane and forward stdin to it
    -k                                  # Keep pane open until key press
    -l: tmux-size                       # Size of the new pane
    -m: tmux-format                     # Exit message format (implies -k)
    -P                                  # Print information about the new pane
    -p: int                             # New pane percentage size
    -R: tmux-style                      # Inactive pane border style
    -S: tmux-style                      # Active pane border style
    -s: tmux-style                      # Pane content style
    -T: tmux-format                     # Initial pane title
    -t: tmux-target-pane                # Pane to split
    -W                                  # Wait for command exit status
    -Z                                  # Zoom the new pane
    ...command: string@(script sh)      # Shell command to run
]

# Create a new floating pane.
@options-first
export extern "tmux new-pane(newp)" [
    -A                                  # Keep visible above zoomed pane
    -B: string@$tmux_pane_border_lines  # Floating pane border line style
    -b                                  # Place left of or above target
    -C                                  # Close modal pane on outside click
    -c: directory                       # Start directory
    -D                                  # Close modal pane on Escape or C-c
    -d                                  # Do not make new pane active
    -E                                  # Create empty pane without command
    -e*: tmux-env                       # Environment variable (VAR=value)
    -F: tmux-format                     # Output format for -P
    -f                                  # Span full window width or height
    (
        -h                              # Split horizontally (with -L)
        | -v                            # Split vertically (with -L)
    )?
    -I                                  # Forward stdin into empty pane
    -K                                  # Pass all keys directly to modal pane
    -k                                  # Keep pane open until key press
    -L                                  # Create tiled pane like split-window
    -l: tmux-size                       # Pane size or percentage
    -M                                  # Resize pane via mouse drag
    -m: tmux-format                     # Exit message format (implies -k)
    -O                                  # Create modal floating pane
    -P                                  # Print new pane information
    -p: int                             # Pane percentage size
    -R: tmux-style                      # Inactive pane border style
    -S: tmux-style                      # Active pane border style
    -s: tmux-style                      # Pane content style
    -T: tmux-format                     # Initial pane title
    -t: tmux-target-pane                # Target pane
    -W                                  # Wait for command exit status
    -X: tmux-size                       # Horizontal offset or percentage
    -x: tmux-size                       # Floating pane width
    -Y: tmux-size                       # Vertical offset or percentage
    -y: tmux-size                       # Floating pane height
    -Z                                  # Zoom new pane
    ...command: string@(script sh)      # Shell command to execute
]

# Select or configure a pane.
export extern "tmux select-pane(selectp)" [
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
    -g                    # Print current pane style
    (
        -M                # Clear the marked pane
        | -m              # Set the marked pane
    )?
    -P: tmux-style        # Set pane style
    -T: tmux-format       # Set the pane title
    -t: tmux-target-pane  # Pane to select
    -Z                    # Keep the window zoomed
]

# Select the previously active pane.
export extern "tmux last-pane(lastp)" [
    (
        -d                  # Disable input to the pane
        | -e                # Enable input to the pane
    )?
    -t: tmux-target-window  # Window
    -Z                      # Keep the window zoomed
]

# Resize or zoom a pane.
@options-first
export extern "tmux resize-pane(resizep)" [
    (
        -D?: int          # Resize downward, by this many lines (default 1)
        | -L?: int        # Resize left, by this many columns (default 1)
        | -R?: int        # Resize right, by this many columns (default 1)
        | -U?: int        # Resize upward, by this many lines (default 1)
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

# Destroy one or more panes.
@requires [-f] [-a]
export extern "tmux kill-pane(killp)" [
    -a                    # Kill every pane except the target
    -f: tmux-format       # Filter panes killed with -a
    -t: tmux-target-pane  # Pane to kill
]

# Swap two panes.
export extern "tmux swap-pane(swapp)" [
    (
        -D                # Swap with the next pane
        | -U              # Swap with the previous pane
    )?
    -d                    # Do not change the active pane
    -s: tmux-target-pane  # Swap this pane with the target
    -t: tmux-target-pane  # Destination pane
    -Z                    # Keep the window zoomed
]

# Join a pane into another window.
export extern "tmux join-pane(joinp)" [
    -b                    # Join left of or above the target
    -d                    # Do not make the joined pane active
    -f                    # Span the full window height or width
    (
        -h                # Join side by side
        | -v              # Join one above the other
    )?
    -l: tmux-size         # Size of the joined pane
    -p: int               # Joined pane percentage size
    -s: tmux-target-pane  # Pane to move
    -t: tmux-target-pane  # Pane to join next to
]

# Move a pane (like join-pane), or move a floating pane.
export extern "tmux move-pane(movep)" [
    -b                                # Move left of or above the target
    (
        -D?: int                      # Move the floating pane down, by this many lines (default 1)
        | -L?: int                    # Move the floating pane left, by this many columns (default 1)
        | -R?: int                    # Move the floating pane right, by this many columns (default 1)
        | -U?: int                    # Move the floating pane up, by this many lines (default 1)
    )?
    -d                                # Do not make the moved pane active
    -f                                # Span the full window height or width
    (
        -h                            # Side by side
        | -v                          # One above the other
    )?
    -l: tmux-size                     # Size of the moved pane
    -M                                # Move the floating pane with the mouse
    -P: string@$tmux_float_positions  # Move the floating pane to this position
    -s: tmux-target-pane              # Pane to move
    -t: tmux-target-pane              # Pane to move next to
    -X: tmux-size                     # Move the floating pane to this column
    -Y: tmux-size                     # Move the floating pane to this line
    -z: int                           # Move the floating pane to this z-index (0 is the front)
]

# Break a pane into a new window or make it floating.
export extern "tmux break-pane(breakp)" [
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
    -W                      # Lift pane into floating layout
    -X: tmux-size           # Floating horizontal offset
    -x: tmux-size           # Floating pane width
    -Y: tmux-size           # Floating vertical offset
    -y: tmux-size           # Floating pane height
]

# List panes on the server, in a session, or in a window.
export extern "tmux list-panes(lsp)" [
    (
        -a                                                  # List every pane of the server
        | -s                                                # List every pane of the target session
    )?
    -F: tmux-format                                         # Output format
    -f: tmux-format                                         # Filter: only panes for which it is true
    -O: string@[index name title size creation activity z]  # Sort order
    -r                                                      # Reverse the sort order
    -t: tmux-target-window                                  # Window (session with -s)
]

# Restart a pane's command.
@options-first
export extern "tmux respawn-pane(respawnp)" [
    -c: directory               # Start directory
    -E                          # Create empty pane without command
    -e*: tmux-env               # Set an environment variable (VAR=value)
    -k                          # Kill the running command first
    -t: tmux-target-pane        # Pane
    ...command: string@(script sh)  # Shell command to run
]

# Pipe pane input or output to a shell command.
@options-first
export extern "tmux pipe-pane(pipep)" [
    -I                    # Write the command's output to the pane
    -O                    # Send the pane's output to the command (default)
    -o                    # Only open a pipe if none is open (toggle)
    -t: tmux-target-pane  # Pane
    command?: string@(script sh)# Shell command to pipe to
]

# Capture the contents of a pane.
export extern "tmux capture-pane(capturep)" [
    (
        -a                # Use the alternate screen
        | -M              # Capture the screen of the pane's mode
    )?
    (
        -b: tmux-buffer   # Store the capture in this buffer
        | -p              # Print the capture to stdout
    )?
    -C                    # Escape non-printable characters as octal
    -E: tmux-line         # End line (`-` for the end of the visible content)
    -e                    # Include text and background attributes
    -F                    # Prepend line flags column
    -H                    # Capture hyperlinks only
    -I                    # Prepend line history timestamp
    -J                    # Join wrapped lines and keep trailing spaces
    -L                    # Prepend line numbers
    -N                    # Preserve trailing spaces at line ends
    -P                    # Capture only an incomplete escape sequence
    -q                    # No error if the alternate screen is absent
    -R                    # Dump internal grid diagnostics
    -S: tmux-line         # Start line (negative is history, `-` for the start)
    -T                    # Ignore trailing positions without characters
    -t: tmux-target-pane  # Pane
]

# Clear a pane's scrollback history.
export extern "tmux clear-history(clearhist)" [
    -H                    # Also remove hyperlinks
    -t: tmux-target-pane  # Pane
]

# Send keys to a pane or client.
export extern "tmux send-keys(send)" [
    -c: tmux-target-client  # Client (with -K)
    -F                      # Expand formats in the arguments
    (
        -H                  # Keys are hexadecimal character codes
        | -l                # Send the keys literally (no key-name lookup)
    )?
    -K                      # Treat keys as key presses from a client
    -M                      # Pass through a mouse event
    -N: int                 # Repeat count
    -R                      # Reset the terminal state
    -t: tmux-target-pane    # Pane
    ...keys: tmux-key       # Keys or, with -X, copy-mode commands
]

# Send a copy-mode command to a pane.
export extern "tmux send-keys(send)" [
    -c: tmux-target-client  # Client (with -K)
    -F                      # Expand formats in the arguments
    -N: int                 # Repeat count
    -t: tmux-target-pane    # Pane
    -X                      # Send a copy-mode command
]

# Copy-mode command and flags when `send-keys -X` is active.
export extern "tmux send-keys -X" [
    -C                                         # Do not update system clipboard
    -e                                         # Exit copy mode at bottom
    -o                                         # Jump to command output line
    -P                                         # Do not store in paste buffer
    command?: string@$tmux_copy_mode_commands  # Copy-mode command
    ...args: string                            # Copy-mode command arguments
]

# Send the prefix key to a pane.
export extern "tmux send-prefix" [
    -2                    # Send the secondary prefix key
    -t: tmux-target-pane  # Pane
]

# Enter copy mode in a pane.
export extern "tmux copy-mode" [
    -d                    # Scroll one page down
    -e                    # Leave copy mode when scrolling to the bottom
    -H                    # Hide the position indicator
    -k                    # Kill pane when mode exits
    -M                    # Begin a mouse drag
    -q                    # Cancel copy mode and any other modes
    -S                    # Scroll with mouse drag event
    -s: tmux-target-pane  # Copy from this pane
    -t: tmux-target-pane  # Pane
    -u                    # Scroll one page up
]

# Display a large clock in a pane.
export extern "tmux clock-mode" [
    -t: tmux-target-pane  # Pane
]

# Display visible pane indicators.
@options-first
export extern "tmux display-panes(displayp)" [
    -d: int                                       # Time to show the numbers (ms)
    -k                                            # Kill pane when mode exits
    -N                                            # Do not close on a key press
    -s: tmux-target-window                        # Source window to display
    -t: tmux-target-pane                          # Pane
    -Z                                            # Start mode unzoomed
    template?: string@(argv-of tmux --split " ")  # Command to run for the chosen pane (%% is the pane)
]

# ------------------------------------------------------------------ modes and menus

# Browse sessions, windows, and panes interactively.
@options-first
export extern "tmux choose-tree(choose-session choose-window)" [
    -F: tmux-format                               # Format of each line
    -f: tmux-format                               # Filter: only items for which it is true
    -G                                            # Include all sessions in groups
    -h                                            # Hide pane containing mode
    -K: tmux-format                               # Format of each shortcut key
    -k                                            # Kill pane when mode exits
    -N*                                           # Start without the preview (twice: a larger one)
    -O: string@[index name activity z]            # Sort order
    -r                                            # Reverse the sort order
    (
        -s                                        # Start with sessions collapsed
        | -w                                      # Start with windows collapsed
    )?
    -t: tmux-target-pane                          # Pane
    -y                                            # Disable confirmation prompts
    -Z                                            # Zoom the pane
    template?: string@(argv-of tmux --split " ")  # Command to run for the chosen item (%% is the target)
]

# Choose a client interactively.
@options-first
export extern "tmux choose-client" [
    -F: tmux-format                               # Format of each line
    -f: tmux-format                               # Filter
    -h                                            # Hide pane containing mode
    -i                                            # Show info instead of preview
    -K: tmux-format                               # Format of each shortcut key
    -k                                            # Kill pane when mode exits
    -N*                                           # Start without the preview (twice: a larger one)
    -O: string@[name size creation activity]      # Sort order
    -r                                            # Reverse the sort order
    -t: tmux-target-pane                          # Pane
    -y                                            # Disable confirmation prompts
    -Z                                            # Zoom the pane
    template?: string@(argv-of tmux --split " ")  # Command to run for the chosen client
]

# Choose a paste buffer interactively.
@options-first
export extern "tmux choose-buffer" [
    -F: tmux-format                               # Format of each line
    -f: tmux-format                               # Filter
    -K: tmux-format                               # Format of each shortcut key
    -k                                            # Kill pane when mode exits
    -N*                                           # Start without the preview (twice: a larger one)
    -O: string@[name size creation]               # Sort order
    -r                                            # Reverse the sort order
    -t: tmux-target-pane                          # Pane
    -y                                            # Disable confirmation prompts
    -Z                                            # Zoom the pane
    template?: string@(argv-of tmux --split " ")  # Command to run for the chosen buffer
]

# Browse and edit options and key bindings interactively.
export extern "tmux customize-mode" [
    -F: tmux-format       # Format of each line
    -f: tmux-format       # Filter
    -k                    # Kill pane when mode exits
    -N*                   # Start without the preview (twice: a larger one)
    -t: tmux-target-pane  # Pane
    -y                    # Disable confirmation prompts
    -Z                    # Zoom the pane
]

# Choose a session or window with fuzzy filtering.
@options-first
export extern "tmux switch-mode" [
    -F: tmux-format                              # Item display format
    -k                                           # Kill pane when mode exits
    (
        -s                                       # List sessions
        | -w                                     # List windows
    )?
    -t: tmux-target-pane                         # Target pane
    -Z                                           # Zoom mode pane
    command?: string@(argv-of tmux --split " ")  # Command run on selection
]

# Display a message or expand a format string.
@options-first
export extern "tmux display-message(display)" [
    -a                      # List every format variable and its value
    -C                      # Do not freeze panes while the message shows
    -c: tmux-target-client  # Client
    -d: int                 # How long to show the message (ms)
    -F: tmux-format         # Format string to expand
    -I                      # Forward stdin to the target pane
    -j                      # Parse and print message as JSON
    -l                      # Print the message literally (no format expansion)
    -N                      # Ignore key presses; close only after the delay
    -p                      # Print to stdout instead of the status line
    -t: tmux-target-pane    # Pane the formats refer to
    -v                      # Show how the format is parsed
    message?: tmux-format   # Message or format, e.g. '#{pane_current_path}'
]

# Display a popup box running a shell command.
@options-first
export extern "tmux display-popup(popup)" [
    (
        -B                               # Do not draw a border
        | -b: string@$tmux_border_lines  # Border line style
    )?
    -C                                   # Close any popup on the client
    -c: tmux-target-client               # Client
    -d: directory                        # Start directory
    -E*                                  # Close when the command exits (-EE: only on success)
    -e*: tmux-env                        # Set an environment variable (VAR=value)
    -h: tmux-size                        # Height
    -k                                   # Any key dismisses the popup
    -N                                   # Ignore earlier -E, -EE and -k
    -S: tmux-style                       # Border style
    -s: tmux-style                       # Popup style
    -T: tmux-format                      # Title
    -t: tmux-target-pane                 # Pane the formats refer to
    -w: tmux-size                        # Width
    -x: tmux-popup-x                     # Horizontal position (or a number)
    -y: tmux-popup-y                     # Vertical position (or a number)
    ...command: string@(script sh)       # Shell command to run in the popup
]

# Display an interactive menu.
@options-first
export extern "tmux display-menu(menu)" [
    -b: string@$tmux_border_lines  # Border style
    -C: string                     # Starting choice index or `-`
    -c: tmux-target-client         # Client
    -H: tmux-style                 # Style of the selected item
    -M                             # Use the mouse to select
    -O                             # Keep the menu open when the mouse button is released
    -S: tmux-style                 # Border style
    -s: tmux-style                 # Menu style
    -T: tmux-format                # Title
    -t: tmux-target-pane           # Pane the formats refer to
    -x: tmux-popup-x               # Horizontal position (or a number)
    -y: tmux-popup-y               # Vertical position (or a number)
    ...items: string               # name key command, repeated
]

# Open the interactive command prompt in a client.
@options-first
export extern "tmux command-prompt" [
    (
        -1                                        # Accept only one key
        | -e                                      # Backspace cancels empty prompt
        | -i                                      # Run the template on every key change
        | -k                                      # Like -1, with the key press as a key name
        | -N                                      # Accept only numeric input
    )?
    -b                                            # Do not block
    -C                                            # Keep updating panes while open
    -F                                            # Expand the template as a format
    -I: string                                    # Initial text of each prompt, comma-separated
    -l                                            # Do not split -I/-p on commas
    -P                                            # Open prompt inside pane
    -p: string                                    # Prompts, comma-separated
    -T: string@$tmux_prompt_types                 # Prompt type
    -t: tmux-target-client                        # Client
    template?: string@(argv-of tmux --split " ")  # Command to run (%% is the input)
]

# Ask for confirmation before running a tmux command.
@options-first
export extern "tmux confirm-before(confirm)" [
    -b                                          # Do not block
    -c: string                                  # Default answer key
    -p: string                                  # Prompt
    -t: tmux-target-client                      # Client
    -y                                          # Enter means yes
    command: string@(argv-of tmux --split " ")  # tmux command to run
]

# ---------------------------------------------------------------- options and keys

# Set or toggle a server, session, window, or pane option.
@options-first
export extern "tmux set-option(set)" [
    -a                                       # Append to a string or array option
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

# Unset a server, session, window, or pane option.
@options-first
export extern "tmux set-option(set)" [
    -g                                  # Global option
    (
        -p                              # Pane option
        | -s                            # Server option
        | -w                            # Window option
    )?
    -q                                  # No error for unknown or ambiguous options
    -t: tmux-target-pane                # Session, window or pane
    (
        -U                              # Unset a window option and its panes' options
        | -u                            # Unset the option
    )
    option: string@tmux-options.option  # Option
]

# Set or toggle a window option.
@options-first
export extern "tmux set-window-option(setw)" [
    -a                                         # Append to a string or array option
    -F                                         # Expand formats in the value
    -g                                         # Global option
    -o                                         # Do not overwrite an option that is already set
    -q                                         # No error for unknown or ambiguous options
    -t: tmux-target-window                     # Window
    option: string@tmux-window-options.option  # Option
    value?: string@tmux-option-values.value    # Value
]

# Unset a window option.
@options-first
export extern "tmux set-window-option(setw)" [
    -g                                         # Global option
    -q                                         # No error for unknown or ambiguous options
    -t: tmux-target-window                     # Window
    -u                                         # Unset the option
    option: string@tmux-window-options.option  # Option
]

# Show server, session, window, or pane options.
@options-first
export extern "tmux show-options(show)" [
    -A                                   # Include options inherited from a parent
    -F: tmux-format                      # Line output format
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
@options-first
export extern "tmux show-window-options(showw)" [
    -F: tmux-format                             # Line output format
    -g                                          # Global options
    -t: tmux-target-window                      # Window
    -v                                          # Show only the value
    option?: string@tmux-window-options.option  # Show only this option
]

# Set, run, or emit a hook.
@options-first
export extern "tmux set-hook" [
    (
        -a                                       # Append to the hook
        | -E                                     # Emit named user event
        | -R                                     # Run the hook now
    )?
    -B: tmux-subscription                        # Monitor format subscription
    -g                                           # Global hook
    (
        -p                                       # Pane hook
        | -w                                     # Window hook
    )?
    -T                                           # Run -B hook only when true
    -t: tmux-target-pane                         # Session, window or pane
    hook?: tmux-hook                             # Hook
    command?: string@(argv-of tmux --split " ")  # tmux command to run
]

# Unset a hook.
@options-first
export extern "tmux set-hook" [
    -B: tmux-subscription  # Monitor subscription to unset
    -g                     # Global hook
    (
        -p                 # Pane hook
        | -w               # Window hook
    )?
    -t: tmux-target-pane   # Session, window or pane
    -u                     # Unset the hook
    hook?: tmux-hook       # Hook
]

# Show configured hooks.
@options-first
export extern "tmux show-hooks" [
    -B                    # Show monitor subscriptions from -B
    -F: tmux-format       # Line output format
    -g                    # Global hooks
    (
        -p                # Pane hooks
        | -w              # Window hooks
    )?
    -t: tmux-target-pane  # Session, window or pane
    hook?: tmux-hook      # Show only this hook
]

# Set an environment variable.
@options-first
export extern "tmux set-environment(setenv)" [
    -F                                      # Expand formats in the value
    -g                                      # Global environment
    -h                                      # Hidden: only used by new processes, not shown
    -t: tmux-target-session                 # Session
    variable: string@tmux-environment.name  # Environment variable name
    value: string                           # Value
]

# Unset or remove an environment variable.
@options-first
export extern "tmux set-environment(setenv)" [
    -g                                      # Global environment
    -h                                      # Hidden: only used by new processes, not shown
    (
        -r                                  # Mark the variable for removal from new processes
        | -u                                # Unset the variable
    )
    -t: tmux-target-session                 # Session
    variable: string@tmux-environment.name  # Environment variable name
]

# Show environment variables.
@options-first
export extern "tmux show-environment(showenv)" [
    -g                                       # Global environment
    -h                                       # Include hidden variables
    -s                                       # Print as sh(1) commands
    -t: tmux-target-session                  # Session
    variable?: string@tmux-environment.name  # Specific variable name
]

# Bind a key to a tmux command with unquoted arguments.
@options-first
export extern "tmux bind-key(bind)" [
    -N: string                              # Note shown by list-keys -N
    (
        -n                                  # Bind in the root table (no prefix; -T root)
        | -T: string@tmux-key-tables.table  # Bind in this key table
    )?
    -r                                      # The key may repeat
    key: tmux-key                           # Key, e.g. C-a, M-Left, F1
    ...command: string@(argv-of tmux)       # tmux command and arguments
]

# Bind a key to a single quoted tmux command string.
@options-first
export extern "tmux bind-key(bind)" [
    -N: string                                  # Note shown by list-keys -N
    (
        -n                                      # Bind in the root table (no prefix; -T root)
        | -T: string@tmux-key-tables.table      # Bind in this key table
    )?
    -r                                          # The key may repeat
    key: tmux-key                               # Key, e.g. C-a, M-Left, F1
    command: string@(argv-of tmux --split " ")  # Quoted tmux command string
]

# Remove one or all key bindings.
@options-first
export extern "tmux unbind-key(unbind)" [
    -a                                      # Remove every binding of the table
    (
        -n                                  # The root table (-T root)
        | -T: string@tmux-key-tables.table  # Unbind in this key table
    )?
    -q                                      # No error for missing bindings
    key?: tmux-key                          # Key
]

# List key bindings.
@options-first
export extern "tmux list-keys(lsk)" [
    -1                                    # List only the first matching key
    -a                                    # With -N, include keys without notes
    -F: tmux-format                       # Line output format
    -N                                    # List only keys with notes
    -O: string@[key index modifier name]  # Sort order
    -P: string                            # Prefix of each -N line
    -r                                    # Reverse sort order
    -T: string@tmux-key-tables.table      # Table
    key?: tmux-key                        # Only this key
]

# List tmux commands and their syntax.
@options-first
export extern "tmux list-commands(lscm)" [
    -F: tmux-format                         # Output format
    command?: string@tmux-commands.command  # Only this command
]

# Load and execute commands from configuration files.
@options-first
export extern "tmux source-file(source)" [
    -F                    # Expand formats in the paths
    -n                    # Parse only; do not run the commands
    -q                    # No error for missing files
    -t: tmux-target-pane  # Target for format expansion
    -v                    # Show the parsed commands
    ...paths: path        # Files (globs allowed)
]

# --------------------------------------------------------------------------- buffers

# Print the contents of a paste buffer.
export extern "tmux show-buffer(showb)" [
    -b: tmux-buffer  # Buffer
]

# Paste a buffer into a pane.
export extern "tmux paste-buffer(pasteb)" [
    -b: tmux-buffer       # Buffer
    -d                    # Delete the buffer after pasting
    -p                    # Bracketed paste if the application asked for it
    (
        -r                # Do not replace LF with CR
        | -s: string      # Separator replacing line endings
    )?
    -S                    # Do not pass control characters (except \n)
    -t: tmux-target-pane  # Pane
]

# List global paste buffers.
export extern "tmux list-buffers(lsb)" [
    -F: tmux-format                  # Output format
    -f: tmux-format                  # Filter: only buffers for which it is true
    -O: string@[name size creation]  # Sort order
    -r                               # Reverse the sort order
]

# Delete a paste buffer.
export extern "tmux delete-buffer(deleteb)" [
    -b: tmux-buffer  # Buffer
]

# Create, rename, or modify a paste buffer.
@options-first
export extern "tmux set-buffer(setb)" [
    -a                      # Append to the buffer
    -b: tmux-buffer         # Buffer
    -n: string              # Rename the buffer
    -t: tmux-target-client  # Client (with -w)
    -w                      # Also send to the clipboard with OSC 52
    data?: string           # Content
]

# Save a paste buffer to a file.
@options-first
export extern "tmux save-buffer(saveb)" [
    -a               # Append to the file
    -b: tmux-buffer  # Buffer
    path: path       # File (`-` for stdout)
]

# Load a paste buffer from a file.
@options-first
export extern "tmux load-buffer(loadb)" [
    -b: tmux-buffer         # Name of the buffer
    -t: tmux-target-client  # Client (with -w)
    -w                      # Also send to the clipboard with OSC 52
    path: path              # File (`-` for stdin)
]

# ----------------------------------------------------------------- server and shell

# Stop the tmux server and all sessions.
export extern "tmux kill-server" []

# Start the tmux server without creating a session.
export extern "tmux start-server(start)" []

# List clients attached to the server.
export extern "tmux list-clients(lsc)" [
    -F: tmux-format                           # Output format
    -f: tmux-format                           # Filter: only clients for which it is true
    -O: string@[name size creation activity]  # Sort order
    -r                                        # Reverse the sort order
    -t: tmux-target-session                   # Only clients of this session
]

# Show server message log, jobs, or terminal info.
export extern "tmux show-messages(showmsgs info server-info)" [
    -J                      # Show job information
    -T                      # Show terminal information
    -t: tmux-target-client  # Client
]

# Show interactive prompt history.
export extern "tmux show-prompt-history(showphist)" [
    -T: string@$tmux_prompt_types  # Prompt type
]

# Clear interactive prompt history.
export extern "tmux clear-prompt-history(clearphist)" [
    -T: string@$tmux_prompt_types  # Prompt type
]

# Manage user access permissions on the server.
@options-first
export extern "tmux server-access" [
    (
        -a               # Allow the user access
        | -d             # Deny the user access
        | -l             # List the users with access
    )?
    (
        -r               # Read-only access
        | -w             # Write access
    )?
    user?: string@users  # User
]

# Manage group access permissions on the server.
export extern "tmux server-access" [
    (
        -a    # Allow the user access
        | -d  # Deny the user access
        | -l  # List the users with access
    )?
    -g        # Apply permission to group
    (
        -r    # Read-only access
        | -w  # Write access
    )?
]

# Group target when `server-access -g` is active.
export extern "tmux server-access -g" [
    group?: string@groups  # Target group name
]

# Run a shell command in the background without creating a window.
@options-first
export extern "tmux run-shell(run)" [
    -b                            # Run in the background
    -c: directory                 # Start directory
    -d: number                    # Delay in seconds before running
    -E                            # Redirect stderr to stdout
    -t: tmux-target-pane          # Pane for the output
    command?: string@(script sh)  # Shell command
    ...args: string               # Arguments exposed as #{1}, #{2}...
]

# Run a tmux command directly via run-shell -C.
export extern "tmux run-shell(run)" [
    -b                    # Run in the background
    -C                    # Run a tmux command instead of a shell command
    -c: directory         # Start directory
    -d: number            # Delay in seconds before running
    -E                    # Redirect stderr to stdout
    -t: tmux-target-pane  # Pane for the output
]

# Delegated tmux command when `run-shell -C` is active.
export extern "tmux run-shell -C" [
    command?: string@(argv-of tmux --split " ")  # tmux command to execute
    ...args: string                              # Extra arguments
]

# Run a tmux command conditionally based on a shell command exit status.
@options-first
export extern "tmux if-shell(if)" [
    -b                                          # Run the shell command in the background
    -t: tmux-target-pane                        # Pane the formats refer to
    condition: string@(script sh)               # Shell command or (with -F) format
    command: string@(argv-of tmux --split " ")  # tmux command to run if it succeeds
    else?: string@(argv-of tmux --split " ")    # tmux command to run otherwise
]

# Run a tmux command conditionally based on a format expression.
export extern "tmux if-shell(if)" [
    -b                    # Run the shell command in the background
    -F                    # The condition is a format, not a shell command
    -t: tmux-target-pane  # Pane the formats refer to
]

# Format condition and tmux commands when `if-shell -F` is active.
export extern "tmux if-shell -F" [
    condition: tmux-format                      # Format condition expression
    command: string@(argv-of tmux --split " ")  # tmux command when true
    else?: string@(argv-of tmux --split " ")    # tmux command when false
]

# Wait for, signal, lock, or list a named synchronization channel.
@options-first
export extern "tmux wait-for(wait)" [
    (
        -L                        # Lock the channel
        | -l                      # List waiting clients on channel
        | -S                      # Signal (wake) the channel
        | -U                      # Unlock the channel
        | -w: tmux-target-client  # Wake specific waiting client
    )?
    channel: string               # Channel name
]

# Wait for, list, or wake a tmux hook or user event.
export extern "tmux wait-for(wait)" [
    -E                            # Wait on named hook or @event
    (
        -l                        # List clients waiting on event
        | -w: tmux-target-client  # Wake specific client on event
    )?
]

# Hook event arguments when `wait-for -E` is active.
export extern "tmux wait-for -E" [
    -F: tmux-format   # Filter format required to wake
    -v                # Print event payload key-values
    event: tmux-hook  # Hook or @event name
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
