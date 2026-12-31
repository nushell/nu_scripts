# Completions for cargo-tarpaulin, the code coverage tool for Rust, written in the completion
# language. Load with `use cargo-tarpaulin-completions.nu *`, or let `cargo tarpaulin` load it.
#
# tarpaulin reads its value names in any case (`--out html` is `--out Html`); the lists below use
# the spellings of its documentation and match in any case.

# --- Sources --------------------------------------------------------------------------------------

const TARPAULIN_OUTPUTS = {options: {case_sensitive: false}, completions: {
    Stdout: "Summary on stdout (default)"
    Html: "HTML report"
    Xml: "Cobertura XML"
    Lcov: "LCOV info file"
    Json: "JSON report"
    Markdown: "Markdown summary"
}}

const TARPAULIN_ENGINES = {options: {case_sensitive: false}, completions: {
    Auto: "LLVM where supported, else ptrace (default)"
    Llvm: "LLVM source-based coverage"
    Ptrace: "ptrace breakpoints (Linux, x86_64)"
}}

const TARPAULIN_RUN_TYPES = {options: {case_sensitive: false}, completions: {
    Tests: "Unit and integration tests (default)"
    Doctests: "Documentation tests"
    Benchmarks: "Benchmarks"
    Examples: "Examples"
    Lib: "The library's unit tests"
    Bins: "Binaries"
    AllTargets: "Every target"
}}

const TARPAULIN_COLORS = {options: {case_sensitive: false}, completions: {
    Auto: "Color on a terminal (default)"
    Always: "Always color"
    Never: "Never color"
}}

const TARPAULIN_CI_SERVERS = {
    travis-ci: "Travis CI"
    travis-pro: "Travis CI Pro"
    circle-ci: "CircleCI"
    semaphore: "Semaphore"
    jenkins: "Jenkins"
    codeship: "Codeship"
}

const TARPAULIN_CARGO_PROFILES = {
    dev: "Unoptimized, with debug info"
    release: "Optimized"
    test: "Profile of `cargo test` (default)"
    bench: "Profile of `cargo bench`"
}

# Run an external command quietly; its stdout, or empty when it fails.
def tarpaulin-quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The workspace root: `--root`, else the nearest directory up from `--manifest-path` (or here)
# whose Cargo.toml has `[workspace]`, else the nearest with a Cargo.toml.
def tarpaulin-root [root?: string, manifest_path?: string]: nothing -> string {
    if ($root | is-not-empty) { return ($env.PWD | path join $root) }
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

# The config files at the workspace root, with the configurations each one holds.
@refresh --watch [tarpaulin.toml .tarpaulin.toml]
def tarpaulin-config-files [--root(-r): string, --manifest-path: string]: nothing -> table<value: string, description: string> {
    let dir = tarpaulin-root $root $manifest_path
    [tarpaulin.toml .tarpaulin.toml] | each {|name|
        let file = $dir | path join $name
        if ($file | path exists) {
            let configs = try { open $file | columns | str join ', ' } catch { '' }
            {value: (try { $file | path relative-to $env.PWD } catch { $file }), description: $configs}
        }
    } | compact
}

# The packages of the workspace, their targets and their features, one row each.
@refresh --watch [Cargo.toml Cargo.lock]
def tarpaulin-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        tarpaulin-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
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
def tarpaulin-profiles [--root(-r): string, --manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifest = tarpaulin-root $root $manifest_path | path join Cargo.toml
    let custom = try {
        open $manifest | get -o profile | default {} | columns | each {|p| {value: $p, description: '[profile] in Cargo.toml'} }
    } catch { [] }
    $custom ++ ($TARPAULIN_CARGO_PROFILES | transpose value description | where value not-in ($custom | get value))
}

# Target triples: rustup's (installed ones marked), else rustc's.
@refresh 5min
def tarpaulin-target-triples []: nothing -> table<value: string, description: string> {
    let rustup = tarpaulin-quietly { ^rustup target list } | lines
    if ($rustup | is-not-empty) {
        return ($rustup | each {|l|
            if ($l | str ends-with ' (installed)') {
                {value: ($l | str replace ' (installed)' ''), description: installed}
            } else {
                {value: $l, description: ''}
            }
        })
    }
    tarpaulin-quietly { ^rustc --print target-list } | lines | each {|t| {value: $t, description: ''} }
}

# --- cargo tarpaulin ------------------------------------------------------------------------------

# Print help, the version, or the flags tarpaulin compiles with.
export extern "cargo tarpaulin" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
        | --print-rust-flags  # Print the RUSTFLAGS tarpaulin compiles with
        | --print-rustdoc-flags  # Print the RUSTDOCFLAGS tarpaulin runs doctests with
    )
]

# Measure the code coverage of a crate or workspace.
@at-most-one [--config --ignore-config]
@at-most-one [--force-clean --skip-clean]
@at-most-one [--ignore-tests --include-tests]
@at-most-one [--no-fail-fast --fail-immediately]
export extern "cargo tarpaulin" [
    --config: string@tarpaulin-config-files.value | path  # Config file (default: tarpaulin.toml or .tarpaulin.toml)
    --ignore-config  # Ignore the project's config file
    --out(-o)?*: ...string@$TARPAULIN_OUTPUTS  # Report formats
    --output-dir: directory  # Directory to write the reports to
    --engine: string@$TARPAULIN_ENGINES  # Coverage engine
    --command: string@[test build]  # Run the tests, or only build them
    --fail-under: number  # Fail when coverage is below this percentage
    --coveralls: string  # Coveralls token or job ID to upload the report with
    --ciserver: string@$TARPAULIN_CI_SERVERS | string  # CI service of the Coveralls upload
    --report-uri: string  # URI to upload the Coveralls report to
    --run-types*: ...string@$TARPAULIN_RUN_TYPES  # Kinds of targets to run
    --count  # Count the hits of each line
    --line(-l)  # Line coverage (default)
    --branch(-b)  # Branch coverage
    --ignored(-i)  # Run ignored tests too
    --ignore-tests  # Don't count lines in test code (default)
    --include-tests  # Count lines in test code
    --ignore-panics  # Don't count panic macros
    --no-dead-code  # Don't link dead code
    --avoid-cfg-tarpaulin  # Don't pass `--cfg=tarpaulin`
    --follow-exec  # Follow the processes the tests start
    --forward(-f)  # Forward signals to the test binaries
    --implicit-test-threads  # Don't pass --test-threads to the test binaries
    --timeout(-t): int  # Seconds a test may go without output (default: 60)
    --post-test-delay: int  # Seconds to wait after a test exits for its profiles
    --no-fail-fast  # Run every test binary after a failure
    --fail-immediately  # Stop at the first failing test
    --force-clean  # Clean the build before building
    --skip-clean  # Don't clean the build first
    --objects*: ...path  # More instrumented objects to include
    --exclude-files*: ...glob  # Files to leave out of the results
    --include-files*: ...glob  # Only these files
    --manifest-path: path  # Path to Cargo.toml
    --root(-r): directory  # Root directory of the project
    --workspace(--all)     # All members of the workspace
    --packages(-p --package)*: ...string@tarpaulin-workspace.name(kind: package)  # Only these packages
    --exclude(-e)*: ...string@tarpaulin-workspace.name(kind: package)  # Leave these packages out
    --lib  # Only the library
    --bins  # All binaries
    --bin?*: string@tarpaulin-workspace.name(kind: bin)  # Only this binary
    --examples  # All examples
    --example?*: string@tarpaulin-workspace.name(kind: example)  # Only this example
    --tests  # All tests
    --test?*: string@tarpaulin-workspace.name(kind: test)  # Only this integration test
    --benches  # All benchmarks
    --bench?*: string@tarpaulin-workspace.name(kind: bench)  # Only this benchmark
    --doc  # Only the library's documentation tests
    --all-targets  # All targets (not doctests)
    --features*: ...string@tarpaulin-workspace.name(kind: feature)  # Features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release  # Build with the release profile
    --profile: string@tarpaulin-profiles  # Build with this Cargo profile
    --no-run  # Build without measuring
    --jobs(-j): int  # Number of parallel build jobs
    --target: string@tarpaulin-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --rustflags: string  # More RUSTFLAGS to compile with
    --locked  # Require Cargo.lock is up to date
    --frozen  # Require Cargo.lock and cache are up to date
    --offline  # Run without accessing the network
    -Z*: ...string  # Unstable (nightly-only) Cargo flags
    --color: string@$TARPAULIN_COLORS  # When to color the output
    --verbose(-v)  # Verbose output
    --debug  # Debug output, with a dump of the trace events
    --dump-traces  # Write the trace events to a JSON file
    --stderr  # Log to stderr
    --help(-h)  # Print help
    --
    ...args: string  # Arguments of the test binaries
]
