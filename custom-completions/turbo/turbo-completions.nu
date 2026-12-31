# Completions for turbo (Turborepo), the high-performance monorepo build system.
# Load with `use turbo-completions.nu *`.

# --- Constant value sets --------------------------------------------------------------------------

const TURBO_UI_MODES = {
    tui: "Interactive terminal user interface"
    stream: "Plain streaming log lines"
}

const TURBO_ENV_MODES = {
    strict: "Pass only environment variables declared in turbo.json (default)"
    loose: "Pass the entire host environment through to tasks"
}

const TURBO_CONTINUE_MODES = {
    never: "Cancel all running tasks immediately on error (default)"
    dependencies-successful: "Continue tasks whose upstream dependencies succeeded"
    always: "Continue running all tasks even after dependency failures"
}

const TURBO_OUTPUT_LOGS = {
    full: "Display all task output logs (default)"
    none: "Hide all task process output"
    hash-only: "Display computed task hashes only"
    new-only: "Show full logs on cache misses and hashes only on cache hits"
    errors-only: "Display logs only for tasks that fail"
}

const TURBO_LOG_ORDERS = {
    auto: "Choose streaming or grouped logs automatically (default)"
    stream: "Print log lines immediately as tasks emit them"
    grouped: "Buffer and print logs per task after each task completes"
}

const TURBO_LOG_PREFIXES = {
    auto: "Prefix task logs automatically when running concurrently (default)"
    task: "Always prefix lines with package:task identifier"
    none: "Omit task identifier prefixes from log lines"
}

const TURBO_DRY_RUN_MODES = {
    text: "Human-readable dry-run execution summary (default)"
    json: "Machine-readable JSON dry-run execution plan"
}

const TURBO_CACHE_PERMS = {
    rw: "Read from and write artifacts to cache"
    r: "Read from cache without writing new artifacts"
    w: "Write new artifacts without reading existing cache"
}

const TURBO_OUTPUT_FORMATS = {
    pretty: "Human-readable formatted output (default)"
    json: "Machine-readable JSON output"
}

const TURBO_COMPLETION_SHELLS = {
    bash: "Bourne Again SHell completions"
    elvish: "Elvish shell completions"
    fish: "Friendly Interactive SHell completions"
    powershell: "PowerShell completions"
    zsh: "Z shell completions"
}

const TURBO_HOOK_SHELLS = {
    bash: "POSIX Bash prompt hook"
    zsh: "Zsh precmd/chpwd hook"
    fish: "Fish prompt hook"
    powershell: "PowerShell prompt hook"
}

const TURBO_PRINT_ENV_FORMATS = {
    bin: "Print path to managed repository bin directory"
    sh: "Print POSIX shell export statements"
    fish: "Print Fish shell set -gx statements"
    pwsh: "Print PowerShell $env: assignments"
    json: "Print JSON map of managed environment variables"
}

const TURBO_OTEL_PROTOCOLS = {
    grpc: "OTLP over gRPC transport"
    http-protobuf: "OTLP over HTTP/protobuf transport"
}

const TURBO_TRACE_FRAMEWORKS = {
    all: "All supported test frameworks (default)"
    jest: "Jest test suites"
    vitest: "Vitest test suites"
    node-test: "Node.js built-in node:test suites"
    gotest: "Go test packages"
    cargo-test: "Rust cargo test targets"
}

const TURBO_CONCURRENCY_HINTS = [
    "1" "4" "8" "16" "50%" "100%" "200%"
]

# --- Dynamic project providers (`turbo.json`, `turbo.jsonc`, workspace packages) ------------------

def turbo-find-file [names: list<string>]: nothing -> string {
    mut dir = $env.PWD
    loop {
        for name in $names {
            let candidate = ($dir | path join $name)
            if ($candidate | path exists) {
                return $candidate
            }
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return ""
        }
        $dir = $parent
    }
    ""
}

def turbo-parse-jsonc [file_path: string]: nothing -> record {
    if ($file_path | is-empty) { return {} }
    try {
        open --raw $file_path
        | lines
        | each {|line| $line | str replace -r '^\s*//.*$' '' }
        | str join "\n"
        | str replace -ra ',(\s*[}\]])' '$1'
        | from json
    } catch { {} }
}

# Tasks defined in turbo.json or turbo.jsonc (`tasks` in v2+, `pipeline` in v1).
@refresh --watch [turbo.json turbo.jsonc]
export def turbo-tasks []: nothing -> table<name: string, description: string> {
    let cfg_path = (turbo-find-file ["turbo.json" "turbo.jsonc"])
    if ($cfg_path | is-empty) { return [] }
    let cfg = (turbo-parse-jsonc $cfg_path)
    let tasks_rec = ($cfg | get -o tasks | default ($cfg | get -o pipeline | default {}))
    $tasks_rec
    | transpose name spec
    | each {|row|
        let task_name = ($row.name | str replace -r '^.*#' '')
        let desc_field = (try { $row.spec | get -o description | default "" } catch { "" })
        let deps = (try { $row.spec | get -o dependsOn | default [] | str join ", " } catch { "" })
        let cache = (try { $row.spec | get -o cache } catch { null })
        let summary = if not ($desc_field | is-empty) {
            $desc_field
        } else if not ($deps | is-empty) {
            $"dependsOn: [($deps)]"
        } else if $cache == false {
            "cache: false"
        } else {
            $"Task in ($cfg_path | path basename)"
        }
        {name: $task_name, description: $summary}
    }
    | uniq-by name
}

# Workspace package names from package.json `workspaces` or `pnpm-workspace.yaml`.
@refresh --watch [package.json pnpm-workspace.yaml]
export def turbo-packages []: nothing -> table<name: string, description: string> {
    let root_cfg = (turbo-find-file ["turbo.json" "turbo.jsonc" "pnpm-workspace.yaml" "package.json"])
    if ($root_cfg | is-empty) { return [] }
    let root = ($root_cfg | path dirname)
    let pkg_globs = try {
        let pkg = (open ($root | path join "package.json"))
        let ws = ($pkg | get -o workspaces | default [])
        if ($ws | describe) =~ '^record' { $ws | get -o packages | default [] } else { $ws }
    } catch { [] }
    let pnpm_globs = try {
        open ($root | path join "pnpm-workspace.yaml") | get -o packages | default []
    } catch { [] }
    ($pkg_globs | append $pnpm_globs | where {|g| not ($g | str starts-with "!") })
    | each {|pat| try { glob --no-file ($root | path join $pat) } catch { [] } }
    | flatten
    | uniq
    | each {|dir|
        let rel = (try { $dir | path relative-to $root } catch { $dir })
        let name = (try { open ($dir | path join "package.json") | get name } catch { $rel })
        {name: $name, description: $rel}
    }
}

# --- Sequence types & reusable spreads ------------------------------------------------------------

type turbo-concurrency = [pct: int "%"] | int | string@$TURBO_CONCURRENCY_HINTS

type turbo-cache-item = [target: string@[local remote] ":" (perms: string@$TURBO_CACHE_PERMS)?]

type turbo-kv = [key: text "=" value: text]

type turbo-task-name = string@turbo-tasks.name | string

type turbo-pkg-filter = string@turbo-packages.name | string

type turbo-trace-fw = string@$TURBO_TRACE_FRAMEWORKS | string

# Global options shared across all `turbo` subcommands
type turbo-global-flags = (
    --skip-infer                                        # Skip local repository turbo binary version inference
    --no-update-notifier                                # Suppress turbo update notification banner
    --api: string                                       # Override remote cache API endpoint URL
    --login: string                                     # Override authentication login endpoint URL
    --team: string                                      # Vercel team slug for remote cache API requests
    --token: string                                     # Bearer auth token for remote cache API requests
    --remote-cache-timeout: int                         # HTTP request timeout in seconds for remote cache
    --preflight                                         # Send HTTP OPTIONS preflight request before cache calls
    (
        --color                                         # Force ANSI color output
        | --no-color                                    # Disable ANSI color output
    )?
    --cwd: directory@cwd                                # Working directory in which to run turbo
    --ui: string@$TURBO_UI_MODES                        # Terminal UI mode (tui or stream)
    --heap: path                                        # Save heap allocation profile to file
    --trace: path                                       # Save execution trace profile to file
    (
        --verbosity: int                                # Explicit log verbosity count
        | -v*                                           # Increase log verbosity (-v, -vv, -vvv)
    )?
    --dangerously-disable-package-manager-check         # Allow running when package.json omits packageManager
    --root-turbo-json: path                             # Custom path to root turbo.json configuration file
    --single-package                                    # Run in single-package mode without workspaces
    --experimental-otel-enabled?: bool                  # Enable OpenTelemetry OTLP metrics export
    --experimental-otel-protocol: string@$TURBO_OTEL_PROTOCOLS # OTLP transport protocol (grpc or http-protobuf)
    --experimental-otel-endpoint: string                # HTTPS OTLP collector endpoint URL
    --experimental-otel-timeout-ms: int                 # OTLP export request timeout in milliseconds
    --experimental-otel-interval-ms: int                # Periodic OTLP export interval in milliseconds
    --experimental-otel-header*: turbo-kv               # Extra KEY=VALUE HTTP/gRPC header for OTLP exporter
    --experimental-otel-resource*: turbo-kv             # Extra KEY=VALUE OpenTelemetry resource attribute
    --experimental-otel-metrics-run-summary?: bool      # Emit run-level summary metrics
    --experimental-otel-metrics-task-details?: bool     # Emit per-task duration and cache status metrics
    --experimental-otel-use-remote-cache-token?: bool   # Authenticate OTLP requests using remote cache token
    --help(-h)                                          # Print help information
)

# Task execution options shared between `turbo`, `turbo run`, and `turbo watch`
type turbo-execution-flags = (
    --cache-dir: directory                              # Override local filesystem cache directory
    --concurrency: turbo-concurrency                    # Limit task concurrency (integer count or CPU %, e.g. 50%)
    --continue[=]: string@$TURBO_CONTINUE_MODES         # How execution proceeds after a task failure
    --framework-inference?: bool                        # Toggle automatic framework environment variable inference
    --global-deps*: string                              # Additional global file globs included in task hashes
    --env-mode?: string@$TURBO_ENV_MODES                # Environment variable pass-through mode (strict or loose)
    --filter(-F)*: turbo-pkg-filter                     # Filter packages/directories/git ranges to execute
    --affected                                          # Execute only packages changed since merge-base with main
    --output-logs: string@$TURBO_OUTPUT_LOGS            # Task process log output verbosity mode
    --log-order: string@$TURBO_LOG_ORDERS               # Task output ordering (auto, stream, grouped)
    --log-prefix: string@$TURBO_LOG_PREFIXES            # Task log line prefix style (auto, task, none)
    --json                                              # Stream machine-readable NDJSON events to stdout
    --log-file?: path                                   # Write structured JSON run logs to file
    --only                                              # Execute named tasks without running upstream dependsOn tasks
)

# Run-specific caching, profiling, dry-run, and graph options
type turbo-run-flags = (
    (
        --cache: list<turbo-cache-item>                 # Configure cache read/write policy (e.g. local:rw,remote:r)
        | (
            --force?: bool                              # Bypass existing cache and re-execute tasks
            --remote-only?: bool                        # Ignore local cache and use remote cache exclusively
            --remote-cache-read-only?: bool             # Read from remote cache without uploading new artifacts
            --no-cache                                  # Do not store task outputs in cache
        )
    )?
    --cache-workers: int                                # Concurrent cache read/write workers (default 10)
    --dry-run(--dry)?: string@$TURBO_DRY_RUN_MODES      # Print planned tasks without executing (text or json)
    --graph?: path                                      # Output task graph to stdout (DOT) or file (.svg, .html, .mermaid, .dot)
    (
        --daemon                                        # Force using background daemon (deprecated)
        | --no-daemon                                   # Disable background daemon (deprecated)
    )?
    (
        --profile?: path                                # Write Chrome tracing performance profile to file
        | --anon-profile?: path                         # Write anonymized Chrome tracing performance profile
    )?
    --summarize?: bool                                  # Write JSON run summary under .turbo/runs
    --parallel                                          # Run tasks across packages in parallel ignoring graph edges
)

# --- Root `turbo` readings (Reading 1: `@global`; Reading 2: root default `run` tasks) ------------

# Global Turborepo flags accepted before or after any subcommand.
@global
export extern turbo [
    ...turbo-global-flags
]

# Run Turborepo tasks directly from the root command, or print version.
export extern turbo [
    ...turbo-global-flags
    ...turbo-execution-flags
    ...turbo-run-flags
    --version                                           # Print Turborepo version and exit
    ...tasks: turbo-task-name                           # Task names from turbo.json to execute
    --
    ...pass_through_args: string                        # Arguments forwarded to underlying package scripts
]

# --- Subcommands ----------------------------------------------------------------------------------

# Run tasks across monorepo packages in topological dependency order.
@example "Build the current project" "turbo run build"
@example "Run a task without concurrency" "turbo run <task_name> --concurrency=<1>"
@example "Run a task ignoring cached artifacts and forcibly re-execute all tasks" "turbo run <task_name> --force"
@example "Run a task in parallel across packages" "turbo run <task_name> --parallel --no-cache"
@example "Generate a Dot graph of a specific task execution (the output file format can be controlled with the filename)" "turbo run <task_name> --graph=<path_to_file>.<html_jpg_json_pdf_png_svg>"
export extern "turbo run" [
    ...turbo-execution-flags
    ...turbo-run-flags
    ...tasks: turbo-task-name                           # Task names from turbo.json to execute
    --
    ...pass_through_args: string                        # Arguments forwarded to underlying package scripts
]

# Re-run tasks automatically whenever source files or dependencies change.
export extern "turbo watch" [
    ...turbo-execution-flags
    --experimental-write-cache                          # Write task outputs to cache during watch mode
    ...tasks: turbo-task-name                           # Task names from turbo.json to watch
    --
    ...pass_through_args: string                        # Arguments forwarded to underlying package scripts
]

# List packages in the monorepo or inspect specific packages and their tasks.
export extern "turbo ls" [
    --affected                                          # Show only packages affected by changes against main
    --filter(-F)*: turbo-pkg-filter                     # Filter packages using Turborepo package selector syntax
    --output: string@$TURBO_OUTPUT_FORMATS              # Output format (pretty or json)
    ...packages: turbo-pkg-filter                       # Specific workspace package names to inspect
]

# Print the resolved filesystem path to the active turbo binary.
export extern "turbo bin" []

# Generate shell completion scripts for turbo.
export extern "turbo completion" [
    shell: string@$TURBO_COMPLETION_SHELLS              # Target shell
]

# Print a shell prompt hook that activates repository-managed tools.
export extern "turbo hook" [
    --export                                            # Print environment changes for current directory
    shell: string@$TURBO_HOOK_SHELLS                    # Target shell
]

# Manage or run the Turborepo background file-watching daemon.
export extern "turbo daemon" [
    --idle-time: string                                 # Daemon idle shutdown timeout (e.g. 4h0m0s)
    --turbo-json-path: path                             # Custom turbo.json file path to watch
]

# Start the Turborepo background daemon if not running.
export extern "turbo daemon start" [
    --idle-time: string                                 # Daemon idle shutdown timeout
    --turbo-json-path: path                             # Custom turbo.json file path
]

# Stop the running Turborepo background daemon.
export extern "turbo daemon stop" []

# Restart the Turborepo background daemon.
export extern "turbo daemon restart" [
    --idle-time: string                                 # Daemon idle shutdown timeout
    --turbo-json-path: path                             # Custom turbo.json file path
]

# Report the status of the Turborepo background daemon.
export extern "turbo daemon status" [
    --json                                              # Format daemon status output as JSON
]

# Display recent logs from the Turborepo background daemon.
export extern "turbo daemon logs" []

# Stop the daemon and clean stale daemon sockets, pidfiles, and logs.
export extern "turbo daemon clean" [
    --clean-logs?: bool                                 # Also remove daemon log files (default true)
]

# Launch interactive browser devtools visualizing the monorepo package graph.
export extern "turbo devtools" [
    --port: int                                         # Local WebSocket port for devtools server (default 9876)
    --no-open                                           # Do not open browser window automatically
]

# Search official Turborepo documentation from the terminal.
export extern "turbo docs" [
    --docs-version: string                              # Target Turborepo documentation version
    query: string                                       # Documentation search query
]

# Run code generators or scaffold a new app/package in the monorepo.
export extern "turbo generate(g gen)" [
    --tag: string                                       # Generator package version tag
    --config(-c): path                                  # Custom generator configuration file
    --root(-r): directory                               # Repository root directory
    --args(-a)*: string                                 # Answers passed non-interactively to generator prompts
    generator_name?: string                             # Name of custom Plop/Turbo generator to run
]

# Add a new workspace app or package to the monorepo.
export extern "turbo generate workspace(w)" [
    --name(-n): string                                  # Name for the new workspace package
    (
        --empty(-b)                                     # Generate an empty workspace (default)
        | --copy(-c)?: turbo-pkg-filter                 # Copy an existing local workspace or GitHub URL template
    )?
    --destination(-d): directory                        # Destination directory for the new workspace
    --type(-t): string@[app package] | string           # Workspace category (app or package)
    --root(-r): directory                               # Repository root directory
    --example-path(-p): string                          # Subdirectory path inside remote GitHub template repository
    --show-all-dependencies                             # Show all workspace dependencies regardless of workspace type
]

# Run a named custom generator in the monorepo.
export extern "turbo generate run(r)" [
    --config(-c): path                                  # Custom generator configuration file
    --root(-r): directory                               # Repository root directory
    --args(-a)*: string                                 # Answers passed directly to generator prompts
    generator_name?: string                             # Name of generator to execute
]

# Print environment, workspace, and debugging diagnostics for the repository.
export extern "turbo info" []

# Print resolved effective turbo.json configuration as JSON.
export extern "turbo config" []

# Check monorepo package import boundaries and dependency rules.
@requires [--reason] [--ignore]
export extern "turbo boundaries" [
    --filter(-F)*: turbo-pkg-filter                     # Check boundaries only in matching workspace packages
    --ignore[=]: string@[all prompt]                    # Insert @boundaries-ignore comments (all or prompt)
    --reason: string                                    # Comment rationale inserted with --ignore
]

# Link the repository to a Vercel Remote Cache team/project.
export extern "turbo link" [
    --no-gitignore                                      # Do not add .turbo to .gitignore
    --scope: string                                     # Vercel team slug or scope to link against
    --yes(-y)                                           # Accept all confirmation prompts automatically
]

# Unlink the repository from Vercel Remote Cache.
export extern "turbo unlink" []

# Authenticate with your Vercel Remote Cache account.
export extern "turbo login" [
    (
        --sso-team: string                              # Authenticate via SAML/SSO for the given team slug
        | --manual                                      # Paste an authentication token manually in terminal
    )?
    --force(-f)                                         # Force re-authentication
]

# Sign out of your Vercel Remote Cache account.
export extern "turbo logout" [
    --invalidate?: bool                                 # Revoke authentication token on server (default true)
]

# Generate a pruned sparse monorepo subset for a target workspace (e.g. Docker builds).
export extern "turbo prune" [
    --docker                                            # Emit split json/ and full/ layout optimized for Docker layer caching
    --production                                        # Exclude devDependencies from pruned lockfile and workspace graph
    --out-dir: directory                                # Output directory for pruned repository (default "out")
    --use-gitignore[=]: bool                            # Respect .gitignore when copying workspace files
    --scope*: turbo-pkg-filter                          # Workspace package name to prune (deprecated: pass positional)
    ...scopes: turbo-pkg-filter                         # Target workspace package name(s) to include in subset
]

# Query the monorepo package and task graph with GraphQL or launch GraphiQL.
@requires [--variables] [query]
export extern "turbo query" [
    (
        --variables(-V): path                           # JSON file containing GraphQL query variables
        | --schema                                      # Print the GraphQL schema SDL and exit
    )?
    query?: path | string                               # GraphQL query string or .graphql file path
]

# Query packages or tasks affected between two git refs.
export extern "turbo query affected" [
    --packages?: ...turbo-pkg-filter                    # Return affected packages (optionally filtered by name)
    --tasks?: ...turbo-task-name                        # Filter affected tasks by task name
    --base: string                                      # Base git revision for diff comparison
    --head: string                                      # Head git revision for diff comparison
    --exit-code                                         # Exit 1 when affected items exist (for CI gating)
]

# List workspace packages via the query engine.
export extern "turbo query ls" [
    --affected                                          # Show only packages affected since main
    --filter(-F)*: turbo-pkg-filter                     # Filter packages by selector
    --output: string@$TURBO_OUTPUT_FORMATS              # Output format (pretty or json)
    ...packages: turbo-pkg-filter                       # Specific packages to inspect
]

# Provision repository-managed tools and dependencies.
export extern "turbo setup" [
    (
        --plan                                          # Print proposed tool setup plan without installing
        | --check                                       # Re-verify hashes of installed tools without modifying disk
    )?
    --force                                             # Reinstall selected tool versions
    (
        --frozen                                        # Require an up-to-date turbo.lock (default in CI)
        | --no-frozen                                   # Allow creating or updating turbo.lock
    )?
    --offline                                           # Use local tool store only without network requests
    --tools-only                                        # Provision tools only and skip dependency installation
    (
        --no-lock                                       # Provision without writing turbo.lock
        | --update-lock                                 # Refresh floating versions and update turbo.lock
    )?
    --verbose                                           # Stream installer output live
]

# Run an arbitrary command or print environment variables using repository-managed tools.
export extern "turbo exec" [
    --print-env=: string@$TURBO_PRINT_ENV_FORMATS # Print managed tool environment instead of executing a command
    --
    ...command: string@command                          # Command and arguments to execute under managed tools
]

# Static import trace analysis for selecting affected tests.
export extern "turbo trace" []

# List test files affected by changes between git refs or specified files.
export extern "turbo trace affected" [
    (
        (
            --base: string                              # Base git ref for diff comparison
            --head: string                              # Head git ref for diff comparison
        )
        | --changed: ...path                            # Explicit modified/deleted files instead of reading git diff
    )?
    --filter(-F)*: turbo-pkg-filter                     # Filter output to tests in matching workspace packages
    --tests: ...turbo-trace-fw                          # Restrict to specific test frameworks
    --strict                                            # Select conservatively on every static uncertainty
    --explain: ...path                                  # Explain why specific test files were or were not selected
    (
        --json                                          # Output selected tests as JSON
        | --for-runners                                 # Output runner selection payload
    )?
    --exit-code                                         # Exit 1 when at least one test is selected
    --cache-dir: directory                              # Override filesystem cache directory for trace graphs
    --cache: list<turbo-cache-item>                     # Cache read/write policy for trace graphs
]

# Explain the dependency chain connecting a changed file to a selected test.
export extern "turbo trace why" [
    (
        (
            --base: string                              # Base git ref
            --head: string                              # Head git ref
        )
        | --changed: ...path                            # Explicit changed files
    )?
    --tests: ...turbo-trace-fw                          # Restrict to specific test frameworks
    --strict                                            # Conservative static analysis mode
    --summary                                           # Rank constructs by number of tests they select
    --top: int                                          # Maximum constructs listed with --summary (default 20)
    --json                                              # Output explanation as JSON
    test?: path                                         # Target test file
    file?: path                                         # Specific changed source file
]

# Report dynamic constructs that static trace analysis cannot resolve precisely.
export extern "turbo trace lint" [
    --json                                              # Output trace lint findings as JSON
]

# Configure anonymous Turborepo telemetry settings.
export extern "turbo telemetry" []

# Enable anonymous Turborepo telemetry.
export extern "turbo telemetry enable" []

# Disable anonymous Turborepo telemetry.
export extern "turbo telemetry disable" []

# Display current Turborepo telemetry status.
export extern "turbo telemetry status" []

# Deprecated repository scan command.
export extern "turbo scan" []

# Print the port assigned to the current microfrontend application.
export extern "turbo get-mfe-port" []

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
