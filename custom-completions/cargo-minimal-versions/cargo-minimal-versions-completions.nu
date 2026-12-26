# Completions for cargo-minimal-versions, which builds and tests against the minimal versions of
# the dependencies, written in the completion language. Load with
# `use cargo-minimal-versions-completions.nu *`, or let `cargo minimal-versions` load it.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_MINIMAL_VERSIONS_COLORS = {
    auto: "Color output when connected to a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Never emit ANSI color codes"
}

const CARGO_MINIMAL_VERSIONS_DETACH = {
    all: "Replace all path dependencies with version requirements (default when omitted)"
    "skip-exact": "Keep path dependencies that carry exact `=x.y.z` version pins"
}

const CARGO_MINIMAL_VERSIONS_CARGO_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized release profile"
    test: "Cargo test profile"
    bench: "Cargo benchmark profile"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-minimal-versions-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Locate workspace root upward from `--manifest-path` or `$env.PWD`.
def cargo-minimal-versions-root [manifest_path?: string]: nothing -> string {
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
def cargo-minimal-versions-workspace [
    --manifest-path(-m): string
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-minimal-versions-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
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
        let opt_rows = $p.dependencies? | default [] | where {|d| ($d.optional? | default false) == true } | each {|d|
            let dname = $d.rename? | default $d.name
            {name: $dname, kind: "optional-dep", package: $p.name, description: $"optional dep of ($p.name)"}
        }
        $pkg_row ++ $target_rows ++ $feat_rows ++ $opt_rows
    } | flatten | uniq-by name kind package
}

# Cargo profiles from Cargo.toml plus built-ins.
@refresh --watch [Cargo.toml]
def cargo-minimal-versions-profiles [--manifest-path(-m): string]: nothing -> table<value: string, description: string> {
    let manifest = (cargo-minimal-versions-root $manifest_path) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_MINIMAL_VERSIONS_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Installed and supported rustc target triples.
@refresh 5min
def cargo-minimal-versions-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-minimal-versions-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-minimal-versions-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# Minimal-version resolution and cargo-hack passthrough options
type cargo-minimal-versions-flags = (
    --direct  # Resolve `-Z direct-minimal-versions` instead of transitive `-Z minimal-versions`
    --detach-path-deps[=]: string@$CARGO_MINIMAL_VERSIONS_DETACH  # Detach workspace path dependencies (`=all` or `=skip-exact`)
    --no-private(--ignore-private)  # Exclude `publish = false` workspace crates before resolving lockfile
    --no-dev-deps  # Strip `[dev-dependencies]` before minimal-version lockfile resolution
    --remove-dev-deps  # Compatibility alias for stripping dev-dependencies
    --each-feature  # Run for each feature individually via cargo-hack
    --feature-powerset  # Run for the feature powerset via cargo-hack
    --optional-deps?: list<string@cargo-minimal-versions-workspace.name(kind: optional-dep)>  # Treat optional dependencies as features
    --exclude-features(--skip)*: list<string@cargo-minimal-versions-workspace.name(kind: feature)>  # Exclude features from matrix
    --include-features*: list<string@cargo-minimal-versions-workspace.name(kind: feature)>  # Restrict matrix to listed features
    --depth: int  # Maximum simultaneous features in `--feature-powerset`
    --group-features*: list<string@cargo-minimal-versions-workspace.name(kind: feature)>  # Group features together in powerset
    --mutually-exclusive-features*: list<string@cargo-minimal-versions-workspace.name(kind: feature)>  # Never combine listed features
    --features(-F)*: list<string@cargo-minimal-versions-workspace.name(kind: feature)>  # Activate Cargo features
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --ignore-unknown-features  # Skip `--features` absent from a member crate
    --package(-p)*: string@cargo-minimal-versions-workspace.name(kind: package)  # Package(s) to check
    --workspace(--all)                                                       # Run across all packages in the workspace
    --exclude*: string@cargo-minimal-versions-workspace.name(kind: package)  # Exclude packages from workspace run
    --lib  # Build/check only the package's library
    --bin*: string@cargo-minimal-versions-workspace.name(kind: bin)  # Build/check only the named binary
    --bins  # Build/check all binary targets
    --example*: string@cargo-minimal-versions-workspace.name(kind: example)  # Build/check only the named example
    --examples  # Build/check all example targets
    --test*: string@cargo-minimal-versions-workspace.name(kind: test)  # Build/check only the named test
    --tests  # Build/check all test targets
    --bench*: string@cargo-minimal-versions-workspace.name(kind: bench)  # Build/check only the named benchmark
    --benches  # Build/check all benchmark targets
    --all-targets  # Build/check all targets
    --release(-r)  # Build in release mode
    --profile: string@cargo-minimal-versions-profiles  # Build with the named Cargo profile
    --jobs(-j): int  # Number of parallel Cargo build jobs
    --target*: string@cargo-minimal-versions-targets  # Target triple(s) to build for
    --target-dir: directory  # Custom Cargo target directory
    --manifest-path(-m): path  # Path to Cargo.toml
    --rust-version  # Execute under each package's `package.rust-version` toolchain
    --keep-going  # Continue across remaining runs after a failure
    --offline  # Run without accessing the network
    --color: string@$CARGO_MINIMAL_VERSIONS_COLORS  # Control ANSI color output
    --verbose(-v)*  # Print executed commands (-vv forwards verbosity to Cargo)
    --quiet(-q)  # Suppress Cargo log output
    -Z*: string  # Unstable nightly-only Cargo flags
    --help(-h)  # Print help
)

# --- cargo minimal-versions -----------------------------------------------------------------------

# Check a crate against the minimal versions of its dependencies.
export extern "cargo minimal-versions" [
    --direct  # Resolve `-Z direct-minimal-versions` instead of `-Z minimal-versions`
    --detach-path-deps[=]: string@$CARGO_MINIMAL_VERSIONS_DETACH  # Detach workspace path dependencies (`=all` or `=skip-exact`)
    --no-private(--ignore-private)  # Exclude `publish = false` workspace crates
    --manifest-path(-m): path  # Path to Cargo.toml
    --color: string@$CARGO_MINIMAL_VERSIONS_COLORS  # Control ANSI color output
    --verbose(-v)*  # Verbose command output
    --quiet(-q)  # Quiet Cargo output
]

# Print cargo-minimal-versions help or version information.
export extern "cargo minimal-versions" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Run `cargo check` against minimal dependency versions (stripping dev-dependencies unless needed).
@at-most-one [--each-feature --feature-powerset --all-features]
export extern "cargo minimal-versions check(c)" [
    ...cargo-minimal-versions-flags
]

# Run `cargo test` against minimal dependency versions (retaining dev-dependencies).
@at-most-one [--each-feature --feature-powerset --all-features]
export extern "cargo minimal-versions test(t)" [
    testname?: string  # Filter tests by name substring
    --doc  # Test only library documentation examples
    --no-run  # Compile test binaries without running them
    --no-fail-fast  # Run all tests regardless of failure
    ...cargo-minimal-versions-flags
    --
    ...test_args: string  # Arguments forwarded to test binaries
]

# Run `cargo build` against minimal dependency versions.
@at-most-one [--each-feature --feature-powerset --all-features]
export extern "cargo minimal-versions build(b)" [
    ...cargo-minimal-versions-flags
]

# Run `cargo clippy` against minimal dependency versions.
@at-most-one [--each-feature --feature-powerset --all-features]
export extern "cargo minimal-versions clippy" [
    --no-deps  # Run Clippy only on selected workspace packages
    ...cargo-minimal-versions-flags
    --
    ...clippy_args: string  # Lint flags forwarded to clippy-driver
]

# Run `cargo run` against minimal dependency versions.
export extern "cargo minimal-versions run(r)" [
    ...cargo-minimal-versions-flags
    --
    ...args: string  # Arguments passed to the executed binary
]

# Run `cargo bench` against minimal dependency versions.
export extern "cargo minimal-versions bench" [
    benchname?: string  # Filter benchmarks by name
    --no-run  # Compile benchmark binaries without running them
    ...cargo-minimal-versions-flags
    --
    ...bench_args: string  # Arguments forwarded to benchmark binaries
]

# Build rustdoc documentation against minimal dependency versions.
export extern "cargo minimal-versions doc" [
    --no-deps  # Document only workspace crates without dependencies
    ...cargo-minimal-versions-flags
]
