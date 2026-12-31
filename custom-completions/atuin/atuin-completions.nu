# Completions for atuin, the shell history database, in the completion language.

const atuin_filter_modes = {
    global: "Include command history across all hosts, sessions, and directories",
    host: "Filter history to commands executed on the current host",
    session: "Filter history to commands executed in the current shell session",
    "session-preload": "Include current session commands preloaded with global history",
    directory: "Filter history to commands executed in the current working directory",
    workspace: "Filter history to commands executed inside the current VCS workspace",
}

const atuin_search_modes = {
    prefix: "Match commands starting with the query string",
    "full-text": "Match commands containing substrings in full-text order",
    fulltext: "Alias for full-text substring matching",
    fuzzy: "Fuzzy match characters across commands",
    skim: "Skim ranking fuzzy match algorithm",
    "daemon-fuzzy": "Background daemon-indexed fuzzy search",
}

const atuin_keymap_modes = {
    auto: "Automatically mirror the calling shell's active keymap (default)",
    emacs: "Emacs-style keybindings",
    "vim-normal": "Vim modal keybindings starting in normal mode",
    "vim-insert": "Vim modal keybindings starting in insert mode",
}

const atuin_json_styles = {
    json: "Serialize matching entries as a single JSON array",
    ndjson: "Serialize matching entries as newline-delimited JSON objects",
}

const atuin_output_styles = {
    auto: "Pretty output on a terminal unless NO_COLOR is set, plain otherwise (default)",
    plain: "Plain uncolored text output",
    pretty: "Colored terminal output with matched excerpts",
    json: "JSON array output",
    ndjson: "Newline-delimited JSON output",
}

const atuin_workspace_styles = {
    plain: "Human-readable workspace organization summary (default)",
    json: "Machine-readable JSON object",
}

const atuin_init_shells = {
    zsh: "Z shell integration script",
    bash: "Bourne Again SHell integration script",
    fish: "Friendly Interactive Shell integration script",
    nu: "Nushell integration script",
    xonsh: "Xonsh shell integration script",
    powershell: "PowerShell integration script",
}

const atuin_hookable_shells = {
    zsh: "Hook ~/.zshrc",
    bash: "Hook ~/.bashrc / ~/.bash_profile",
    fish: "Hook ~/.config/fish/config.fish",
    powershell: "Hook PowerShell $PROFILE",
}

const atuin_gen_shells = {
    bash: "Bourne Again SHell completions",
    elvish: "Elvish shell completions",
    fish: "Friendly Interactive Shell completions",
    nushell: "Nushell completions",
    powershell: "PowerShell completions",
    zsh: "Z shell completions",
}

const atuin_author_kinds = {
    user: "Command entered directly by a human user",
    agent: "Command executed by an AI coding agent",
}

const atuin_dotfiles_sort = {
    name: "Sort entries alphabetically by name (default)",
    value: "Sort entries alphabetically by value",
}

const atuin_config_types = {
    auto: "Infer TOML value type automatically (default)",
    string: "Store value explicitly as a TOML string",
    boolean: "Parse and store value as a TOML boolean",
    integer: "Parse and store value as a TOML integer",
    float: "Parse and store value as a TOML float",
}

const atuin_config_features = {
    daemon: "Background search and history daemon (moved to `atuin setup`)",
    "output-capture": "PTY command output capture (moved to `atuin setup`)",
    threads: "Coding agent thread capture (moved to `atuin setup`)",
    "ai-sessions": "Alias for threads capture (moved to `atuin setup`)",
}

const atuin_store_tags = {
    history: "Encrypted shell command history records",
    scripts: "Encrypted executable Atuin scripts",
    kv: "Encrypted key-value store records",
    "dotfiles-alias": "Legacy synced shell aliases",
    "dotfiles-var": "Legacy synced shell and environment variables",
    "ai-session": "Captured AI coding agent session threads",
}

const atuin_rebuild_tags = {
    history: "Rebuild local SQLite history database from encrypted record store",
    scripts: "Rebuild local scripts database from encrypted record store",
    threads: "Rebuild daemon AI threads sidecar index from encrypted record store",
    "ai-session": "Alias for rebuilding the AI threads sidecar index",
}

const atuin_wrapped_modes = {
    auto: "Play GPU shader film on proven terminals, falling back to TUI (default)",
    gfx: "Require GPU shader film on any capable terminal",
    tui: "Play the terminal cell TUI version of Wrapped",
}

const atuin_wrapped_demos = {
    typical: "Balanced developer working office hours",
    "agent-heavy": "Late-night agent wrangler profile",
    artisan: "Hand-typing early riser profile",
    ancient: "Veteran developer with classic Unix tools",
    toddler: "Newcomer using bleeding-edge tools around the clock",
    insomniac: "Twenty-hours-a-day mixed manners profile",
    tie: "Equal user and agent command counts",
    solo: "Developer with zero agent commands or threads",
}

const atuin_setup_sync = {
    cloud: "Sync encrypted records with Atuin Cloud / Atuin Hub",
    off: "Keep all history and records strictly local",
}

const atuin_setup_sync_modes = {
    full: "Upload and download encrypted records bidirectionally",
    upload: "Upload local encrypted records without downloading",
    download: "Download remote encrypted records without uploading",
    off: "Disable record synchronization",
}

const atuin_upload_threads = {
    all: "Upload all captured coding agent threads",
    workspaces: "Upload only threads started inside a configured workspace",
    off: "Do not upload coding agent threads",
}

const atuin_subcommands = {
    search: "Interactive and non-interactive shell history search",
    output: "Search captured command stdout/stderr output",
    stats: "Compute statistics over your command history",
    sync: "Sync encrypted history and records with the configured sync server",
    login: "Log in to an Atuin sync account",
    logout: "Log out of the active Atuin sync session",
    register: "Register a new Atuin sync account",
    key: "Print your Atuin encryption key mnemonic or base64 key",
    status: "Display local and remote sync status",
    account: "Manage your Atuin sync account",
    history: "Record, list, tail, prune, or deduplicate shell history",
    setup: "Configure shell hooks, agent integrations, daemon, and sync",
    init: "Print shell integration startup code",
    import: "Import command history from shell history files",
    doctor: "Run diagnostics on your Atuin environment and configuration",
    update: "Self-update a standalone Atuin installation",
    kv: "Get, set, list, or delete synced key-value pairs",
    store: "Inspect, verify, rekey, compact, push, pull, or rebuild the record store",
    dotfiles: "List legacy synced shell aliases and variables",
    scripts: "Create, run, edit, and manage synced Atuin scripts",
    hook: "Process coding agent lifecycle hook events from stdin",
    threads: "Search, inspect, and resume captured coding agent threads",
    hub: "Manage thread sharing permissions on Atuin Hub",
    resume: "Pick a captured coding agent thread and resume it",
    mcp: "Run Atuin's Model Context Protocol (MCP) server over stdio",
    wrapped: "Play your annual Atuin Wrapped terminal film or summary card",
    "default-config": "Print the example default config.toml to stdout",
    config: "Get, set, check, or print values in config.toml",
    workspace: "Initialize or inspect project .atuin.lua workspace sharing",
    info: "Print Atuin config paths, environment variables, version, and host ID",
    daemon: "Manage the background Atuin gRPC daemon",
    contributors: "List Atuin open-source contributors",
    "gen-completions": "Generate shell completion scripts for atuin",
    uuid: "Generate a UUIDv7 session identifier",
    server: "Run the external atuin-server plugin",
    help: "Print help for atuin or a subcommand",
}

# Open provider of coding agent harnesses recognized by `atuin setup` and `atuin hook`.
@refresh once
def atuin-agents []: nothing -> table<value: string, description: string> {
    [
        {value: "amp", description: "Sourcegraph Amp coding agent"}
        {value: "antigravity", description: "Google Antigravity CLI agent"}
        {value: "claude-code", description: "Anthropic Claude Code CLI agent"}
        {value: "codex", description: "OpenAI Codex CLI agent"}
        {value: "grok", description: "xAI Grok Build coding agent"}
        {value: "hermes", description: "Hermes coding agent"}
        {value: "kiro", description: "AWS Kiro coding agent"}
        {value: "opencode", description: "OpenCode CLI coding agent"}
        {value: "pi", description: "Pi coding agent"}
    ]
}

# Open provider of period keywords and date expressions accepted by `atuin stats`.
@refresh once
def atuin-stat-periods []: nothing -> table<value: string, description: string> {
    [
        {value: "all", description: "Compute statistics across all recorded history (default)"}
        {value: "today", description: "Commands executed since the start of today"}
        {value: "week", description: "Commands executed over the past 7 days"}
        {value: "month", description: "Commands executed over the past 31 days"}
        {value: "year", description: "Commands executed over the past 365 days"}
    ]
}

# Open provider of common Atuin `config.toml` keys for `atuin config get/set/print`.
@refresh once
def atuin-config-keys []: nothing -> table<value: string, description: string> {
    [
        {value: "db_path", description: "Path to the local SQLite history database"}
        {value: "key_path", description: "Path to the local PASETO encryption key"}
        {value: "session_path", description: "Path to the sync session token file"}
        {value: "dialect", description: "Date parsing dialect (us or uk)"}
        {value: "timezone", description: "Display timezone (local, utc, or offset/IANA name)"}
        {value: "auto_sync", description: "Automatically sync history in the background"}
        {value: "update_check", description: "Check for newer Atuin releases"}
        {value: "sync_address", description: "Base URL of the Atuin sync server"}
        {value: "sync_frequency", description: "Minimum interval between automatic syncs (e.g. 10m, 1h)"}
        {value: "search_mode", description: "Default search engine mode (fuzzy, prefix, full-text, skim, daemon-fuzzy)"}
        {value: "filter_mode", description: "Default history filter scope (global, host, session, directory, workspace)"}
        {value: "filter_mode_shell_up_key_binding", description: "Filter scope when invoked via Up arrow"}
        {value: "style", description: "TUI layout style (auto, full, compact)"}
        {value: "inline_height", description: "Maximum number of TUI rows in inline mode"}
        {value: "invert", description: "Place the search bar at the top instead of the bottom"}
        {value: "show_preview", description: "Show full command preview pane"}
        {value: "show_help", description: "Show keybinding help banner in TUI"}
        {value: "show_tabs", description: "Show Search/Inspect tabs in TUI"}
        {value: "exit_mode", description: "Behavior on Esc (return-original or return-query)"}
        {value: "keymap_mode", description: "Default keymap mode (auto, emacs, vim-normal, vim-insert)"}
        {value: "workspaces", description: "Enable Git/VCS workspace filter mode"}
        {value: "enter_accept", description: "Execute selected command immediately on Enter"}
        {value: "prefers_reduced_motion", description: "Disable TUI animations"}
        {value: "no_mouse", description: "Disable mouse capture in TUI"}
        {value: "bind_ctrl_r", description: "Bind Ctrl-R during shell initialization"}
        {value: "bind_up_arrow", description: "Bind Up arrow during shell initialization"}
        {value: "bind_ai_resume", description: "Bind Ctrl-T to agent thread resume during shell initialization"}
        {value: "daemon.enabled", description: "Use the background Atuin gRPC daemon"}
        {value: "daemon.autostart", description: "Automatically launch the daemon when needed"}
        {value: "daemon.sync_frequency", description: "Daemon background sync cadence in seconds"}
        {value: "daemon.socket_path", description: "Unix domain socket path for the daemon"}
        {value: "sync.records", description: "Use v2 encrypted record store sync"}
        {value: "sync.mode", description: "Record sync direction (full, upload, download, off)"}
    ]
}

# Shared login options used by both `atuin login` and `atuin account login`.
type atuin-login-flags = (
    --username(-u): string           # Account username for headless authentication
    --password(-p): string           # Account password or '-' to read from stdin
    --key(-k): string                # Encryption key mnemonic or base64 key
    --totp-code(-t): string          # Two-factor authentication TOTP code
    --from-registration              # Internal flag indicating post-registration login
)

# Shared registration options used by both `atuin register` and `atuin account register`.
type atuin-register-flags = (
    --username(-u): string           # Desired account username
    --password(-p): string           # Account password or '-' to read from stdin
    --email(-e): string              # Account email address
)

# Magical shell history.
@global [--help]
export extern atuin [
    --help(-h)                       # Print help information
    --version(-V)                    # Print version information
]

# Interactive and non-interactive shell history search.
@at-most-one [--style --interactive]
@at-most-one [--style --human]
@at-most-one [--style --cmd-only]
@at-most-one [--style --format]
@at-most-one [--style --print0]
@at-most-one [--style --delete]
@at-most-one [--style --delete-it-all]
@example "Search shell history for a specific command" "atuin search <command>"
export extern "atuin search" [
    --cwd(-c): directory                             # Filter results to this working directory
    --exclude-cwd: directory                         # Exclude commands run in this working directory
    --exit(-e)*: int                                 # Filter results by command exit code
    --exclude-exit*: int                             # Exclude results with this command exit code
    --before(-b): string                             # Only include commands run before this date/time
    --after: string                                  # Only include commands run after this date/time
    --limit: int                                     # Maximum number of matching commands to return
    --offset: int                                    # Number of matching results to skip from the start
    --interactive(-i)                                # Open the interactive TUI search interface
    --filter-mode: string@$atuin_filter_modes        # Override history filter scope
    --search-mode: string@$atuin_search_modes        # Override search matching engine
    --shell-up-key-binding                           # Use Up-arrow keybinding filter mode semantics
    --keymap-mode: string@$atuin_keymap_modes        # Keymap mode for interactive TUI (default auto)
    --human                                          # Use human-readable duration and timestamp formatting
    --cmd-only                                       # Print only the command text without metadata
    --print0                                         # Terminate output entries with NUL bytes instead of newlines
    --delete                                         # Delete all history entries matching the query
    --delete-it-all                                  # Delete every single entry in your history
    --reverse(-r)                                    # Reverse the order of printed results
    --timezone(--tz)?: string                        # Display timestamps in this timezone
    --format(-f): string                             # Custom format template ({time}, {command}, {duration}, {exit}, {directory}, {user}, {host})
    --style: string@$atuin_json_styles               # Emit structured JSON or NDJSON output
    --inline-height: int                             # Maximum number of terminal lines for inline TUI
    --author*: string                                # Filter by command author name or $all-user / $all-agent
    --include-duplicates                             # Show duplicate command runs instead of deduplicating
    --result-file: path                              # Write selected interactive command to this file
    --shell*: string                                 # Filter history by originating shell name
    ...query: string                                 # Search query terms
]

# Work with captured command output from the PTY proxy.
export extern "atuin output" []

# Full-text search over captured command stdout/stderr output.
export extern "atuin output search" [
    --limit: int                                     # Maximum number of matched runs to display (default 5)
    --context(-C): int                               # Lines of output context around each match
    --style: string@$atuin_output_styles             # Output formatting style (default auto)
    query: string                                    # First full-text query term
    ...terms: string                                 # Additional full-text query terms
]

# Compute statistics for your shell history.
export extern "atuin stats" [
    --count(-c): int                                 # Number of top commands to list (default 10)
    --ngram-size(-n): int                            # Command phrase n-gram window size >= 1 (default 1)
    --filter-mode: string@$atuin_filter_modes        # Filter scope to restrict statistics to
    ...period: string@atuin-stat-periods             # Time period
]

# Sync encrypted history and records with the configured sync server.
export extern "atuin sync" [
    --force(-f)                                      # Force full sync re-evaluation
]

# Log in to an Atuin sync account.
@example "Log in to the default sync server" "atuin login -u <username> -p <password>"
export extern "atuin login" [
    ...atuin-login-flags
]

# Log out of the active Atuin sync session.
export extern "atuin logout" []

# Register a new Atuin sync account.
@example "Register an account on the default sync server using the specified username, email, and password" "atuin register -u <username> -e <email> -p <password>"
export extern "atuin register" [
    ...atuin-register-flags
]

# Print your local Atuin encryption key (BIP-39 mnemonic by default).
export extern "atuin key" [
    --base64                                         # Print the raw key encoded as base64 instead of mnemonic words
]

# Display local and remote sync status, username, and record counts.
export extern "atuin status" []

# Manage your Atuin sync account.
export extern "atuin account" []

# Log in to an Atuin sync account.
export extern "atuin account login" [
    ...atuin-login-flags
]

# Register a new Atuin sync account.
export extern "atuin account register" [
    ...atuin-register-flags
]

# Log out of the active Atuin sync account.
export extern "atuin account logout" []

# Permanently delete your remote Atuin sync account.
export extern "atuin account delete" [
    --password(-p): string                           # Account password for confirmation
    --totp-code(-t): string                          # Two-factor authentication TOTP code
]

# Change your Atuin sync account password.
export extern "atuin account change-password" [
    --current-password(-c): string                   # Current account password
    --new-password(-n): string                       # New account password
    --totp-code(-t): string                          # Two-factor authentication TOTP code
]

# Link an existing legacy CLI sync account to Atuin Hub.
export extern "atuin account link" []

# Manipulate and inspect recorded shell history.
export extern "atuin history" []

# Record the start of a shell command execution and print its history ID.
export extern "atuin history start" [
    --command-from-env                               # Read command string from $ATUIN_COMMAND_LINE
    --author: string                                 # Name of the human or agent author running the command
    --author-kind: string@$atuin_author_kinds        # Author category (user or agent)
    --intent: string                                 # High-level intent description provided by an agent
    --hook                                           # Invoked from an automated shell hook
    --,
    ...command: string                               # Command words being executed
]

# Record thestart of a shell command execution without `--` separator.
export extern "atuin history start" [
    --command-from-env                               # Read command string from $ATUIN_COMMAND_LINE
    --author: string                                 # Name of the human or agent author running the command
    --author-kind: string@$atuin_author_kinds        # Author category (user or agent)
    --intent: string                                 # High-level intent description provided by an agent
    --hook                                           # Invoked from an automated shell hook
    ...command: string                               # Command words being executed
]

# Finalize a started history entry with its exit code and duration.
export extern "atuin history end" [
    (--exit(-e): int)                                # Exit status code of the finished command
    --duration(-d): int                              # Execution duration in nanoseconds
    --hook                                           # Invoked from an automated shell hook
    id: string                                       # History entry ID returned by `atuin history start`
]

# Live-tail history events from the running Atuin daemon.
export extern "atuin history tail" []

# List recorded history entries.
@at-most-one [--style --human]
@at-most-one [--style --cmd-only]
@at-most-one [--style --format]
@at-most-one [--style --print0]
export extern "atuin history list" [
    --cwd(-c)                                        # Filter entries to the current working directory
    --session(-s)                                    # Filter entries to the current shell session
    --human                                          # Format timestamps and durations for humans
    --cmd-only                                       # Show only the command string
    --print0                                         # Terminate entries with NUL bytes instead of newlines
    --reverse(-r)?: bool                             # Reverse entry order (default true)
    --timezone(--tz): string                         # Display timestamps in this timezone
    --format(-f): string                             # Custom format string ({time}, {command}, {duration}, ...)
    --style: string@$atuin_json_styles               # Output entries as JSON array or NDJSON
]

# Print the most recently executed history entry.
@at-most-one [--style --human]
@at-most-one [--style --cmd-only]
@at-most-one [--style --format]
export extern "atuin history last" [
    --human                                          # Format timestamp and duration for humans
    --cmd-only                                       # Show only the command string
    --timezone(--tz): string                         # Display timestamp in this timezone
    --format(-f): string                             # Custom format string
    --style: string@$atuin_json_styles               # Output entry as JSON array or NDJSON
]

# Initialize the v2 encrypted record store from legacy SQLite history.
export extern "atuin history init-store" []

# Delete history entries matching configured `history_filter` regexes.
export extern "atuin history prune" [
    --dry-run(-n)                                    # List matching lines that would be removed without deleting
]

# Remove duplicate commands executed before a cutoff timestamp.
export extern "atuin history dedup" [
    --dry-run(-n)                                    # Preview duplicate entries without deleting
    (--before(-b): string)                           # Cutoff date/time before which to deduplicate
    (--dupkeep: int)                                 # Number of most-recent copies of each duplicate to keep
]

# Configure shell hooks, agent integrations, background daemon, and sync.
export extern "atuin setup" [
    --yes                                            # Apply setup non-interactively without prompting
    --only                                           # Modify only the choices explicitly named by flags
    --no-import                                      # Skip importing pre-existing shell history and threads
    --[no-]shell-history                             # Enable or disable capturing shell command history
    --shells*: list<string@$atuin_hookable_shells>   # Shells whose rc files to hook
    --[no-]output-capture                            # Enable or disable PTY command output capture
    --[no-]threads                                   # Enable or disable coding agent conversation thread capture
    --[no-]agent-history                             # Enable or disable recording commands executed by coding agents
    --agents*: list<string@atuin-agents>             # Coding agents to hook and connect via MCP
    --[no-]ctrl-r                                    # Bind or unbind Ctrl-R to Atuin search
    --[no-]up-arrow                                  # Bind or unbind Up arrow to Atuin search
    --[no-]ai-resume                                 # Bind or unbind Ctrl-T to `atuin resume`
    --[no-]mcp                                       # Connect or disconnect coding agents to Atuin's MCP server
    --[no-]mods                                      # Install or remove Atuin's mod in hooked agents
    --[no-]daemon                                    # Enable/start or stop/disable the background Atuin daemon
    --sync: [string@$atuin_setup_sync | string]      # Sync destination (`cloud`, `off`, or `http(s)://...` server URL)
    --sync-mode: string@$atuin_setup_sync_modes      # Encrypted record sync mode
    --[no-]hub                                       # Turn Atuin Hub integration on or off
    --teams                                          # Legacy alias for --hub
    --upload-threads: string@$atuin_upload_threads   # Which agent threads Atuin Hub uploads (all, workspaces, off)
    --[no-]backfill                                  # Upload existing local data to Atuin Hub on activation
]

# Print shell integration initialization code for your shell.
export extern "atuin init" [
    shell: string@$atuin_init_shells                 # Shell to emit initialization script for
    --disable-ctrl-r                                 # Do not bind Ctrl-R keybinding
    --disable-up-arrow                               # Do not bind Up arrow keybinding
    --bind-ai-resume                                 # Bind Ctrl-T to resume coding agent threads
    --disable-ai                                     # Deprecated no-op flag retained for backwards compatibility
]

# Import shell command history from existing shell history files.
export extern "atuin import" []

# Automatically detect current shell and import its history file.
export extern "atuin import auto" []

# Import history from Zsh (`$HISTFILE` / `~/.zsh_history`).
export extern "atuin import zsh" []

# Import history from zsh-histdb SQLite database.
export extern "atuin import zsh-hist-db" []

# Import history from Bash (`$HISTFILE` / `~/.bash_history`).
export extern "atuin import bash" []

# Import history from a replxx history file.
export extern "atuin import replxx" []

# Import history from RESH (Rich Enhanced Shell History).
export extern "atuin import resh" []

# Import history from Fish (`~/.local/share/fish/fish_history`).
export extern "atuin import fish" []

# Import history from Nushell plain-text `history.txt`.
export extern "atuin import nu" []

# Import history from Nushell SQLite `history.sqlite3`.
export extern "atuin import nu-hist-db" []

# Import history from Xonsh JSON history files.
export extern "atuin import xonsh" []

# Import history from Xonsh SQLite history database.
export extern "atuin import xonsh-sqlite" []

# Import history from PowerShell PSReadLine history file.
export extern "atuin import powershell" []

# Import history from a McFly SQLite history database.
export extern "atuin import mcfly" [
    --file(-f): path                                 # Custom path to McFly SQLite history database
]

# Run environment, database, shell hook, and network diagnostics.
export extern "atuin doctor" []

# Self-update a standalone Atuin installation.
@at-most-one [--check --version]
@at-most-one [--version --prerelease]
export extern "atuin update" [
    --check                                          # Check whether an update is available without installing
    --version: string                                # Install a specific version tag
    --prerelease                                     # Check and install from the nightly prerelease channel
]

# Get, set, list, delete, or rebuild synced key-value pairs.
export extern "atuin kv" []

# Store a key-value entry in the encrypted KV store (reads stdin if value omitted).
export extern "atuin kv set" [
    (--key(-k): string)                              # Key name to set
    --namespace(-n): string                          # KV namespace (default 'default')
    value?: string                                   # Value to store (piped from stdin if omitted)
]

# Retrieve a value by key from the encrypted KV store.
export extern "atuin kv get" [
    --namespace(-n): string                          # KV namespace (default 'default')
    key: string                                      # Key name to look up
]

# Delete one or more keys from the encrypted KV store.
export extern "atuin kv delete(rm)" [
    --namespace(-n): string                          # KV namespace (default 'default')
    key: string                                      # First key to delete
    ...keys: string                                  # Additional keys to delete
]

# List keys in a namespace or across all namespaces.
export extern "atuin kv list(ls)" [
    --namespace(-n): string                          # KV namespace to list (default 'default')
    --all-namespaces(-a --all)                       # List entries across all namespaces as `namespace.key`
]

# Rebuild the local KV SQLite projection from the encrypted record store.
export extern "atuin kv rebuild" []

# Manage the encrypted Atuin record store.
export extern "atuin store" []

# Show per-host and per-tag record counts and timestamps in the local store.
export extern "atuin store status" []

# Rebuild a local SQLite database or daemon index from the record store.
export extern "atuin store rebuild" [
    tag: string@$atuin_rebuild_tags                  # Store projection tag to rebuild
]

# Re-encrypt the local record store with a new or provided key.
export extern "atuin store rekey" [
    key?: string                                     # Existing BIP-39 mnemonic key (generates a new key if omitted)
]

# Compact redundant records in the local store.
export extern "atuin store compact" []

# Purge records from the local store that cannot be decrypted with the active key.
export extern "atuin store purge" []

# Verify that every record in the local store decrypts cleanly with the active key.
export extern "atuin store verify" []

# Push local encrypted records directly to the remote sync server.
export extern "atuin store push" [
    --tag(-t): string@$atuin_store_tags              # Push only records with this record tag
    --host: string                                   # Push records belonging to this host UUID (defaults to current host)
    --force                                          # Wipe remote store first and overwrite with local records
    --page: int                                      # Number of records per upload page (default 100)
]

# Pull encrypted records from the remote sync server into the local store.
export extern "atuin store pull" [
    --tag(-t): string@$atuin_store_tags              # Pull only records with this record tag
    --force                                          # Wipe local store first and re-download all remote records
    --page: int                                      # Number of records per download page (default 100)
]

# List legacy synced shell aliases and environment variables.
export extern "atuin dotfiles" []

# List legacy shell aliases synced with Atuin.
export extern "atuin dotfiles alias" []

# List legacy synced shell aliases (`name=value`).
export extern "atuin dotfiles alias list" [
    --sort-by: string@$atuin_dotfiles_sort           # Sort aliases by name or value (default name)
    --reverse(-r)                                    # Reverse the sorted listing order
    --name(-n): string                               # Case-insensitive substring filter on alias name
    --value(-v): string                              # Case-insensitive substring filter on alias expansion
]

# List legacy shell and environment variables synced with Atuin.
export extern "atuin dotfiles var" []

# List legacy synced shell and environment variables.
export extern "atuin dotfiles var list" [
    --sort-by: string@$atuin_dotfiles_sort           # Sort variables by name or value (default name)
    --reverse(-r)                                    # Reverse the sorted listing order
    --name(-n): string                               # Case-insensitive substring filter on variable name
    --value(-v): string                              # Case-insensitive substring filter on variable value
    (
        --exports-only                               # Show only exported environment variables
        | --shell-only                               # Show only non-exported shell variables
    )?
]

# Create, run, inspect, edit, and delete synced Atuin scripts.
export extern "atuin scripts" []

# Create a new synced script from an editor, file, stdin, or recent commands.
export extern "atuin scripts new" [
    name: string                                     # Name of the new script
    --description(-d): string                        # Short human-readable script description
    --tags(-t)*: string                              # Tags to attach to the script
    --shebang(-s): string                            # Interpreter shebang line
    --script: path                                   # Read script body from this file path
    --last?: int                                     # Seed script body with the last N commands from history (default 1)
    --no-edit                                        # Skip opening $EDITOR before saving
]

# Execute a stored script interactively with optional template variables.
export extern "atuin scripts run" [
    name: string                                     # Name of the script to execute
    --var(-v)*: string                               # Template variable binding (`KEY=VALUE`)
]

# List all stored Atuin scripts.
export extern "atuin scripts list(ls)" []

# Display a stored script's metadata or raw executable body.
export extern "atuin scripts get" [
    name: string                                     # Name of the script to display
    --script(-s)                                     # Print only the raw executable script with shebang
]

# Edit an existing stored script's metadata or body.
export extern "atuin scripts edit" [
    name: string                                     # Name of the script to edit
    --description(-d): string                        # Updated description
    --tags(-t)*: string                              # Replace script tags with these values
    --no-tags                                        # Clear all tags from the script
    --rename: string                                 # Rename the script to a new name
    --shebang(-s): string                            # Updated interpreter shebang
    --script: path                                   # Replace script body from this file path
    --no-edit                                        # Apply flag updates without opening $EDITOR
]

# Delete a stored script.
export extern "atuin scripts delete(rm)" [
    name: string                                     # Name of the script to delete
    --force(-f)                                      # Delete immediately without interactive confirmation
]

# Handle coding agent lifecycle hook JSON events from stdin.
export extern "atuin hook" [
    agent: string@atuin-agents                       # Coding agent harness sending the hook event
]

# Legacy hook installer subcommand (redirects to `atuin setup`).
export extern "atuin hook install" [
    agent: string@atuin-agents                       # Coding agent harness name
]

# Search, inspect, and resume captured coding agent conversation threads.
export extern "atuin threads" [
    ...args: string                                  # Threads subcommand and arguments
]

# Legacy alias for `atuin threads`.
export extern "atuin ai" [
    ...args: string                                  # AI / threads subcommand and arguments
]

# Manage thread sharing permissions on Atuin Hub.
export extern "atuin hub" [
    ...args: string                                  # Hub subcommand and arguments
]

# Pick a captured coding agent thread interactively and resume it.
export extern "atuin resume" [
    ...args: string                                  # Optional query or resume flags
]

# Serve Atuin's Model Context Protocol (MCP) server over stdio.
export extern "atuin mcp" []

# Legacy MCP installer subcommand (redirects to `atuin setup`).
export extern "atuin mcp install" [
    agent?: string@atuin-agents                      # Optional coding agent harness name
]

# Play your annual Atuin Wrapped terminal film or print the summary card.
@at-most-one [--explain-age --explain-quotes]
@at-most-one [--demo --explain-quotes]
export extern "atuin wrapped" [
    year?: int                                       # Calendar year to play Wrapped for (defaults to current/latest)
    --mode: string@$atuin_wrapped_modes              # Playback renderer mode (auto, gfx, tui)
    --demo: string@$atuin_wrapped_demos              # Synthetic demo profile (debug builds only)
    --explain-age                                    # Print terminal-age breakdown instead of playing (debug builds)
    --explain-quotes                                 # Print manners quote candidates instead of playing (debug builds)
]

# Dig up a forgotten command or command-graveyard tombstone during Halloween season.
export extern "atuin trick-or-treat" []

# Print the default annotated `config.toml` to stdout.
export extern "atuin default-config" []

# Inspect, modify, or validate `config.toml` settings.
export extern "atuin config" []

# Get a configuration setting from `config.toml` or its effective resolved value.
export extern "atuin config get" [
    key: string@atuin-config-keys                    # Dotted TOML configuration key
    --resolved(-r)                                   # Print effective value after defaults and env overrides
    --verbose(-v)                                    # Print both config.toml value and effective resolved value
]

# Set a configuration key in `config.toml`.
export extern "atuin config set" [
    key: string@atuin-config-keys                    # Dotted TOML configuration key
    value: string                                    # Value to write
    --type(-t): string@$atuin_config_types           # Value type interpretation
    --force                                          # Overwrite non-table intermediate keys when creating nested paths
]

# Print the user's `config.toml` or a subsection of it.
export extern "atuin config print" [
    key?: string@atuin-config-keys                   # Optional dotted table/key path to print
]

# Validate `config.toml` and fail if unknown keys are present.
export extern "atuin config check" []

# Print Lua type annotations for `atuin.lua` / `.atuin.lua`.
export extern "atuin config types" []

# Legacy feature toggle (redirects to `atuin setup --only ...`).
export extern "atuin config enable" [
    feature: string@$atuin_config_features           # Feature name
]

# Legacy feature toggle (redirects to `atuin setup --only ...`).
export extern "atuin config disable" [
    feature: string@$atuin_config_features           # Feature name
]

# Manage `.atuin.lua` workspace configuration files.
export extern "atuin workspace" []

# Create a `.atuin.lua` workspace file in the current directory.
export extern "atuin workspace init" [
    --org*: string                                   # Atuin Hub organization slug(s) to share workspace threads with
]

# Show resolved organization sharing for a workspace directory.
export extern "atuin workspace orgs" [
    dir?: directory                                  # Directory to inspect (defaults to current directory)
    --style: string@$atuin_workspace_styles          # Output format (plain or json)
]

# Print Atuin config/db file paths, environment variables, version, and host ID.
export extern "atuin info" []

# Manage or run the background Atuin gRPC daemon.
export extern "atuin daemon" [
    --daemonize                                      # Fork daemon into the background
    --show-logs                                      # Mirror daemon log events to the console
]

# Start the background Atuin daemon.
export extern "atuin daemon start" [
    --daemonize                                      # Fork daemon process into the background
    --show-logs                                      # Mirror daemon log events to the console
    --force                                          # Replace an already-running daemon instance
]

# Show the status of the background Atuin daemon.
export extern "atuin daemon status" []

# Stop the running background Atuin daemon.
export extern "atuin daemon stop" []

# Restart the background Atuin daemon.
export extern "atuin daemon restart" []

# Run the PTY proxy wrapper around an interactive shell (`atuin hex`).
export extern "atuin pty-proxy(hex)" [
    ...args: string                                  # PTY proxy flags and wrapped shell arguments
]

# Generate a new UUIDv7 session identifier.
export extern "atuin uuid" []

# Dump CLI and config JSON reference metadata for documentation generation.
export extern "atuin gen-reference" []

# Print the list of Atuin open-source contributors.
export extern "atuin contributors" []

# Generate shell completion scripts for Atuin.
export extern "atuin gen-completions" [
    (--shell(-s): string@$atuin_gen_shells)          # Target shell to generate completions for
    --out-dir(-o): directory                         # Write completion file into this directory instead of stdout
]

# External `atuin-server` plugin subcommand.
export extern "atuin server" []

# Start the Atuin sync HTTP server (`atuin-server`).
export extern "atuin server start" [
    --host: string                                   # Bind address for the sync HTTP server
    --port(-p): int                                  # TCP port to listen on
]

# Internal plumbing subcommands invoked by shell hooks.
export extern "atuin __internal" []

# Ask the daemon to prewarm the search index for the current shell context.
export extern "atuin __internal prepare-search-index" []

# Check whether the current terminal is inside an active PTY proxy.
export extern "atuin __internal pty-proxy-active" []

# Print current PID, NUL byte, and executable path.
export extern "atuin __internal print-exe" []

# Keep stdin text on the X11/Wayland clipboard until replaced (Linux).
export extern "atuin __internal persist-clipboard" []

# Print help for atuin or one of its subcommands.
export extern "atuin help" [
    subcommand?: string@$atuin_subcommands           # Subcommand to display help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
