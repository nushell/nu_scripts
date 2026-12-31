# Completions for Claude Code (`claude`), written in the completion language and checked
# against `claude --help` 2.1.303.
#
# Sources: models, permission modes and built-in tools are constant tables; MCP servers come
# from ~/.claude.json and .mcp.json, plugins and marketplaces from ~/.claude/plugins, agents
# from the agent directories, saved conversations from ~/.claude/projects, and running
# sessions from `claude agents --json`. `$env.CLAUDE_CONFIG_DIR` replaces ~/.claude.
#
# Load with `use claude-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

# Claude Code's configuration directory.
def claude-config-dir []: nothing -> path {
    $env.CLAUDE_CONFIG_DIR? | default ($nu.home-dir | path join .claude) | path expand
}

# The global configuration file (~/.claude.json, or .claude.json in CLAUDE_CONFIG_DIR).
def claude-global-config []: nothing -> path {
    if $env.CLAUDE_CONFIG_DIR? != null {
        $env.CLAUDE_CONFIG_DIR | path join .claude.json | path expand
    } else {
        $nu.home-dir | path join .claude.json
    }
}

# MCP servers configured for the user, for this project (local) and in .mcp.json (project),
# with the scope `claude mcp remove --scope` takes.
export def claude-mcp-servers []: nothing -> table<name: string, scope: string, description: string> {
    let describe = {|scope|
        items {|name, cfg|
            let target = $cfg.url? | default ([$cfg.command?] ++ ($cfg.args? | default []) | compact | str join " ")
            {name: $name, scope: $scope, description: $"($scope): ($cfg.type? | default stdio) ($target)"}
        }
    }
    let cfg = try { open (claude-global-config) } catch { {} }
    let user = $cfg.mcpServers? | default {} | do $describe user
    let local = $cfg.projects? | default {} | get -o $env.PWD | get -o mcpServers | default {} | do $describe local
    let project = try { open .mcp.json | get -o mcpServers | default {} | do $describe project } catch { [] }
    [$user $local $project] | flatten
}

# Installed plugins as `name@marketplace`, one row per installation scope.
export def claude-plugins []: nothing -> table<plugin: string, scope: string, description: string> {
    try {
        open (claude-config-dir | path join plugins installed_plugins.json)
        | get plugins
        | items {|plugin, installs|
            $installs | each {|i|
                {plugin: $plugin, scope: ($i.scope? | default user), description: $"($i.scope? | default user) ($i.version? | default '')"}
            }
        }
        | flatten
    } catch { [] }
}

# Configured plugin marketplaces and where they come from.
export def claude-marketplaces []: nothing -> table<name: string, description: string> {
    try {
        open (claude-config-dir | path join plugins known_marketplaces.json)
        | items {|name, m|
            let src = $m.source? | default {}
            {name: $name, description: ($src.repo? | default $src.url? | default $src.path? | default "")}
        }
    } catch { [] }
}

# Plugins the configured marketplaces offer, as `name@marketplace`.
export def claude-marketplace-plugins []: nothing -> table<plugin: string, marketplace: string, description: string> {
    try {
        open (claude-config-dir | path join plugins known_marketplaces.json)
        | items {|marketplace, m|
            try {
                open ($m.installLocation | path join .claude-plugin marketplace.json)
                | get plugins
                | each {|p| {plugin: $"($p.name)@($marketplace)", marketplace: $marketplace, description: ($p.description? | default "")} }
            } catch { [] }
        }
        | flatten
    } catch { [] }
}

const CLAUDE_BUILTIN_AGENTS = [
    [agent description];
    [general-purpose "Built-in: research and multi-step tasks"]
    [Explore "Built-in: read-only codebase search"]
    [Plan "Built-in: implementation planning"]
    [statusline-setup "Built-in: configure the status line"]
]

# Agents: the built-in ones and those defined in the user and project agent directories.
export def claude-agents []: nothing -> table<agent: string, description: string> {
    let defined = [[dir origin]; [(claude-config-dir | path join agents) user] [(".claude/agents" | path expand) project]]
        | each {|d|
            try { glob ($d.dir | path join "*.md") } catch { [] }
            | each {|f| {agent: ($f | path parse | get stem), description: $d.origin} }
        }
        | flatten
    $defined ++ $CLAUDE_BUILTIN_AGENTS | uniq-by agent
}

# Saved conversations of this directory, newest first: what `--resume` takes.
export def claude-sessions []: nothing -> table<session: string, description: string> {
    let slug = $env.PWD | str replace --all --regex '[^A-Za-z0-9]' '-'
    try {
        %ls (claude-config-dir | path join projects $slug "*.jsonl" | into glob)
        | sort-by modified --reverse
        | first 50
        | each {|f| {session: ($f.name | path parse | get stem), description: $"saved ($f.modified | date humanize)"} }
    } catch { [] }
}

# Running and finished sessions `claude agents` lists: what attach, logs, stop and rm take.
@refresh 5sec
export def claude-running []: nothing -> table<session: string, description: string> {
    let out = try { ^claude agents --json --all | complete } catch { {exit_code: 1} }
    if $out.exit_code != 0 { return [] }
    try {
        $out.stdout | from json | each {|s|
            {session: $s.name, description: $"($s.status? | default '') ($s.kind? | default '') ($s.cwd? | default '')"}
        }
    } catch { [] }
}

const CLAUDE_MODELS = {
    fable: "Latest Fable"
    opus: "Latest Opus"
    sonnet: "Latest Sonnet"
    haiku: "Latest Haiku"
    opusplan: "Opus while planning, Sonnet otherwise"
    default: "Account default"
    claude-fable-5-1: "Claude Fable 5.1"
    claude-opus-5-5: "Claude Opus 5.5"
    claude-sonnet-5-5: "Claude Sonnet 5.5"
    claude-haiku-5-5: "Claude Haiku 5.5"
}

const CLAUDE_PERMISSION_MODES = {
    manual: "Ask before each tool use (default)"
    acceptEdits: "Accept file edits without asking"
    auto: "Let the classifier approve safe actions"
    plan: "Plan only: no edits or commands"
    dontAsk: "Deny anything not already allowed"
    bypassPermissions: "Skip every permission check"
}

const CLAUDE_EFFORTS = {
    low: "Fastest, least thinking"
    medium: "Balanced"
    high: "More thinking"
    xhigh: "Even more thinking"
    max: "Most thinking"
}

const CLAUDE_TOOLS = [
    [tool description];
    [Agent "Run a subagent"]
    [AskUserQuestion "Ask the user a question"]
    [Bash "Run shell commands"]
    [CronCreate "Schedule a recurring prompt"]
    [CronDelete "Cancel a scheduled cron job"]
    [CronList "List scheduled cron jobs"]
    [Edit "Edit files"]
    [EnterPlanMode "Enter plan mode"]
    [EnterWorktree "Create and enter an isolated git worktree"]
    [ExitPlanMode "Leave plan mode"]
    [ExitWorktree "Exit a git worktree session"]
    [Glob "Find files by pattern"]
    [Grep "Search file contents"]
    [ListMcpResources "List resources exposed by MCP servers"]
    [LSP "Language server queries"]
    [Monitor "Watch background output"]
    [NotebookEdit "Edit Jupyter notebooks"]
    [PowerShell "Run PowerShell commands"]
    [Read "Read files"]
    [ReadMcpResource "Read a specific MCP resource"]
    [RemoteTrigger "Manage scheduled remote agent triggers"]
    [ScheduleWakeup "Schedule a delayed wakeup in dynamic mode"]
    [Skill "Run a skill"]
    [TaskCreate "Create a structured task"]
    [TaskGet "Read a structured task"]
    [TaskList "List structured tasks"]
    [TaskStop "Stop a running background task"]
    [TaskUpdate "Update a structured task"]
    [TodoWrite "Keep a todo list"]
    [ToolSearch "Load deferred tools"]
    [WebFetch "Fetch web pages"]
    [WebSearch "Search the web"]
    [Write "Write files"]
    [default "Every built-in tool (--tools)"]
]

# Tools: the built-in ones, and each MCP server's tools as `mcp__<server>`.
export def claude-tools []: nothing -> table<tool: string, description: string> {
    $CLAUDE_TOOLS ++ (claude-mcp-servers | each {|s| {tool: $"mcp__($s.name)", description: $"MCP server ($s.name)"} })
}

# A tool permission rule: a tool, optionally with a specifier (`Bash(git *)`, `Read(./src/**)`),
# or an MCP tool (`mcp__server__tool`).
type claude-tool-rule = [tool: string@claude-tools.tool ("(" text ")")?] | ["mcp__" text]

# KEY=value for an MCP server's environment.
type claude-env-assign = [name: string@env "=" text]

# key=value for plugin userConfig options.
type claude-kv-config = [key: string "=" value: text]

# Plugin selector for `claude plugin install`: `name@marketplace`, `pkg@npm`, or bare name.
type claude-plugin-spec = string@claude-marketplace-plugins.plugin
    | [name: string "@" (marketplace: string@claude-marketplaces.name | "npm")]

const CLAUDE_HEADERS = [
    [header description];
    [Authorization "Credentials, e.g. Bearer <token>"]
    [Content-Type "Payload media type, e.g. application/json"]
    [X-Api-Key "API key"]
    [Accept "Accepted media types"]
    [User-Agent "Client name"]
]

# `Name: value` HTTP header.
type claude-header = [header: string@$CLAUDE_HEADERS ":" text]

# file_id:relative_path, a file resource to download at startup.
type claude-file-spec = [file_id: string ":" path]

const CLAUDE_OUTPUT_FORMATS = {
    text: "Plain text (default)"
    json: "Single JSON result"
    stream-json: "Realtime streaming JSON"
}
const CLAUDE_INPUT_FORMATS = {
    text: "Plain text (default)"
    stream-json: "Realtime streaming input"
}
const CLAUDE_PROMPT_TARGETS = {
    host: "The SDK host or --permission-prompt-tool"
    none: "Deny anything that would prompt"
}
const CLAUDE_SCOPES = {
    local: "This project, only for you (default)"
    project: "This project, shared in .mcp.json"
    user: "All your projects"
}
const CLAUDE_PLUGIN_SCOPES = {
    user: "All your projects (default)"
    project: "This project, shared"
    local: "This project, only for you"
}

# --- claude ---------------------------------------------------------------------------------------

# Help or the version instead of a session
@example "Execute with prompt" "claude prompt"
@example "Create commit with command" "claude commit"
@example "Get the list of configurations" "claude config list"
@example "Continue the most recent session" "claude -c"
@example "Interactively select a session to continue" "claude -r"
export extern claude [
    (
        --help(-h)       # Display help
        | --version(-v)  # Print the version
    )
]

# Claude Code: starts an interactive session by default; -p/--print prints the response and exits
@at-most-one [--continue --resume --from-pr --teleport --cloud --session-id]
@at-most-one [--background --bg --print]
@at-most-one [--dangerously-skip-permissions --permission-mode]
export extern claude [
    prompt?: string                              # Your prompt
    --add-dir: ...directory                           # Additional directories to allow tool access to
    --agent: string@claude-agents.agent               # Agent for the session (overrides the 'agent' setting)
    --agents: string                             # JSON object defining custom agents (with --print, a file holding one)
    --allow-dangerously-skip-permissions              # Make bypassing permission checks available without enabling it
    --allowedTools: ...list<claude-tool-rule>            # Tools to allow, comma-separated (e.g. "Bash(git *),Edit")
    --allowed-tools: ...list<claude-tool-rule>           # Tools to allow, comma-separated (e.g. "Bash(git *),Edit")
    --append-system-prompt: string               # Append text to the default system prompt
    --autocompact: string@[auto]                      # Auto-compact window size: auto, or 100k to 1M tokens
    --ax-screen-reader                                # Render screen-reader friendly output (flat text, no decorations)
    --background                                      # Start the session in the background and return immediately
    --bg                                              # Start the session in the background (same as --background)
    --bare                                            # Minimal mode: skip hooks, LSP, plugin sync, auto-memory and CLAUDE.md discovery
    --betas: ...string                           # Beta headers to include in API requests (API key users)
    --brief                                           # Enable the SendUserMessage tool for agent-to-user messages
    --[no-]chrome                                     # Enable or disable the Claude in Chrome integration
    --cloud?: string                             # Create a cloud session with this description, or attach to one by id or URL
    --continue(-c)                                    # Continue the most recent conversation in this directory
    --dangerously-skip-permissions                    # Bypass all permission checks (sandboxes only)
    --debug(-d)?: string                         # Enable debug mode, optionally filtered by category ("api,hooks", "!1p")
    --debug-file: path                                # Write debug logs to this file (enables debug mode)
    --desktop                                         # Open in the Claude Desktop app instead of the terminal
    --disable-slash-commands                          # Disable all skills
    --disallowedTools: ...list<claude-tool-rule>         # Tools to deny, comma-separated
    --disallowed-tools: ...list<claude-tool-rule>        # Tools to deny, comma-separated
    --effort: string@$CLAUDE_EFFORTS                  # Effort level for the session
    --environment: string                        # Create a cloud session on this self-hosted environment (ccpool_...)
    --exclude-dynamic-system-prompt-sections          # Move per-machine sections into the first user message
    --fallback-model: list<string@$CLAUDE_MODELS>     # Models to fall back to, in order, when the default is overloaded
    --file: ...claude-file-spec                       # File resources to download at startup (file_id:relative_path)
    --fork-session                                    # When resuming, create a new session id instead of reusing it
    --forward-subagent-text                           # Forward subagent text and thinking blocks (--print, stream-json)
    --from-pr?: string                           # Resume a session linked to a PR number or URL, or search the picker
    --ide                                             # Connect to the IDE on startup if exactly one is available
    --include-hook-events                             # Include hook lifecycle events in the output stream (stream-json)
    --include-partial-messages                        # Include partial message chunks as they arrive (--print, stream-json)
    --input-format: string@$CLAUDE_INPUT_FORMATS      # Input format (with --print)
    --json-schema: string                        # JSON Schema the structured output must validate against
    --max-budget-usd: string                     # Maximum dollar amount to spend on API calls (with --print)
    --mcp-config: ...path                             # Load MCP servers from JSON files or strings
    --mcp-debug                                       # Enable MCP debug mode (deprecated, use --debug)
    --model: string@$CLAUDE_MODELS                    # Model for the session: an alias or a full model name
    --name(-n): string                           # Display name for this session
    --no-session-persistence                          # Do not save the session to disk (with --print)
    --output-format: string@$CLAUDE_OUTPUT_FORMATS    # Output format (with --print)
    --permission-mode: string@$CLAUDE_PERMISSION_MODES  # Permission mode for the session
    --permission-prompt-tool: string@claude-tools.tool  # MCP tool that answers permission prompts
    --permission-prompts: string@$CLAUDE_PROMPT_TARGETS  # Who answers permission prompts with --print
    --plugin-dir*: path                               # Load a plugin (or a folder of plugins) from a directory or .zip
    --plugin-url*: string                        # Fetch a plugin .zip from a URL for this session
    --print(-p)                                       # Print the response and exit
    --prompt-suggestions?: string@["true" "false"]  # Enable prompt suggestions
    --remote-control?: string                    # Start an interactive session with Remote Control (optionally named)
    --remote-control-session-name-prefix: string # Prefix for Remote Control session names (default: hostname)
    --replay-user-messages                            # Re-emit user messages from stdin on stdout (stream-json)
    --restricted                                      # Restricted mode: remove the tools that run code, ignore settings files
    --resume(-r)?: string@claude-sessions.session     # Resume a conversation by session id, or search the picker
    --safe-mode                                       # Start with all customizations disabled
    --session-id: string                         # Use this session id (a UUID)
    --setting-sources: list<string@[user project local]>  # Setting sources to load
    --settings: path                                  # Settings JSON file, or a JSON string
    --strict-mcp-config                               # Only use MCP servers from --mcp-config
    --system-prompt: string                      # System prompt for the session
    --system-prompt-snapshot: string@[on off]         # Record the system prompt once per conversation (on) or not (off)
    --teleport?: string                          # Resume a teleport session, optionally by session id
    --tmux[=]: string@[classic]                       # Create a tmux session for the worktree (=classic: plain tmux)
    --tools: ...list<string@claude-tools.tool>        # Built-in tools to make available ("" for none, default for all)
    --verbose                                         # Override the verbose mode setting
    --worktree(-w)?: string                      # Create a new git worktree for this session, optionally named
]

# Manage background agents
@at-most-one [--dangerously-skip-permissions --permission-mode]
export extern "claude agents" [
    --add-dir*: directory                             # Additional directory for dispatched sessions
    --agent: string@claude-agents.agent               # Default agent for dispatched sessions
    --all                                             # With --json: include completed background sessions
    --allow-dangerously-skip-permissions              # Make bypass-permissions mode available to dispatched sessions
    --cwd: directory                                  # Only show background sessions started under this path
    --dangerously-skip-permissions                    # Same as --permission-mode bypassPermissions
    --effort: string@$CLAUDE_EFFORTS                  # Default effort level for dispatched sessions
    --json                                            # Print the active sessions as JSON and exit
    --mcp-config*: path                               # MCP server configuration for dispatched sessions
    --model: string@$CLAUDE_MODELS                    # Default model for dispatched sessions
    --permission-mode: string@$CLAUDE_PERMISSION_MODES  # Default permission mode for dispatched sessions
    --plugin-dir*: directory                          # Load plugins from this directory
    --restricted                                      # Start dispatched sessions in restricted mode
    --setting-sources: list<string@[user project local]>  # Setting sources to load
    --settings: path                                  # Settings file or JSON string for dispatched sessions
    --strict-mcp-config                               # Only use MCP servers from --mcp-config
    --help(-h)                                        # Display help
]

# Open a background session in this terminal
export extern "claude attach" [
    session: string@claude-running.session  # The short id `claude --bg` prints, or part of the session's name
    --help(-h)                              # Display help
]

# Print a background session's recent output
export extern "claude logs" [
    session: string@claude-running.session  # The short id, or part of the session's name
    --help(-h)                              # Display help
]

# Restart a background session, or all of them, on the current version
export extern "claude respawn" [
    session?: string@claude-running.session  # The session to restart
    --all                                    # Restart every background session
    --help(-h)                               # Display help
]

# Delete a background session, and its worktree when that is safe
export extern "claude rm" [
    session: string@claude-running.session  # The session to delete
    --help(-h)                              # Display help
]

# Stop a background session, keeping its conversation
export extern "claude stop(kill)" [
    session: string@claude-running.session  # The session to stop
    --help(-h)                              # Display help
]

# Manage authentication
export extern "claude auth" [
    --help(-h)  # Display help
]

# Sign in to your Anthropic account
export extern "claude auth login" [
    (
        --claudeai            # Use a Claude subscription (default)
        | --console           # Use the Anthropic Console (API usage billing)
    )?
    --email: string      # Pre-fill the email address on the login page
    --sso                     # Force the SSO login flow
    --help(-h)                # Display help
]

# Log out from your Anthropic account
export extern "claude auth logout" [
    --help(-h)  # Display help
]

# Show the authentication status
export extern "claude auth status" [
    (
        --json      # Output as JSON (default)
        | --text    # Output as human-readable text
    )?
    --help(-h)      # Display help
]

# Inspect or reset the auto mode classifier configuration
export extern "claude auto-mode" [
    --help(-h)  # Display help
]

# Print the effective auto mode configuration
export extern "claude auto-mode config" [
    --help(-h)  # Display help
]

# Get feedback on your custom auto mode rules
export extern "claude auto-mode critique" [
    --model: string@$CLAUDE_MODELS  # Model to give the feedback
    --help(-h)                      # Display help
]

# Print the default auto mode rules
export extern "claude auto-mode defaults" [
    --label: string  # Only the rules whose label starts with this
    --help(-h)       # Display help
]

# Reset the auto mode configuration
export extern "claude auto-mode reset" [
    --yes(-y)   # Don't ask for confirmation
    --help(-h)  # Display help
]

# Check the health of your Claude Code installation
export extern "claude doctor" [
    --help(-h)  # Display help
]

# Run the enterprise auth and telemetry gateway
export extern "claude gateway" [
    --config: path  # The gateway's YAML configuration
    --help(-h)      # Display help
]

# Import configuration from another AI coding agent
export extern "claude import" [
    source?: string@[codex gemini cursor]  # The agent to import from
    --dry-run                              # Show what would be imported, writing nothing
    --yes                                  # Skip the interactive picker
    --help(-h)                             # Display help
]

# Install the Claude Code native build
export extern "claude install" [
    target?: string@[stable latest]  # Release channel, or a specific version
    --force                          # Install even if already installed
    --help(-h)                       # Display help
]

# Configure and manage MCP servers
export extern "claude mcp" [
    --help(-h)  # Display help
]

# Add an MCP server: a command for stdio, a URL for sse/http
export extern "claude mcp add" [
    name: string                         # Server name
    ...command: string@command                # Command (stdio) or URL (sse/http), with its arguments
    --callback-port: int                 # Fixed port for the OAuth callback
    --client-id: string                  # OAuth client id for HTTP/SSE servers
    --client-secret                           # Prompt for the OAuth client secret (or set MCP_CLIENT_SECRET)
    --env(-e): ...claude-env-assign           # Environment variables for the server, KEY=value
    --header(-H): ...claude-header            # Headers for HTTP/SSE servers, "Name: value"
    --scope(-s): string@$CLAUDE_SCOPES        # Configuration scope
    --transport(-t): string@[stdio sse http]  # Transport type (default stdio)
    --help(-h)                                # Display help
]

# Import MCP servers from Claude Desktop
export extern "claude mcp add-from-claude-desktop" [
    --scope(-s): string@$CLAUDE_SCOPES  # Configuration scope
    --help(-h)                          # Display help
]

# Add an MCP server from a JSON string
export extern "claude mcp add-json" [
    name: string                   # Server name
    json: string                   # Server configuration as JSON
    --client-secret                     # Prompt for the OAuth client secret
    --scope(-s): string@$CLAUDE_SCOPES  # Configuration scope
    --help(-h)                          # Display help
]

# Get details about an MCP server
export extern "claude mcp get" [
    name: string@claude-mcp-servers.name  # Server name
    --help(-h)                            # Display help
]

# List the configured MCP servers
export extern "claude mcp list" [
    --help(-h)  # Display help
]

# Sign in to an MCP server that uses OAuth
export extern "claude mcp login" [
    name: string@claude-mcp-servers.name  # Server name
    --no-browser                          # Print the authorization URL instead of opening a browser
    --help(-h)                            # Display help
]

# Sign out of an MCP server
export extern "claude mcp logout" [
    name: string@claude-mcp-servers.name  # Server name
    --help(-h)                            # Display help
]

# Remove an MCP server (--scope narrows the servers offered)
export extern "claude mcp remove" [
    name: string@claude-mcp-servers.name  # Server name
    --scope(-s): string@$CLAUDE_SCOPES    # Configuration scope
    --help(-h)                            # Display help
]

# Reset approved and rejected project-scoped (.mcp.json) servers
export extern "claude mcp reset-project-choices" [
    --help(-h)  # Display help
]

# Start the Claude Code MCP server
export extern "claude mcp serve" [
    --debug(-d)  # Enable debug mode
    --verbose    # Override the verbose mode setting
    --help(-h)   # Display help
]

# Manage Claude Code plugins
export extern "claude plugin(plugins)" [
    --help(-h)  # Display help
]

# Disable an enabled plugin (--scope narrows the plugins offered)
export extern "claude plugin disable" [
    plugin?: string@claude-plugins.plugin       # Plugin to disable
    --all(-a)                                   # Disable every plugin
    --json                                      # Print one machine-readable result line
    --scope(-s): string@$CLAUDE_PLUGIN_SCOPES   # Installation scope
    --help(-h)                                  # Display help
]

# Enable a disabled plugin
export extern "claude plugin enable" [
    plugin: string@claude-plugins.plugin       # Plugin to enable
    --json                                     # Print one machine-readable result line
    --scope(-s): string@$CLAUDE_PLUGIN_SCOPES  # Installation scope
    --help(-h)                                 # Display help
]

# Install a plugin from the available marketplaces
export extern "claude plugin install" [
    plugin: claude-plugin-spec                       # plugin, plugin@marketplace or package@npm
    (
        --accept-command: string                # Accept the marketplace-declared command (its sha256)
        | --yes(-y)                                  # Accept the displayed marketplace-declared command
    )?
    --config*: claude-kv-config                      # Set a userConfig option, key=value
    --json                                           # Print one machine-readable result line
    --marketplace: string@claude-marketplaces.name   # Marketplace to install from
    --registry: string                          # Registry URL for a <package>@npm install
    --scope(-s): string@$CLAUDE_PLUGIN_SCOPES        # Installation scope
    --help(-h)                                       # Display help
]

# List installed plugins
export extern "claude plugin list" [
    --available                           # Include plugins available from marketplaces
    --data-size?: string@claude-plugins.plugin  # Measure the saved data of every plugin, or of this one
    --json                                # Output as JSON
    --help(-h)                            # Display help
]

# Uninstall an installed plugin
export extern "claude plugin uninstall(remove)" [
    plugin: string@claude-plugins.plugin       # Plugin to uninstall
    --json                                     # Print one machine-readable result line
    --keep-data                                # Keep the plugin's saved data
    --prune                                    # Also remove dependencies nothing needs any more
    --yes(-y)                                  # Don't ask before pruning
    --scope(-s): string@$CLAUDE_PLUGIN_SCOPES  # Installation scope
    --help(-h)                                 # Display help
]

# Update a plugin to the latest version
export extern "claude plugin update" [
    plugin: string@claude-plugins.plugin              # Plugin to update
    (
        --accept-command: string                      # Accept the marketplace-declared command (sha256)
        | --yes(-y)                                   # Accept the displayed marketplace-declared command
    )?
    --json                                            # Print one machine-readable result line
    --scope(-s): string@[user project local managed]  # Installation scope
    --help(-h)                                        # Display help
]

# Validate a plugin or marketplace manifest
export extern "claude plugin validate" [
    target: path  # Plugin or marketplace directory
    --json        # Print the report as JSON
    --strict      # Treat warnings as errors
    --help(-h)    # Display help
]

# Set the userConfig options of an installed plugin
export extern "claude plugin configure" [
    plugin: string@claude-plugins.plugin  # Plugin to configure
    --json                                # Output as JSON
    --values-stdin                        # Read the option values from stdin, as a JSON object
    --help(-h)                            # Display help
]

# Show the details of a plugin
export extern "claude plugin details" [
    name: string@claude-marketplace-plugins.plugin  # Plugin
    --help(-h)                                      # Display help
]

# Run the eval cases of a plugin and report the scores
export extern "claude plugin eval" [
    target?: path                               # Plugin directory, or an installed plugin's name
    --ablation: string@[none with-without]      # Also run a baseline without the plugin
    --allow-real-servers                        # With --mocks record, start real MCP servers that have no mock
    --allow-tools: ...string@claude-tools.tool  # Gated tools to allow (Bash, Write, mcp__*)
    --case: string                              # Only the cases whose name matches this glob
    --concurrency(-j): int                      # Agent runs at once (1-8, default 1)
    --disallow-tools: ...string@claude-tools.tool  # Tools to keep from Claude in every case
    --eval-dir: string                          # Directory of the cases below the plugin (default evals)
    --json?: path                               # Print the result as JSON, or write it to this file
    --judge-model: string@$CLAUDE_MODELS        # Model of the LLM graders (default haiku)
    --keep-temp                                 # Keep the scaffold directories
    --max-cost-usd: string                      # Stop when the cost reaches this many dollars
    --mocks: string@[record off]                # MCP server stand-ins (default record)
    --model: string@$CLAUDE_MODELS              # Model for every case
    (
        --publish-report                        # Publish the report to claude.ai
        | --no-publish                          # Keep the report local
    )?
    (
        --scaffold                              # Run each case's scaffold_script
        | --no-scaffold                         # Skip the scaffold_script
    )?
    --output-dir: directory                     # Directory for aggregate-result.json
    --report: path                              # Write the HTML report to this file
    --runs: int                                 # Runs of each case (default 3)
    --tag: ...string                            # Only the cases with these tags
    --threshold: string                         # Exit 1 if a case scores below this (0..1, default 1.0)
    --trust-plugin                              # Trust the plugin and its suite without asking
    --verbose                                   # Log every message to the debug log
    --help(-h)                                  # Display help
]

# Write an eval suite for a plugin
export extern "claude plugin eval init" [
    name?: string             # Name of the case
    --bare                    # Write a blank template instead of running the interview
    --eval-dir: directory     # Directory to write the cases into (default evals)
    --interactive(-i)         # Run the authoring interview
    --help(-h)                # Display help
]

# Create a plugin in a new directory
export extern "claude plugin init(new)" [
    name: string                                         # Name of the plugin
    --author: string                                     # Author name (default: git config user.name)
    --author-email: string                               # Author email (default: git config user.email)
    --description: string                                # Manifest description
    --force(-f)                                          # Overwrite an existing .claude-plugin/
    --with: ...list<string@[skills agents hooks mcp lsp]>  # Also scaffold these components
    --help(-h)                                           # Display help
]

# Remove the auto-installed dependencies nothing needs any more
export extern "claude plugin prune(autoremove)" [
    --dry-run                                  # List what would be removed
    --scope(-s): string@$CLAUDE_PLUGIN_SCOPES  # Scope to prune (default user)
    --yes(-y)                                  # Don't ask for confirmation
    --help(-h)                                 # Display help
]

# Tag a plugin release in git
export extern "claude plugin tag" [
    path?: directory        # Plugin directory
    --dry-run               # Print what would be tagged
    --force(-f)             # Skip the dirty-tree and existing-tag checks
    --message(-m): string   # Tag message (%s: the version)
    --push                  # Push the tag to --remote
    --remote: string        # Remote to push to (default origin)
    --help(-h)              # Display help
]

# Load a plugin from a directory in a test session
export extern "claude plugin test" [
    dir?: directory  # Plugin directory
    --help(-h)       # Display help
]

# Manage Claude Code marketplaces
export extern "claude plugin marketplace" [
    --help(-h)  # Display help
]

# Add a marketplace from a URL, a path or a GitHub repo
export extern "claude plugin marketplace add" [
    source: string                             # URL, local path or owner/repo
    --claudeai                                 # Add the marketplace of this name that claude.ai hosts
    --json                                     # Print one machine-readable result line
    --scope: string@$CLAUDE_PLUGIN_SCOPES      # Where to declare the marketplace (default user)
    --sparse: ...string                        # Check out only these directories
    --help(-h)                                 # Display help
]

# List the configured marketplaces
export extern "claude plugin marketplace list" [
    --json      # Output as JSON
    --help(-h)  # Display help
]

# Remove a marketplace
export extern "claude plugin marketplace remove(rm)" [
    name: string@claude-marketplaces.name  # Marketplace to remove
    --json                                 # Print one machine-readable result line
    --scope: string@$CLAUDE_PLUGIN_SCOPES  # Remove it from this scope only
    --help(-h)                             # Display help
]

# Update one marketplace, or all of them
export extern "claude plugin marketplace update" [
    name?: string@claude-marketplaces.name  # Marketplace to update
    --json                                  # Print one machine-readable result line
    --help(-h)                              # Display help
]

# Delete all Claude Code state for a project (transcripts, tasks, file history, config entry)
export extern "claude purge" [
    project?: directory      # Project directory to purge (this directory by default)
    --all                    # Purge the state of every project
    --dry-run                # List what would be deleted
    (
        --interactive(-i)    # Ask before deleting each item
        | --yes(-y)          # Do not ask for confirmation
    )?
    --help(-h)               # Display help
]

# Set up a long-lived authentication token (needs a Claude subscription)
export extern "claude setup-token" [
    --help(-h)  # Display help
]

# Run a cloud-hosted multi-agent code review of the current branch
export extern "claude ultrareview" [
    target?: string  # A PR number or a base branch
    --json                # Print the raw findings
    --[no-]post           # Post the findings to the PR
    --timeout: int   # Minutes to wait for the review
    --help(-h)            # Display help
]

# Check for updates and install them
export extern "claude update(upgrade)" [
    --help(-h)  # Display help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
