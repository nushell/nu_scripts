# Completions for Bazelisk, the launcher that runs the Bazel version a project asks for, in the
# completion language. It takes Bazel's arguments, so the declarations follow bazel-completions.nu.

const BAZEL_COMPILATION_MODES = {
    fastbuild: "Fast incremental build with minimal debug info (-O0)"
    dbg: "Full debug symbols without optimization (-g)"
    opt: "Optimized production build with assertions disabled (-O2, -DNDEBUG)"
}

const BAZEL_LOCKFILE_MODES = {
    update: "Update MODULE.bazel.lock automatically when inputs change"
    refresh: "Refresh mutable module extension results in MODULE.bazel.lock"
    error: "Fail the build if MODULE.bazel.lock is out of date"
    off: "Ignore and do not write MODULE.bazel.lock"
}

const BAZEL_TEST_OUTPUTS = {
    summary: "Print only pass/fail summary and log file paths"
    errors: "Print test logs to stdout only when a test fails"
    all: "Print stdout/stderr of all completed tests after they finish"
    streamed: "Stream test output live (forces non-parallel local execution)"
}

const BAZEL_TEST_SUMMARIES = {
    short: "Print brief pass/fail result per target"
    detailed: "Print individual test case failures"
    none: "Do not print test summary"
    terse: "Print only failed test targets"
}

const BAZEL_TEST_TIMEOUTS = {
    short: "60 second timeout tier"
    moderate: "300 second timeout tier"
    long: "900 second timeout tier"
    eternal: "3600 second timeout tier"
}

const BAZEL_QUERY_OUTPUTS = {
    label: "Print each matching target label"
    label_kind: "Print rule class, target kind, and target label"
    build: "Print reconstructed BUILD-style rule definitions"
    minrank: "Prefix labels with minimum DAG distance from query roots"
    maxrank: "Prefix labels with maximum DAG distance from query roots"
    package: "Print unique package names containing matching targets"
    location: "Print BUILD file path, line number, and target label"
    graph: "Print Graphviz DOT dependency graph"
    xml: "Print structured XML target metadata"
    proto: "Emit binary `blaze_query.QueryResult` protobuf"
    streamed_jsonproto: "Emit newline-delimited JSON protobuf messages"
    streamed_proto: "Emit length-delimited binary protobuf messages"
}

const BAZEL_CQUERY_OUTPUTS = {
    label: "Print configured target labels with configuration hashes"
    label_kind: "Print rule class and configured target label"
    transitions: "Show configuration transitions along dependency edges"
    proto: "Emit binary `analysis.CqueryResult` protobuf"
    textproto: "Emit text-format `analysis.CqueryResult` protobuf"
    jsonproto: "Emit JSON-encoded `analysis.CqueryResult` protobuf"
    build: "Print configured BUILD-style target definitions"
    graph: "Print Graphviz DOT configured dependency graph"
    starlark: "Format each configured target with `--starlark:expr` or `--starlark:file`"
    files: "Print output file paths produced by matching configured targets"
}

const BAZEL_AQUERY_OUTPUTS = {
    text: "Human-readable action mnemonics, inputs, outputs, and command lines"
    summary: "Count of actions grouped by mnemonic and configuration"
    proto: "Binary `analysis.ActionGraphContainer` protobuf"
    textproto: "Text-format `analysis.ActionGraphContainer` protobuf"
    jsonproto: "JSON-encoded `analysis.ActionGraphContainer` protobuf"
}

const BAZEL_COLOR_MODES = {
    yes: "Always emit ANSI colors"
    no: "Disable ANSI colors"
    auto: "Emit ANSI colors when stderr is a terminal"
}

const BAZEL_INFO_KEYS = {
    "bazel-bin": "Output directory for compiled binaries"
    "bazel-genfiles": "Output directory for generated source files"
    "bazel-testlogs": "Output directory for test logs and XML reports"
    execution_root: "Root directory where build actions execute"
    output_base: "Per-workspace Bazel output base directory"
    output_path: " `bazel-out` root inside execution_root"
    workspace: "Absolute path to workspace root directory"
    install_base: "Extracted Bazel server installation directory"
    server_pid: "PID of running Bazel background server JVM"
    server_log: "Filesystem path to Bazel server JVM log"
    release: "Bazel release version string"
    java-home: "Embedded or configured Server JDK path"
    command_log: "Path to raw output log of most recent command"
}

# Parse `--config=<name>` definitions from `.bazelrc`, `user.bazelrc`, and `.bazelrc.user`.
def bazel-configs []: nothing -> table<value: string, description: string> {
    mut rows = []
    for rc in [".bazelrc" "user.bazelrc" ".bazelrc.user" "tools/bazel.rc"] {
        if ($rc | path exists) {
            let lines = (try { open --raw $rc | lines } catch { [] })
            for line in $lines {
                let trimmed = ($line | str trim)
                if ($trimmed | is-empty) or ($trimmed | str starts-with "#") { continue }
                let m = ($trimmed | parse --regex '^(common|always|build|test|run|query|cquery|aquery|coverage|fetch|sync|vendor|clean|info|mobile-install):([A-Za-z0-9_.-]+)\s+(.*)$')
                if not ($m | is-empty) {
                    let row = ($m | first)
                    let desc = $"($row.capture0):($row.capture1) in ($rc) (($row.capture2 | str substring 0..60))"
                    $rows = ($rows | append [[value description]; [$row.capture1 $desc]])
                }
            }
        }
    }
    $rows | uniq-by value
}

# Parse external Bzlmod repository names from `MODULE.bazel`.
def bazel-repos []: nothing -> table<repo: string, description: string> {
    if not ("MODULE.bazel" | path exists) { return [] }
    let raw = (try { open --raw "MODULE.bazel" | str replace --all "\n" " " } catch { "" })
    mut rows = []
    let deps = ($raw | split row "bazel_dep(" | skip 1)
    for blk in $deps {
        let head = ($blk | split row ")" | first)
        let nm = ($head | parse --regex 'name\s*=\s*"([^"]+)"')
        let rp = ($head | parse --regex 'repo_name\s*=\s*"([^"]+)"')
        let ver = ($head | parse --regex 'version\s*=\s*"([^"]+)"')
        if not ($nm | is-empty) {
            let mod_name = ($nm | first | get capture0)
            let repo_name = if ($rp | is-empty) { $mod_name } else { $rp | first | get capture0 }
            let v = if ($ver | is-empty) { "bzlmod" } else { $ver | first | get capture0 }
            $rows = ($rows | append [[repo description]; [$repo_name $"MODULE.bazel ($mod_name)@($v)"]])
        }
    }
    $rows | uniq-by repo
}

# Scan `BUILD.bazel` and `BUILD` files up to depth 3 for `(pkg, target, description)` join rows.
def bazel-labels []: nothing -> table<pkg: string, target: string, description: string> {
    mut build_files = []
    for root_f in ["BUILD.bazel" "BUILD"] {
        if ($root_f | path exists) { $build_files = ($build_files | append $root_f) }
    }
    for pat in ["*/BUILD.bazel" "*/BUILD" "*/*/BUILD.bazel" "*/*/BUILD" "*/*/*/BUILD.bazel" "*/*/*/BUILD"] {
        let found = (try { glob $pat } catch { [] })
        for f in $found {
            let rel = ($f | path relative-to $env.PWD)
            if not ($rel | str starts-with "bazel-") and not ($rel | str starts-with ".") {
                $build_files = ($build_files | append $rel)
            }
        }
    }

    mut rows = []
    for bf in ($build_files | uniq) {
        let dir = ($bf | path dirname)
        let pkg = if $dir == "." or ($dir | is-empty) { "" } else { $dir | str replace --all "\\" "/" }
        let raw = (try { open --raw $bf } catch { "" })
        let chunks = ($raw | parse --regex '(?m)^\s*([A-Za-z_][A-Za-z0-9_]*)\s*\(([^)]*)\)')
        for ch in $chunks {
            let rule_kind = $ch.capture0
            let nm = ($ch.capture1 | parse --regex 'name\s*=\s*["'']([^"'']+)["'']')
            if not ($nm | is-empty) {
                let tname = ($nm | first | get capture0)
                $rows = ($rows | append [[pkg target description]; [$pkg $tname $"($rule_kind) in ($bf)"]])
            }
        }
    }
    $rows | uniq-by pkg target
}

# Open `--config` choice backed by `.bazelrc`.
type bazel-config-choice = string@bazel-configs.value | [custom: string]

# Bazel target pattern (`//pkg:target`, `//pkg/...`, `//...`, `:target`, `@repo//...`, or open pattern) with package-to-target join.
type bazel-label-spec = [
    "//" pkg: string@bazel-labels.pkg ":" target: string@bazel-labels.target
] | [
    "//" pkg: string@bazel-labels.pkg "/..."
] | [
    "//" pkg: string@bazel-labels.pkg ":all"
] | [
    "//:" target: string@bazel-labels.target
] | [
    "//..."
] | [
    ":" target: string@bazel-labels.target
] | [
    "@" repo: string@bazel-repos.repo "//" rest: text
] | [
    pattern: string
]

# Open `--jobs` count (`auto`, `HOST_CPUS`, or integer).
type bazel-jobs-spec = int | string@[auto HOST_CPUS] | [expr: string]

# A range of Bazel commits for `--bisect=[~]<good>..<bad>`.
type bazelisk-bisect-range = [("~")? good: text ".." bad: text]

# Bazelisk's own options, read before the Bazel command.
type bazelisk-wrapper-flags = (
    --strict                                        # Pass every `--incompatible_*` flag the selected Bazel supports
    --migrate                                       # Run the command once per `--incompatible_*` flag and report what breaks
    --print_env                                     # Print the environment Bazelisk passes to Bazel, and exit
    --bisect: bazelisk-bisect-range                 # Bisect Bazel commits between a good and a bad one
)

# Bazel 8 client startup flags accepted before the subcommand.
type bazel-startup-flags = (
    --bazelrc*: path                                # Read additional `.bazelrc` file (`--bazelrc=/dev/null` to ignore)
    --ignore_all_rc_files                           # Disregard all system, workspace, home, and explicit `.bazelrc` files
    --[no]home_rc                                   # Read `~/.bazelrc`
    --[no]system_rc                                 # Read `/etc/bazel.bazelrc`
    --[no]workspace_rc                              # Read `%workspace%/.bazelrc`
    --output_base: directory                        # Override workspace output_base directory
    --output_user_root: directory                   # Root directory under which per-workspace output_bases live
    --install_base: directory                       # Override extracted server binaries install_base
    --server_javabase: directory                    # Explicit JDK directory used to launch the Bazel server JVM
    --[no]autodetect_server_javabase                # Fall back to local system JDK when embedded JDK is absent
    --host_jvm_args*: string                        # Pass extra JVM startup flag (`-Xmx8g`) to the Bazel server
    --host_jvm_debug                                # Suspend server JVM waiting for JDWP debugger on port 5005
    --[no]batch                                     # Run Bazel as a single-shot foreground JVM instead of a persistent server
    --max_idle_secs: int                            # Shut down idle background server after N seconds (default: 10800)
    --[no]shutdown_on_low_sys_mem                   # Shut down idle server when host RAM runs low
    --[no]client_debug                              # Log C++ client startup/RPC diagnostics to stderr
    --[no]preemptible                               # Allow newer commands to preempt this running command
    --[no]block_for_lock                            # Wait for concurrent Bazel command lock
    --[no]quiet                                     # Suppress informational startup and progress banners
    --windows_unix_root: directory                  # MSYS2/bash root directory on Windows
    --failure_detail_out: path                      # Write binary `FailureDetail` protobuf to path on exit
    --connect_timeout_secs: int                     # Timeout in seconds connecting to Bazel server
    --local_startup_timeout_secs: int               # Timeout in seconds waiting for new server JVM startup
    --io_nice_level: int                            # Linux `ionice` best-effort priority level (0-7)
    --[no]batch_cpu_scheduling                      # Use Linux `SCHED_BATCH` CPU scheduling for server
)

# Shared build, analysis, execution, caching, and Bzlmod options (`build`, `test`, `run`, `coverage`, `cquery`, `aquery`).
type bazel-build-flags = (
    --config*: bazel-config-choice                  # Activate `<cmd>:<name>` flag bundle from `.bazelrc`
    --compilation_mode(-c): string@$BAZEL_COMPILATION_MODES  # Set compilation mode (`fastbuild`, `dbg`, `opt`)
    --platforms: bazel-label-spec                   # Target platform label(s) for platform-based toolchain resolution
    --host_platform: bazel-label-spec               # Host execution platform label
    --extra_toolchains*: bazel-label-spec           # Register extra toolchain target patterns with highest priority
    --extra_execution_platforms*: bazel-label-spec  # Register extra execution platform target patterns
    --cpu: string                                   # Legacy target CPU identifier
    --copt*: string                                 # Pass flag to every C and C++ compile action
    --cxxopt*: string                               # Pass flag to every C++ compile action
    --conlyopt*: string                             # Pass flag to C-only compile actions
    --host_copt*: string                            # Pass C/C++ compile flag to exec-configuration tool builds
    --host_cxxopt*: string                          # Pass C++ compile flag to exec-configuration tool builds
    --linkopt*: string                              # Pass flag to C/C++ linker actions
    --define*: [key: string "=" val: text]          # Set `MAKE` / `config_setting` variable (`VAR=VALUE`)
    --features*: string                             # Enable or disable (`-feat`) toolchain features
    --jobs(-j): bazel-jobs-spec                     # Maximum concurrent build/test execution jobs
    --local_resources: string                       # Override local CPU/RAM resource capacities (`cpu=8`, `memory=HOST_RAM*.7`)
    --[no]keep_going(-k)                            # Continue building independent targets as far as possible on error
    --subcommands(-s)[=]: string@[true pretty_print false]  # Print full command lines before executing actions
    --verbose_failures                              # Print full failing action command line on build error
    --sandbox_debug                                 # Preserve sandbox directory and print exact sandbox wrapper invocation
    --spawn_strategy: string                        # Default action execution strategy (`remote`, `linux-sandbox`, `local`, `worker`)
    --strategy*: [mnemonic: string "=" strat: text] # Override execution strategy for an action mnemonic (`CppCompile=remote`)
    --remote_executor: string                       # gRPC URI of Remote Execution API service
    --remote_cache: string                          # gRPC or HTTP(S) URI of Remote Action/CAS cache
    --remote_header*: [hdr: string "=" val: text]   # Extra HTTP/gRPC metadata header for remote cache/executor
    --remote_instance_name: string                  # REAPI instance name string
    --[no]remote_upload_local_results               # Upload locally executed action outputs to `--remote_cache`
    --remote_download_outputs: string@[all minimal toplevel]  # Remote build without the bytes mode
    --disk_cache: directory                         # Local filesystem directory for action/CAS disk cache
    --repository_cache: directory                   # Shared directory caching content-addressed external downloads
    --[no]enable_bzlmod                             # Enable Bzlmod external dependency resolution via `MODULE.bazel`
    --[no]enable_workspace                          # Enable legacy `WORKSPACE` external repositories
    --lockfile_mode: string@$BAZEL_LOCKFILE_MODES   # Bzlmod `MODULE.bazel.lock` update/verification mode
    --registry*: string                             # Bazel Central Registry or custom module registry URL
    --override_module*: [mod: string "=" dir: directory]  # Override a Bzlmod module with a local directory
    --override_repository*: [repo: string "=" dir: directory]  # Override a canonical repository with a local directory
    --symlink_prefix: string                        # Prefix for convenience symlinks (`bazel-bin`, `/`, etc.)
    --experimental_convenience_symlinks: string@[normal clean ignore log_only]  # Convenience symlink creation policy
    --build_event_json_file: path                   # Write Build Event Protocol (BEP) stream as newline-delimited JSON
    --build_event_binary_file: path                 # Write Build Event Protocol (BEP) stream in binary protobuf format
    --profile: path                                 # Write Chrome trace JSON execution profile to file
    --color: string@$BAZEL_COLOR_MODES              # Control ANSI color escape sequences
    --curses: string@[yes no auto]                  # Control multi-line dynamic terminal UI progress display
    --show_timestamps                               # Prefix progress log messages with timestamps
    --show_result: int                              # Print output file paths when target count is at most N
    --explain: path                                 # Write detailed rebuild explanations for executed actions to file
    --verbose_explanations                          # Include full action input/command diffs in `--explain` output
    --nobuild                                       # Run loading and analysis phases only, without executing actions
    --[no]stamp                                     # Embed workspace status information into stamped targets
    --workspace_status_command: path                # Executable producing `STABLE_*` and volatile key-value lines
    "--//<flag: string>": string                    # Starlark user-defined build setting (`--//pkg:flag=value`)
    "--@<flag: string>": string                     # External-repo Starlark build setting (`--@repo//pkg:flag=value`)
)

# Bazel test & coverage execution flags.
type bazel-test-flags = (
    ...bazel-build-flags
    --test_output: string@$BAZEL_TEST_OUTPUTS       # How and when test stdout/stderr logs are displayed
    --test_summary: string@$BAZEL_TEST_SUMMARIES    # Granularity of final test result summary
    --test_filter: string                           # Filter expression selecting individual test cases inside test binaries
    --test_arg*: string                             # Extra command-line argument passed to every test executable
    --test_env*: [name: string@env ("=" val: text)?] # Environment variable propagated or set inside test sandbox
    --action_env*: [name: string@env ("=" val: text)?] # Environment variable propagated or set inside build actions
    --runs_per_test: string                         # Repeat tests N times (or `regex@N`) to detect flakiness
    --runs_per_test_detects_flakes                  # Mark target flaky rather than failed if at least one repeat passes
    --flaky_test_attempts: string                   # Maximum retry attempts (`N` or `regex@N`) for failing tests
    --nocache_test_results                          # Force re-running tests even if cached passing results exist
    --cache_test_results                            # Reuse cached test results when inputs are unchanged
    --test_timeout: string                          # Override test timeout seconds (single int or `short,mod,long,eternal`)
    --test_tag_filters: string                      # Comma-separated required/excluded (`-tag`) test tags
    --build_tag_filters: string                     # Comma-separated required/excluded (`-tag`) build target tags
    --test_size_filters: string                     # Comma-separated `small`, `medium`, `large`, `enormous` filters
    --test_timeout_filters: list<string@$BAZEL_TEST_TIMEOUTS>  # Filter tests by declared timeout tier
    --test_lang_filters: string                     # Filter tests by rule language prefix (`cc`, `java`, `py`, `rs`)
    --test_sharding_strategy: string@[explicit disabled]  # Control parallel test shard execution
    --build_tests_only                              # Build only targets needed by selected tests, skipping skipped tests
    --run_under: string                             # Prefix command or target wrapper (`valgrind`, `gdb --args`) around test runs
)

# Unconfigured loading-phase `query` options.
type bazel-query-flags = (
    --config*: bazel-config-choice                  # Activate `query:<name>` or `common:<name>` `.bazelrc` options
    --output: string@$BAZEL_QUERY_OUTPUTS           # Output representation format for query results
    --[no]keep_going(-k)                            # Continue evaluating query across packages with loading errors
    --universe_scope: list<bazel-label-spec>        # Preload target patterns for `allrdeps()` queries
    --order_output: string@[auto no deps full]      # Result sorting and dependency ordering mode
    --[no]implicit_deps                             # Traverse implicit rule tool/runtime dependencies
    --[no]tool_deps                                 # Traverse exec/host tool dependencies
    "--graph:factored"*                               # Group identically connected nodes in `--output=graph`
    "--nograph:factored"*                             # Keep every node distinct in `--output=graph`
    --relative_locations                            # Print workspace-relative paths in `--output=location`
    --query_file: path                              # Read query expression from a file instead of positional argument
)

# Configured target graph `cquery` options.
type bazel-cquery-flags = (
    ...bazel-build-flags
    --output: string@$BAZEL_CQUERY_OUTPUTS          # Output format for configured target query results
    --universe_scope: list<bazel-label-spec>        # Top-level targets defining configuration universe
    --[no]implicit_deps                             # Include implicit rule dependencies
    --[no]tool_deps                                 # Include exec-configuration tool dependencies
    "--starlark:expr": string                         # Inline Starlark expression formatting `target` with `--output=starlark`
    "--starlark:file": path                           # Starlark `.cquery` file defining `format(target)`
    --query_file: path                              # Read cquery expression from file
)

# Action graph `aquery` options.
type bazel-aquery-flags = (
    ...bazel-build-flags
    --output: string@$BAZEL_AQUERY_OUTPUTS          # Output format for action graph query results
    --universe_scope: list<bazel-label-spec>        # Top-level targets whose action graph is built and queried
    --[no]include_commandline                       # Include full command-line argv lists in output
    --[no]include_artifacts                         # Include input/output artifact file names
    --[no]include_param_files                       # Expand compiler/linker `@params` file contents in output
    --[no]include_file_write_contents               # Include contents of `FileWrite` actions
    --skyframe_state                                # Query actions already resident in Skyframe memory without target expression
    --query_file: path                              # Read aquery expression from file
)

# Clean options.
type bazel-clean-flags = (
    --expunge                                       # Remove the entire `output_base` and stop the Bazel server
    --expunge_async                                 # Rename `output_base`, stop server, and delete asynchronously in background
    --async                                         # Move output tree aside and delete asynchronously in background
    --color: string@$BAZEL_COLOR_MODES              # Control ANSI color output
)

# Fetch / sync / vendor options.
type bazel-fetch-flags = (
    --config*: bazel-config-choice                  # Apply `.bazelrc` configuration
    --all                                           # Fetch every external dependency declared in `MODULE.bazel`
    --configure                                     # Fetch only `configure = True` local system-configuration repos
    --repo*: string                                 # Fetch specific repository name(s) (`@abseil-cpp`)
    --force                                         # Re-fetch repositories even if already cached
    --keep_going(-k)                                # Continue fetching remaining repositories on error
    --repository_cache: directory                   # Shared content-addressed download cache directory
    --lockfile_mode: string@$BAZEL_LOCKFILE_MODES   # Bzlmod lockfile update policy
)

# Bzlmod `bazel mod` inspection options.
type bazel-mod-flags = (
    --config*: bazel-config-choice                  # Apply `.bazelrc` configuration
    --from*: string                                 # Starting module(s) `<name>@<version>` (defaults to root module)
    --output: string@[text json graph]              # Dependency graph output format
    --charset: string@[utf8 ascii]                  # Box-drawing character set for text tree output
    --depth: int                                    # Maximum module dependency depth to render
    --cycles                                        # Highlight dependency cycles
    --verbose                                       # Show requested vs resolved versions and registry URLs
    --include_builtin                               # Include built-in modules (`bazel_tools`, `platforms`)
    --extension_info: string@[hidden usages repos all]  # Level of module extension detail shown in graph
    --base_module: string                           # Context module used to resolve apparent repository names
    --lockfile_mode: string@$BAZEL_LOCKFILE_MODES   # Bzlmod lockfile handling mode
    --registry*: string                             # Module registry URL(s)
)

# Run the Bazel version a project asks for (`.bazelversion`, `USE_BAZEL_VERSION`), passing it every argument.
export extern bazelisk [
    ...bazelisk-wrapper-flags
    ...bazel-startup-flags
    (
        --help(-h)                                  # Print Bazel help summary
        | --version                                 # Print Bazel version information
    )?
]

# Build specified targets (`//pkg:target`, `//pkg/...`, `:target`).
export extern "bazelisk build" [
    ...bazel-build-flags
    ...targets: bazel-label-spec                    # Target patterns to build
]

# Build and run specified `*_test` targets or test suites.
export extern "bazelisk test" [
    ...bazel-test-flags
    ...targets: bazel-label-spec                    # Test target patterns to build and run
]

# Build a single executable target and run it directly (`--` passes arguments to the binary).
export extern "bazelisk run" [
    ...bazel-build-flags
    --script_path: path                             # Write a standalone launcher shell script instead of running
    --run_in_cwd                                    # Execute target in the invoking terminal directory instead of runfiles
    target: bazel-label-spec                        # Executable target label to build and run
    --
    ...run_args: string                             # Command-line arguments forwarded to the target binary
]

# Collect code coverage instrumentation reports across specified test targets.
export extern "bazelisk coverage" [
    ...bazel-test-flags
    --combined_report: string@[none lcov]           # Merge per-test LCOV files into `_coverage/_coverage_report.dat`
    --instrumentation_filter: string                # Regex over target labels controlling coverage instrumentation
    --instrument_test_targets                       # Also instrument `*_test` rule sources themselves
    ...targets: bazel-label-spec                    # Test target patterns to run with coverage enabled
]

# Remove build output directories (or `--expunge` the entire workspace `output_base`).
export extern "bazelisk clean" [
    ...bazel-clean-flags
]

# Execute a loading-phase dependency graph query over unconfigured BUILD targets.
export extern "bazelisk query" [
    ...bazel-query-flags
    expression?: string                             # Bazel query expression (`deps(//app:server)`, `rdeps(//..., //lib:core)`)
]

# Execute an analysis-phase dependency graph query over configured targets (`cquery`).
export extern "bazelisk cquery" [
    ...bazel-cquery-flags
    expression?: string                             # Configured target query expression
]

# Execute an action-graph query over analysis-phase build actions (`aquery`).
export extern "bazelisk aquery" [
    ...bazel-aquery-flags
    expression?: string                             # Action query expression (`mnemonic("CppCompile", deps(//app:main))`)
]

# Pre-fetch external repositories required by targets or `MODULE.bazel`.
export extern "bazelisk fetch" [
    ...bazel-fetch-flags
    ...targets: bazel-label-spec                    # Optional target patterns whose external deps to fetch
]

# Unconditionally execute all legacy `WORKSPACE` repository rules.
export extern "bazelisk sync" [
    --config*: bazel-config-choice                  # Apply `.bazelrc` configuration
    --only*: string                                 # Sync only the named external repository
    --configure                                     # Sync only `configure = True` repositories
    --repository_cache: directory                   # Content-addressed download cache directory
]

# Materialize external Bzlmod/repository dependencies into a local vendor directory for offline builds.
export extern "bazelisk vendor" [
    ...bazel-fetch-flags
    --vendor_dir: directory                         # Destination vendor directory path
    ...targets: bazel-label-spec                    # Optional target patterns whose external repos to vendor
]

# Inspect the Bzlmod external module dependency graph and module extensions (`bazel mod`).
export extern "bazelisk mod" [
    --help(-h)                                      # Print `bazel mod` subcommand help
]

# Print the resolved Bzlmod external module dependency graph.
export extern "bazelisk mod graph" [
    ...bazel-mod-flags
]

# Print direct dependencies of specific Bzlmod modules.
export extern "bazelisk mod deps" [
    ...bazel-mod-flags
    ...modules: string                              # Module specs (`<name>` or `<name>@<version>`)
]

# Explain why specific Bzlmod modules were resolved to their selected versions.
export extern "bazelisk mod explain" [
    ...bazel-mod-flags
    ...modules: string                              # Module specs to explain
]

# Display the generated repository rule definition of external Bzlmod repo(s).
export extern "bazelisk mod show_repo" [
    ...bazel-mod-flags
    ...repos: string                                # Apparent or canonical repository names
]

# Display usages and generated repositories of Bzlmod module extension(s).
export extern "bazelisk mod show_extension" [
    ...bazel-mod-flags
    --extension_usages*: string                     # Filter output to usages from specific modules
    ...extensions: string                           # Extension specs (`@rules_cc//cc:extensions.bzl%cc_configure_extension`)
]

# Update `use_repo` declarations in `MODULE.bazel` based on module extension metadata (`bazel mod tidy`).
export extern "bazelisk mod tidy" [
    --config*: bazel-config-choice                  # Apply `.bazelrc` configuration
    --lockfile_mode: string@$BAZEL_LOCKFILE_MODES   # Bzlmod lockfile update policy
]

# Dump JSON mapping from apparent repo names to canonical repo names for canonical repo(s).
export extern "bazelisk mod dump_repo_mapping" [
    --config*: bazel-config-choice                  # Apply `.bazelrc` configuration
    ...canonical_repos: string                      # Canonical repository names (`""` for root module)
]

# Display runtime configuration paths and server status (`bazel-bin`, `output_base`, `release`).
export extern "bazelisk info" [
    ...bazel-build-flags
    --show_make_env                                 # Also display Make variables (`CC`, `BINDIR`, `GENDIR`)
    key?: string@$BAZEL_INFO_KEYS | string        # Specific info key to print
]

# Inspect active `BuildConfigurationValue` hashes and flag diffs from the server cache.
export extern "bazelisk config" [
    --output: string@[text json]                    # Output format for configuration report
    --dump_all                                      # Dump all cached configurations in full
    ...config_ids: string                           # One or two configuration checksums (two computes diff)
]

# Dump internal state of the running Bazel server JVM (`--memory`, `--skyframe`, `--rules`).
export extern "bazelisk dump" [
    --action_cache                                  # Dump on-disk action cache entries
    --packages                                      # Dump loaded package names
    --vfs                                           # Dump virtual filesystem statistics
    --rules                                         # Dump Starlark rule memory and instance counts
    --skylark_memory: path                          # Write `pprof.gz` heap dump of Starlark values
    --skyframe: string@[summary count value_count deps rdeps function_graph]  # Dump Skyframe graph state
    --memory: string                                # Dump RAM accounting for a Skyframe object mode
]

# Display detailed reference help on a Bazel command, flag category, or syntax topic.
export extern "bazelisk help" [
    --short                                         # List options concisely without full descriptions
    --long                                          # Show full option documentation including hidden metadata
    topic?: string@[build test run query cquery aquery coverage fetch sync vendor mod info config dump clean shutdown mobile-install startup_options target-syntax info-keys completion flags-as-proto]  # Command or help topic
]

# Incrementally deploy an Android `android_binary` target onto a connected device or emulator.
export extern "bazelisk mobile-install" [
    ...bazel-build-flags
    --adb: path                                     # Path to Android SDK `adb` executable
    --adb_arg*: string                              # Extra flag forwarded to `adb` (e.g. `-s <serial>`)
    --device: string                                # Target Android device serial number
    --start: string@[no cold warm debug]            # Launch main activity after installing APK
    --incremental                                   # Deploy only changed dex/resource splits
    target: bazel-label-spec                        # `android_binary` target label to install
]

# Dump binary `ExtraActionInfo` protobuf summaries for build actions of matching targets.
export extern "bazelisk print_action" [
    ...bazel-build-flags
    --compile_one_dependency                        # Match direct target owning the given source file paths
    ...targets: bazel-label-spec                    # Targets or source files whose actions to print
]

# Stop the background Bazel server process for the current workspace.
export extern "bazelisk shutdown" []

# Print the Bazelisk version and the Bazel release, build label and timestamp.
export extern "bazelisk version" [
    --gnu_format                                    # Print single-line `Bazel <version>` GNU format
]

# Canonicalize a list of Bazel command flags into normalized effective order.
export extern "bazelisk canonicalize-flags" [
    --for_command: string@[build test run coverage query cquery aquery]  # Command context used to parse flags
    --invocation_policy: string                     # Base64/textproto `InvocationPolicy` applied during canonicalization
    --canonicalize_policy                           # Output canonicalized policy instead of flags
    --show_warnings                                 # Emit option deprecation and override warnings
    --
    ...flags: string                                # Flags to canonicalize
]

# Summarize JSON Chrome-trace execution profiles produced via `--profile`.
export extern "bazelisk analyze-profile" [
    --dump: string@[text raw]                       # Dump raw or aggregated profile phase data
    profile_file: path                              # Path to `.profile.gz` or `.profile.json` trace file
]

# Print the Apache 2.0 software license of Bazel and bundled third-party components.
export extern "bazelisk license" []
