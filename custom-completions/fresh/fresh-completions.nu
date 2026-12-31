# Completions for Fresh (`fresh`), a terminal, GUI, and web text editor.

const fresh_skill_topics = {
    tour: "Interactive editor feature tour"
    script: "TypeScript automation and scripting guide"
    plugin: "Plugin authoring and init.ts runtime guide"
}

const fresh_init_types = {
    plugin: "Scaffold a new TypeScript plugin package"
    theme: "Scaffold a new color theme package"
    language: "Scaffold a new language grammar package"
    reload: "Reload init.ts in a running Fresh session"
}

const fresh_locales = {
    en: "English interface language"
    de: "German interface language"
    es: "Spanish interface language"
    fr: "French interface language"
    it: "Italian interface language"
    ja: "Japanese interface language"
    ko: "Korean interface language"
    pt-BR: "Brazilian Portuguese interface language"
    ru: "Russian interface language"
    zh-CN: "Simplified Chinese interface language"
    zh-TW: "Traditional Chinese interface language"
}

const fresh_commands = {
    daemon: "List, attach, create, kill, or open files in daemons"
    session: "Alias for daemon session management"
    config: "Inspect effective configuration and runtime paths"
    grammar: "List available syntax highlighting grammars"
    init: "Scaffold a plugin/theme/language or reload init.ts"
    update: "Check for and install the latest Fresh release"
    script: "Search API, type-check, or run TypeScript automation"
    command: "List or invoke registered command-palette commands"
    workspace: "List workspaces tracked in the orchestrator dock"
    agent: "Inspect, wait on, or launch coding agents in workspaces"
    help: "Print built-in tour, scripting, or plugin guides"
}

const fresh_daemon_actions = {
    list: "List active and stale Fresh daemon sessions"
    ls: "Alias for list"
    attach: "Attach terminal UI to an existing daemon session"
    a: "Alias for attach"
    new: "Start and attach to a new named daemon session"
    n: "Alias for new"
    kill: "Terminate a named daemon session or --all"
    k: "Alias for kill"
    info: "Show status details for a daemon session"
    open-file: "Open files in a running daemon without attaching"
}

const fresh_config_actions = {
    show: "Print effective merged configuration JSON"
    dump: "Alias for show"
    paths: "Print config, data, log, and socket directory paths"
}

const fresh_grammar_actions = {
    list: "List bundled and user syntax grammars"
    ls: "Alias for list"
}

const fresh_script_actions = {
    api: "Search editor.* TypeScript API declarations"
    check: "Parse and validate a TypeScript script without running"
    run: "Evaluate a TypeScript script against the workspace"
    types: "Print filesystem paths to TypeScript .d.ts files"
}

const fresh_command_actions = {
    run: "Execute a registered command by its palette name"
    list: "List registered built-in and plugin commands"
}

const fresh_workspace_actions = {
    list: "List all workspaces tracked by the dock"
}

const fresh_agent_actions = {
    list: "List live workspaces and their coding agent state"
    get: "Inspect agent state for one workspace"
    explain: "Explain state detection rule, evidence, and timing"
    wait: "Block until workspace agent reaches target state"
    start: "Launch a coding agent command inside the workspace"
}

# Line/column point or range `L[:C][-EL[:EC]]`
type fresh-line-range = [line: int (":" col: int)? ("-" end_line: int (":" end_col: int)?)?]

# Local path with optional `:line[:col][-end_line[:end_col]]` and `@"message"`
type fresh-local-location = [file: path (":" range: fresh-line-range)? ("@" ("'" message: text "'" | '"' message: text '"'))?]

# Remote SCP-style `user@host:path[:line[:col]]` location
type fresh-scp-location = [
    user: string@users "@" host: string@hosts ":" remote_path: text (":" line: int (":" col: int)?)?
]

# Remote URL-style `ssh://[user@]host[:port]/path[:line[:col]]` location
type fresh-ssh-url = [
    "ssh://" (user: string@users "@")? host: string@hosts (":" port: int)? "/" remote_path: text (":" line: int (":" col: int)?)?
]

# Local or remote location accepted by `fresh`
type fresh-location = fresh-local-location | fresh-scp-location | fresh-ssh-url

# Shared launch flags accepted across Fresh invocations
type fresh-common-flags = (
    --no-plugins                             # Disable loading all plugins
    --no-init                                # Skip ~/.config/fresh/init.ts for this launch
    --safe                                   # Safe mode: skip both init.ts and all plugins
    --config: path                           # Use specified configuration file
    --log-file: path                         # Write editor diagnostic logs to file
    --event-log: path                        # Stream UI/input event log to file
    --no-upgrade-check                       # Disable release checks and telemetry
    --locale: string@$fresh_locales | string  # Override UI locale code (e.g. en, ja, zh-CN)
    --help(-h)                               # Print help information and exit
    --version(-V)                            # Print version information and exit
)

# Flags accepted by `fresh --update` and `fresh --cmd update`
type fresh-update-flags = (
    --check                                  # Only check if a newer release is available
    --yes(-y)                                # Install update without confirmation prompt
    --allow-downgrade                        # Permit installing an older version
    --pre                                    # Include pre-release versions
    --print-command                          # Print package-manager upgrade command only
    --download-only                          # Download release archive without swapping
    --force                                  # Force reinstall even if already up to date
    --skip-attestation                       # Verify SHA-256 checksum without attestation
    --releases-url: string                   # Custom release feed URL
    --download-base: string                  # Custom release asset download base URL
)

# Open files, attach to background sessions, or run automation in Fresh
@requires [+] [files]
@at-most-one [--no-restore --restore]
@at-most-one [--no-restore --restore]
@at-most-one [--simple --restore]
@example "Open a file" "fresh <path_to_file>"
export extern fresh [
    ...fresh-common-flags
    --skill[=]: string@$fresh_skill_topics   # Print agent/scripting guide (=tour|script|plugin)
    --attach(-a)?: string                    # Attach to daemon for current dir or named session
    --stdin                                  # Stream initial buffer content from stdin
    --no-restore(--no-session)               # Do not restore previous workspace layout
    --restore                                # Force restore of previous workspace layout
    --simple                                 # Open single-buffer terminal view without daemon
    --wait                                   # Wait until editor exits (for $EDITOR)
    --workspace-server: string               # Connect to remote HTTP workspace server URL
    --gui                                    # Launch native GPU-accelerated GUI window
    --web?: string                           # Serve web client on bind address (127.0.0.1:8137)
    --server                                 # Run as detached background session daemon
    --session-name: string                   # Session name for internal daemon mode
    --orchestrator-mode                      # Boot daemon in bare-launch orchestrator mode
    --ssh-url: string                        # Internal startup SSH authority URL
    --dump-config                            # Print effective configuration JSON and exit
    --show-paths                             # Print config, data, and runtime paths
    --check-plugin: path                     # Validate a TypeScript plugin file and exit
    --init?: string@$fresh_init_types        # Scaffold a new plugin, theme, or language
    "+<line>": int                           # Open first file at 1-based line number
    --
    ...files: fresh-location                 # Files, dirs, or ssh:// / user@host: targets
]

# Compare two files side by side in Fresh diff view
export extern fresh [
    ...fresh-common-flags
    (--diff: (left: path, right: path))      # Compare LEFT and RIGHT files side by side
    --no-restore(--no-session)               # Do not restore previous workspace layout
    --simple                                 # Run diff without session dock
    --wait                                   # Wait until diff tab closes
    --gui                                    # Open side-by-side diff in native GUI window
]

# Update Fresh to the latest release
export extern fresh [
    ...fresh-common-flags
    (--update)                               # Check for and install latest Fresh release
    ...fresh-update-flags
]

# Run a Fresh CLI command
export extern fresh [
    ...fresh-common-flags
    (--cmd: string@$fresh_commands)          # Run a Fresh CLI command instead of opening files
]

export extern "fresh --cmd daemon" [
    action: string@$fresh_daemon_actions     # Daemon operation to perform
    --json                                   # Format daemon session list as JSON
    --all                                    # Terminate all running daemon sessions
    --wait                                   # Wait until opened buffers are closed
    ...targets: fresh-location               # Session name and/or files to open
]

export extern "fresh --cmd session" [
    action: string@$fresh_daemon_actions     # Daemon operation to perform
    --json                                   # Format daemon session list as JSON
    --all                                    # Terminate all running daemon sessions
    --wait                                   # Wait until opened buffers are closed
    ...targets: fresh-location               # Session name and/or files to open
]

export extern "fresh --cmd config" [
    action: string@$fresh_config_actions     # Config inspection action
]

export extern "fresh --cmd grammar" [
    action?: string@$fresh_grammar_actions   # Grammar listing action
]

export extern "fresh --cmd init" [
    kind?: string@$fresh_init_types          # Package kind to scaffold or reload
    --session(-s): string                    # Target session name for init reload
]

export extern "fresh --cmd update" [
    ...fresh-update-flags
]

export extern "fresh --cmd script" [
    --session(-s): string                    # Target a named Fresh daemon session
    action: string@$fresh_script_actions     # Script automation verb
    --json                                   # Format matched API entries as JSON
    target?: string                          # API query or TypeScript script path
]

export extern "fresh --cmd command" [
    --session(-s): string                    # Target a named Fresh daemon session
    action: string@$fresh_command_actions    # Command registry action
    target?: string                          # Palette command name or filter query
]

export extern "fresh --cmd workspace" [
    --session(-s): string                    # Target a named Fresh daemon session
    action: string@$fresh_workspace_actions  # Workspace query action
    --json                                   # Format workspace list as JSON
]

export extern "fresh --cmd agent" [
    --session(-s): string                    # Target a named Fresh daemon session
    action: string@$fresh_agent_actions      # Coding agent orchestration action
    target?: string                          # Workspace ID or agent command to start
    --until: list<string>                    # Comma-separated target agent states
    --timeout: int                           # Seconds to wait before timeout
    --prompt: string                         # Initial prompt text to send to agent
    --auto                                   # Enable autonomous agent execution mode
    --no-teach                               # Skip injecting Fresh skill instructions
    --no-wait                                # Return without waiting for startup probe
    --json                                   # Format agent output as JSON
]

export extern "fresh --cmd help" [
    topic?: string@$fresh_skill_topics       # Built-in guide topic to print
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
