# Completions for cargo-hack, which runs Cargo over feature combinations and Rust versions, written
# in the completion language. Load with `use cargo-hack-completions.nu *`, or let `cargo hack` load it.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_HACK_COLORS = {
    auto: "Color output when connected to a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Never emit ANSI color codes"
}

const CARGO_HACK_LOG_GROUPS = {
    none: "Do not emit CI collapsible log group markers"
    "github-actions": "Wrap each run in GitHub Actions `::group::` markers"
}

const CARGO_HACK_SUBCOMMANDS = {
    check: "Analyze each feature combination without codegen"
    test: "Build and run unit, integration, and doc tests"
    build: "Compile each feature combination"
    clippy: "Run Clippy lints across each feature combination"
    doc: "Build rustdoc documentation across each feature combination"
    bench: "Compile and run benchmarks"
    run: "Build and run a binary or example"
    rustc: "Compile with custom rustc flags"
    rustdoc: "Build docs with custom rustdoc flags"
    metadata: "Output resolved Cargo workspace metadata"
}

const CARGO_HACK_CARGO_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized release profile"
    test: "Cargo test profile"
    bench: "Cargo benchmark profile"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-hack-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Locate workspace root upward from `--manifest-path` or `$env.PWD`.
def cargo-hack-root [manifest_path?: string]: nothing -> string {
    mut at = if ($manifest_path | is-not-empty) {
        $env.PWD | path join $manifest_path | path dirname
    } else {
        $env.PWD
    }
    mut nearest = ""
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) {
            if ($nearest | is-empty) { $nearest = $at }
            let toml = try { open $candidate } catch { {} }
            if ($toml.workspace? != null) { return $at }
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    if ($nearest | is-empty) { $env.PWD } else { $nearest }
}

# Workspace packages, targets, features, and optional dependencies from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-hack-workspace [
    --manifest-path(-m): string
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-hack-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}]
        let target_rows = $p.targets? | default [] | each {|t|
            let raw = $t.kind? | default ["lib"] | first
            let kind = if $raw in ["bin" "example" "test" "bench"] { $raw } else { "lib" }
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) in ($p.name)"}
        }
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        let opt_dep_rows = $p.dependencies? | default [] | where {|d| ($d.optional? | default false) == true } | each {|d|
            let dname = $d.rename? | default $d.name
            [
                {name: $dname, kind: "optional-dep", package: $p.name, description: $"optional dep of ($p.name) (($d.req? | default '*'))"}
                {name: $dname, kind: "feature", package: $p.name, description: $"optional-dep feature of ($p.name)"}
            ]
        } | flatten
        $pkg_row ++ $target_rows ++ $feat_rows ++ $opt_dep_rows
    } | flatten | uniq-by name kind package
}

# Cargo profiles from Cargo.toml plus built-ins.
@refresh --watch [Cargo.toml]
def cargo-hack-profiles [--manifest-path(-m): string]: nothing -> table<value: string, description: string> {
    let manifest = (cargo-hack-root $manifest_path) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_HACK_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Installed and supported rustc target triples.
@refresh 5min
def cargo-hack-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-hack-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-hack-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# Partition slice `M/N` (1 <= M <= N, e.g. `1/4`)
type cargo-hack-partition = [shard: int "/" total: int]

# Inclusive Rust toolchain version range `[START]..[=END]` (e.g. `1.70..=1.85` or `1.75..`)
type cargo-hack-version-range = [(start: string)? ".." ("=")? (end: string)?]

# Feature matrix, MSRV range, and workspace flags shared across cargo-hack commands
type cargo-hack-matrix-flags = (
    --each-feature  # Run once for each feature (plus no-default-features and default)
    --feature-powerset  # Run across the powerset of features
    --optional-deps?: list<string@cargo-hack-workspace.name(kind: optional-dep)>  # Treat optional dependencies as features
    --include-features*: list<string@cargo-hack-workspace.name(kind: feature)>  # Restrict matrix to only these features
    --include-deps-features  # Include dependency features in matrix combinations
    --exclude-features(--skip)*: list<string@cargo-hack-workspace.name(kind: feature)>  # Exclude specific features from matrix
    --exclude-no-default-features  # Skip the bare `--no-default-features` run
    --exclude-all-features  # Skip the `--all-features` run
    --depth: int  # Maximum simultaneous features in `--feature-powerset`
    --group-features*: list<string@cargo-hack-workspace.name(kind: feature)>  # Treat listed features as a single combined group
    --mutually-exclusive-features*: list<string@cargo-hack-workspace.name(kind: feature)>  # Never enable listed features together
    --at-least-one-of*: list<string@cargo-hack-workspace.name(kind: feature)>  # Require at least one listed feature in every powerset run
    --features(-F)*: list<string@cargo-hack-workspace.name(kind: feature)>  # Always activate these features
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --ignore-unknown-features  # Ignore `--features` / `--group-features` absent from a package
    --rust-version  # Execute command using each package's `package.rust-version` toolchain
    --version-range: cargo-hack-version-range  # Execute across inclusive Rust version range `[START]..[=END]`
    --version-step: int  # Minor-version step interval for `--version-range` (default: 1)
    --clean-per-run  # Remove package build artifacts before each matrix run
    --clean-per-version  # Remove all target artifacts between `--version-range` toolchains
    --clean-toolchain-per-version  # Uninstall each rustup toolchain after its version-range pass
    --package(-p)*: string@cargo-hack-workspace.name(kind: package)  # Package(s) to run command on
    --workspace(--all)                                           # Run command across all workspace members
    --exclude*: string@cargo-hack-workspace.name(kind: package)  # Exclude packages from workspace run
    --no-private  # Skip and temporarily strip `publish = false` workspace members
    --ignore-private  # Skip `publish = false` packages
    --manifest-path(-m): path  # Path to Cargo.toml
    --no-manifest-path  # Do not pass `--manifest-path` to underlying Cargo commands
    --partition: cargo-hack-partition  # Execute only shard M/N of the generated command list
    --keep-going  # Continue running remaining feature/version combinations after a failure
    --print-command-list  # Print generated Cargo commands without executing them
    --log-group: string@$CARGO_HACK_LOG_GROUPS  # CI log grouping format (none or github-actions)
    --target*: string@cargo-hack-targets  # Build for specified target triple(s) (repeatable)
    --target-dir: directory  # Directory for generated Cargo artifacts
    --release(-r)  # Build artifacts in release mode
    --profile: string@cargo-hack-profiles  # Build artifacts with the named Cargo profile
    --jobs(-j): int  # Number of parallel Cargo build jobs
    --locked  # Require Cargo.lock is up to date
    --frozen  # Require Cargo.lock and cache are up to date
    --offline  # Run Cargo without accessing the network
    --color: string@$CARGO_HACK_COLORS  # Control ANSI color output
    --verbose(-v)*  # Print executed commands (-vv forwards verbosity to Cargo)
    --quiet(-q)  # Suppress Cargo log output
    -Z*: string  # Unstable nightly-only Cargo flags
    --help(-h)  # Print help
)

# Cargo target-selection flags forwarded to build/check/test/clippy
type cargo-hack-target-flags = (
    --lib  # Check/build only the package's library
    --bin*: string@cargo-hack-workspace.name(kind: bin)  # Check/build only the named binary
    --bins  # Check/build all binary targets
    --example*: string@cargo-hack-workspace.name(kind: example)  # Check/build only the named example
    --examples  # Check/build all example targets
    --test*: string@cargo-hack-workspace.name(kind: test)  # Check/build only the named integration test
    --tests  # Check/build all test targets
    --bench*: string@cargo-hack-workspace.name(kind: bench)  # Check/build only the named benchmark
    --benches  # Check/build all benchmark targets
    --all-targets  # Check/build all targets
)

# --- cargo hack -----------------------------------------------------------------------------------

# Run Cargo commands across feature combinations, optional dependencies, and Rust version ranges.
@at-most-one [--each-feature --feature-powerset --all-features]
@at-most-one [--each-feature --feature-powerset --no-default-features]
@at-most-one [--no-dev-deps --remove-dev-deps]
@at-most-one [--include-features --optional-deps]
@at-most-one [--include-features --include-deps-features]
@at-most-one [--version-range --rust-version]
@requires [--optional-deps --skip --exclude-features --exclude-no-default-features --exclude-all-features --include-features --include-deps-features] [--each-feature --feature-powerset]
@requires [--depth --group-features --mutually-exclusive-features --at-least-one-of] [--feature-powerset]
@requires [--ignore-unknown-features] [--features --include-features --group-features]
@requires [--version-step --clean-per-version] [--version-range]
@requires [--clean-toolchain-per-version] [--version-range --rust-version]
export extern "cargo hack" [
    subcommand?: string@$CARGO_HACK_SUBCOMMANDS | string  # Cargo command to run for each combination
    --no-dev-deps  # Temporarily strip `[dev-dependencies]` during execution
    --remove-dev-deps  # Strip `[dev-dependencies]` from Cargo.toml without restoring
    ...cargo-hack-target-flags
    ...cargo-hack-matrix-flags
    --
    ...trailing_args: string  # Arguments forwarded after `--` to Cargo
]

# Print cargo-hack help, version, or Cargo subcommand list.
export extern "cargo hack" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
        | --list  # List installed Cargo subcommands
    )
]

# Run `cargo check` across feature powersets, optional dependencies, or Rust version ranges.
@at-most-one [--each-feature --feature-powerset --all-features]
@at-most-one [--each-feature --feature-powerset --no-default-features]
@at-most-one [--no-dev-deps --remove-dev-deps]
@at-most-one [--include-features --optional-deps]
@at-most-one [--include-features --include-deps-features]
@at-most-one [--version-range --rust-version]
@requires [--optional-deps --skip --exclude-features --exclude-no-default-features --exclude-all-features --include-features --include-deps-features] [--each-feature --feature-powerset]
@requires [--depth --group-features --mutually-exclusive-features --at-least-one-of] [--feature-powerset]
@requires [--ignore-unknown-features] [--features --include-features --group-features]
@requires [--version-step --clean-per-version] [--version-range]
@requires [--clean-toolchain-per-version] [--version-range --rust-version]
export extern "cargo hack check" [
    --no-dev-deps  # Temporarily strip `[dev-dependencies]` during check
    --remove-dev-deps  # Strip `[dev-dependencies]` without restoring
    ...cargo-hack-target-flags
    ...cargo-hack-matrix-flags
]

# Run `cargo test` across feature powersets, optional dependencies, or Rust version ranges.
@at-most-one [--each-feature --feature-powerset --all-features]
@at-most-one [--each-feature --feature-powerset --no-default-features]
@at-most-one [--include-features --optional-deps]
@at-most-one [--include-features --include-deps-features]
@at-most-one [--version-range --rust-version]
@requires [--optional-deps --skip --exclude-features --exclude-no-default-features --exclude-all-features --include-features --include-deps-features] [--each-feature --feature-powerset]
@requires [--depth --group-features --mutually-exclusive-features --at-least-one-of] [--feature-powerset]
@requires [--ignore-unknown-features] [--features --include-features --group-features]
@requires [--version-step --clean-per-version] [--version-range]
@requires [--clean-toolchain-per-version] [--version-range --rust-version]
export extern "cargo hack test" [
    testname?: string  # Filter tests by name substring
    --doc  # Test only library documentation examples
    --no-run  # Compile test binaries without running them
    --no-fail-fast  # Run all tests regardless of failure
    ...cargo-hack-target-flags
    ...cargo-hack-matrix-flags
    --
    ...test_args: string  # Arguments passed to test binaries
]

# Run `cargo build` across feature powersets, optional dependencies, or Rust version ranges.
@at-most-one [--each-feature --feature-powerset --all-features]
@at-most-one [--each-feature --feature-powerset --no-default-features]
@at-most-one [--no-dev-deps --remove-dev-deps]
@at-most-one [--include-features --optional-deps]
@at-most-one [--include-features --include-deps-features]
@at-most-one [--version-range --rust-version]
@requires [--optional-deps --skip --exclude-features --exclude-no-default-features --exclude-all-features --include-features --include-deps-features] [--each-feature --feature-powerset]
@requires [--depth --group-features --mutually-exclusive-features --at-least-one-of] [--feature-powerset]
@requires [--ignore-unknown-features] [--features --include-features --group-features]
@requires [--version-step --clean-per-version] [--version-range]
@requires [--clean-toolchain-per-version] [--version-range --rust-version]
export extern "cargo hack build" [
    --no-dev-deps  # Temporarily strip `[dev-dependencies]` during build
    --remove-dev-deps  # Strip `[dev-dependencies]` without restoring
    ...cargo-hack-target-flags
    ...cargo-hack-matrix-flags
]

# Run `cargo clippy` across feature powersets, optional dependencies, or Rust version ranges.
@at-most-one [--each-feature --feature-powerset --all-features]
@at-most-one [--each-feature --feature-powerset --no-default-features]
@at-most-one [--no-dev-deps --remove-dev-deps]
@at-most-one [--include-features --optional-deps]
@at-most-one [--include-features --include-deps-features]
@at-most-one [--version-range --rust-version]
@requires [--optional-deps --skip --exclude-features --exclude-no-default-features --exclude-all-features --include-features --include-deps-features] [--each-feature --feature-powerset]
@requires [--depth --group-features --mutually-exclusive-features --at-least-one-of] [--feature-powerset]
@requires [--ignore-unknown-features] [--features --include-features --group-features]
@requires [--version-step --clean-per-version] [--version-range]
@requires [--clean-toolchain-per-version] [--version-range --rust-version]
export extern "cargo hack clippy" [
    --no-deps  # Run Clippy only on the selected packages
    --fix  # Automatically apply machine-applicable Clippy suggestions
    --allow-dirty  # Allow `--fix` with uncommitted working tree changes
    --allow-staged  # Allow `--fix` with staged git changes
    --no-dev-deps  # Temporarily strip `[dev-dependencies]`
    --remove-dev-deps  # Strip `[dev-dependencies]` without restoring
    ...cargo-hack-target-flags
    ...cargo-hack-matrix-flags
    --
    ...clippy_lint_args: string  # Lint flags passed to clippy-driver (e.g. -D warnings)
]

# Run `cargo doc` across feature powersets, optional dependencies, or Rust version ranges.
@at-most-one [--each-feature --feature-powerset --all-features]
@at-most-one [--each-feature --feature-powerset --no-default-features]
@at-most-one [--no-dev-deps --remove-dev-deps]
@requires [--optional-deps --skip --exclude-features --exclude-no-default-features --exclude-all-features --include-features --include-deps-features] [--each-feature --feature-powerset]
@requires [--depth --group-features --mutually-exclusive-features --at-least-one-of] [--feature-powerset]
export extern "cargo hack doc" [
    --no-deps  # Do not build documentation for dependencies
    --document-private-items  # Include non-public items in generated documentation
    --open  # Open generated documentation in browser
    --no-dev-deps  # Temporarily strip `[dev-dependencies]`
    --remove-dev-deps  # Strip `[dev-dependencies]` without restoring
    ...cargo-hack-target-flags
    ...cargo-hack-matrix-flags
]
