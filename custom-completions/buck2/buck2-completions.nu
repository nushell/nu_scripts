# Completions for Meta Buck2 (`app/buck2_client/src/commands/*.rs` & `app/buck2_client_ctx/src/common/*.rs`).

const BUCK2_CONSOLES = {
    auto: "Superconsole on interactive TTYs, simple console otherwise"
    super: "Multi-line interactive live TUI superconsole"
    simple: "Streaming line-oriented plain console"
    simpletty: "Streaming line-oriented console with ANSI colors"
    simplenotty: "Streaming line-oriented console without ANSI colors"
    simpletui: "Compact terminal status bar console"
    none: "Suppress all progress console output"
}

const BUCK2_UI_ELEMENTS = {
    dice: "Show DICE incremental computation graph node counters"
    debug_events: "Show raw daemon event stream metrics"
    io: "Show disk andEdenFS I/O throughput counters"
    re: "Show Remote Execution queue and worker counters"
    commands: "Show active subprocess command lines"
}

const BUCK2_MATERIALIZATIONS = {
    all: "Materialize all final build artifacts onto local disk"
    none: "Leave remote build outputs virtualized without downloading"
    deferred: "Defer downloading remote artifacts until accessed"
}

const BUCK2_ROOT_KINDS = {
    cell: "Root directory of the enclosing Buck2 cell"
    project: "Top-level `.buckconfig` monorepo project root"
    package: "Nearest enclosing directory containing a `BUCK` / `TARGETS` file"
    daemon: "Per-daemon state directory under `~/.buck/buckd`"
}

const BUCK2_BUILD_REPORT_OPTIONS = {
    "fill-out-failures": "Populate failure strings matching Buck1 report schema"
    "package-project-relative-paths": "Include project-relative package paths in report"
    "include-artifact-hash-information": "Include CAS content hashes for built artifacts"
    "exclude-action-error-diagnostics": "Omit verbose action error diagnostics from JSON report"
    "truncate-error-content": "Truncate large stderr payloads in build report"
}

const BUCK2_PREEMPTIBLE = {
    never: "Never allow another Buck2 command to preempt this invocation"
    always: "Allow any newer command on the daemon to preempt this invocation"
    ondifferentstate: "Preempt only when a newer command alters daemon configuration state"
}

const BUCK2_EXIT_WHEN = {
    never: "Wait for daemon lock when busy"
    differentstate: "Fail immediately if daemon is busy with a different config state"
    notidle: "Fail immediately if daemon is already executing any command"
}

const BUCK2_QUERY_OUTPUT_FORMATS = {
    dot: "Graphviz DOT dependency graph"
    dot_compact: "Compact integer-ID Graphviz DOT graph"
    json: "Structured JSON target output"
    starlark: "Reconstructed BUCK Starlark rule invocations"
    html: "Self-contained interactive HTML graph"
}

const BUCK2_PROFILE_MODES = {
    "time-flame": "Wall/CPU flamegraph of Starlark evaluation"
    "heap-flame-allocated": "Flamegraph of total bytes allocated during evaluation"
    "heap-flame-retained": "Flamegraph of retained Starlark heap memory"
    "heap-summary-allocated": "Tabular summary of total Starlark allocations"
    "heap-summary-retained": "Tabular summary of retained Starlark heap objects"
    statement: "Per-statement execution counts across `.bzl` files"
    bytecode: "Starlark bytecode instruction frequency profile"
    "bytecode-pairs": "Adjacent Starlark bytecode pair profile"
    typecheck: "Time spent in runtime Starlark typechecking"
}

const BUCK2_LOG_FORMATS = {
    tabulated: "Aligned human-readable columns"
    json: "Newline-delimited JSON records"
    csv: "Comma-separated values"
}

# Parse `section.key` configuration entries, `[cells]`, and `[alias]` targets from `.buckconfig` and `.buckconfig.local`.
def buck2-buckconfig-entries []: nothing -> table<kind: string, key: string, val: string, description: string> {
    mut rows = [
        [kind key val description];
        [config "build.threads" "8" "Default local execution thread count"]
        [config "project.ignore" ".git" "Ignored directory list"]
        [config "cxx.cxxflags" "-O2" "Default C++ compiler flags"]
        [config "rust.edition" "2024" "Default Rust crate edition"]
    ]
    for cf in [".buckconfig" ".buckconfig.local"] {
        if ($cf | path exists) {
            let lines = (try { open --raw $cf | lines } catch { [] })
            mut section = ""
            for line in $lines {
                let trimmed = ($line | str trim)
                if ($trimmed | is-empty) or ($trimmed | str starts-with "#") or ($trimmed | str starts-with ";") {
                    continue
                }
                if ($trimmed | str starts-with "[") and ($trimmed | str ends-with "]") {
                    $section = ($trimmed | str substring 1..(($trimmed | str length) - 2) | str trim)
                } else if ($section | is-not-empty) and ($trimmed | str contains "=") {
                    let parts = ($trimmed | split row "=")
                    let k = ($parts | first | str trim)
                    let v = ($parts | skip 1 | str join "=" | str trim)
                    if not ($k | is-empty) {
                        $rows = ($rows | append [[kind key val description]; [config $"($section).($k)" $v $"From ($cf) [($section)]"]])
                        if $section == "cells" or $section == "repositories" or $section == "cell_aliases" {
                            $rows = ($rows | append [[kind key val description]; [cell $k $v $"Cell in ($cf) -> ($v)"]])
                        } else if $section == "alias" {
                            $rows = ($rows | append [[kind key val description]; [alias $k $v $"Alias in ($cf) -> ($v)"]])
                        }
                    }
                }
            }
        }
    }
    $rows | uniq-by kind key
}

# Scan `BUCK` and `TARGETS` files up to depth 3 for `(pkg, target, description)` package-to-target join rows.
def buck2-package-targets []: nothing -> table<pkg: string, target: string, description: string> {
    mut files = []
    for rf in ["BUCK" "BUCK.v2" "TARGETS" "TARGETS.v2"] {
        if ($rf | path exists) { $files = ($files | append $rf) }
    }
    for pat in ["*/BUCK" "*/TARGETS" "*/*/BUCK" "*/*/TARGETS" "*/*/*/BUCK" "*/*/*/TARGETS"] {
        let found = (try { glob $pat } catch { [] })
        for f in $found {
            let rel = ($f | path relative-to $env.PWD)
            if not ($rel | str starts-with "buck-out") and not ($rel | str starts-with ".") {
                $files = ($files | append $rel)
            }
        }
    }

    mut rows = []
    for bf in ($files | uniq) {
        let dir = ($bf | path dirname)
        let pkg = if $dir == "." or ($dir | is-empty) { "" } else { $dir | str replace --all "\\" "/" }
        let raw = (try { open --raw $bf } catch { "" })
        let chunks = ($raw | parse --regex '(?m)^\s*([A-Za-z_][A-Za-z0-9_]*)\s*\(([^)]*)\)')
        for ch in $chunks {
            let nm = ($ch.capture1 | parse --regex 'name\s*=\s*["'']([^"'']+)["'']')
            if not ($nm | is-empty) {
                let tname = ($nm | first | get capture0)
                $rows = ($rows | append [[pkg target description]; [$pkg $tname $"($ch.capture0) in ($bf)"]])
            }
        }
    }
    $rows | uniq-by pkg target
}

# `-c` / `--config` `section.key=value` assignment reading `.buckconfig`.
type buck2-config-override = [
    key: string@buck2-buckconfig-entries.key(kind: config) "=" val: text
] | [
    custom: string "=" val: text
]

# Buck2 target pattern (`cell//pkg:target`, `//pkg:target`, `//pkg:`, `//pkg/...`, `:target`, or `[alias]`) with package-to-target join.
type buck2-target-pattern = [
    "//" pkg: string@buck2-package-targets.pkg ":" target: string@buck2-package-targets.target
] | [
    "//" pkg: string@buck2-package-targets.pkg ":"
] | [
    "//" pkg: string@buck2-package-targets.pkg "/..."
] | [
    "//:" target: string@buck2-package-targets.target
] | [
    "//..."
] | [
    cell: string@buck2-buckconfig-entries.key(kind: cell) "//" pkg: string@buck2-package-targets.pkg ":" target: string@buck2-package-targets.target
] | [
    cell: string@buck2-buckconfig-entries.key(kind: cell) "//" rest: text
] | [
    ":" target: string@buck2-package-targets.target
] | string@buck2-buckconfig-entries.key(kind: alias) | [
    pattern: string
]

# Pre-command client options (`buck2_client/src/args.rs`) shared across root and daemon commands.
type buck2-client-flags = (
    --isolation-dir: string                         # Isolate daemon socket and buck-out state under this directory name
    --verbose(-v): int                              # Client verbosity level (0-4)
    --oncall: string                                # Team oncall identifier tagged onto invocation telemetry
    --client-metadata*: [key: string "=" val: text] # Arbitrary `key=value` client metadata logged in event stream
    --no-buckd                                      # Launch a fresh in-process/ephemeral daemon instead of persistent buckd
)

# Common command, `.buckconfig`, console UI, event-log, and target-configuration options (`CommonCommandOptions`).
type buck2-common-flags = (
    --config(-c)*: buck2-config-override            # Override `.buckconfig` entry (`section.key=value`)
    --config-file*: path                            # Load an extra `.buckconfig` file
    --target-platforms: buck2-target-pattern        # Target platform configuration label
    --modifier(-m)*: string                         # Configuration modifier constraint value target
    --console: string@$BUCK2_CONSOLES               # Interactive or streaming progress console renderer
    --ui*: string@$BUCK2_UI_ELEMENTS                # Extra superconsole diagnostic panels
    --no-interactive-console                        # Disable interactive keyboard handling in superconsole
    --event-log: path                               # Write invocation binary/JSON event log to path
    --write-build-id: path                          # Write invocation UUID to file
    --reuse-current-config                          # Reuse active daemon `.buckconfig` state without re-parsing
    --preemptible: string@$BUCK2_PREEMPTIBLE        # Policy when a concurrent Buck2 invocation arrives
    --exit-when: string@$BUCK2_EXIT_WHEN            # Exit policy if the Buck2 daemon is currently busy
    --disable-starlark-types                        # Skip Starlark runtime type validation
    --stack                                         # Record full Starlark rule instantiation call stacks
)

# Execution, remote caching, parallelism, materialization, and output flags (`CommonBuildOptions`).
type buck2-build-flags = (
    ...buck2-common-flags
    --num-threads(-j): int                          # Number of concurrent local execution threads
    (
        --local-only                                # Execute all actions locally without Remote Execution
        | --remote-only                             # Execute all actions on Remote Execution only
        | --prefer-local                            # Run locally-capable actions locally before falling back to RE
        | --prefer-remote                           # Run RE-capable actions remotely before falling back locally
    )?
    --no-remote-cache                               # Do not query Remote Execution action cache
    --write-to-cache-anyway                         # Upload action results to remote cache even with `--no-remote-cache`
    --eager-dep-files                               # Upload and check dependency files eagerly
    --upload-all-actions                            # Upload all locally executed action blobs to CAS
    (
        --fail-fast                                 # Stop executing remaining actions on first failure
        | --keep-going                              # Continue building independent targets after failures
    )?
    --skip-missing-targets                          # Ignore missing targets in wildcard target patterns
    --skip-incompatible-targets                     # Skip targets incompatible with `--target-platforms`
    --materialize-failed-inputs                     # Download input artifacts of failed remote actions
    --materialize-failed-outputs                    # Download partial output artifacts of failed remote actions
    --materializations: string@$BUCK2_MATERIALIZATIONS  # Final artifact materialization policy (`all`, `none`, `deferred`)
    --build-report: path                            # Write JSON build report to file
    --build-report-options: list<string@$BUCK2_BUILD_REPORT_OPTIONS>  # Comma-separated build report customization flags
    --streaming-build-report: path                  # Write incremental JSON lines build report during execution
    --enable-optional-validations: list<string>     # Comma-separated optional validation names to enforce
    (
        --show-output                               # Print relative `buck-out` path beside each built target
        | --show-full-output                        # Print absolute filesystem output path beside each built target
        | --show-simple-output                      # Print only relative artifact paths without target labels
        | --show-full-simple-output                 # Print only absolute artifact paths without target labels
        | --show-json-output                        # Print target-to-output mapping as JSON
        | --show-full-json-output                   # Print target-to-absolute-output mapping as JSON
    )?
)

# Fast, hermetic, polyglot monorepo build system written in Rust and Starlark (Meta Buck2).
@global [--isolation-dir --verbose --oncall --client-metadata --no-buckd]
export extern buck2 [
    ...buck2-client-flags
    (
        --help(-h)                                  # Print Buck2 CLI overview
        | --version(-V)                             # Print Buck2 client version
    )?
]

# Build one or more target patterns (`cell//pkg:target`, `//pkg/...`, `:target`).
@requires [--build-report-options] [--build-report]
@requires [--write-to-cache-anyway] [--no-remote-cache]
export extern "buck2 build" [
    ...buck2-build-flags
    --out: path                                     # Copy single built target artifact directly to destination path
    --default-info                                  # Build `DefaultInfo` default outputs
    --run-info                                      # Build runtime dependencies from `RunInfo`
    --test-info                                     # Build test dependencies from `ExternalRunnerTestInfo`
    --target-universe(-u): list<buck2-target-pattern>  # Comma-separated universe targets used to resolve configurations
    ...patterns: buck2-target-pattern               # Target patterns or `.buckconfig` aliases to build
]

# Build and execute tests matching target patterns via the configured test runner.
@requires [--build-report-options] [--build-report]
@requires [--write-to-cache-anyway] [--no-remote-cache]
export extern "buck2 test" [
    ...buck2-build-flags
    --include*: string                              # Run only tests carrying matching labels
    --exclude*: string                              # Skip tests carrying matching labels
    --always-exclude                                # Apply `--exclude` even to targets named explicitly on CLI
    --build-filtered                                # Still compile tests excluded by label filters
    --timeout: int                                  # Per-test execution timeout override in seconds
    --ignore-tests-attribute                        # Do not expand `tests = [...]` attribute on non-test targets
    ...patterns: buck2-target-pattern               # Test target patterns to build and run
    --
    ...test_executor_args: string                   # Arguments forwarded directly to the test runner (e.g. `-- --nocapture`)
]

# Build and execute a single runnable binary target (`buck2 run //pkg:bin -- args...`).
@requires [--build-report-options] [--build-report]
@requires [--write-to-cache-anyway] [--no-remote-cache]
export extern "buck2 run" [
    ...buck2-build-flags
    --chdir: directory                              # Working directory in which to execute the built target
    --emit-shell                                    # Print shell command line that would run the binary instead of executing
    target: buck2-target-pattern                    # Executable target label or alias to run
    --
    ...executable_args: string                      # Command-line arguments forwarded to the target binary
]

# Build and deploy an installable target (such as mobile APK/bundle) via the Buck2 installer protocol.
@requires [--build-report-options] [--build-report]
@requires [--write-to-cache-anyway] [--no-remote-cache]
export extern "buck2 install" [
    ...buck2-build-flags
    --run(-r)                                       # Launch installed application immediately after installation
    --installer-debug                               # Stream verbose logs from the installer helper daemon
    ...patterns: buck2-target-pattern               # Installable target pattern(s)
    --
    ...installer_args: string                       # Extra arguments forwarded to the target installer
]

# Execute a Buck2 Extension Language (`.bxl`) script (`//path/to/script.bxl:func`).
export extern "buck2 bxl" [
    ...buck2-build-flags
    bxl_label: string                               # BXL function label (`//tools/my.bxl:main`)
    --
    ...bxl_args: string                             # Script-specific `--key value` CLI arguments defined by `bxl_main(cli_args=...)`
]

# Remove `buck-out` artifacts and stop the isolated daemon (or `--stale` old artifacts).
export extern "buck2 clean" [
    ...buck2-common-flags
    --dry-run                                       # Report what would be deleted without removing files
    --stale?: string                                # Clean only untracked/stale `buck-out` artifacts older than duration
    --background                                    # Run filesystem deletion asynchronously in the background
    --keep-cache                                    # Clean `buck-out` while preserving local HTTP/materializer caches
]

# Clean stale untracked artifacts from `buck-out` without stopping buckd.
export extern "buck2 clean-stale" [
    ...buck2-common-flags
    --dry-run                                       # Report reclaimable stale bytes without deleting
    --keep-since-time: int                          # Unix timestamp cutoff preserving newer artifacts
]

# List unconfigured targets matching target patterns (`buck2 targets` / `utargets`).
export extern "buck2 targets(utargets)" [
    ...buck2-common-flags
    --json                                          # Output matched targets as a JSON array
    --json-lines                                    # Output matched targets as newline-delimited JSON objects
    --stats                                         # Print package/target evaluation statistics
    --resolve-alias                                 # Resolve `[alias]` names to canonical cell//pkg:target labels
    --show-target-hash                              # Compute deterministic unconfigured/configured target hashes
    --target-hash-file-mode: string@[paths_only paths_and_contents none]  # How source files contribute to `--show-target-hash`
    --target-hash-recursive                         # Include transitive dependency hashes in `--show-target-hash`
    --output-attribute(-A)*: string                 # Regex selecting rule attributes to include in JSON output
    --imports                                       # Include `.bzl` load graph edges in output
    --streaming                                     # Stream package results immediately as each BUCK file evaluates
    --keep-going                                    # Continue listing targets across packages with parse errors
    --output: path                                  # Write target output to file instead of stdout
    ...patterns: buck2-target-pattern               # Target patterns to resolve
]

# List configured targets (including configuration platform hash) matching patterns (`buck2 ctargets`).
export extern "buck2 ctargets" [
    ...buck2-common-flags
    --json                                          # Emit JSON array of configured target labels
    --json-lines                                    # Emit newline-delimited JSON records
    --output-attribute(-A)*: string                 # Regex selecting configured attributes to display
    --skip-missing-targets                          # Ignore missing targets in wildcard patterns
    --keep-going                                    # Continue past evaluation errors
    --target-universe(-u): list<buck2-target-pattern>  # Comma-separated universe targets
    ...patterns: buck2-target-pattern               # Target patterns to configure and list
]

# Query the configured target graph (`buck2 cquery`, alias `buck2 query`).
export extern "buck2 cquery(query)" [
    ...buck2-common-flags
    --output-format: string@$BUCK2_QUERY_OUTPUT_FORMATS  # Graph or structured output format
    --output-attribute(-A)*: string                 # Regex of target attributes to print (implies JSON)
    --json                                          # Shorthand for `--output-format=json`
    --dot                                           # Shorthand for `--output-format=dot`
    --dot-compact                                   # Shorthand for `--output-format=dot_compact`
    --target-universe(-u): list<buck2-target-pattern>  # Target universe used to configure query nodes
    --show-providers                                # Print Starlark providers advertised by matched targets
    query: string                                   # Buck2 cquery expression (`deps(//app:bin)`, `owner("src/main.rs")`)
    ...query_args: buck2-target-pattern             # Replacement values for `%s` / `%Ss` placeholders in query
]

# Query the unconfigured loading-phase target graph (`buck2 uquery`).
export extern "buck2 uquery" [
    ...buck2-common-flags
    --output-format: string@$BUCK2_QUERY_OUTPUT_FORMATS  # Graph or structured output format
    --output-attribute(-A)*: string                 # Regex of unconfigured attributes to print
    --json                                          # Shorthand for `--output-format=json`
    --dot                                           # Shorthand for `--output-format=dot`
    --dot-compact                                   # Shorthand for `--output-format=dot_compact`
    query: string                                   # Unconfigured uquery expression
    ...query_args: buck2-target-pattern             # Replacement values for `%s` / `%Ss` placeholders
]

# Query the low-level build action graph (`buck2 aquery`).
export extern "buck2 aquery" [
    ...buck2-common-flags
    --output-format: string@$BUCK2_QUERY_OUTPUT_FORMATS  # Graph or structured output format
    --output-attribute(-A)*: string                 # Regex of action attributes (`cmd`, `inputs`, `outputs`) to include
    --json                                          # Shorthand for `--output-format=json`
    --dot                                           # Shorthand for `--output-format=dot`
    query: string                                   # Action query expression (`deps(//app:bin)`)
    ...query_args: buck2-target-pattern             # Replacement values for `%s` / `%Ss` placeholders
]

# Audit internal Buck2 configuration, cells, providers, subtargets, includes, and visibility.
export extern "buck2 audit" [
    --help(-h)                                      # Show subcommand help
]

# Audit effective `.buckconfig` sections and key-value pairs (`buck2 audit config`).
export extern "buck2 audit config" [
    ...buck2-common-flags
    --cell: string                                  # Audit config from perspective of a specific cell
    --all-cells                                     # Audit config across every cell in the workspace
    --output-format: string@[simple json]           # Output format (`simple` INI or `json`)
    --location                                      # Show exact file and line number defining each key
    --value-only                                    # Print raw value only when querying a single `section.key`
    ...specs: string                                # Optional `section` or `section.key` filters
]

# Print resolved filesystem paths of Buck2 cells (`buck2 audit cell`).
export extern "buck2 audit cell" [
    ...buck2-common-flags
    --json                                          # Output cell-to-path mapping as JSON
    --aliases                                       # Include cell aliases visible from current directory
    --paths-only                                    # Print filesystem paths without cell names
    ...cells: string                                # Specific cell names or aliases to query
]

# Print Java runtime classpath jars for targets (`buck2 audit classpath`).
export extern "buck2 audit classpath" [
    ...buck2-common-flags
    --json                                          # Emit target-to-classpath JSON mapping
    --materialize                                   # Materialize classpath artifacts on disk
    ...patterns: buck2-target-pattern               # JVM target patterns
]

# Inspect dependency file (`dep-files`) digests for an action (`buck2 audit dep-files`).
export extern "buck2 audit dep-files" [
    ...buck2-common-flags
    target: buck2-target-pattern                    # Configured target owning the action
    category: string                                # Action category name
    identifier?: string                             # Optional action identifier within category
]

# Inspect or refresh the deferred artifact materializer state (`buck2 audit deferred-materializer`).
export extern "buck2 audit deferred-materializer" [
    ...buck2-common-flags
    subcmd: string@[list fsck refresh test-iter]    # Deferred materializer inspection command
]

# Show how Buck2 resolved execution platforms for configured targets (`buck2 audit execution-platform-resolution`).
export extern "buck2 audit execution-platform-resolution" [
    ...buck2-common-flags
    ...patterns: buck2-target-pattern               # Target patterns to inspect
]

# Print `.bzl` transitive `load()` tree for `BUCK` files (`buck2 audit includes`).
export extern "buck2 audit includes" [
    ...buck2-common-flags
    --json                                          # Emit JSON mapping of BUCK files to transitive `.bzl` loads
    ...patterns: path                               # BUCK file paths to inspect
]

# Map a `buck-out/...` artifact path back to the configured target/action that produces it (`buck2 audit output`).
export extern "buck2 audit output" [
    ...buck2-common-flags
    --json                                          # Output owner target/action metadata as JSON
    output_path: string                             # `buck-out/...` path to trace
]

# Parse a `buck-out` configuration path into its components (`buck2 audit parse`).
export extern "buck2 audit parse" [
    ...buck2-common-flags
    --json                                          # Emit parsed path components as JSON
    output_path: string                             # `buck-out/...` path to parse
]

# Dump evaluated Starlark prelude globals (`buck2 audit prelude`).
export extern "buck2 audit prelude" [
    ...buck2-common-flags
]

# Inspect Starlark providers returned by configured targets (`buck2 audit providers`).
export extern "buck2 audit providers" [
    ...buck2-common-flags
    --json                                          # Emit provider details as JSON
    --list                                          # List available provider names without full values
    --print-debug                                   # Pretty-print Rust debug representation of providers
    --quiet                                         # Print only target headings
    ...patterns: buck2-target-pattern               # Target patterns (supports `[subtarget]` syntax)
]

# Inspect evaluated `.bzl` module state in memory (`buck2 audit starlark`).
export extern "buck2 audit starlark" [
    ...buck2-common-flags
    subcmd: string@[module package]                 # Starlark module or package inspection subcommand
    ...targets: string                              # Module import paths or package specs
]

# List all nested `[subtarget]` providers available on targets (`buck2 audit subtargets`).
export extern "buck2 audit subtargets" [
    ...buck2-common-flags
    --shallow                                       # List immediate first-level subtargets only
    --json                                          # Emit nested subtarget hierarchy as JSON
    ...patterns: buck2-target-pattern               # Target patterns to inspect
]

# Verify `visibility = [...]` rules across dependency edges (`buck2 audit visibility`).
export extern "buck2 audit visibility" [
    ...buck2-common-flags
    ...patterns: buck2-target-pattern               # Targets whose transitive visibility constraints to verify
]

# Low-level internal Buck2 daemon and DICE debugging utilities (`buck2 debug`).
export extern "buck2 debug" [
    ...args: string                                 # Internal debug subcommand and arguments
]

# Generate Markdown or JSON documentation for Starlark builtins, rules, and query functions (`buck2 docs`).
export extern "buck2 docs" [
    --help(-h)                                      # Show subcommand help
]

# Render documentation for `.bzl` Starlark symbols and built-in APIs (`buck2 docs starlark`).
export extern "buck2 docs starlark" [
    ...buck2-common-flags
    --format: string@[markdown json]                # Documentation output format
    --markdown-files-destination-dir: directory     # Write per-module Markdown files into directory
    --builtins                                      # Include native Buck2 Starlark built-in globals and types
    ...symbol_patterns: string                      # `.bzl` import path patterns (`//prelude/...`)
]

# Render reference documentation for `uquery` functions (`buck2 docs uquery`).
export extern "buck2 docs uquery" [
    ...buck2-common-flags
    --format: string@[markdown json]                # Documentation output format
]

# Render reference documentation for `cquery` functions (`buck2 docs cquery`).
export extern "buck2 docs cquery" [
    ...buck2-common-flags
    --format: string@[markdown json]                # Documentation output format
]

# Generate an interactive HTML build-graph explanation report (`buck2 explain`).
export extern "buck2 explain" [
    ...buck2-common-flags
    --output(-o): path                              # Write standalone HTML report file
    --fbs-dump: path                                # Write raw FlatBuffers target graph dump
    target?: buck2-target-pattern                   # Configured target to explain
]

# List all `BUCK2_*` environment variables recognized by client and daemon (`buck2 help-env`).
export extern "buck2 help-env" [
    --self-testing                                  # Include internal test-only environment variables
]

# Initialize a new Buck2 repository (`.buckconfig`, `BUCK`, and optional prelude submodule) (`buck2 init`).
export extern "buck2 init" [
    --git                                           # Also initialize Git repo and add `buck2-prelude` submodule
    --no-prelude                                    # Create minimal stub prelude instead of full Buck2 prelude
    --allow-dirty                                   # Allow initializing inside a non-empty working tree
    path?: directory                                # Directory to initialize (defaults to `.`)
]

# Terminate the Buck2 background daemon (`buckd`) for the active project (`buck2 kill`).
export extern "buck2 kill" []

# Terminate every running Buck2 daemon process owned by the user across the machine (`buck2 killall`).
export extern "buck2 killall" []

# Inspect past invocation event logs (`what-ran`, `what-failed`, `critical-path`, `summary`, `last`).
export extern "buck2 log" [
    --help(-h)                                      # Show subcommand help
]

# Shared options for `buck2 log` subcommands reading recent or explicit event logs.
type buck2-log-source-flags = (
    --recent: int                                   # Select the Nth most recent invocation log (0 = latest)
    --trace-id: string                              # Select invocation log by TraceId UUID
    (event_log: path)?                              # Explicit path to a saved event-log file
)

# List every subprocess or Remote Execution action that ran (`buck2 log what-ran`).
export extern "buck2 log what-ran" [
    ...buck2-log-source-flags
    --format: string@$BUCK2_LOG_FORMATS             # Output table/JSON/CSV format
    --failed                                        # Show only actions that failed
    --show-std-err                                  # Include action stderr output
    --omit-empty-std-err                            # Hide actions whose stderr was empty
    --filter-category: string                       # Filter actions by category regex
]

# List only actions that failed in an invocation (`buck2 log what-failed`).
export extern "buck2 log what-failed" [
    ...buck2-log-source-flags
    --format: string@$BUCK2_LOG_FORMATS             # Output table/JSON/CSV format
]

# Show actions that were still in flight when an invocation ended or crashed (`buck2 log what-up`).
export extern "buck2 log what-up" [
    ...buck2-log-source-flags
    --after: int                                    # Inspect state N milliseconds after invocation start
]

# List artifacts materialized to local disk during an invocation (`buck2 log what-materialized`).
export extern "buck2 log what-materialized" [
    ...buck2-log-source-flags
    --format: string@$BUCK2_LOG_FORMATS             # Output format
    --sort-by-size                                  # Sort materialized artifacts largest-first
    --aggregate-by-ext                              # Group byte counts by file extension
]

# List CAS blobs and actions uploaded to Remote Execution (`buck2 log what-uploaded`).
export extern "buck2 log what-uploaded" [
    ...buck2-log-source-flags
    --format: string@$BUCK2_LOG_FORMATS             # Output format
    --aggregate-by-ext                              # Group uploaded bytes by target rule/extension
]

# Compute the longest latency critical path of build actions (`buck2 log critical-path`).
export extern "buck2 log critical-path" [
    ...buck2-log-source-flags
    --format: string@[tabulated json dot]           # Critical path output representation
]

# Print high-level timing, cache-hit, I/O, and RE summary statistics (`buck2 log summary`).
export extern "buck2 log summary" [
    ...buck2-log-source-flags
]

# Print the filesystem path to the latest (or `--recent N`) event-log file (`buck2 log last`).
export extern "buck2 log last" [
    --recent: int                                   # Select Nth most recent log file (0 = latest)
    --all                                           # List paths of all retained local event logs
]

# Stream decoded JSON events from an invocation event log (`buck2 log show`).
export extern "buck2 log show" [
    ...buck2-log-source-flags
]

# Replay the superconsole progress output of a recorded invocation (`buck2 log replay`).
export extern "buck2 log replay" [
    ...buck2-log-source-flags
    --speed: number                                 # Playback speed multiplier (e.g. `2.0`, `10.0`)
]

# Compare action executions between two Buck2 event logs (`buck2 log diff`).
export extern "buck2 log diff" [
    ...args: string                                # Event log paths or trace IDs to compare
]

# Start the Starlark Language Server Protocol (`LSP`) server over stdio (`buck2 lsp`).
export extern "buck2 lsp" [
    ...buck2-common-flags
]

# Profile Starlark evaluation or BXL execution time and heap memory (`buck2 profile`).
export extern "buck2 profile" [
    ...buck2-common-flags
    subcmd: string@[loading analysis bxl]           # Phase to profile (`loading`, `analysis`, or `bxl`)
    --mode(-m): string@$BUCK2_PROFILE_MODES         # Starlark profiler instrumentation mode
    --output(-o): path                              # Destination path for flamegraph/summary output
    ...targets: buck2-target-pattern                # Target patterns (or BXL label) to profile
]

# Collect diagnostic logs, `.buckconfig`, system metrics, and recent event logs for bug reports (`buck2 rage`).
export extern "buck2 rage" [
    --no-paste                                      # Output diagnostics locally without uploading
    --timeout: int                                  # Timeout in seconds collecting diagnostics
    --invocation-offset: int                        # Recent invocation index to attach (0 = latest)
]

# Print the resolved cell, project, package, or daemon root directory (`buck2 root`).
export extern "buck2 root" [
    --kind(-k): string@$BUCK2_ROOT_KINDS            # Which root directory kind to print
    --dir: directory                                # Resolve root relative to this directory instead of `$PWD`
]

# Print connection endpoint and PID details of the active `buckd` server (`buck2 server`).
export extern "buck2 server" [
    ...buck2-common-flags
]

# Lint, typecheck, format, or attach DAP debugger to Starlark `.bzl` and `BUCK` files (`buck2 starlark`).
export extern "buck2 starlark" [
    --help(-h)                                      # Show subcommand help
]

# Run static lint checks across Starlark `.bzl` and `BUCK` files (`buck2 starlark lint`).
export extern "buck2 starlark lint" [
    ...buck2-common-flags
    ...paths: path                                  # Starlark files or directories to lint
]

# Run static and type annotations checking on Starlark files (`buck2 starlark typecheck`).
export extern "buck2 starlark typecheck" [
    ...buck2-common-flags
    ...paths: path                                  # Starlark files or directories to typecheck
]

# Format Starlark files (`buck2 starlark format`).
export extern "buck2 starlark format" [
    ...buck2-common-flags
    --check                                         # Verify formatting without modifying files
    ...paths: path                                  # Starlark files or directories to format
]

# Attach a Debug Adapter Protocol (DAP) client over stdio to `buckd` (`buck2 starlark debug-attach`).
export extern "buck2 starlark debug-attach" [
    ...buck2-common-flags
]

# Report runtime health, memory, DICE stats, and uptime of running `buckd` daemons (`buck2 status`).
export extern "buck2 status" [
    --all                                           # Show status of every `buckd` daemon running on host
    --json                                          # Emit daemon status snapshot as JSON
]

# Subscribe to daemon file-watcher and incremental build notifications over stdin/stdout (`buck2 subscribe`).
export extern "buck2 subscribe" [
    ...buck2-common-flags
    --active-commands                               # Stream active command lifecycle updates
    --json                                          # Use JSON framing instead of protobuf
]
