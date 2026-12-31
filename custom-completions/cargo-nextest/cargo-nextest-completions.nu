# Completions for cargo-nextest, the next-generation test runner for Rust, written in the
# completion language. Load with `use cargo-nextest-completions.nu *`, or let `cargo nextest` load it.
#
# Packages, targets and features come from `cargo metadata --no-deps --offline`; nextest profiles
# and test groups from `.config/nextest.toml` (or `--config-file`).

# --- Sources --------------------------------------------------------------------------------------

const NEXTEST_COLORS = {
    auto: "Color on a terminal (default)"
    always: "Always color"
    never: "Never color"
}

const NEXTEST_BUILTIN_PROFILES = {
    default: "Default nextest profile"
    default-miri: "Profile used under Miri"
}

const NEXTEST_CARGO_PROFILES = {
    dev: "Unoptimized, with debug info"
    release: "Optimized"
    test: "Profile of `cargo test` (default)"
    bench: "Profile of `cargo bench`"
}

const NEXTEST_RUN_IGNORED = {
    default: "Run only the tests that aren't ignored (default)"
    only: "Run only the ignored tests"
    ignored-only: "Same as only"
    all: "Run ignored and not-ignored tests"
}

const NEXTEST_PLATFORM_FILTERS = {
    any: "Host and target binaries (default)"
    target: "Binaries built for the target"
    host: "Binaries built for the host (proc macros, build scripts)"
}

const NEXTEST_OUTPUT_DISPLAY = {
    immediate: "As soon as the test finishes"
    immediate-final: "As soon as the test finishes, and again at the end"
    final: "At the end of the run"
    never: "Never"
}

const NEXTEST_STATUS_LEVELS = {
    none: "No status lines"
    fail: "Failed tests"
    retry: "Retried and failed tests"
    slow: "Slow, retried and failed tests"
    leak: "Leaky, slow, retried and failed tests"
    pass: "Passed tests too"
    skip: "Skipped tests too"
    all: "Every status"
}

const NEXTEST_FINAL_STATUS_LEVELS = {
    none: "No summary lines"
    fail: "Failed tests"
    flaky: "Flaky and failed tests"
    retry: "Same as flaky"
    slow: "Slow, flaky and failed tests"
    skip: "Skipped tests too"
    pass: "Passed tests too"
    all: "Every status"
}

const NEXTEST_SHOW_PROGRESS = {
    auto: "Bar on a terminal, counter otherwise (default)"
    none: "No progress bar or counter"
    bar: "A progress bar with the running tests"
    running: "Same as bar"
    counter: "A completion counter next to each test"
    only: "The bar, hiding the lines of passing tests"
}

const NEXTEST_NO_TESTS = {
    auto: "Fail (default)"
    pass: "Exit successfully"
    warn: "Warn and exit successfully"
    fail: "Fail with exit code 4"
    error: "Same as fail"
}

const NEXTEST_LIST_FORMATS = {
    auto: "human on a terminal, oneline otherwise (default)"
    human: "Grouped by binary"
    oneline: "One test per line"
    json: "Compact JSON"
    json-pretty: "Indented JSON"
}

const NEXTEST_MESSAGE_FORMATS = {
    human: "Human-readable (default)"
    libtest-json: "libtest's JSON events"
    libtest-json-plus: "libtest's JSON events with nextest's additions"
}

const NEXTEST_CARGO_MESSAGE_FORMATS = {
    human: "Human-readable (default)"
    short: "One line per diagnostic"
    json: "JSON messages on stdout"
    json-diagnostic-short: "JSON, with short rendered diagnostics"
    json-diagnostic-rendered-ansi: "JSON, with ANSI colors in rendered diagnostics"
    json-render-diagnostics: "JSON, with diagnostics rendered by cargo"
}

const NEXTEST_HELP_TOPICS = {
    list: "cargo nextest list"
    run: "cargo nextest run"
    bench: "cargo nextest bench"
    archive: "cargo nextest archive"
    show-config: "cargo nextest show-config"
    replay: "cargo nextest replay"
    store: "cargo nextest store"
    self: "cargo nextest self"
    debug: "cargo nextest debug"
    filterset: "The filterset language"
    repo-config: "The repository's .config/nextest.toml"
    user-config: "The user's ~/.config/nextest/config.toml"
}

# Run an external command quietly; its stdout, or empty when it fails.
def nextest-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The workspace root: the nearest directory up from `--manifest-path` (or here) whose Cargo.toml
# has `[workspace]`, else the nearest with a Cargo.toml.
def nextest-root [manifest_path?: string]: nothing -> string {
    mut dir = if ($manifest_path | is-empty) { $env.PWD } else { $env.PWD | path join $manifest_path | path dirname }
    mut nearest = ''
    loop {
        let manifest = $dir | path join Cargo.toml
        if ($manifest | path exists) {
            if ($nearest | is-empty) { $nearest = $dir }
            if ((try { open $manifest } catch { {} }).workspace? != null) { return $dir }
        }
        let up = $dir | path dirname
        if $up == $dir { break }
        $dir = $up
    }
    if ($nearest | is-empty) { $env.PWD } else { $nearest }
}

# The packages of the workspace, their targets and their features, one row each.
@refresh --watch [Cargo.toml Cargo.lock]
def nextest-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        nextest-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let targets = $p.targets? | default [] | each {|t|
            let kind = $t.kind? | default [lib] | first
            let kind = if $kind in [bin example test bench] { $kind } else { 'lib' }
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) of ($p.name)"}
        }
        let features = $p.features? | default {} | columns | each {|f|
            {name: $f, kind: feature, package: $p.name, description: $"feature of ($p.name)"}
        }
        [{name: $p.name, kind: package, package: $p.name, description: $"v($p.version)"}] ++ $targets ++ $features
    } | flatten
}

# Cargo profiles: the `[profile.*]` of the workspace's Cargo.toml and the built-in ones.
@refresh --watch [Cargo.toml]
def nextest-cargo-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifest = nextest-root $manifest_path | path join Cargo.toml
    let custom = try {
        open $manifest | get -o profile | default {} | columns | each {|p| {value: $p, description: '[profile] in Cargo.toml'} }
    } catch { [] }
    $custom ++ ($NEXTEST_CARGO_PROFILES | transpose value description | where value not-in ($custom | get value))
}

# nextest's config file: `--config-file`, else `.config/nextest.toml` at the workspace root.
def nextest-config [manifest_path?: string, config_file?: string]: nothing -> record {
    let file = $config_file | default (nextest-root $manifest_path | path join .config nextest.toml)
    try { open $file } catch { {} }
}

# nextest profiles: the `[profile.*]` of the config file and the built-in ones.
@refresh --watch [.config/nextest.toml]
def nextest-profiles [--manifest-path: string, --config-file: string]: nothing -> table<value: string, description: string> {
    let custom = nextest-config $manifest_path $config_file | get -o profile | default {} | columns
    | each {|p| {value: $p, description: '[profile] in nextest.toml'} }
    $custom ++ ($NEXTEST_BUILTIN_PROFILES | transpose value description | where value not-in ($custom | get value))
}

# The `[test-groups.*]` of the config file, with their thread limits, and `@global`.
@refresh --watch [.config/nextest.toml]
def nextest-test-groups [--manifest-path: string, --config-file: string]: nothing -> table<value: string, description: string> {
    let groups = nextest-config $manifest_path $config_file | get -o test-groups | default {} | transpose value body
    | each {|g| {value: $g.value, description: $"max-threads = ($g.body.max-threads? | default '?')"} }
    [{value: '@global', description: 'Tests in no group'}] ++ $groups
}

# Target triples: rustup's (installed ones marked), else rustc's.
@refresh 5min
def nextest-target-triples []: nothing -> table<value: string, description: string> {
    let rustup = nextest-quietly { ^rustup target list } | lines
    if ($rustup | is-not-empty) {
        return ($rustup | each {|l|
            if ($l | str ends-with ' (installed)') {
                {value: ($l | str replace ' (installed)' ''), description: installed}
            } else {
                {value: $l, description: ''}
            }
        })
    }
    nextest-quietly { ^rustc --print target-list } | lines | each {|t| {value: $t, description: ''} }
}

# --- Value syntaxes -------------------------------------------------------------------------------

# Thread count, or `num-cpus`; a negative count is that many fewer than the CPUs.
type nextest-threads = int | string@[num-cpus]

# A count, or `infinite`.
type nextest-infinite-int = int | string@[infinite]

# A user config file, or `none` to load none.
type nextest-user-config = string@[none] | path

# A recorded run: `latest`, a run ID (or prefix), or a `.zip` recording.
type nextest-run-id = string@[latest] | path | string

# A test shard: `hash:M/N`, `count:M/N` or `slice:M/N`.
type nextest-partition = [kind: string@[hash count slice] ":" shard: int "/" total: int]

# When to stop: `N` failures, `N:wait` or `N:immediate`, or `all`.
type nextest-max-fail = string@[all] | [count: int (":" mode: string@[wait immediate])?]

# A tool's config file: `TOOL:ABS_PATH`.
type nextest-tool-config = [tool: string ":" config: path]

# Arguments after `--`: a test name filter, or one of the libtest flags nextest emulates.
type nextest-harness-arg = (--ignored
    | --include-ignored
    | --exact
    | --skip: string
    | --nocapture
    | filter: string)

# --- Shared options -------------------------------------------------------------------------------

# Package and target selection
type nextest-build-scope-flags = (
    --package(-p)*: string@nextest-workspace.name(kind: package)  # Only this package
    --workspace(--all)                                        # All members of the workspace
    --exclude*: string@nextest-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --lib  # Only the library
    --bins  # All binaries
    --bin*: string@nextest-workspace.name(kind: bin)  # Only this binary
    --examples  # All examples
    --example*: string@nextest-workspace.name(kind: example)  # Only this example
    --tests  # All targets with `test = true`
    --test*: string@nextest-workspace.name(kind: test)  # Only this integration test
    --benches  # All targets with `bench = true`
    --bench*: string@nextest-workspace.name(kind: bench)  # Only this benchmark
    --all-targets  # All targets
    --features(-F)*: list<string@nextest-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
)

# Cargo build options
type nextest-cargo-build-flags = (
    --build-jobs: int  # Number of parallel build jobs
    --release(-r)  # Build with the release profile
    --cargo-profile: string@nextest-cargo-profiles  # Build with this Cargo profile
    --target: string@nextest-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --unit-graph  # Output the build graph as JSON (unstable)
    --timings[=]: list<string@[html json]>  # Timing report formats
    --frozen  # Require Cargo.lock and cache are up to date
    --locked  # Require Cargo.lock is up to date
    --offline  # Run without accessing the network
    --cargo-message-format*: list<string@$NEXTEST_CARGO_MESSAGE_FORMATS>  # How Cargo reports build messages
    --cargo-quiet*  # Less Cargo output (twice: none)
    --cargo-verbose*  # More Cargo output (twice: build scripts too)
    --ignore-rust-version  # Ignore `rust-version` of the packages
    --future-incompat-report  # Report future incompatibilities after the build
    --config*: string  # Override a Cargo configuration value: KEY=VALUE or a TOML file
    -Z*: string  # Unstable (nightly-only) Cargo flag
)

# Test filters
type nextest-filter-flags = (
    --run-ignored: string@$NEXTEST_RUN_IGNORED  # Which ignored tests to run
    --partition: nextest-partition  # Run only this shard of the tests
    --platform-filter: string@$NEXTEST_PLATFORM_FILTERS  # Filter test binaries by build platform
    --filterset(-E --filter-expr)*: string  # Filterset expression of the tests to run
    --ignore-default-filter  # Ignore the profile's default filter
)

# Reusing an earlier build
type nextest-reuse-build-flags = (
    --archive-file: path  # Prebuilt archive (.tar.zst)
    --archive-format: string@[auto tar-zst]  # Format of the archive
    --extract-to: directory  # Extract the archive into this directory
    --extract-overwrite  # Overwrite files in --extract-to
    --persist-extract-tempdir  # Keep the temporary extraction directory
    --cargo-metadata: path  # Pre-generated `cargo metadata` JSON
    --workspace-remap: directory  # Where the workspace root is now
    --binaries-metadata: path  # Pre-generated binaries-metadata JSON
    --target-dir-remap: directory  # Where the target directory is now
    --build-dir-remap: directory  # Where the build directory is now
)

# Reporter options
type nextest-reporter-flags = (
    --failure-output: string@$NEXTEST_OUTPUT_DISPLAY  # When to show the output of failing tests
    --success-output: string@$NEXTEST_OUTPUT_DISPLAY  # When to show the output of passing tests
    --status-level: string@$NEXTEST_STATUS_LEVELS  # Which status lines to show during the run
    --final-status-level: string@$NEXTEST_FINAL_STATUS_LEVELS  # Which status lines to show at the end
    --no-output-indent  # Don't indent captured output
)

# Options of running tests
type nextest-run-flags = (
    ...nextest-build-scope-flags
    ...nextest-cargo-build-flags
    ...nextest-filter-flags
    --no-run  # Build the test binaries without running them
    (
        --[no-]fail-fast  # Stop after the first failure, or run every test
        | --max-fail: nextest-max-fail  # Stop after this many failures
    )?
    --ff  # Same as --fail-fast
    --nff  # Same as --no-fail-fast
    (
        --debugger: string  # Run one test under a debugger, as "rust-gdb --args"
        | --tracer: string  # Run one test under a syscall tracer, as "strace -tt"
        | --stress-count: nextest-infinite-int  # Run each test this many times
        | --stress-duration: string  # Run the tests again for this long, as 30m or 24h
    )?
    --no-capture(--nocapture)             # Run tests serially, without capturing their output
    --no-tests: string@$NEXTEST_NO_TESTS  # What to do when no tests match
    --show-progress: string@$NEXTEST_SHOW_PROGRESS  # How to show progress
    --no-input-handler  # Don't read keys from the terminal during the run
    --help(-h)  # Print help
)

# --- cargo nextest --------------------------------------------------------------------------------

# Next-generation test runner for Rust.
@global [--manifest-path --config-file --tool-config-file --override-version-check --user-config-file --profile --color --no-pager --verbose]
export extern "cargo nextest" [
    --manifest-path: path  # Path to Cargo.toml
    --config-file: path  # Config file (default: .config/nextest.toml)
    --tool-config-file*: nextest-tool-config  # A tool's config file, as TOOL:ABS_PATH
    --override-version-check  # Ignore the minimum nextest version of the config
    --user-config-file: nextest-user-config  # User config file (`none` loads none)
    --profile(-P): string@nextest-profiles  # nextest profile to use
    --color: string@$NEXTEST_COLORS  # When to color the output
    --no-pager  # Don't pipe the output through a pager
    --verbose(-v)  # Verbose output
]

# Print help or the version.
export extern "cargo nextest" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Build and run tests.
@at-most-one [--release --cargo-profile]
@at-most-one [--all-features --no-default-features]
@requires [--archive-format --extract-to --extract-overwrite --persist-extract-tempdir] [--archive-file]
@requires [--extract-overwrite] [--extract-to]
@requires [--message-format-version] [--message-format]
export extern "cargo nextest run(r)" [
    ...filters: string  # Test name filters
    --rerun(-R): nextest-run-id  # Run the tests that failed in a recorded run
    ...nextest-run-flags
    --test-threads(-j --jobs): nextest-threads  # Number of tests to run at once
    --retries: int  # Number of retries of a failing test
    --flaky-result: string@[pass fail]  # Whether a test that passes on retry passes or fails
    ...nextest-reporter-flags
    --hide-progress-bar  # Hide the progress bar (deprecated: --show-progress none)
    --max-progress-running: nextest-infinite-int  # Most running tests shown under the bar
    --message-format: string@$NEXTEST_MESSAGE_FORMATS  # Format of test results on stdout (experimental)
    --message-format-version: string  # Schema version of --message-format (experimental)
    ...nextest-reuse-build-flags
    --
    ...harness_args: nextest-harness-arg  # Test name filters and libtest flags
]

# Build and run benchmarks, one at a time (experimental).
@at-most-one [--release --cargo-profile]
@at-most-one [--all-features --no-default-features]
export extern "cargo nextest bench(b)" [
    ...filters: string  # Benchmark name filters
    ...nextest-run-flags
    --
    ...harness_args: nextest-harness-arg  # Benchmark name filters and libtest flags
]

# List the tests or test binaries of the workspace.
@at-most-one [--release --cargo-profile]
@at-most-one [--all-features --no-default-features]
@requires [--archive-format --extract-to --extract-overwrite --persist-extract-tempdir] [--archive-file]
@requires [--extract-overwrite] [--extract-to]
export extern "cargo nextest list" [
    ...filters: string  # Test name filters
    ...nextest-build-scope-flags
    ...nextest-cargo-build-flags
    ...nextest-filter-flags
    --message-format(-T): string@$NEXTEST_LIST_FORMATS  # Output format
    --list-type: string@[full binaries-only]  # List the tests, or only the test binaries
    --show-progress: string@$NEXTEST_SHOW_PROGRESS  # How to show build progress
    ...nextest-reuse-build-flags
    --help(-h)  # Print help
    --
    ...harness_args: nextest-harness-arg  # Test name filters and libtest flags
]

# Build the test binaries and archive them as `.tar.zst`.
@at-most-one [--release --cargo-profile]
@at-most-one [--all-features --no-default-features]
export extern "cargo nextest archive" [
    --archive-file: path  # Archive to write
    --archive-format: string@[auto tar-zst]  # Format of the archive (default: from its extension)
    --zstd-level: int  # Zstandard compression level, -7 to 22 (default: 0)
    --zstd-long  # Long-distance matching (128 MiB window)
    --filterset(-E)*: string  # Filterset of the test binaries to archive
    ...nextest-build-scope-flags
    ...nextest-cargo-build-flags
    --help(-h)  # Print help
]

# Replay a recorded run (experimental).
export extern "cargo nextest replay" [
    --run-id(-R): nextest-run-id  # Run to replay
    --exit-code  # Exit with the run's own exit code
    --no-capture(--nocapture)  # Show output as a run with --no-capture would
    ...nextest-reporter-flags
    --help(-h)  # Print help
]

# Show nextest's configuration of this workspace.
export extern "cargo nextest show-config" [
    --help(-h)  # Print help
]

# Show the version requirements of `.config/nextest.toml`.
export extern "cargo nextest show-config version" [
    --help(-h)  # Print help
]

# Show the test groups and the tests in them.
@at-most-one [--release --cargo-profile]
@at-most-one [--all-features --no-default-features]
export extern "cargo nextest show-config test-groups" [
    ...filters: string  # Test name filters
    --show-default  # Include the built-in groups
    --groups*: string@nextest-test-groups  # Only these groups
    ...nextest-build-scope-flags
    ...nextest-cargo-build-flags
    ...nextest-filter-flags
    ...nextest-reuse-build-flags
    --help(-h)  # Print help
    --
    ...harness_args: nextest-harness-arg  # Test name filters and libtest flags
]

# Manage the recorded runs (experimental).
export extern "cargo nextest store" [
    --help(-h)  # Print help
]

# List the recorded runs.
export extern "cargo nextest store list" [
    --help(-h)  # Print help
]

# Show a recorded run.
export extern "cargo nextest store info" [
    run_id?: nextest-run-id  # Run to show
    --run-id(-R): nextest-run-id  # Same as the positional run
    --help(-h)  # Print help
]

# Delete old recorded runs, as the retention policy says.
export extern "cargo nextest store prune" [
    --dry-run  # Show what would be deleted, deleting nothing
    --help(-h)  # Print help
]

# Export a recorded run as a portable `.zip` recording.
export extern "cargo nextest store export" [
    run_id?: nextest-run-id  # Run to export
    --run-id(-R): nextest-run-id  # Same as the positional run
    --archive-file: path  # The `.zip` to write
    --help(-h)  # Print help
]

# Export a recorded run as a Chrome Trace / Perfetto timeline.
export extern "cargo nextest store export-chrome-trace" [
    run_id?: nextest-run-id  # Run to export
    --run-id(-R): nextest-run-id  # Same as the positional run
    --group-by: string@[binary slot]  # One track per test binary (default) or per slot
    --message-format: string@[json json-pretty]  # JSON layout (default: json)
    --output(-o): path  # File to write (default: stdout)
    --help(-h)  # Print help
]

# Manage the nextest installation.
export extern "cargo nextest self" [
    --help(-h)  # Print help
]

# Run the post-install setup.
export extern "cargo nextest self setup" [
    --source: string@[user self-update package-manager install-script]  # Who runs the setup (default: user)
    --help(-h)  # Print help
]

# Print the JSON Schema of a nextest config file.
export extern "cargo nextest self schema" [
    --help(-h)  # Print help
]

# Print the JSON Schema of `.config/nextest.toml`.
export extern "cargo nextest self schema repo-config" [
    --output(-o): path  # File to write (default: stdout)
    --help(-h)  # Print help
]

# Print the JSON Schema of `~/.config/nextest/config.toml`.
export extern "cargo nextest self schema user-config" [
    --output(-o): path  # File to write (default: stdout)
    --help(-h)  # Print help
]

# Download and install a nextest update.
@at-most-one [--check --yes]
export extern "cargo nextest self update" [
    (
        --version: string  # Version, or version requirement, to install
        | --beta  # The latest release, betas and RCs included
        | --rc  # The latest RC or stable release
    )?
    --check(-n)  # Only check for an update
    --yes(-y)  # Don't ask for confirmation
    --force(-f)  # Reinstall or downgrade too
    --releases-url: string  # URL or path of releases.json
    --help(-h)  # Print help
]

# Debugging commands.
export extern "cargo nextest debug" [
    --help(-h)  # Print help
]

# Show what nextest extracts from test output for summaries and JUnit.
@at-most-one [--combined --stdout]
@at-most-one [--combined --stderr]
export extern "cargo nextest debug extract" [
    output_format: string@[raw junit-description highlight]  # What to show
    --stdout: path  # File of standard output
    --stderr: path  # File of standard error
    --combined: path  # File of both
    --help(-h)  # Print help
]

# Print the path of the running nextest.
export extern "cargo nextest debug current-exe" [
    --help(-h)  # Print help
]

# Show the host and target platforms nextest detects.
export extern "cargo nextest debug build-platforms" [
    --target: string@nextest-target-triples  # Target triple to resolve
    --config*: string  # Override a Cargo configuration value
    --output-format: string@[debug triple json json-pretty]  # Output format (default: debug)
    --help(-h)  # Print help
]

# Extract the metadata files of a portable `.zip` recording.
export extern "cargo nextest debug extract-portable-recording" [
    archive: path  # The `.zip` recording
    output_dir: directory  # Directory to extract into
    --help(-h)  # Print help
]

# Parse and check a filterset expression.
export extern "cargo nextest debug parse-filterset" [
    expression: string  # Filterset expression
    --kind: string@[test override-filter archive-filter default-filter]  # Where the filterset is used
    --cargo-metadata: path  # `cargo metadata` JSON to evaluate against
    --help(-h)  # Print help
]

# Show the help of a command or topic.
export extern "cargo nextest help" [
    ...topic: string@$NEXTEST_HELP_TOPICS  # Command or topic
]
