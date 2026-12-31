# Completions for aerc, written in the completion language.
#
# aerc (https://git.sr.ht/~rjarry/aerc / https://github.com/rjarry/aerc) is a terminal email
# client using `go-opt/v2` (`@options-first`). Accounts complete from `[Section]` headers in
# `accounts.conf` (honoring `-A`/`--accounts-conf` or `$XDG_CONFIG_HOME/aerc/accounts.conf`), and
# the optional command argument models `mailto:<addr>`, `mbox:<path>`, and `:<ex-command> ...`.

const AERC_EX_COMMANDS = {
    abort: "Close compose tab without sending"
    archive: "Move selected message(s) to the archive folder"
    attach: "Attach file(s) to the composed message"
    attach-key: "Attach your configured PGP public key"
    bcc: "Edit or add Bcc header recipients"
    bounce: "Re-introduce selected message(s) into the transport system"
    cc: "Edit or add Cc header recipients"
    cd: "Change aerc's current working directory"
    cf: "Change the active mail folder"
    change-tab: "Switch focus to another open tab"
    check-mail: "Check for new mail on the current account"
    choose: "Choose among flag-conditioned command alternatives"
    clear: "Clear active message list filter or search"
    close: "Close the current tab or message viewer"
    compose: "Open a new message composition tab"
    copy: "Copy selected message(s) to another folder"
    copy-link: "Copy hyperlink under cursor to clipboard"
    cp: "Alias for :copy"
    ct: "Alias for :change-tab"
    delete: "Delete selected message(s)"
    delete-message: "Alias for :delete"
    detach: "Save or detach message attachment(s)"
    echo: "Print text to the status line"
    edit: "Re-open text editor in compose view"
    eml: "Preview raw RFC 5322 .eml file or piped message"
    encrypt: "Toggle PGP encryption on composed message"
    envelope: "Display message envelope headers"
    exec: "Execute external command in the background"
    export-mbox: "Export messages in folder to an mbox file"
    filter: "Filter displayed messages by search terms"
    flag: "Set flag on selected message(s)"
    fold: "Collapse message thread in thread view"
    forward: "Forward selected message"
    header: "Add or edit a header in compose view"
    help: "Open built-in manual page in a tab"
    history: "Select previously executed Ex-commands"
    import-mbox: "Import messages from an mbox file into current folder"
    invite: "Respond to calendar invitation (accept/tentative/decline)"
    mark: "Mark message(s) for batch actions"
    menu: "Pick items interactively via an external picker command"
    mkdir: "Create a new mail folder on the current account"
    modify-labels: "Add, remove, or toggle Notmuch/JMAP labels"
    move: "Move selected message(s) to another folder"
    move-tab: "Reorder the current tab"
    multipart: "Add an alternative MIME part to composed message"
    mv: "Alias for :move"
    new-account: "Launch interactive account configuration wizard"
    next: "Select next message in list"
    next-field: "Focus next header field in compose view"
    next-folder: "Select next folder in sidebar"
    next-part: "Switch to next MIME part in message viewer"
    next-result: "Jump to next search match"
    next-tab: "Switch to next tab"
    open: "Open attachment with configured handler"
    open-link: "Open URL with configured URL handler"
    patch: "Manage local git patch series tracking"
    pin-tab: "Pin current tab to the left of unpinned tabs"
    pipe: "Pipe message or part into an external shell command"
    postpone: "Save composed message to Drafts folder"
    prev: "Select previous message in list"
    prev-field: "Focus previous header field in compose view"
    prev-folder: "Select previous folder in sidebar"
    prev-part: "Switch to previous MIME part in message viewer"
    prev-result: "Jump to previous search match"
    prev-tab: "Switch to previous tab"
    prompt: "Prompt for input and append it to a command"
    pwd: "Print aerc's current working directory"
    q: "Alias for :quit"
    quit: "Exit aerc"
    read: "Mark selected message(s) as read"
    recall: "Open postponed draft message for editing"
    recover: "Recover crashed draft composition file"
    redraw: "Force full terminal screen redraw"
    reload: "Reload configuration file(s)"
    remark: "Restore previous message mark selection"
    repeat: "Repeat the last executed Ex-command"
    reply: "Reply to selected message"
    rmdir: "Remove an empty mail folder"
    save: "Save message or MIME part to disk"
    search: "Search messages in the current folder"
    select: "Select Nth message in list"
    send: "Send composed message"
    send-keys: "Send keystrokes to embedded terminal tab"
    sign: "Toggle cryptographic signature on composed message"
    sort: "Sort message list by criterion"
    split: "Horizontally split message list and preview pane"
    suspend: "Suspend aerc to the parent shell"
    switch-account: "Switch focus to another configured account tab"
    term: "Open an embedded terminal tab running a command"
    toggle-headers: "Toggle full RFC 5322 headers in message viewer"
    toggle-key-passthrough: "Toggle raw key passthrough mode"
    toggle-sidebar: "Show or hide the folder sidebar"
    toggle-thread-context: "Toggle full thread context alongside filtered results"
    toggle-threads: "Toggle threaded message grouping"
    unfold: "Expand collapsed message thread"
    unflag: "Unset flag on selected message(s)"
    unmark: "Clear message mark selection"
    unread: "Mark selected message(s) as unread"
    unsubscribe: "Act on List-Unsubscribe header of selected message"
    version: "Display running aerc version in status bar"
    view: "Open selected message in viewer tab"
    vsplit: "Vertically split message list and preview pane"
    z: "Change directory via zoxide integration"
}

# Resolve candidate `accounts.conf` files from `-A`/`--accounts-conf` or XDG defaults.
def aerc-accounts-conf-files [explicit_conf: any]: nothing -> list<string> {
    let explicit = if $explicit_conf == null {
        ""
    } else if (($explicit_conf | describe) | str starts-with "list") {
        if ($explicit_conf | is-empty) { "" } else { $explicit_conf | last | into string }
    } else {
        $explicit_conf | into string
    }
    if $explicit != "" {
        let p = ($explicit | path expand)
        return (if ($p | path exists) { [$p] } else { [] })
    }
    let xdg_base = if ($env.XDG_CONFIG_HOME? | default "") != "" {
        $env.XDG_CONFIG_HOME
    } else {
        $nu.home-dir | path join ".config"
    }
    [
        ($xdg_base | path join "aerc" "accounts.conf")
        ($nu.home-dir | path join ".config" "aerc" "accounts.conf")
        ($nu.home-dir | path join "Library" "Preferences" "aerc" "accounts.conf")
    ]
    | uniq
    | where {|p| $p | path exists }
}

# Parse `[Account]` INI sections from `accounts.conf` without exposing credentials in URLs.
def aerc-accounts [--accounts-conf: any]: nothing -> table<name: string, description: string> {
    aerc-accounts-conf-files $accounts_conf
    | each {|file|
        try {
            mut sections = []
            mut cur_name = ""
            mut cur_from = ""
            mut cur_backend = ""
            for raw_line in (open --raw $file | lines) {
                let line = ($raw_line | str trim)
                if ($line == "") or ($line | str starts-with "#") or ($line | str starts-with ";") {
                    continue
                }
                if ($line | str starts-with "[") and ($line | str ends-with "]") {
                    if $cur_name != "" {
                        $sections = ($sections | append {name: $cur_name, from: $cur_from, backend: $cur_backend})
                    }
                    $cur_name = ($line | str substring 1..<-1 | str trim)
                    $cur_from = ""
                    $cur_backend = ""
                } else if ($cur_name != "") and ($line | str contains "=") {
                    let parts = ($line | split row -n 2 "=")
                    let key = ($parts.0 | str trim)
                    let val = ($parts.1 | str trim)
                    if $key == "from" {
                        $cur_from = $val
                    } else if $key == "source" {
                        let scheme = if ($val | str contains "://") {
                            ($val | split row -n 2 "://").0
                        } else {
                            $val
                        }
                        $cur_backend = $scheme
                    }
                }
            }
            if $cur_name != "" {
                $sections = ($sections | append {name: $cur_name, from: $cur_from, backend: $cur_backend})
            }
            $sections | each {|s|
                let parts = (
                    [(if $s.from != "" { $s.from } else { null }) (if $s.backend != "" { $"[($s.backend)]" } else { null })]
                    | compact
                )
                let desc = if ($parts | is-empty) { "aerc account" } else { $parts | str join " " }
                {name: $s.name, description: $desc}
            }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

type aerc-target = ["mailto:" (address: text)?] | ["mbox:" file: path] | [":" (cmd: string@$AERC_EX_COMMANDS | string)?]

# Terminal email client with account filtering and IPC URI/Ex-command dispatch
@options-first
export extern aerc [
    --help(-h) # Show command-line usage and exit
    --version(-v) # Print installed aerc version and exit
    --account(-a)*: list<string@aerc-accounts.name | string> # Load only the specified comma-separated account(s), in order
    --aerc-conf(-C): path # Override path to main aerc.conf configuration file
    --accounts-conf(-A): path # Override path to accounts.conf file
    --binds-conf(-B): path # Override path to binds.conf keybindings file
    --no-ipc(-I) # Run mailto:, mbox:, or :command locally instead of via IPC
    target?: aerc-target # Optional mailto:<address>, mbox:<path>, or :<ex-command>
    ...args: string # Arguments forwarded to an initial :<ex-command>
]
