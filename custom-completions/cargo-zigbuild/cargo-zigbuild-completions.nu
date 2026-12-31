# Completions for cargo-zigbuild, which cross-compiles Rust crates with zig as the linker, in the
# completion language. Load with `use cargo-zigbuild-completions.nu *`.
#
# Through cargo, `cargo zigbuild` builds; the other commands are run on the binary itself, as
# `cargo-zigbuild check` or `cargo-zigbuild test`. A linux-gnu target may end in the glibc version
# to link against: `aarch64-unknown-linux-gnu.2.17`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_ZIGBUILD_COLORS = {
    auto: "Color when the output is a terminal (default)"
    always: "Always color the output"
    never: "Never color the output"
}

const CARGO_ZIGBUILD_MESSAGE_FORMATS = {
    human: "Human-readable diagnostics (default)"
    short: "Short human-readable diagnostics"
    json: "JSON messages on stdout"
    json-diagnostic-short: "JSON messages with short rendered diagnostics"
    json-diagnostic-rendered-ansi: "JSON messages with diagnostics rendered in color"
    json-render-diagnostics: "JSON messages, diagnostics rendered by cargo"
}

const CARGO_ZIGBUILD_CRATE_TYPES = {
    bin: "Executable"
    lib: "Rust library"
    rlib: "Rust static library"
    dylib: "Rust dynamic library"
    cdylib: "C dynamic library"
    staticlib: "C static library"
    proc-macro: "Procedural macro"
}

const CARGO_ZIGBUILD_BUILTIN_PROFILES = {
    dev: "Unoptimized, with debug info (default)"
    release: "Optimized"
    test: "For tests"
    bench: "For benchmarks"
}

const CARGO_ZIGBUILD_GLIBC_VERSIONS = {
    "2.17": "CentOS 7, Amazon Linux 2"
    "2.24": "Debian 9"
    "2.27": "Ubuntu 18.04"
    "2.28": "RHEL 8, Debian 10"
    "2.31": "Ubuntu 20.04, Debian 11"
    "2.34": "RHEL 9, Amazon Linux 2023"
    "2.35": "Ubuntu 22.04"
    "2.36": "Debian 12"
    "2.39": "Ubuntu 24.04"
}

def cargo-zigbuild-quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The target triples rustc knows, and zig's `universal2-apple-darwin`.
@refresh once
def cargo-zigbuild-triples []: nothing -> table<value: string, description: string> {
    let installed = cargo-zigbuild-quietly { ^rustup target list --installed } | lines
    let special = [{value: universal2-apple-darwin, description: 'macOS fat binary, x86_64 and aarch64'}]
    let rustc = cargo-zigbuild-quietly { ^rustc --print target-list } | lines | each {|t|
        {value: $t, description: (if $t in $installed { 'installed' } else { '' })}
    }
    $special ++ $rustc | uniq-by value
}

# The packages, targets and features of the workspace, from `cargo metadata`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-zigbuild-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-zigbuild-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg = [{name: $p.name, kind: package, package: $p.name, description: $"package v($p.version)"}]
        let targets = $p.targets | each {|t|
            let k = $t.kind | first
            let kind = if $k in ['bin' 'example' 'test' 'bench'] { $k } else { 'lib' }
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) of ($p.name)"}
        }
        let feats = $p.features | transpose name enables | each {|f|
            {name: $f.name, kind: feature, package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg ++ $targets ++ $feats
    } | flatten
}

# The profiles of Cargo.toml and cargo's own.
@refresh --watch [Cargo.toml]
def cargo-zigbuild-profiles [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-empty) { 'Cargo.toml' } else { $manifest_path }
    let custom = if ($file | path exists) {
        try {
            open $file | get -o profile | default {} | transpose value cfg
            | each {|p| {value: $p.value, description: $"[profile.($p.value)]"} }
        } catch { [] }
    } else { [] }
    $custom ++ ($CARGO_ZIGBUILD_BUILTIN_PROFILES | transpose value description) | uniq-by value
}

# cargo's unstable `-Z` flags.
@refresh once
def cargo-zigbuild-unstable-flags []: nothing -> table<value: string, description: string> {
    let out = cargo-zigbuild-quietly { ^cargo -Z help }
    $out | lines | parse --regex '^\s+-Z (?<value>\S+)\s+(?<description>.*)$'
}

# The registries of the cargo configuration, and crates-io.
@refresh --watch [.cargo/config.toml]
def cargo-zigbuild-registries []: nothing -> table<value: string, description: string> {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let regs = [($home | path join config.toml) ('.cargo' | path join config.toml)]
    | where { path exists }
    | each {|f|
        try {
            open $f | get -o registries | default {} | transpose value cfg
            | each {|r| {value: $r.value, description: ($r.cfg.index? | default '')} }
        } catch { [] }
    } | flatten
    [{value: crates-io, description: 'crates.io'}] ++ $regs | uniq-by value
}

# --- Value syntaxes -------------------------------------------------------------------------------

# A target triple, with the glibc version to link against: `aarch64-unknown-linux-gnu.2.17`.
type cargo-zigbuild-target = [
    triple: string@cargo-zigbuild-triples
    ("." (glibc: string@$CARGO_ZIGBUILD_GLIBC_VERSIONS | glibc: string))?
]

# Features, separated by spaces or commas.
type cargo-zigbuild-feature-list = [
    feature: string@cargo-zigbuild-workspace.name(kind: feature)
    ((',' | ' ') feature: string@cargo-zigbuild-workspace.name(kind: feature))*
]

# Options of the test harness, after `--`.
type cargo-zigbuild-libtest-arg = (--nocapture
    | --show-output
    | --test-threads: int
    | --ignored
    | --include-ignored
    | --exact
    | --skip: string
    | --list
    | --quiet
    | --color: string@$CARGO_ZIGBUILD_COLORS
    | --format: string@[pretty terse json junit]
    | filter: string)

# Cargo options
export type cargo-zigbuild-cargo-flags = (
    --target?*: cargo-zigbuild-target  # Build for this target, with an optional glibc version
    --release(-r)  # Build with the release profile
    --profile: string@cargo-zigbuild-profiles  # Build with this profile
    --features(-F)*: cargo-zigbuild-feature-list  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Build as much as possible, past errors
    --timings[=]: list<string@[html json]>  # Write a report of the build's timings
    --message-format*: list<string@$CARGO_ZIGBUILD_MESSAGE_FORMATS>  # Format of the diagnostics
    --manifest-path: path  # Path to Cargo.toml
    --ignore-rust-version  # Ignore the packages' `rust-version`
    --unit-graph  # Print the unit graph as JSON (unstable)
    --quiet(-q)  # Print no cargo log messages
    --verbose(-v)*  # More output (-vv for build scripts' output)
    --color: string@$CARGO_ZIGBUILD_COLORS  # When to color the output
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    --offline  # Don't access the network
    --config*: string  # Override a configuration value (KEY=VALUE) or add a config file
    -Z*: string@cargo-zigbuild-unstable-flags  # Unstable (nightly) cargo flag
    --help(-h)  # Print help
)

# Package and target selection
export type cargo-zigbuild-selection = (
    --package(-p)?*: string@cargo-zigbuild-workspace.name(kind: package)  # Only this package
    --workspace  # All packages of the workspace
    --exclude*: string@cargo-zigbuild-workspace.name(kind: package)  # Leave out this package
    --lib  # Only the library
    --bin?*: string@cargo-zigbuild-workspace.name(kind: bin)  # Only this binary
    --bins  # All binaries
    --example?*: string@cargo-zigbuild-workspace.name(kind: example)  # Only this example
    --examples  # All examples
    --test?*: string@cargo-zigbuild-workspace.name(kind: test)  # Only this integration test
    --tests  # All targets with `test = true`
    --bench?*: string@cargo-zigbuild-workspace.name(kind: bench)  # Only this benchmark
    --benches  # All targets with `bench = true`
    --all-targets  # All targets
)

# --- cargo zigbuild -------------------------------------------------------------------------------

# Compile a package and its dependencies with zig as the linker.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo zigbuild" [
    ...cargo-zigbuild-selection
    ...cargo-zigbuild-cargo-flags
    --artifact-dir: directory  # Copy the final artifacts to this directory (unstable)
    --future-incompat-report  # Report future-incompatible code in dependencies
]

# --- cargo-zigbuild, run directly -----------------------------------------------------------------

# cargo's commands with zig as the linker.
export extern cargo-zigbuild [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Compile a package and its dependencies with zig as the linker.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo-zigbuild zigbuild(build b)" [
    ...cargo-zigbuild-selection
    ...cargo-zigbuild-cargo-flags
    --artifact-dir: directory  # Copy the final artifacts to this directory (unstable)
    --future-incompat-report  # Report future-incompatible code in dependencies
]

# Check a package and its dependencies for errors.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo-zigbuild check(c)" [
    ...cargo-zigbuild-selection
    ...cargo-zigbuild-cargo-flags
    --future-incompat-report  # Report future-incompatible code in dependencies
]

# Lint a package with Clippy.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo-zigbuild clippy" [
    ...cargo-zigbuild-selection
    ...cargo-zigbuild-cargo-flags
    --no-deps  # Lint only the selected packages, not their dependencies
    --fix  # Apply the lints' suggestions
    --allow-no-vcs  # Fix even without version control
    --allow-dirty  # Fix even with uncommitted changes
    --allow-staged  # Fix even with staged changes
    --
    ...clippy_args: string  # Options for clippy-driver
]

# Build a package's documentation.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo-zigbuild doc" [
    --package(-p)?*: string@cargo-zigbuild-workspace.name(kind: package)  # Only this package
    --workspace  # All packages of the workspace
    --exclude*: string@cargo-zigbuild-workspace.name(kind: package)  # Leave out this package
    --lib  # Only the library
    --bin?*: string@cargo-zigbuild-workspace.name(kind: bin)  # Only this binary
    --bins  # All binaries
    --example?*: string@cargo-zigbuild-workspace.name(kind: example)  # Only this example
    --examples  # All examples
    ...cargo-zigbuild-cargo-flags
    --open  # Open the docs in a browser
    --no-deps  # Don't document the dependencies
    --document-private-items  # Document private items
]

# Build and install a Rust binary.
@at-most-one [--verbose --quiet]
@at-most-one [--debug --profile]
@at-most-one [--git --path --registry --index]
export extern "cargo-zigbuild install" [
    ...crates: string  # Crates to install
    --version: string  # Version to install
    --git: string  # Install from this git repository
    --branch: string  # Branch of the git repository
    --tag: string  # Tag of the git repository
    --rev: string  # Commit of the git repository
    --path: directory  # Install from this local crate
    --list  # List the installed packages
    --force(-f)  # Overwrite installed crates or binaries
    --no-track  # Don't record the installation
    --debug  # Build with the dev profile
    --root: directory  # Install into this directory
    --index: string  # Registry index to install from
    --registry: string@cargo-zigbuild-registries  # Registry to install from
    --bin?*: string  # Only this binary
    --bins  # All binaries
    --example?*: string  # Only this example
    --examples  # All examples
    ...cargo-zigbuild-cargo-flags
]

# Compile a package, passing extra options to rustc.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo-zigbuild rustc" [
    ...cargo-zigbuild-selection
    ...cargo-zigbuild-cargo-flags
    --print: string  # Print compiler information instead of compiling
    --crate-type*: list<string@$CARGO_ZIGBUILD_CRATE_TYPES>  # Crate types to build
    --future-incompat-report  # Report future-incompatible code in dependencies
    --
    ...rustc_args: string  # Options for rustc
]

# Run a binary or example of the package.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--bin --example]
export extern "cargo-zigbuild run(r)" [
    --package(-p)?: string@cargo-zigbuild-workspace.name(kind: package)  # Package with the target to run
    --bin?: string@cargo-zigbuild-workspace.name(kind: bin)  # Binary to run
    --example?: string@cargo-zigbuild-workspace.name(kind: example)  # Example to run
    ...cargo-zigbuild-cargo-flags
    --
    ...args: string  # Arguments of the program
]

# Run the unit and integration tests of a package.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo-zigbuild test(t)" [
    testname?: string  # Only tests whose name contains this
    ...cargo-zigbuild-selection
    ...cargo-zigbuild-cargo-flags
    --doc  # Only the library's documentation tests
    --no-run  # Compile the tests without running them
    --no-fail-fast  # Run every test, whatever fails
    --future-incompat-report  # Report future-incompatible code in dependencies
    --
    ...harness_args: cargo-zigbuild-libtest-arg  # Options of the test harness
]
