# Completions for the Codex CLI (`codex`), written in the completion language and checked
# against codex-cli 0.165.0.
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
@refresh once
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
@refresh once
export def codex-profiles []: nothing -> table<profile: string, description: string> {
    let home = codex-home
    let tables = try { open ($home | path join config.toml) | get -o profiles | default {} | columns } catch { [] }
        | each {|p| {profile: $p, description: "[profiles] in config.toml"} }
    let layers = try { glob ($home | path join "*.config.toml") } catch { [] }
        | each {|f| {profile: ($f | path basename | str replace '.config.toml' ''), description: $"layer ($f | path basename)"} }
    $tables ++ $layers | uniq-by profile
}

# MCP servers configured in config.toml.
@refresh once
export def codex-mcp-servers []: nothing -> table<name: string, description: string> {
    try {
        open (codex-home | path join config.toml) | get -o mcp_servers | default {}
        | items {|name, s|
            let target = $s.url? | default ([$s.command?] ++ ($s.args? | default []) | compact | str join ' ')
            {name: $name, description: $target}
        }
    } catch { [] }
}

# Feature flags with their stage and effective state (`enabled` is "true" or "false").
@refresh once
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
    let db = glob ($home | path join "state_*.sqlite") | sort | last 1
    let rows = try {
        open $db.0
        | query db "select id, name, substr(title, 1, 60) as title, cwd, archived, updated_at from threads order by updated_at desc limit 80"
        | each {|t|
            let label = if ($t.name | is-not-empty) { $t.name } else { $t.title | str replace --all "\n" " " }
            {session: $t.id, archived: ($t.archived | into string), dir: $t.cwd, description: $"($label) — ($t.cwd | path basename), ($t.updated_at * 1_000_000_000 | into datetime | date humanize)"}
        }
    } catch { null }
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
        | each {|m| {name: ($m.name? | default ''), description: ($m.source? | default $m.root? | default '' | into string)} }
    } catch { [] }
}

# Plugins as `name@marketplace`: installed ones (`installed` is "true") and those the
# marketplaces offer.
@refresh 1min
export def codex-plugin-rows []: nothing -> table<plugin: string, installed: string, description: string> {
    let out = try { ^codex plugin list --json --available | complete } catch { {exit_code: 1} }
    if $out.exit_code != 0 { return [] }
    let row = {|p, installed|
        let name = $p.name? | default $p.id? | default ''
        let mkt = $p.marketplace? | default $p.marketplace_name? | default ''
        let id = if ($mkt | is-empty) or ($name | str contains '@') { $name } else { $"($name)@($mkt)" }
        {plugin: $id, installed: $installed, description: ($p.description? | default $p.version? | default '' | into string)}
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
    let branches = do { ^git for-each-ref --format='%(refname:short)%09%(subject)' refs/heads refs/remotes } | complete
    let commits = do { ^git log --max-count=50 --format='%h%x09%s' } | complete
    let rows = {|out, kind|
        if $out.exit_code != 0 { [] } else {
            $out.stdout | lines | split column "\t" ref description | insert kind $kind
        }
    }
    (do $rows $branches branch) ++ (do $rows $commits commit) | select ref kind description
}

const CODEX_SANDBOX_MODES = [
    [value description];
    [read-only "Read files only"]
    [workspace-write "Write inside the workspace"]
    [danger-full-access "No sandbox"]
]

const CODEX_APPROVAL_POLICIES = [
    [value description];
    [untrusted "Ask for anything not trusted"]
    [on-request "The model decides when to ask"]
    [never "Never ask; failures return to the model"]
]

const CODEX_EFFORTS = [[value description]; [minimal "Least reasoning"] [low "Light reasoning"] [medium "Balanced (default)"] [high "Deep reasoning"] [xhigh "Deepest reasoning"]]

# config.toml keys `-c` overrides commonly set, beyond the typed ones below.
const CODEX_CONFIG_KEYS = [
    [key description];
    [model_provider "Provider id from [model_providers]"]
    [model_reasoning_summary "auto, concise, detailed or none"]
    [model_verbosity "low, medium or high"]
    [model_context_window "Context window size in tokens"]
    [model_auto_compact_token_limit "Token count that triggers auto-compaction"]
    [service_tier "fast or flex"]
    [web_search "disabled, cached or live"]
    [hide_agent_reasoning "Hide reasoning events (true/false)"]
    [show_raw_agent_reasoning "Show raw reasoning (true/false)"]
    [file_opener "vscode, cursor, windsurf, vscode-insiders or none"]
    [notify "Command to run on notifications (TOML array)"]
    [instructions "Extra instructions"]
    [developer_instructions "Extra developer instructions"]
    [project_doc_max_bytes "Maximum bytes read from AGENTS.md"]
    [shell_environment_policy.inherit "all, core or none"]
    [sandbox_workspace_write.network_access "Allow network in workspace-write (true/false)"]
    [sandbox_workspace_write.writable_roots "Extra writable roots (TOML array)"]
    [history.persistence "save-all or none"]
    [tui.notifications "Desktop notifications (true/false)"]
    [otel.exporter "OpenTelemetry exporter"]
]

# `-c key=value`: typed values for the settings that have them, a feature toggle, or any
# other dotted key with a TOML value.
type codex-config-override = ["model=" model: string@codex-models.model]
    | ["profile=" profile: string@codex-profiles.profile]
    | ["model_reasoning_effort=" string@$CODEX_EFFORTS]
    | ["approval_policy=" string@$CODEX_APPROVAL_POLICIES]
    | ["sandbox_mode=" string@$CODEX_SANDBOX_MODES]
    | ["features." feature: string@codex-features.feature "=" string@["true" "false"]]
    | [key: string@$CODEX_CONFIG_KEYS.key "=" text]

# KEY=value for an MCP server's environment.
type codex-env-assign = [name: string@env "=" text]

# --- codex ----------------------------------------------------------------------------------------

# --help / --version instead of the usual arguments.
export extern codex [
  (
      --help(-h)  # Print help (see more with '--help')
    | --version(-V)  # Print version
  )
]

# Codex CLI
@at-most-one [--dangerously-bypass-approvals-and-sandbox --sandbox]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --ask-for-approval]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --approve-for-me]
@at-most-one [--approve-for-me --ask-for-approval]
export extern codex [
    prompt?: string@none  # Optional user prompt to start the session
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --remote: string@none  # Connect the TUI to a remote app server endpoint
    --remote-auth-token-env: string@env  # Name of the environment variable containing the bearer token to send to a remote app server websocket
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --image(-i): list<path>  # Optional image(s) to attach to the initial prompt
    --model(-m): string@codex-models.model  # Model the agent should use
    --oss  # Use open-source provider
    --local-provider: string@[lmstudio ollama]  # Specify which local provider to use (lmstudio or ollama). If not specified with --oss, will use config default or show selection
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --sandbox(-s): string@$CODEX_SANDBOX_MODES  # Select the sandbox policy to use when executing model-generated shell commands
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --cd(-C): directory@cwd  # Tell the agent to use the specified directory as its working root
    --add-dir*: directory  # Additional directories that should be writable alongside the primary workspace
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --approve-for-me  # Route approval requests through automatic review using the workspace-write sandbox
    --ask-for-approval(-a): string@$CODEX_APPROVAL_POLICIES  # Configure when the model requires human approval before executing a command
    --search  # Enable live web search. When enabled, the native Responses `web_search` tool is available to the model (no per‑call approval)
    --no-alt-screen  # Disable alternate screen mode
    --worktree  # Run the session in a new managed Git worktree
    --no-daemon  # Run without the shared background server
]

# Browse all agent sessions on the shared local app-server daemon
export extern "codex agents" [
    --remote: string@none  # Connect the TUI to a remote app server endpoint
    --remote-auth-token-env: string@env  # Name of the environment variable containing the bearer token to send to a remote app server websocket
    --cd(-C): directory@cwd  # Use this directory for new tasks on a remote server
    --no-alt-screen  # Disable alternate screen mode
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# --help / --version instead of the usual arguments.
export extern "codex exec" [
  (
      --help(-h)  # Print help (see more with '--help')
    | --version(-V)  # Print version
  )
]

# Run Codex non-interactively
@at-most-one [--dangerously-bypass-approvals-and-sandbox --sandbox]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --approve-for-me]
@at-most-one [--json --color]
export extern "codex exec" [
    prompt?: string@none  # Initial instructions for the agent. If not provided as an argument (or if `-` is used), instructions are read from stdin. If stdin is piped and a prompt is also provided, stdin is appended as a `<stdin>` block
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --image(-i): list<path>  # Optional image(s) to attach to the initial prompt
    --oss  # Use open-source provider
    --local-provider: string@[lmstudio ollama]  # Specify which local provider to use (lmstudio or ollama). If not specified with --oss, will use config default or show selection
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --sandbox(-s): string@$CODEX_SANDBOX_MODES  # Select the sandbox policy to use when executing model-generated shell commands
    --approve-for-me  # Route approval requests through automatic review using the workspace-write sandbox
    --cd(-C): directory@cwd  # Tell the agent to use the specified directory as its working root
    --add-dir*: directory  # Additional directories that should be writable alongside the primary workspace
    --model(-m): string@codex-models.model  # Model the agent should use
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --skip-git-repo-check  # Allow running Codex outside a Git repository
    --ephemeral  # Run without persisting session files to disk
    --ignore-user-config  # Do not load `$CODEX_HOME/config.toml`; auth still uses `CODEX_HOME`
    --ignore-rules  # Do not load user or project execpolicy `.rules` files
    --output-schema: path  # Path to a JSON Schema file describing the model's final response shape
    --color: string@[always never auto]  # Specifies color settings for use in the output
    --json  # Print events to stdout as JSONL
    --output-last-message(-o): path  # Specifies file where the last message from the agent should be written
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
]

# Resume a previous session by id or pick the most recent with --last
@at-most-one [--last --all]
export extern "codex exec resume" [
    session_id?: string@codex-sessions-here.session  # Conversation/session id (UUID) or thread name. UUIDs take precedence if it parses. If omitted, use --last to pick the most recent recorded session
    prompt?: string@none  # Prompt to send after resuming the session. If `-` is used, read from stdin
    --last  # Resume the most recent recorded session (newest) without specifying an id
    --all  # Show all sessions (disables cwd filtering)
    --image(-i): list<path>  # Optional image(s) to attach to the prompt sent after resuming
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --model(-m): string@codex-models.model  # Model the agent should use
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --skip-git-repo-check  # Allow running Codex outside a Git repository
    --ephemeral  # Run without persisting session files to disk
    --ignore-user-config  # Do not load `$CODEX_HOME/config.toml`; auth still uses `CODEX_HOME`
    --ignore-rules  # Do not load user or project execpolicy `.rules` files
    --output-schema: path  # Path to a JSON Schema file describing the model's final response shape
    --json  # Print events to stdout as JSONL
    --output-last-message(-o): path  # Specifies file where the last message from the agent should be written
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Fork a previous session by id into a new session
export extern "codex exec fork" [
    session_id: string@codex-sessions.session  # Conversation/session id (UUID) or thread name to fork
    prompt?: string@none  # Optional prompt to send after forking. If `-` is used, read from stdin
    --image(-i): list<path>  # Optional image(s) to attach to the prompt sent after forking
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --model(-m): string@codex-models.model  # Model the agent should use
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --skip-git-repo-check  # Allow running Codex outside a Git repository
    --ephemeral  # Run without persisting session files to disk
    --ignore-user-config  # Do not load `$CODEX_HOME/config.toml`; auth still uses `CODEX_HOME`
    --ignore-rules  # Do not load user or project execpolicy `.rules` files
    --output-schema: path  # Path to a JSON Schema file describing the model's final response shape
    --json  # Print events to stdout as JSONL
    --output-last-message(-o): path  # Specifies file where the last message from the agent should be written
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Run a code review against the current repository
export extern "codex exec review" [
    prompt?: string@none  # Custom review instructions. If `-` is used, read from stdin
    --uncommitted  # Review staged, unstaged, and untracked changes
    --base: string@codex-git-refs.ref(kind: branch)  # Review changes against the given base branch
    --commit: string@codex-git-refs.ref(kind: commit)  # Review the changes introduced by a commit
    --title: string@none  # Optional commit title to display in the review summary
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --model(-m): string@codex-models.model  # Model the agent should use
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --skip-git-repo-check  # Allow running Codex outside a Git repository
    --ephemeral  # Run without persisting session files to disk
    --ignore-user-config  # Do not load `$CODEX_HOME/config.toml`; auth still uses `CODEX_HOME`
    --ignore-rules  # Do not load user or project execpolicy `.rules` files
    --output-schema: path  # Path to a JSON Schema file describing the model's final response shape
    --json  # Print events to stdout as JSONL
    --output-last-message(-o): path  # Specifies file where the last message from the agent should be written
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Run a code review non-interactively
export extern "codex review" [
    prompt?: string@none  # Custom review instructions. If `-` is used, read from stdin
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --uncommitted  # Review staged, unstaged, and untracked changes
    --base: string@codex-git-refs.ref(kind: branch)  # Review changes against the given base branch
    --commit: string@codex-git-refs.ref(kind: commit)  # Review the changes introduced by a commit
    --title: string@none  # Optional commit title to display in the review summary
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Manage login
export extern "codex login" [
    --with-api-key  # Read the API key from stdin (e.g. `printenv OPENAI_API_KEY | codex login --with-api-key`)
    --with-access-token  # Read the access token from stdin (e.g. `printenv CODEX_ACCESS_TOKEN | codex login --with-access-token`)
    --api-key: string@none  # (deprecated) Previously accepted the API key directly; now exits with guidance to use --with-api-key
    --device-auth  # Sign in with a device code (for machines without a browser)
    --experimental_issuer: string@none  # EXPERIMENTAL: Use custom OAuth issuer base URL (advanced) Override the OAuth issuer base URL (advanced)
    --experimental_client-id: string@none  # EXPERIMENTAL: Use custom OAuth client ID (advanced)
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Show login status
export extern "codex login status" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Remove stored authentication credentials
export extern "codex logout" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Manage external MCP servers for Codex
export extern "codex mcp" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

export extern "codex mcp list" [
    --json  # Output the configured servers as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

export extern "codex mcp get" [
    name: string@codex-mcp-servers.name  # Name of the MCP server to display
    --json  # Output the server configuration as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

export extern "codex mcp add" [
    name: string@none  # Name for the MCP server configuration
    ...command: string@command  # Command to launch the MCP server. Use --url for a streamable HTTP server
    --env*: codex-env-assign  # Environment variable for a stdio server, KEY=value (repeatable)
    --url: string@none  # URL for a streamable HTTP MCP server
    --bearer-token-env-var: string@env  # Optional environment variable to read for a bearer token. Only valid with streamable HTTP servers
    --oauth-client-id: string@none  # Optional OAuth client identifier to use for this MCP server
    --oauth-client-registration: string@[auto cimd dcr]  # OAuth client-registration strategy for the immediate login only
    --oauth-resource: string@none  # Optional OAuth resource parameter to include during MCP login
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

export extern "codex mcp remove" [
    name: string@codex-mcp-servers.name  # Name of the MCP server configuration to remove
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

export extern "codex mcp login" [
    name: string@codex-mcp-servers.name  # Name of the MCP server to authenticate with oauth
    --scopes: string@none  # Comma-separated list of OAuth scopes to request
    --oauth-client-registration: string@[auto cimd dcr]  # OAuth client-registration strategy for this login only
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

export extern "codex mcp logout" [
    name: string@codex-mcp-servers.name  # Name of the MCP server to deauthenticate
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Manage Codex plugins
export extern "codex plugin" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Install a plugin from a configured marketplace snapshot
export extern "codex plugin add" [
    plugin: string@codex-marketplace-plugins.plugin  # Plugin selector to install: either PLUGIN@MARKETPLACE or PLUGIN with --marketplace
    --marketplace(-m): string@codex-marketplaces.name  # Configured marketplace name to use when PLUGIN does not include @MARKETPLACE
    --json  # Output install result as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# List plugins available from configured marketplace snapshots
export extern "codex plugin list" [
    --marketplace(-m): string@codex-marketplaces.name  # Only list plugins from this configured marketplace name
    --json  # Output plugin list as JSON
    --available  # Include uninstalled marketplace plugins in the JSON output
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Add, list, upgrade, or remove configured plugin marketplaces
export extern "codex plugin marketplace" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Add a local or Git marketplace to the configured marketplace sources
export extern "codex plugin marketplace add" [
    source: string@none  # Marketplace source: a local path, owner/repo[@ref], HTTPS Git URL, or SSH Git URL
    --ref: string@none  # Git ref to fetch for Git marketplace sources
    --sparse*: string@none  # Sparse checkout path for Git marketplace sources. Can be repeated
    --json  # Output add result as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# List plugin marketplaces Codex is currently considering and their roots
export extern "codex plugin marketplace list" [
    --json  # Output marketplace list as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Refresh configured Git marketplace snapshots
export extern "codex plugin marketplace upgrade" [
    marketplace_name?: string@codex-marketplaces.name  # Optional configured marketplace name to upgrade. Omit to upgrade all Git marketplaces
    --json  # Output upgrade result as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Remove a configured marketplace source by name
export extern "codex plugin marketplace remove" [
    marketplace_name: string@codex-marketplaces.name  # Configured marketplace name to remove
    --json  # Output remove result as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Remove an installed plugin from local config and cache
export extern "codex plugin remove" [
    plugin: string@codex-plugins.plugin  # Plugin selector to remove: either PLUGIN@MARKETPLACE or PLUGIN with --marketplace
    --marketplace(-m): string@codex-marketplaces.name  # Marketplace name to use when PLUGIN does not include @MARKETPLACE
    --json  # Output remove result as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Start Codex as an MCP server (stdio)
export extern "codex mcp-server" [
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# [experimental] Run the app server or related tooling
export extern "codex app-server" [
    --code-mode-host: string@none  # Connect to a remote code-mode host instead of starting a local host
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --listen: string@none  # Transport endpoint URL. Supported values: `stdio://` (default), `unix://`, `unix://PATH`, `ws://IP:PORT`, `off`
    --stdio  # Use stdio as the transport (equivalent to `--listen stdio://`)
    --remote-control  # Enable remote control for this app-server process without changing persistence
    --analytics-default-enabled  # Controls whether analytics are enabled by default
    --ws-auth: string@[capability-token signed-bearer-token]  # Websocket auth mode for non-loopback listeners
    --ws-token-file: path  # Absolute path to the capability-token file
    --ws-token-sha256: string@none  # Hex-encoded SHA-256 digest of the capability token
    --ws-shared-secret-file: path  # Absolute path to the shared secret file for signed JWT bearer tokens
    --ws-issuer: string@none  # Expected issuer for signed JWT bearer tokens
    --ws-audience: string@none  # Expected audience for signed JWT bearer tokens
    --ws-max-clock-skew-seconds: int@none  # Maximum clock skew when validating signed JWT bearer tokens
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Manage the local app-server daemon
export extern "codex app-server daemon" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Install durable local app-server management for SSH-driven use
export extern "codex app-server daemon bootstrap" [
    --remote-control  # Launch the managed app-server with remote control enabled
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Start the local app server daemon if it is not already running
export extern "codex app-server daemon start" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Restart the local app server daemon
export extern "codex app-server daemon restart" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Enable remote control for future starts and a currently running managed daemon
export extern "codex app-server daemon enable-remote-control" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Disable remote control for future starts and a currently running managed daemon
export extern "codex app-server daemon disable-remote-control" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Stop the local app server daemon
export extern "codex app-server daemon stop" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Print local CLI and running app-server versions as JSON
export extern "codex app-server daemon version" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# [internal] Run the detached pid-backed standalone updater loop
export extern "codex app-server daemon pid-update-loop" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Proxy stdio bytes to the running app-server control socket
export extern "codex app-server proxy" [
    --sock: path  # Path to the app-server Unix domain socket to connect to
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# [experimental] Generate TypeScript bindings for the app server protocol
export extern "codex app-server generate-ts" [
    --out(-o): path  # Output directory where .ts files will be written
    --prettier(-p): path  # Optional path to the Prettier executable to format generated files
    --experimental  # Include experimental methods and fields in the generated output
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# [experimental] Generate JSON Schema for the app server protocol
export extern "codex app-server generate-json-schema" [
    --out(-o): path  # Output directory where the schema bundle will be written
    --experimental  # Include experimental methods and fields in the generated output
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# [internal] Generate internal JSON Schema artifacts for Codex tooling
export extern "codex app-server generate-internal-json-schema" [
    --out(-o): path  # Output directory where internal JSON Schema artifacts will be written
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# [experimental] Manage the app-server daemon with remote control enabled
export extern "codex remote-control" [
    --json  # Emit machine-readable JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Start the app-server daemon with remote control enabled
export extern "codex remote-control start" [
    --json  # Emit machine-readable JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Stop the app-server daemon
export extern "codex remote-control stop" [
    --json  # Emit machine-readable JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Create and print a short-lived manual pairing code
export extern "codex remote-control pair" [
    --json  # Emit machine-readable JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Generate shell completion scripts
export extern "codex completion" [
    shell?: string@[bash elvish fish powershell zsh nushell]  # Shell to generate completions for
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Update Codex to the latest version
export extern "codex update" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Diagnose local Codex installation, config, auth, and runtime health
export extern "codex doctor" [
    --json  # Emit a redacted machine-readable report
    --summary  # Only show grouped check rows and the final count summary
    --all  # Expand long lists in detailed human output
    --no-color  # Disable ANSI color in human output
    --ascii  # Use ASCII status labels and separators in human output
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Run commands within a Codex-provided sandbox
export extern "codex sandbox" [
    ...command: string@command  # Full command args to run under the Linux sandbox
    --sandbox-state-json: string@none  # JSON value from `codex/sandbox-state-meta` to apply directly
    --sandbox-state-readable-root*: directory  # Add a readable root to the supplied sandbox state. Repeat for multiple roots
    --sandbox-state-disable-network  # Disable direct network access in the supplied sandbox state
    --permission-profile(-P): string@none  # Named permissions profile to apply from the active configuration stack
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --cd(-C): directory@cwd  # Working directory used for profile resolution and command execution
    --include-managed-config  # Include managed requirements while resolving an explicit permissions profile
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Debugging tools
export extern "codex debug" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Render the raw model catalog as JSON
export extern "codex debug models" [
    --bundled  # Skip refresh and dump only the bundled catalog shipped with this binary
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Tooling: helps debug the app server
export extern "codex debug app-server" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

export extern "codex debug app-server send-message-v2" [
    user_message: string@none  # The message to send
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Render the model-visible prompt input list as JSON
export extern "codex debug prompt-input" [
    prompt?: string@none  # Optional user prompt to append after session context
    --image(-i): list<path>  # Optional image(s) to attach to the user prompt
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Replay a rollout trace bundle and write reduced state JSON
export extern "codex debug trace-reduce" [
    trace_bundle: path  # Trace bundle directory containing manifest.json and trace.jsonl
    --output(-o): path  # Output path for reduced RolloutTrace JSON. Defaults to TRACE_BUNDLE/state.json
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Internal: reset local memory state for a fresh start
export extern "codex debug clear-memories" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Execpolicy tooling
export extern "codex execpolicy" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Check execpolicy files against a command
export extern "codex execpolicy check" [
    ...command: string@command  # Command tokens to check against the policy
    --rules(-r)*: path  # Paths to execpolicy rule files to evaluate (repeatable)
    --pretty  # Pretty-print the JSON output
    --resolve-host-executables  # Resolve absolute program paths against basename rules, gated by any `host_executable()` definitions in the loaded policy files
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Apply the latest diff produced by Codex agent as a `git apply` to your local working tree
export extern "codex apply" [
    task_id: string@none  # The Codex task whose diff to apply
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# --help / --version instead of the usual arguments.
export extern "codex resume" [
  (
      --help(-h)  # Print help (see more with '--help')
    | --version(-V)  # Print version
  )
]

# Resume a previous interactive session (picker by default; use --last to continue the most recent)
@at-most-one [--dangerously-bypass-approvals-and-sandbox --sandbox]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --ask-for-approval]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --approve-for-me]
@at-most-one [--approve-for-me --ask-for-approval]
@at-most-one [--last --all]
export extern "codex resume" [
    session_id?: string@codex-sessions-here.session  # Session id (UUID) or session name. UUIDs take precedence if it parses. If omitted, use --last to pick the most recent recorded session
    prompt?: string@none  # Optional user prompt to start the session
    --last  # Continue the most recent session without showing the picker
    --all  # Show all sessions (disables cwd filtering and shows CWD column)
    --include-non-interactive  # Include non-interactive sessions in the resume picker and --last selection
    --remote: string@none  # Connect the TUI to a remote app server endpoint
    --remote-auth-token-env: string@env  # Name of the environment variable containing the bearer token to send to a remote app server websocket
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --image(-i): list<path>  # Optional image(s) to attach to the initial prompt
    --model(-m): string@codex-models.model  # Model the agent should use
    --oss  # Use open-source provider
    --local-provider: string@[lmstudio ollama]  # Specify which local provider to use (lmstudio or ollama). If not specified with --oss, will use config default or show selection
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --sandbox(-s): string@$CODEX_SANDBOX_MODES  # Select the sandbox policy to use when executing model-generated shell commands
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --cd(-C): directory@cwd  # Tell the agent to use the specified directory as its working root
    --add-dir*: directory  # Additional directories that should be writable alongside the primary workspace
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --approve-for-me  # Route approval requests through automatic review using the workspace-write sandbox
    --ask-for-approval(-a): string@$CODEX_APPROVAL_POLICIES  # Configure when the model requires human approval before executing a command
    --search  # Enable live web search. When enabled, the native Responses `web_search` tool is available to the model (no per‑call approval)
    --no-alt-screen  # Disable alternate screen mode
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
]

# Queue a message for an existing session
@at-most-one [--dangerously-bypass-approvals-and-sandbox --sandbox]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --approve-for-me]
export extern "codex queue" [
    --thread*: string@codex-sessions.session  # Session UUID or exact session name
    --message: string@none  # Message text to queue
    --remote: string@none  # Connect the TUI to a remote app server endpoint
    --remote-auth-token-env: string@env  # Name of the environment variable containing the bearer token to send to a remote app server websocket
    --image(-i): list<path>  # Optional image(s) to attach to the initial prompt
    --model(-m): string@codex-models.model  # Model the agent should use
    --oss  # Use open-source provider
    --local-provider: string@[lmstudio ollama]  # Specify which local provider to use (lmstudio or ollama). If not specified with --oss, will use config default or show selection
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --sandbox(-s): string@$CODEX_SANDBOX_MODES  # Select the sandbox policy to use when executing model-generated shell commands
    --approve-for-me  # Route approval requests through automatic review using the workspace-write sandbox
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --cd(-C): directory@cwd  # Tell the agent to use the specified directory as its working root
    --add-dir*: directory  # Additional directories that should be writable alongside the primary workspace
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Archive a saved session by id or session name
@at-most-one [--dangerously-bypass-approvals-and-sandbox --sandbox]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --approve-for-me]
export extern "codex archive" [
    target: string@codex-sessions.session(archived: "0")  # Session id (UUID) or session name. UUIDs take precedence if it parses
    --remote: string@none  # Connect the TUI to a remote app server endpoint
    --remote-auth-token-env: string@env  # Name of the environment variable containing the bearer token to send to a remote app server websocket
    --image(-i): list<path>  # Optional image(s) to attach to the initial prompt
    --model(-m): string@codex-models.model  # Model the agent should use
    --oss  # Use open-source provider
    --local-provider: string@[lmstudio ollama]  # Specify which local provider to use (lmstudio or ollama). If not specified with --oss, will use config default or show selection
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --sandbox(-s): string@$CODEX_SANDBOX_MODES  # Select the sandbox policy to use when executing model-generated shell commands
    --approve-for-me  # Route approval requests through automatic review using the workspace-write sandbox
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --cd(-C): directory@cwd  # Tell the agent to use the specified directory as its working root
    --add-dir*: directory  # Additional directories that should be writable alongside the primary workspace
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Permanently delete a saved session by id or session name
@at-most-one [--dangerously-bypass-approvals-and-sandbox --sandbox]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --approve-for-me]
export extern "codex delete" [
    target: string@codex-sessions.session  # Session id (UUID) or session name. UUIDs take precedence if it parses
    --remote: string@none  # Connect the TUI to a remote app server endpoint
    --remote-auth-token-env: string@env  # Name of the environment variable containing the bearer token to send to a remote app server websocket
    --image(-i): list<path>  # Optional image(s) to attach to the initial prompt
    --model(-m): string@codex-models.model  # Model the agent should use
    --oss  # Use open-source provider
    --local-provider: string@[lmstudio ollama]  # Specify which local provider to use (lmstudio or ollama). If not specified with --oss, will use config default or show selection
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --sandbox(-s): string@$CODEX_SANDBOX_MODES  # Select the sandbox policy to use when executing model-generated shell commands
    --approve-for-me  # Route approval requests through automatic review using the workspace-write sandbox
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --cd(-C): directory@cwd  # Tell the agent to use the specified directory as its working root
    --add-dir*: directory  # Additional directories that should be writable alongside the primary workspace
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --force  # Delete without prompting. SESSION must be a UUID
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Inspect or migrate legacy local sessions to paginated thread history
export extern "codex migrate-rollouts" [
    --apply  # Publish the migration. Without this flag the command only reports eligible sessions
    --thread*: string@codex-sessions.session  # Restrict inspection or migration to one or more thread IDs
    --max-mib-per-second: int@none  # Limit aggregate rollout read and write throughput, in MiB per second
    --json  # Emit the complete per-thread report as JSON
    --verbose  # Print one line for every inspected rollout
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Unarchive a saved session by id or session name
@at-most-one [--dangerously-bypass-approvals-and-sandbox --sandbox]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --approve-for-me]
export extern "codex unarchive" [
    target: string@codex-sessions.session(archived: "1")  # Session id (UUID) or session name. UUIDs take precedence if it parses
    --remote: string@none  # Connect the TUI to a remote app server endpoint
    --remote-auth-token-env: string@env  # Name of the environment variable containing the bearer token to send to a remote app server websocket
    --image(-i): list<path>  # Optional image(s) to attach to the initial prompt
    --model(-m): string@codex-models.model  # Model the agent should use
    --oss  # Use open-source provider
    --local-provider: string@[lmstudio ollama]  # Specify which local provider to use (lmstudio or ollama). If not specified with --oss, will use config default or show selection
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --sandbox(-s): string@$CODEX_SANDBOX_MODES  # Select the sandbox policy to use when executing model-generated shell commands
    --approve-for-me  # Route approval requests through automatic review using the workspace-write sandbox
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --cd(-C): directory@cwd  # Tell the agent to use the specified directory as its working root
    --add-dir*: directory  # Additional directories that should be writable alongside the primary workspace
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# --help / --version instead of the usual arguments.
export extern "codex fork" [
  (
      --help(-h)  # Print help (see more with '--help')
    | --version(-V)  # Print version
  )
]

# Fork a previous interactive session (picker by default; use --last to fork the most recent)
@at-most-one [--dangerously-bypass-approvals-and-sandbox --sandbox]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --ask-for-approval]
@at-most-one [--dangerously-bypass-approvals-and-sandbox --approve-for-me]
@at-most-one [--approve-for-me --ask-for-approval]
@at-most-one [--last --all]
export extern "codex fork" [
    session_id?: string@codex-sessions-here.session  # Conversation/session id (UUID). When provided, forks this session. If omitted, use --last to pick the most recent recorded session
    prompt?: string@none  # Optional user prompt to start the session
    --last  # Fork the most recent session without showing the picker
    --all  # Show all sessions (disables cwd filtering and shows CWD column)
    --remote: string@none  # Connect the TUI to a remote app server endpoint
    --remote-auth-token-env: string@env  # Name of the environment variable containing the bearer token to send to a remote app server websocket
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --image(-i): list<path>  # Optional image(s) to attach to the initial prompt
    --model(-m): string@codex-models.model  # Model the agent should use
    --oss  # Use open-source provider
    --local-provider: string@[lmstudio ollama]  # Specify which local provider to use (lmstudio or ollama). If not specified with --oss, will use config default or show selection
    --profile(-p): string@codex-profiles.profile  # Layer $CODEX_HOME/<name>.config.toml on top of the base user config
    --sandbox(-s): string@$CODEX_SANDBOX_MODES  # Select the sandbox policy to use when executing model-generated shell commands
    --dangerously-bypass-hook-trust  # Run enabled hooks without requiring persisted hook trust for this invocation. DANGEROUS. Intended only for automation that already vets hook sources
    --cd(-C): directory@cwd  # Tell the agent to use the specified directory as its working root
    --add-dir*: directory  # Additional directories that should be writable alongside the primary workspace
    --dangerously-bypass-approvals-and-sandbox  # Skip all confirmation prompts and execute commands without sandboxing. EXTREMELY DANGEROUS. Intended solely for running in environments that are externally sandboxed
    --approve-for-me  # Route approval requests through automatic review using the workspace-write sandbox
    --ask-for-approval(-a): string@$CODEX_APPROVAL_POLICIES  # Configure when the model requires human approval before executing a command
    --search  # Enable live web search. When enabled, the native Responses `web_search` tool is available to the model (no per‑call approval)
    --no-alt-screen  # Disable alternate screen mode
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
]

# --help / --version instead of the usual arguments.
export extern "codex cloud" [
  (
      --help(-h)  # Print help (see more with '--help')
    | --version(-V)  # Print version
  )
]

# [EXPERIMENTAL] Browse tasks from Codex Cloud and apply changes locally
export extern "codex cloud" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
]

# Submit a new Codex Cloud task without launching the TUI
export extern "codex cloud exec" [
    query?: string@none  # Task prompt to run in Codex Cloud
    --env: string@none  # Target environment identifier (see `codex cloud` to browse)
    --attempts: int@none  # Number of assistant attempts (best-of-N)
    --branch: string@none  # Git branch to run in Codex Cloud (defaults to current branch)
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Show the status of a Codex Cloud task
export extern "codex cloud status" [
    task_id: string@none  # Codex Cloud task identifier to inspect
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# List Codex Cloud tasks
export extern "codex cloud list" [
    --env: string@none  # Filter tasks by environment identifier
    --limit: int@none  # Maximum number of tasks to return (1-20)
    --cursor: string@none  # Pagination cursor returned by a previous call
    --json  # Emit JSON instead of plain text
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Apply the diff for a Codex Cloud task locally
export extern "codex cloud apply" [
    task_id: string@none  # Codex Cloud task identifier to apply
    --attempt: int@none  # Attempt number to apply (1-based)
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Show the unified diff for a Codex Cloud task
export extern "codex cloud diff" [
    task_id: string@none  # Codex Cloud task identifier to display
    --attempt: int@none  # Attempt number to display (1-based)
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Internal: run the responses API proxy
export extern "codex responses-api-proxy" [
    --port: int@none  # Port to listen on. If not set, an ephemeral port is used
    --server-info: path  # Path to a JSON file to write startup info (single line). Includes {"port": <u16>}
    --http-shutdown  # Enable HTTP shutdown endpoint at GET /shutdown
    --upstream-url: string@none  # Absolute URL the proxy should forward requests to (defaults to OpenAI)
    --dump-dir: path  # Directory where request/response dumps should be written as JSON
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Internal: relay stdio to a Unix domain socket
export extern "codex stdio-to-uds" [
    socket_path: path  # Path to the Unix domain socket to connect to
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# [EXPERIMENTAL] Run the standalone exec-server service
export extern "codex exec-server" [
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --concurrent-requests: int@none  # Maximum number of requests to process concurrently on each connection
    --listen: string@none  # Transport endpoint URL. Supported values: `ws://IP:PORT` (default), `stdio`, `stdio://`
    --remote: string@none  # Register this exec-server as a remote environment using the given base URL
    --environment-id: string@none  # Environment id to attach to when registering remotely
    --name: string@none  # Human-readable environment name
    --use-agent-identity-auth  # Use Agent Identity auth from CODEX_ACCESS_TOKEN for remote registration
    --exit-on-stdin-close  # Exit when the parent-owned standard-input pipe closes
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Register an existing WebSocket exec-server as a remote environment
export extern "codex exec-server forward" [
    --connect: string@none  # Destination exec-server WebSocket URL
    --strict-config  # Error out when config.toml contains fields that are not recognized by this version of Codex
    --remote: string@none  # Register this exec-server as a remote environment using the given base URL
    --environment-id: string@none  # Environment id to attach to when registering remotely
    --name: string@none  # Human-readable environment name
    --use-agent-identity-auth  # Use Agent Identity auth from CODEX_ACCESS_TOKEN for remote registration
    --exit-on-stdin-close  # Exit when the parent-owned standard-input pipe closes
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Inspect feature flags
export extern "codex features" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# List known features with their stage and effective state
export extern "codex features list" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Enable a feature in config.toml
export extern "codex features enable" [
    feature: string@codex-features.feature(enabled: false)  # Feature key to update (for example: unified_exec)
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Disable a feature in config.toml
export extern "codex features disable" [
    feature: string@codex-features.feature(enabled: true)  # Feature key to update (for example: unified_exec)
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --enable*: string@codex-features.feature(enabled: false)  # Enable a feature (repeatable), like `-c features.<name>=true`
    --disable*: string@codex-features.feature(enabled: true)  # Disable a feature (repeatable), like `-c features.<name>=false`
    --help(-h)  # Print help (see more with '--help')
]

# Print this message or the help of the given subcommand(s)
export extern "codex help" [
    ...command: string@[agents exec review login logout mcp plugin app-server remote-control app completion update doctor sandbox debug apply resume queue archive delete migrate-rollouts migrate-nfs-db unarchive fork cloud exec-server features mcp-server execpolicy responses-api-proxy stdio-to-uds]  # Subcommand to show help for
]

# Launch the Desktop app (opens the app installer if missing)
export extern "codex app" [
    path?: path  # Workspace path to open
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --help(-h)  # Print help
]

# [experimental] Migrate configured SQLite databases to DELETE mode in place
export extern "codex migrate-nfs-db" [
    --config(-c)*: codex-config-override  # Override a config.toml value, key=value (dotted keys reach nested tables; the value is parsed as TOML)
    --staging-dir: path  # Directory with room for the database and WAL files
    --help(-h)  # Print help
]
