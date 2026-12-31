# Completions for the Codex CLI (`codex`), written in the completion language and checked
# against codex-cli 0.172.0.
#
# Sources: models from the CLI's model cache, profiles and MCP servers from config.toml,
# feature flags from `codex features list`, sessions from the thread database (or the
# rollout files), plugins and marketplaces from `codex plugin ... --json`.
# `$env.CODEX_HOME` replaces ~/.codex.
#
# Load with `use codex-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Codex's home directory.
def codex-home []: nothing -> path {
    $env.CODEX_HOME? | default ($nu.home-dir | path join .codex) | path expand
}

# Models from the CLI's own cache of the model catalogue, listed ones first.
export def codex-models []: nothing -> table<model: string, description: string> {
    try {
        open (codex-home | path join models_cache.json) | get models
        | sort-by {|m| [($m.visibility? != list) ($m.priority? | default 99)] }
        | each {|m|
            let hidden = if $m.visibility? == hide { " (hidden)" } else { "" }
            {model: $m.slug, description: $"($m.display_name? | default $m.slug): ($m.description? | default '')($hidden)"}
        }
    } catch { [] }
}

# Profiles: `[profiles.<name>]` tables in config.toml and `<name>.config.toml` layers.
export def codex-profiles []: nothing -> table<profile: string, description: string> {
    let home = codex-home
    let tables = try { open ($home | path join config.toml) | get -o profiles | default {} | columns } catch { [] }
        | each {|p| {profile: $p, description: "[profiles] in config.toml"} }
    let layers = try { glob ($home | path join "*.config.toml") } catch { [] }
        | each {|f| {profile: ($f | path basename | str replace ".config.toml" ""), description: $"layer ($f | path basename)"} }
    $tables ++ $layers | uniq-by profile
}

# MCP servers configured in config.toml.
export def codex-mcp-servers []: nothing -> table<name: string, description: string> {
    try {
        open (codex-home | path join config.toml) | get -o mcp_servers | default {}
        | items {|name, s|
            let target = $s.url? | default ([$s.command?] ++ ($s.args? | default []) | compact | str join " ")
            {name: $name, description: $target}
        }
    } catch { [] }
}

# Feature flags with their stage and effective state (`enabled` is "true" or "false").
@refresh 30sec
export def codex-features []: nothing -> table<feature: string, enabled: string, description: string> {
    let out = try { ^codex features list | complete } catch { {exit_code: 1} }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines
    | parse --regex '^(?<feature>\S+)\s+(?<stage>.+?)\s{2,}(?<enabled>true|false)$'
    | where stage != removed
    | each {|f| {feature: $f.feature, enabled: $f.enabled, description: $"($f.stage), (if $f.enabled == 'true' { 'on' } else { 'off' })"} }
}

# Saved sessions, newest first: the thread database, else the rollout files.
# `archived` is "1" for archived sessions; `dir` is the directory a session ran in.
@refresh 10sec
export def codex-sessions []: nothing -> table<session: string, archived: string, dir: string, description: string> {
    let home = codex-home
    let db = try { glob ($home | path join "state_*.sqlite") | sort | last 1 } catch { [] }
    let rows = if ($db | is-not-empty) {
        try {
            open $db.0
            | query db "select id, name, substr(title, 1, 60) as title, cwd, archived, updated_at from threads order by updated_at desc limit 80"
            | each {|t|
                let label = if ($t.name | is-not-empty) { $t.name } else { $t.title | str replace --all "\n" " " }
                {session: $t.id, archived: ($t.archived | into string), dir: $t.cwd, description: $"($label) — ($t.cwd | path basename), ($t.updated_at * 1_000_000_000 | into datetime | date humanize)"}
            }
        } catch { null }
    } else { null }
    if $rows != null { return $rows }
    try {
        glob ($home | path join sessions "*" "*" "*" "rollout-*.jsonl")
        | each {|f| $f | path basename | parse --regex '^rollout-(?<when>\d{4}-\d\d-\d\dT\d\d-\d\d-\d\d)-(?<id>.+)\.jsonl$' }
        | flatten
        | sort-by when --reverse
        | first 200
        | each {|s| {session: $s.id, archived: "0", dir: "", description: $s.when} }
    } catch { [] }
}

# The sessions `codex resume` and `codex fork` pick from: those of this directory, or all
# of them with --all.
@refresh 10sec
export def codex-sessions-here [--all]: nothing -> table<session: string, archived: string, dir: string, description: string> {
    let sessions = codex-sessions | where archived == "0"
    if $all { $sessions } else {
        let here = $sessions | where dir == $env.PWD
        if ($here | is-empty) { $sessions } else { $here }
    }
}

# Configured plugin marketplaces.
@refresh 1min
export def codex-marketplaces []: nothing -> table<name: string, description: string> {
    let out = try { ^codex plugin marketplace list --json | complete } catch { {exit_code: 1} }
    if $out.exit_code != 0 { return [] }
    try {
        $out.stdout | from json | get marketplaces
        | each {|m| {name: ($m.name? | default ""), description: ($m.source? | default $m.root? | default "" | into string)} }
    } catch { [] }
}

# Plugins as `name@marketplace`: installed ones (`installed` is "true") and those the
# marketplaces offer.
@refresh 1min
export def codex-plugin-rows []: nothing -> table<plugin: string, installed: string, description: string> {
    let out = try { ^codex plugin list --json --available | complete } catch { {exit_code: 1} }
    if $out.exit_code != 0 { return [] }
    let row = {|p, installed|
        let name = $p.name? | default $p.id? | default ""
        let mkt = $p.marketplace? | default $p.marketplace_name? | default ""
        let id = if ($mkt | is-empty) or ($name | str contains "@") { $name } else { $"($name)@($mkt)" }
        {plugin: $id, installed: $installed, description: ($p.description? | default $p.version? | default "" | into string)}
    }
    try {
        let all = $out.stdout | from json
        ($all.installed? | default [] | each {|p| do $row $p "true" }) ++ ($all.available? | default [] | each {|p| do $row $p "false" })
    } catch { [] }
}

# Installed plugins.
@refresh 1min
export def codex-plugins []: nothing -> table<plugin: string, installed: string, description: string> {
    codex-plugin-rows | where installed == "true"
}

# Plugins the configured marketplaces offer.
@refresh 1min
export def codex-marketplace-plugins []: nothing -> table<plugin: string, installed: string, description: string> {
    codex-plugin-rows | where installed == "false"
}

# Git branches and recent commits of this repository, for `review --base/--commit`.
@refresh --watch [.git/HEAD .git/refs .git/packed-refs]
export def codex-git-refs []: nothing -> table<ref: string, kind: string, description: string> {
    let branches = try { ^git for-each-ref $"--format=%\(refname:short\)(char tab)%\(subject\)" refs/heads refs/remotes | complete } catch { {exit_code: 1} }
    let commits = try { ^git log --max-count=50 --format="%h%x09%s" | complete } catch { {exit_code: 1} }
    let rows = {|out, kind|
        if $out.exit_code != 0 { [] } else {
            $out.stdout | lines | where $it != "" | split column "\t" ref description | insert kind $kind
        }
    }
    (do $rows $branches branch) ++ (do $rows $commits commit) | select ref kind description
}

const CODEX_SANDBOX_MODES = {
    read-only: "Read files only"
    workspace-write: "Write inside the workspace"
    danger-full-access: "No sandbox"
}

const CODEX_APPROVAL_POLICIES = {
    on-request: "The model decides when to ask"
    never: "Never ask; failures return to the model"
    untrusted: "Ask for anything not trusted (legacy)"
}

const CODEX_EFFORTS = {
    minimal: "Least reasoning"
    low: "Light reasoning"
    medium: "Balanced (default)"
    high: "Deep reasoning"
    xhigh: "Deepest reasoning"
}

# config.toml keys `-c` overrides commonly set, beyond the typed ones below.
const CODEX_CONFIG_KEYS = {
    model_provider: "Provider id from [model_providers]"
    model_reasoning_summary: "auto, concise, detailed or none"
    model_verbosity: "low, medium or high"
    model_context_window: "Context window size in tokens"
    model_auto_compact_token_limit: "Token count that triggers auto-compaction"
    service_tier: "fast or flex"
    web_search: "disabled, cached or live"
    hide_agent_reasoning: "Hide reasoning events (true/false)"
    show_raw_agent_reasoning: "Show raw reasoning (true/false)"
    file_opener: "vscode, cursor, windsurf, vscode-insiders or none"
    notify: "Command to run on notifications (TOML array)"
    instructions: "Extra instructions"
    developer_instructions: "Extra developer instructions"
    project_doc_max_bytes: "Maximum bytes read from AGENTS.md"
    "shell_environment_policy.inherit": "all, core or none"
    "sandbox_workspace_write.network_access": "Allow network in workspace-write (true/false)"
    "sandbox_workspace_write.writable_roots": "Extra writable roots (TOML array)"
    "history.persistence": "save-all or none"
    "tui.notifications": "Desktop notifications (true/false)"
    "otel.exporter": "OpenTelemetry exporter"
}

# `-c key=value`: typed values for the settings that have them, a feature toggle, or any
# other dotted key with a TOML value.
type codex-config-override = ["model=" model: string@codex-models.model]
    | ["profile=" profile: string@codex-profiles.profile]
    | ["model_reasoning_effort=" string@$CODEX_EFFORTS]
    | ["approval_policy=" string@$CODEX_APPROVAL_POLICIES]
    | ["sandbox_mode=" string@$CODEX_SANDBOX_MODES]
    | ["features." feature: string@codex-features.feature "=" string@["true" "false"]]
    | [key: string@$CODEX_CONFIG_KEYS "=" text]

# KEY=value for an MCP server's environment.
type codex-env-assign = [name: string@env "=" text]

# --- Shared Flag Types ----------------------------------------------------------------------------

# Global config overrides and feature toggles (`CliConfigOverrides` + `FeatureToggles`).
type codex-global-flags = (
    --config(-c)*: codex-config-override                      # Override a config.toml value, key=value
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature flag (repeatable)
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature flag (repeatable)
    --help(-h)                                                # Print help
)

# Remote app-server connection options (`InteractiveRemoteOptions`).
type codex-remote-flags = (
    --remote: string              # Remote app server endpoint (ws://, wss://, unix://)
    --remote-auth-token-env: string@env  # Env var holding bearer token for remote websocket
)

# Shared execution options (`SharedCliOptions`).
type codex-shared-options = (
    --image(-i)*: list<path>                      # Attach image(s) to the prompt
    --model(-m): string@codex-models.model        # Model the agent should use
    --oss                                         # Use local open-source model provider
    --local-provider: string@[lmstudio ollama]    # Local provider to use with --oss
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml
    (
        --sandbox(-s): string@$CODEX_SANDBOX_MODES    # Sandbox policy for shell commands
        | --approve-for-me(--not-so-yolo)             # Auto-review approvals in workspace-write sandbox
        | --dangerously-bypass-approvals-and-sandbox(--yolo)  # Skip all approvals and sandboxing
    )?
    --dangerously-bypass-hook-trust               # Run hooks without persisted hook trust
    --cd(-C): directory@cwd                       # Working directory root for the agent
    --worktree                                    # Run the session in a new managed Git worktree
    --add-dir*: directory                         # Additional writable directories
)

# Options of `codex exec resume`, `fork` and `review`
type codex-exec-turn-options = (
    --model(-m): string@codex-models.model        # Model the agent should use
    --dangerously-bypass-approvals-and-sandbox(--yolo)  # Skip all approvals and sandboxing
    --dangerously-bypass-hook-trust               # Run hooks without persisted hook trust
    --worktree                                    # Run the session in a new managed Git worktree
)

# Non-interactive `codex exec` global options.
type codex-exec-flags = (
    ...codex-remote-flags
    --strict-config                                                    # Fail on unrecognized config.toml fields
    --thread-source: string                                       # Source classification for created/forked threads
    --cyber-access-program: string@[standard daybreak_blue daybreak_red]  # Request Cyber access program
    --skip-git-repo-check                                              # Allow running outside a Git repository
    --trust                                                            # Save trust for this project and future chats
    --ephemeral                                                        # Do not persist session rollout files to disk
    --ignore-user-config                                               # Skip loading $CODEX_HOME/config.toml
    --ignore-rules                                                     # Skip loading user or project `.rules` files
    --output-schema: path                                              # JSON Schema file for final response shape
    --json                                                             # Stream events to stdout as JSONL
    --output-last-message(-o): path                                    # Write the agent's final message to file
)

# --- codex ----------------------------------------------------------------------------------------

# Print help or version
@example "Run a single Codex command using a prompt" 'codex "<prompt>"'
@example "Run a prompt allowing Codex to edit files in the workspace" 'codex --sandbox workspace-write "<prompt>"'
@example "Use a specific model" 'codex -m <model_name> "<prompt>"'
@example "Use a local open source model provider" 'codex --oss --local-provider <lmstudio_ollama> "<prompt>"'
@example "Display help" "codex -h"
export extern codex [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print version
    )
]

# OpenAI Codex CLI: starts an interactive session when no subcommand is given
@global [-c --enable --disable]
@at-most-one [--ask-for-approval --approve-for-me --not-so-yolo --dangerously-bypass-approvals-and-sandbox --yolo]
export extern codex [
    prompt?: string                                      # Optional initial user prompt
    ...codex-remote-flags
    --strict-config                                           # Fail on unrecognized config.toml fields
    ...codex-shared-options
    --ask-for-approval(-a): string@$CODEX_APPROVAL_POLICIES   # When human approval is required
    --search                                                  # Enable live native web_search tool
    --no-alt-screen                                           # Run TUI inline, preserving scrollback
    --no-daemon                                               # Run without the shared background server
    ...codex-global-flags
]

# Open the agent command center to browse and switch sessions
export extern "codex agents" [
    ...codex-remote-flags
    --no-daemon             # Run with an embedded app server
    --cd(-C): directory@cwd # Working directory for new tasks on a remote server
    --no-alt-screen         # Disable alternate screen mode
    ...codex-global-flags
]

# Run Codex non-interactively
@at-most-one [--json --color]
export extern "codex exec(e)" [
    prompt?: string               # Instructions for the agent (`-` reads stdin)
    ...codex-exec-flags
    ...codex-shared-options
    --color: string@[always never auto]  # ANSI color policy for human output
    ...codex-global-flags
]

# Print help or version for `codex exec`
export extern "codex exec(e)" [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print version
    )
]

# Resume a previous non-interactive session by id or `--last`
@at-most-one [--last --all]
export extern "codex exec resume" [
    session_id?: string@codex-sessions-here.session  # Session UUID or thread name
    prompt?: string                             # Follow-up prompt (`-` reads stdin)
    --last                                           # Resume the most recent recorded session
    --all                                            # Disable cwd filtering when picking sessions
    ...codex-exec-flags
    --image(-i)*: list<path>                         # Attach image(s) to the prompt
    ...codex-exec-turn-options
    ...codex-global-flags
]

# Fork a previous session by id into a new non-interactive session
export extern "codex exec fork" [
    session_id: string@codex-sessions.session  # Session UUID or thread name to fork
    prompt?: string                       # Follow-up prompt (`-` reads stdin)
    ...codex-exec-flags
    --image(-i)*: list<path>                         # Attach image(s) to the prompt
    ...codex-exec-turn-options
    ...codex-global-flags
]

# Run a code review against the current repository via `codex exec`
@requires [--title] [--commit]
export extern "codex exec review" [
    prompt?: string                                # Custom review instructions (`-` reads stdin)
    (
        --uncommitted                                   # Review staged, unstaged, and untracked changes
        | --base: string@codex-git-refs.ref(kind: branch)   # Review changes against base branch
        | --commit: string@codex-git-refs.ref(kind: commit) # Review changes introduced by commit
    )?
    --title: string                                # Optional commit title for review summary
    ...codex-exec-flags
    ...codex-exec-turn-options
    ...codex-global-flags
]

# Run a code review non-interactively
@requires [--title] [--commit]
export extern "codex review" [
    prompt?: string                                # Custom review instructions (`-` reads stdin)
    --strict-config                                     # Fail on unrecognized config.toml fields
    --trust                                             # Save trust for this project and future chats
    (
        --uncommitted                                   # Review staged, unstaged, and untracked changes
        | --base: string@codex-git-refs.ref(kind: branch)   # Review changes against base branch
        | --commit: string@codex-git-refs.ref(kind: commit) # Review changes introduced by commit
    )?
    --title: string                                # Optional commit title for review summary
    ...codex-global-flags
]

# Manage Codex authentication
@at-most-one [--with-api-key --with-access-token --device-auth]
export extern "codex login" [
    --with-api-key                      # Read OpenAI API key from stdin
    --with-access-token                 # Read Codex access token from stdin
    --api-key[=]: string           # Deprecated direct API key flag
    --device-auth                       # Sign in with a device code (headless machines)
    --experimental_issuer: string  # Custom OAuth issuer base URL
    --experimental_client-id: string  # Custom OAuth client ID
    ...codex-global-flags
]

# Show current login status
export extern "codex login status" [
    ...codex-global-flags
]

# Remove stored authentication credentials
export extern "codex logout" [
    ...codex-global-flags
]

# Manage external MCP servers for Codex
export extern "codex mcp" [
    ...codex-global-flags
]

# List configured MCP servers
export extern "codex mcp list" [
    --json  # Output configured servers as JSON
    ...codex-global-flags
]

# Display configuration for a single MCP server
export extern "codex mcp get" [
    name: string@codex-mcp-servers.name  # Name of the MCP server
    --json                               # Output server configuration as JSON
    ...codex-global-flags
]

# Register a stdio or streamable HTTP MCP server
@requires [--bearer-token-env-var --oauth-client-id --oauth-client-secret --oauth-client-registration --oauth-resource] [--url]
@requires [--oauth-client-secret] [--oauth-client-id]
export extern "codex mcp add" [
    name: string                                      # Name for the MCP server configuration
    ...command: string@command                             # Command to launch a stdio MCP server
    --env*: codex-env-assign                               # Environment variable for stdio server (KEY=VALUE)
    --url: string                                     # URL for a streamable HTTP MCP server
    --bearer-token-env-var: string@env                     # Env var holding bearer token for HTTP server
    --oauth-client-id: string                         # Pre-registered OAuth client ID
    --oauth-client-secret: string                     # Pre-registered OAuth client secret
    --oauth-client-registration: string@[auto cimd dcr]    # OAuth client registration strategy
    --oauth-resource: string                          # OAuth resource parameter during login
    ...codex-global-flags
]

# Remove a configured MCP server
export extern "codex mcp remove" [
    name: string@codex-mcp-servers.name  # Name of the MCP server to remove
    ...codex-global-flags
]

# Authenticate with an MCP server via OAuth
export extern "codex mcp login" [
    name: string@codex-mcp-servers.name                  # Name of the MCP server
    --no-browser                                         # Print authorization URL without opening a browser
    --scopes: list<string>                          # Comma-separated OAuth scopes to request
    --oauth-client-registration: string@[auto cimd dcr]  # OAuth client registration strategy
    ...codex-global-flags
]

# Remove stored OAuth credentials for an MCP server
export extern "codex mcp logout" [
    name: string@codex-mcp-servers.name  # Name of the MCP server
    ...codex-global-flags
]

# Manage Codex plugins
export extern "codex plugin" [
    ...codex-global-flags
]

# Install a plugin from a configured or remote marketplace
export extern "codex plugin add" [
    plugin: string@codex-marketplace-plugins.plugin    # PLUGIN@MARKETPLACE or PLUGIN with --marketplace
    --marketplace(-m): string@codex-marketplaces.name  # Marketplace name when omitted from selector
    --json                                             # Output install result as JSON
    ...codex-global-flags
]

# List installed and available marketplace plugins
@requires [--available] [--json]
export extern "codex plugin list" [
    --marketplace(-m): string@codex-marketplaces.name  # Filter by marketplace name
    --json                                             # Output plugin list as JSON
    --available                                        # Include uninstalled marketplace plugins (with --json)
    ...codex-global-flags
]

# Manage configured plugin marketplaces
export extern "codex plugin marketplace" [
    ...codex-global-flags
]

# Add a local or Git plugin marketplace
export extern "codex plugin marketplace add" [
    source: string     # Local path, owner/repo[@ref], or Git URL
    --ref: string      # Git ref to fetch
    --sparse*: string  # Sparse checkout path (repeatable)
    --json                  # Output add result as JSON
    ...codex-global-flags
]

# List configured plugin marketplaces and their roots
export extern "codex plugin marketplace list" [
    --json  # Output marketplace list as JSON
    ...codex-global-flags
]

# Refresh configured Git marketplace snapshots
export extern "codex plugin marketplace upgrade" [
    marketplace_name?: string@codex-marketplaces.name  # Marketplace to upgrade (omit for all)
    --json                                             # Output upgrade result as JSON
    ...codex-global-flags
]

# Remove a configured plugin marketplace by name
export extern "codex plugin marketplace remove" [
    marketplace_name: string@codex-marketplaces.name  # Configured marketplace to remove
    --json                                            # Output remove result as JSON
    ...codex-global-flags
]

# Uninstall a plugin and clear its local cache
export extern "codex plugin remove" [
    plugin: string@codex-plugins.plugin                # PLUGIN@MARKETPLACE or PLUGIN with --marketplace
    --marketplace(-m): string@codex-marketplaces.name  # Marketplace name when omitted from selector
    --json                                             # Output remove result as JSON
    ...codex-global-flags
]

# Start Codex as an MCP server over stdio
export extern "codex mcp-server" [
    --strict-config  # Fail on unrecognized config.toml fields
    ...codex-global-flags
]

# Run the experimental Codex app server or protocol tooling
export extern "codex app-server" [
    --print-startup-config                                     # Validate the configuration and print the requirements as JSON
    --startup-client-info: string                              # ClientInfo JSON for configuration and auth requests
    --startup-sign-out                                         # Sign out before loading fresh startup requirements
    --cloud-skills-snapshot: path                              # Load frozen cloud skills from JSON snapshot
    --code-mode-host: string                              # Connect to a remote code-mode host
    --strict-config                                            # Fail on unrecognized config.toml fields
    (
        --listen: string                                  # Transport URL (stdio://, unix://, ws://IP:PORT, off)
        | --stdio                                              # Use stdio transport (same as --listen stdio://)
    )?
    --remote-control                                           # Enable remote control for this process
    --analytics-default-enabled                                # Enable analytics by default
    --ws-auth: string@[capability-token signed-bearer-token]   # WebSocket auth mode for non-loopback listeners
    --ws-token-file: path                                      # Path to capability-token file
    --ws-token-sha256: string                             # Hex SHA-256 digest of capability token
    --ws-shared-secret-file: path                              # Path to JWT shared secret file
    --ws-issuer: string                                   # Expected JWT issuer
    --ws-audience: string                                 # Expected JWT audience
    --ws-max-clock-skew-seconds: int                      # Maximum JWT clock skew in seconds
    ...codex-global-flags
]

# Manage the local app-server background daemon
export extern "codex app-server daemon" [
    ...codex-global-flags
]

# Install durable local app-server management for SSH-driven use
export extern "codex app-server daemon bootstrap" [
    --remote-control  # Launch managed app-server with remote control enabled
    ...codex-global-flags
]

# Start the local app-server daemon if not running
export extern "codex app-server daemon start" [
    ...codex-global-flags
]

# Restart the local app-server daemon
export extern "codex app-server daemon restart" [
    ...codex-global-flags
]

# Update the managed app-server daemon package
@requires [--yes] [--from-cli]
export extern "codex app-server daemon update" [
    --from-cli  # Copy and pin this CLI binary package
    --yes(-y)   # Replace daemon package without interactive confirmation
    ...codex-global-flags
]

# Enable remote control for future starts and running daemon
export extern "codex app-server daemon enable-remote-control" [
    ...codex-global-flags
]

# Disable remote control for future starts and running daemon
export extern "codex app-server daemon disable-remote-control" [
    ...codex-global-flags
]

# Stop the local app-server daemon
export extern "codex app-server daemon stop" [
    ...codex-global-flags
]

# Print local CLI and running app-server versions as JSON
export extern "codex app-server daemon version" [
    ...codex-global-flags
]

# Internal detached pid-backed updater loop
export extern "codex app-server daemon pid-update-loop" [
    ...codex-global-flags
]

# Proxy stdio bytes to the running app-server Unix domain control socket
export extern "codex app-server proxy" [
    --sock: path  # Unix domain socket path
    ...codex-global-flags
]

# Generate TypeScript bindings for the app-server protocol
export extern "codex app-server generate-ts" [
    --out(-o): directory  # Output directory for generated .ts files
    --prettier(-p): path  # Optional Prettier binary to format output
    --experimental        # Include experimental protocol methods and fields
    ...codex-global-flags
]

# Generate JSON Schema bundle for the app-server protocol
export extern "codex app-server generate-json-schema" [
    --out(-o): directory  # Output directory for generated JSON Schema bundle
    --experimental        # Include experimental protocol methods and fields
    ...codex-global-flags
]

# Generate internal JSON Schema artifacts for Codex tooling
export extern "codex app-server generate-internal-json-schema" [
    --out(-o): directory  # Output directory for internal JSON Schema artifacts
    ...codex-global-flags
]

# Manage the app-server daemon with remote control enabled
export extern "codex remote-control" [
    --json       # Emit machine-readable JSON
    --no-daemon  # Run an embedded app-server in the foreground
    ...codex-global-flags
]

# Start the app-server daemon with remote control enabled
export extern "codex remote-control start" [
    --json  # Emit machine-readable JSON
    ...codex-global-flags
]

# Stop the remote-control app-server daemon
export extern "codex remote-control stop" [
    --json  # Emit machine-readable JSON
    ...codex-global-flags
]

# Create and print a short-lived manual pairing code
export extern "codex remote-control pair" [
    --json  # Emit machine-readable JSON
    ...codex-global-flags
]

# Generate shell completion scripts
export extern "codex completion" [
    shell?: string@[bash elvish fish powershell zsh nushell]  # Target shell (default bash)
    ...codex-global-flags
]

# Update Codex to the latest version
export extern "codex update" [
    ...codex-global-flags
]

# Diagnose local Codex installation, config, auth, network, and runtime health
export extern "codex doctor" [
    --json          # Emit redacted machine-readable JSON report
    --network-only  # Run only config, network, provider HTTP, and WebSocket checks
    --summary       # Show grouped check rows and final summary counts only
    --all           # Expand long lists in human-readable output
    --no-color      # Disable ANSI color in human-readable output
    --ascii         # Use ASCII status labels and separators
    ...codex-global-flags
]

# Run commands within a Codex-provided OS sandbox
export extern "codex sandbox" [
    ...command: string@command                 # Command and arguments to execute inside sandbox
    --sandbox-state-json: string          # Direct `codex/sandbox-state-meta` JSON payload
    --sandbox-state-readable-root*: directory  # Additional readable root directory (repeatable)
    --sandbox-state-disable-network            # Disable direct network access in sandbox
    --permission-profile(-P): string      # Named permissions profile from configuration
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml
    --cd(-C): directory@cwd                    # Working directory for profile resolution and execution
    --include-managed-config                   # Include managed requirements when resolving profile
    --allow-unix-socket*: path                 # Let the command bind and connect Unix sockets under this path
    --log-denials                              # Print the sandbox denials after the command exits (macOS)
    ...codex-global-flags
]

# Uninstall local Codex sandbox helper artifacts
export extern "codex sandbox uninstall" [
    ...codex-global-flags
]

# Debugging and inspection utilities
export extern "codex debug" [
    ...codex-global-flags
]

# Render the model catalog as JSON
export extern "codex debug models" [
    --bundled  # Dump only the bundled catalog without refreshing
    ...codex-global-flags
]

# Debug utilities for the app server
export extern "codex debug app-server" [
    ...codex-global-flags
]

# Send a V2 user message directly to the app server
export extern "codex debug app-server send-message-v2" [
    user_message: string  # Message text to send
    ...codex-global-flags
]

# Render the model-visible prompt input list as JSON
export extern "codex debug prompt-input" [
    prompt?: string      # Optional user prompt appended after session context
    --image(-i)*: list<path>  # Attach image(s) to the prompt
    ...codex-global-flags
]

# Replay a rollout trace bundle and write reduced state JSON
export extern "codex debug trace-reduce" [
    trace_bundle: directory  # Trace bundle directory with manifest.json and trace.jsonl
    --output(-o): path       # Output path for reduced state JSON
    ...codex-global-flags
]

# Reset local memory state for a fresh start
export extern "codex debug clear-memories" [
    ...codex-global-flags
]

# Execpolicy evaluation utilities
export extern "codex execpolicy" [
    ...codex-global-flags
]

# Check execpolicy `.rules` files against a command invocation
export extern "codex execpolicy check" [
    ...command: string@command  # Command tokens to evaluate against policy
    --rules(-r)*: path          # Execpolicy `.rules` file paths (repeatable)
    --pretty                    # Pretty-print JSON output
    --resolve-host-executables  # Match absolute program paths against basename rules
    ...codex-global-flags
]

# Apply the latest diff produced by a Codex task via `git apply`
export extern "codex apply" [
    task_id: string  # Codex task identifier
    ...codex-global-flags
]

# Print help or version for `codex resume`
export extern "codex resume" [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print version
    )
]

# Resume a previous interactive session (picker by default, or `--last`)
@at-most-one [--ask-for-approval --approve-for-me --not-so-yolo --dangerously-bypass-approvals-and-sandbox --yolo]
@at-most-one [--last --all]
export extern "codex resume" [
    session_id?: string@codex-sessions-here.session          # Session UUID or name
    prompt?: string                                     # Optional prompt to send on resume
    --last                                                   # Continue the most recent session directly
    --all                                                    # Show sessions across all directories
    --include-non-interactive                                # Include non-interactive threads
    ...codex-remote-flags
    --strict-config                                          # Fail on unrecognized config.toml fields
    ...codex-shared-options
    --ask-for-approval(-a): string@$CODEX_APPROVAL_POLICIES  # When human approval is required
    --search                                                 # Enable live native web_search tool
    --no-alt-screen                                          # Run TUI inline, preserving scrollback
    --no-daemon                                              # Run without the shared background server
    ...codex-global-flags
]

# Queue a message for an existing session thread
export extern "codex queue" [
    --thread: string@codex-sessions.session  # Session UUID or exact session name
    --message: string                   # Non-empty message text to queue
    --resume                                 # Try resuming the thread after queueing
    ...codex-remote-flags
    --strict-config                          # Fail on unrecognized config.toml fields
    ...codex-shared-options
    ...codex-global-flags
]

# Archive a saved session by id or session name
export extern "codex archive" [
    target: string@codex-sessions.session(archived: "0")  # Unarchived session UUID or name
    ...codex-remote-flags
    --strict-config                                       # Fail on unrecognized config.toml fields
    ...codex-shared-options
    ...codex-global-flags
]

# Permanently delete a saved session by id or session name
export extern "codex delete" [
    target: string@codex-sessions.session  # Session UUID or name
    --force                                # Delete without prompting (target must be a UUID)
    ...codex-remote-flags
    --strict-config                        # Fail on unrecognized config.toml fields
    ...codex-shared-options
    ...codex-global-flags
]

# Inspect or migrate legacy local session rollouts to paginated thread history
export extern "codex migrate-rollouts" [
    --apply                          # Publish the migration (default is dry-run report)
    --thread*: string@codex-sessions.session  # Restrict to specific thread IDs
    --max-mib-per-second: int   # Throughput cap in MiB/s
    --json                           # Emit complete per-thread report as JSON
    --verbose                        # Print one line per inspected rollout
    ...codex-global-flags
]

# Unarchive a saved session by id or session name
export extern "codex unarchive" [
    target: string@codex-sessions.session(archived: "1")  # Archived session UUID or name
    ...codex-remote-flags
    --strict-config                                       # Fail on unrecognized config.toml fields
    ...codex-shared-options
    ...codex-global-flags
]

# Print help or version for `codex fork`
export extern "codex fork" [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print version
    )
]

# Fork a previous interactive session into a new thread
@at-most-one [--ask-for-approval --approve-for-me --not-so-yolo --dangerously-bypass-approvals-and-sandbox --yolo]
@at-most-one [--last --all]
export extern "codex fork" [
    session_id?: string@codex-sessions-here.session          # Session UUID to fork
    prompt?: string                                     # Optional prompt to send on fork
    --last                                                   # Fork the most recent session directly
    --all                                                    # Show sessions across all directories
    ...codex-remote-flags
    --strict-config                                          # Fail on unrecognized config.toml fields
    ...codex-shared-options
    --ask-for-approval(-a): string@$CODEX_APPROVAL_POLICIES  # When human approval is required
    --search                                                 # Enable live native web_search tool
    --no-alt-screen                                          # Run TUI inline, preserving scrollback
    --no-daemon                                              # Run without the shared background server
    ...codex-global-flags
]

# Browse and apply tasks from Codex Cloud
export extern "codex cloud" [
    --version(-V)  # Print version
    ...codex-global-flags
]

# Submit a new Codex Cloud task without launching the TUI
export extern "codex cloud exec" [
    query?: string                              # Task prompt to run in Codex Cloud
    --env: string                               # Target Cloud environment ID
    --attempts: int                             # Best-of-N assistant attempts
    --branch: string@codex-git-refs.ref(kind: branch)  # Git branch to run in Codex Cloud
    ...codex-global-flags
]

# Show the status of a Codex Cloud task
export extern "codex cloud status" [
    task_id: string  # Codex Cloud task identifier
    ...codex-global-flags
]

# List Codex Cloud tasks
export extern "codex cloud list" [
    --env: string     # Filter tasks by environment ID
    --limit: int      # Maximum tasks to return (1-20)
    --cursor: string  # Pagination cursor
    --json                 # Emit JSON instead of plain text
    ...codex-global-flags
]

# Apply the diff for a Codex Cloud task locally
export extern "codex cloud apply" [
    task_id: string  # Codex Cloud task identifier
    --attempt: int   # 1-based attempt number to apply
    ...codex-global-flags
]

# Show the unified diff for a Codex Cloud task
export extern "codex cloud diff" [
    task_id: string  # Codex Cloud task identifier
    --attempt: int   # 1-based attempt number to display
    ...codex-global-flags
]

# Internal responses API HTTP proxy
export extern "codex responses-api-proxy" [
    --port: int           # Port to listen on (ephemeral when omitted)
    --server-info: path        # Path to write single-line startup JSON
    --http-shutdown            # Enable `GET /shutdown` endpoint
    --upstream-url: string  # Upstream base URL to forward requests to
    --dump-dir: directory      # Directory for JSON request/response dumps
    --github-oidc              # Authenticate with GitHub Actions workload identity (token on stdin)
    --github-oidc-request-url: string  # ACTIONS_ID_TOKEN_REQUEST_URL of the runner
    --oidc-audience: string    # Audience of the OpenAI workload identity provider
    --identity-provider-id: string  # OpenAI workload identity provider id
    --service-account-id: string    # OpenAI service account id
    ...codex-global-flags
]

# Internal stdio-to-Unix-domain-socket relay
export extern "codex stdio-to-uds" [
    socket_path: path  # Unix domain socket to connect to
    ...codex-global-flags
]

# Run the standalone exec-server service
export extern "codex exec-server" [
    --strict-config                 # Fail on unrecognized config.toml fields
    --concurrent-requests: int # Max concurrent requests per connection
    --listen: string           # Transport URL (`ws://IP:PORT`, `stdio`, `stdio://`)
    --remote: string           # Base URL to register as a remote environment
    --environment-id: string   # Environment ID when registering remotely
    --name: string             # Human-readable environment name
    --use-agent-identity-auth       # Authenticate with CODEX_ACCESS_TOKEN Agent Identity
    --remote-transport: string@[noise direct]  # Transport of the remote executor connection (default noise)
    --registration-bearer-stdin     # Read one registration bearer from stdin
    --executor-credential-stdin     # Read rotating executor credentials from stdin
    --aws-sigv4                     # Sign registration and handshake requests with AWS SigV4
    --aws-profile: string           # AWS profile for SigV4
    --aws-region: string            # AWS signing region
    --aws-service: string           # AWS signing service (default execute-api)
    --linux-sandbox-pid-namespace: string@[isolate inherit]  # Linux PID namespace (default isolate)
    --linux-sandbox-transparent-tcp # Route sandboxed TCP through the SOCKS proxy (Linux)
    --tcp-upstream-proxy: string    # HTTP CONNECT proxy for raw TCP, host:port
    --proxy-private-ips-via-upstream  # Let private IP destinations use the upstream proxy
    --chatgpt-token-stdin           # Read a ChatGPT access token from stdin
    --chatgpt-account-id: string    # ChatGPT account id
    --ws-auth: string@[capability-token signed-bearer-token]  # WebSocket auth mode
    --ws-token-file: path           # Capability-token file
    --ws-token-sha256: string       # Hex SHA-256 digest of the capability token
    --ws-shared-secret-file: path   # Shared secret file for signed JWT bearer tokens
    --ws-issuer: string             # Expected JWT issuer
    --ws-audience: string           # Expected JWT audience
    --ws-max-clock-skew-seconds: int  # Maximum JWT clock skew in seconds
    --exit-on-stdin-close           # Exit when parent stdin pipe closes
    ...codex-global-flags
]

# Register an existing WebSocket exec-server as a remote environment
export extern "codex exec-server forward" [
    --connect: string          # Destination exec-server WebSocket URL
    --strict-config                 # Fail on unrecognized config.toml fields
    --remote: string           # Base URL to register as a remote environment
    --environment-id: string   # Environment ID when registering remotely
    --name: string             # Human-readable environment name
    --use-agent-identity-auth       # Authenticate with CODEX_ACCESS_TOKEN Agent Identity
    --remote-transport: string@[noise direct]  # Transport of the remote executor connection (default noise)
    --registration-bearer-stdin     # Read one registration bearer from stdin
    --executor-credential-stdin     # Read rotating executor credentials from stdin
    --aws-sigv4                     # Sign registration and handshake requests with AWS SigV4
    --aws-profile: string           # AWS profile for SigV4
    --aws-region: string            # AWS signing region
    --aws-service: string           # AWS signing service (default execute-api)
    --linux-sandbox-pid-namespace: string@[isolate inherit]  # Linux PID namespace (default isolate)
    --linux-sandbox-transparent-tcp # Route sandboxed TCP through the SOCKS proxy (Linux)
    --tcp-upstream-proxy: string    # HTTP CONNECT proxy for raw TCP, host:port
    --proxy-private-ips-via-upstream  # Let private IP destinations use the upstream proxy
    --exit-on-stdin-close           # Exit when parent stdin pipe closes
    ...codex-global-flags
]

# Inspect and toggle feature flags in `config.toml`
export extern "codex features" [
    ...codex-global-flags
]

# List known feature flags with their stage and effective state
export extern "codex features list" [
    ...codex-global-flags
]

# Enable a feature flag in `config.toml`
export extern "codex features enable" [
    feature: string@codex-features.feature(enabled: false)  # Feature key to enable
    ...codex-global-flags
]

# Disable a feature flag in `config.toml`
export extern "codex features disable" [
    feature: string@codex-features.feature(enabled: true)  # Feature key to disable
    ...codex-global-flags
]

# Show help for Codex or a subcommand
export extern "codex help" [
    ...command: string@[agents exec review login logout mcp plugin app-server remote-control app completion update doctor sandbox debug apply resume queue archive delete migrate-rollouts migrate-nfs-db unarchive fork cloud exec-server features mcp-server execpolicy responses-api-proxy stdio-to-uds]  # Subcommand path
]

# Launch the Codex Desktop app (macOS and Windows)
export extern "codex app" [
    workspace?: path  # Workspace directory or file to open
    --download-url: string  # Use this installer download URL
    ...codex-global-flags
]

# Migrate configured SQLite databases from WAL to DELETE mode in place
export extern "codex migrate-nfs-db" [
    --staging-dir: directory  # Local staging directory for database and WAL files
    ...codex-global-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
