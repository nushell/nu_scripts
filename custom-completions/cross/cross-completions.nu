# Completions for cross, which cross-compiles and tests Rust crates in containers, in the completion
# language. Load with `use cross-completions.nu *`.
#
# cross reads its own options anywhere on the line and hands the rest to cargo, in the container
# for the commands that build. Targets come from Cross.toml and `[*.metadata.cross]` first.

# --- Sources --------------------------------------------------------------------------------------

const CROSS_COLORS = {
    auto: "Color output when attached to a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Disable colored output"
}

const CROSS_MESSAGE_FORMATS = {
    human: "Human-readable diagnostics (default)"
    short: "Concise one-line human-readable diagnostics"
    json: "Machine-readable JSON messages on stdout"
    "json-diagnostic-short": "JSON messages with short rendered diagnostics"
    "json-diagnostic-rendered-ansi": "JSON messages with ANSI-colored diagnostics"
    "json-render-diagnostics": "JSON artifacts with Cargo-rendered diagnostics"
}

const CROSS_CRATE_TYPES = {
    bin: "Runnable executable binary"
    lib: "Default Rust library format"
    rlib: "Rust static library (.rlib)"
    dylib: "Rust dynamic library (.so/.dylib/.dll)"
    cdylib: "C-compatible dynamic shared library"
    staticlib: "C-compatible static archive (.a/.lib)"
    "proc-macro": "Procedural macro crate"
}

const CROSS_BUILTIN_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized release profile"
    test: "Test compilation profile"
    bench: "Benchmark compilation profile"
}

def cross-quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# Installed rustup toolchains for `cross +<toolchain>`.
@refresh 1min
def cross-toolchains []: nothing -> table<value: string, description: string> {
    let host = cross-quietly { ^rustc -vV } | parse --regex '(?m)^host: (?<host>\S+)' | get -o 0.host | default ''
    let channels = [
        {value: stable, description: 'Rust stable channel'}
        {value: beta, description: 'Rust beta channel'}
        {value: nightly, description: 'Rust nightly channel'}
    ]
    let installed = cross-quietly { ^rustup toolchain list } | lines
    | parse --regex '^(?<full>\S+)(?:\s+\((?<status>[^)]*)\))?'
    | each {|t|
        let short = if ($host | is-empty) { $t.full } else { $t.full | str replace $"-($host)" '' }
        {value: $short, description: ([$t.full $t.status] | compact --empty | str join ' · ')}
    }
    ($installed ++ $channels) | uniq-by value
}

# Targets configured in Cross.toml and Cargo.toml `[package.metadata.cross]`, plus all rustc targets.
@refresh --watch [Cross.toml Cargo.toml]
def cross-targets [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let base_dir = if ($manifest_path | is-empty) { '.' } else { $manifest_path | path dirname }
    let cross_file = $base_dir | path join Cross.toml
    let from_cross_toml = if ($cross_file | path exists) {
        try {
            let cfg = open $cross_file
            let def_tgt = $cfg | get -o build.default-target | default ''
            let def_row = if ($def_tgt | is-empty) { [] } else {
                [{value: $def_tgt, description: 'default-target in Cross.toml'}]
            }
            let tgts = $cfg | get -o target | default {} | transpose value spec | each {|t|
                let img = $t.spec.image? | default ($t.spec.dockerfile? | default '')
                let detail = if ($img | describe) == 'string' and not ($img | is-empty) { $" · ($img)" } else { '' }
                {value: $t.value, description: $"configured in Cross.toml($detail)"}
            }
            $def_row ++ $tgts
        } catch { [] }
    } else { [] }

    let cargo_file = if ($manifest_path | is-empty) { 'Cargo.toml' } else { $manifest_path }
    let from_cargo_toml = if ($cargo_file | path exists) {
        try {
            let toml = open $cargo_file
            let pkg_cross = $toml | get -o package.metadata.cross | default {}
            let ws_cross = $toml | get -o workspace.metadata.cross | default {}
            let pkg_def = $pkg_cross | get -o build.default-target | default ''
            let ws_def = $ws_cross | get -o build.default-target | default ''
            let defs = [$pkg_def $ws_def] | where {|x| not ($x | is-empty) }
            | each {|t| {value: $t, description: 'default-target in Cargo.toml [*.metadata.cross]'} }
            let pkg_tgts = $pkg_cross | get -o target | default {} | transpose value spec
            | each {|t| {value: $t.value, description: 'configured in Cargo.toml [package.metadata.cross]'} }
            let ws_tgts = $ws_cross | get -o target | default {} | transpose value spec
            | each {|t| {value: $t.value, description: 'configured in Cargo.toml [workspace.metadata.cross]'} }
            $defs ++ $pkg_tgts ++ $ws_tgts
        } catch { [] }
    } else { [] }

    let installed = cross-quietly { ^rustup target list --installed } | lines
    let rustc = cross-quietly { ^rustc --print target-list } | lines | each {|t|
        {value: $t, description: (if $t in $installed { 'installed' } else { '' })}
    }
    ($from_cross_toml ++ $from_cargo_toml ++ $rustc) | uniq-by value
}

# Workspace packages, targets, and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cross-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cross-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg = [{name: $p.name, kind: package, package: $p.name, description: $"package v($p.version)"}]
        let targets = $p.targets | each {|t|
            let k = $t.kind | first
            let kind = if $k in ['bin' 'example' 'test' 'bench'] { $k } else { 'lib' }
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) · ($p.name)"}
        }
        let feats = $p.features | transpose name enables | each {|f|
            {name: $f.name, kind: feature, package: $p.name, description: $"feature · ($p.name)"}
        }
        $pkg ++ $targets ++ $feats
    } | flatten
}

# Build profiles from Cargo.toml plus built-in Cargo profiles.
@refresh --watch [Cargo.toml]
def cross-profiles [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-empty) { 'Cargo.toml' } else { $manifest_path }
    let custom = if ($file | path exists) {
        try {
            open $file | get -o profile | default {} | transpose value cfg
            | each {|p| {value: $p.value, description: $"[profile.($p.value)] in ($file)"} }
        } catch { [] }
    } else { [] }
    let builtins = $CROSS_BUILTIN_PROFILES | transpose value description
    ($custom ++ $builtins) | uniq-by value
}

# cargo's unstable `-Z` flags.
@refresh once
def cross-unstable-flags []: nothing -> table<value: string, description: string> {
    let out = cross-quietly { ^cargo -Z help }
    $out | lines | parse --regex '^\s+-Z (?<value>\S+)\s+(?<description>.*)$'
}

# --- Value syntaxes -------------------------------------------------------------------------------

# Features, separated by spaces or commas.
type cross-feature-list = [
    feature: string@cross-workspace.name(kind: feature)
    ((',' | ' ') feature: string@cross-workspace.name(kind: feature))*
]

# Options of the test harness, after `--`.
type cross-libtest-arg = (--nocapture
    | --show-output
    | --test-threads: int
    | --ignored
    | --include-ignored
    | --exact
    | --skip: string
    | --list
    | --quiet
    | --color: string@$CROSS_COLORS
    | --format: string@[pretty terse json junit]
    | filter: string)

# Options cross reads anywhere on the line
type cross-global-flags = (
    --target: string@cross-targets  # Target to build and test for
    --manifest-path: path  # Path to Cargo.toml
    --target-dir: directory  # Directory for all generated artifacts
    --verbose(-v)*  # More output (-vv for the container's and build scripts' output)
    --quiet(-q)  # Print no log messages
    --color: string@$CROSS_COLORS  # When to color the output
    --locked  # Require Cargo.lock to be up to date
    --frozen  # Require Cargo.lock and the cache to be up to date
    --offline  # Don't access the network
    --config*: string  # Override a configuration value (KEY=VALUE) or add a config file
    -Z*: string@cross-unstable-flags  # Unstable (nightly) cargo flag
    --help(-h)  # Print help
)

# Cargo options
export type cross-cargo-flags = (
    --features(-F)*: cross-feature-list  # Space- or comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --profile: string@cross-profiles  # Build with the specified Cargo profile
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Build as many crates in the graph as possible
    --timings[=]: list<string@[html json]>  # Write a report of the build's timings
    --message-format*: list<string@$CROSS_MESSAGE_FORMATS>  # Diagnostic output format
    --ignore-rust-version  # Ignore `rust-version` specification in packages
)

# Package and target selection
export type cross-selection = (
    --package(-p)?*: string@cross-workspace.name(kind: package)  # Package(s) to process
    --workspace  # Process all members of the workspace
    --exclude*: string@cross-workspace.name(kind: package)  # Exclude package(s) from the workspace build
    --lib  # Process only the package's library
    --bin?*: string@cross-workspace.name(kind: bin)  # Process only the specified binary
    --bins  # Process all binaries
    --example?*: string@cross-workspace.name(kind: example)  # Process only the specified example
    --examples  # Process all examples
    --test?*: string@cross-workspace.name(kind: test)  # Process only the specified integration test
    --tests  # Process all targets with `test = true`
    --bench?*: string@cross-workspace.name(kind: bench)  # Process only the specified benchmark
    --benches  # Process all targets with `bench = true`
    --all-targets  # Process all targets
)

# --- cross ----------------------------------------------------------------------------------------

# Cross-compile and test Rust crates in containers.
@global [--target --manifest-path --target-dir --verbose --quiet --color --locked --frozen --offline --config -Z --help]
@at-most-one [--verbose --quiet]
export extern cross [
    +<toolchain>: string@cross-toolchains  # Toolchain to build with
    ...cross-global-flags
    --version(-V)  # Print the versions of cross and cargo
    --list  # List the installed commands
]

# Compile local packages and dependencies inside a Cross container.
@at-most-one [--release --profile]
export extern "cross build(b)" [
    ...cross-selection
    ...cross-cargo-flags
    --release(-r)  # Build optimized artifacts with the release profile
    --artifact-dir: directory  # Copy final artifacts to this directory (unstable)
    --unit-graph  # Print the unit graph as JSON (unstable)
    --future-incompat-report  # Report future-incompatible warnings in dependencies
]

# Check local packages and dependencies for errors inside a Cross container.
@at-most-one [--release --profile]
export extern "cross check(c)" [
    ...cross-selection
    ...cross-cargo-flags
    --release(-r)  # Check with the release profile
    --unit-graph  # Print the unit graph as JSON (unstable)
    --future-incompat-report  # Report future-incompatible warnings in dependencies
]

# Cross-compile and run unit and integration tests under QEMU / target runner in a Cross container.
@at-most-one [--release --profile]
export extern "cross test(t)" [
    testname?: string  # Run only tests whose name contains this filter
    --doc  # Test only the library's documentation
    --no-run  # Compile, but don't run tests
    --no-fail-fast  # Run all tests regardless of failure
    ...cross-selection
    ...cross-cargo-flags
    --release(-r)  # Test optimized artifacts with the release profile
    --unit-graph  # Print the unit graph as JSON (unstable)
    --future-incompat-report  # Report future-incompatible warnings in dependencies
    --
    ...harness_args: cross-libtest-arg  # Options forwarded to the test binary
]

# Cross-compile and execute a binary or example inside a Cross container.
@at-most-one [--release --profile]
@at-most-one [--bin --example]
export extern "cross run(r)" [
    --package(-p)?: string@cross-workspace.name(kind: package)  # Package with the target to run
    --bin?: string@cross-workspace.name(kind: bin)  # Binary to run
    --example?: string@cross-workspace.name(kind: example)  # Example to run
    ...cross-cargo-flags
    --release(-r)  # Build optimized artifacts with the release profile
    --unit-graph  # Print the unit graph as JSON (unstable)
    --
    ...args: string  # Arguments passed to the target program
]

# Cross-compile and execute benchmarks inside a Cross container.
export extern "cross bench" [
    benchname?: string  # Run only benchmarks whose name contains this filter
    --no-run  # Compile, but don't run benchmarks
    --no-fail-fast  # Run all benchmarks regardless of failure
    ...cross-selection
    ...cross-cargo-flags
    --unit-graph  # Print the unit graph as JSON (unstable)
    --
    ...harness_args: cross-libtest-arg  # Options forwarded to the benchmark harness
]

# Run Clippy lints inside a Cross container.
@at-most-one [--release --profile]
export extern "cross clippy" [
    --no-deps  # Run Clippy only on the given crate, without linting dependencies
    --fix  # Automatically apply lint suggestions
    --allow-no-vcs  # Fix code even if a VCS was not detected
    --allow-dirty  # Fix code even if the working directory has changes
    --allow-staged  # Fix code even if the working directory has staged changes
    ...cross-selection
    ...cross-cargo-flags
    --release(-r)  # Check with the release profile
    --
    ...clippy_args: string  # Extra lint flags forwarded to clippy-driver
]

# Build documentation for a target inside a Cross container.
@at-most-one [--release --profile]
export extern "cross doc" [
    --open  # Open the docs in a browser after building
    --no-deps  # Do not build documentation for dependencies
    --document-private-items  # Document private items
    --package(-p)?*: string@cross-workspace.name(kind: package)  # Package to document
    --workspace  # Document all members of the workspace
    --exclude*: string@cross-workspace.name(kind: package)  # Exclude package(s)
    --lib  # Document only the package's library
    --bin?*: string@cross-workspace.name(kind: bin)  # Document only this binary
    --bins  # Document all binaries
    --example?*: string@cross-workspace.name(kind: example)  # Document only this example
    --examples  # Document all examples
    ...cross-cargo-flags
    --release(-r)  # Build with the release profile
]

# Compile a package inside a Cross container and pass extra flags to rustc.
@at-most-one [--release --profile]
export extern "cross rustc" [
    ...cross-selection
    ...cross-cargo-flags
    --release(-r)  # Build optimized artifacts with the release profile
    --print: string  # Output compiler information without compiling
    --crate-type*: list<string@$CROSS_CRATE_TYPES>  # Comma-separated crate types to emit
    --future-incompat-report  # Report future-incompatible warnings
    --
    ...rustc_args: string  # Extra flags passed directly to rustc
]

# Remove artifacts generated by Cross and Cargo.
export extern "cross clean" [
    --package(-p)?*: string@cross-workspace.name(kind: package)  # Clean artifacts for this package only
    --doc  # Clean documentation artifacts only
    --release(-r)  # Clean release artifacts only
    --profile: string@cross-profiles  # Clean artifacts of the specified profile
    --dry-run(-n)  # Display what would be deleted without deleting anything
]

# Output resolved workspace and dependency metadata in JSON.
export extern "cross metadata" [
    --filter-platform*: string@cross-targets  # Only include resolve dependencies matching this target triple
    --no-deps  # Output information only about workspace members without fetching dependencies
    --format-version: string@[1]  # Metadata format version
    --features(-F)*: cross-feature-list  # Space- or comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
]
