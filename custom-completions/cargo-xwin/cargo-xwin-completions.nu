# Completions for cargo-xwin, which cross-compiles Rust crates for Windows MSVC targets with the
# Microsoft CRT and Windows SDK it downloads, in the completion language.
# Load with `use cargo-xwin-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_XWIN_COLORS = {
    auto: "Color when the output is a terminal (default)"
    always: "Always color the output"
    never: "Never color the output"
}

const CARGO_XWIN_MESSAGE_FORMATS = {
    human: "Human-readable diagnostics (default)"
    short: "Short human-readable diagnostics"
    json: "JSON messages on stdout"
    json-diagnostic-short: "JSON messages with short rendered diagnostics"
    json-diagnostic-rendered-ansi: "JSON messages with diagnostics rendered in color"
    json-render-diagnostics: "JSON messages, diagnostics rendered by cargo"
}

const CARGO_XWIN_COMPILERS = {
    clang-cl: "clang-cl with the downloaded CRT and SDK (default)"
    clang: "clang with windows-msvc-sysroot"
}

const CARGO_XWIN_ARCHS = {
    x86_64: "64-bit x86"
    aarch64: "64-bit ARM"
    x86: "32-bit x86"
    aarch: "32-bit ARM"
}

const CARGO_XWIN_VARIANTS = {
    desktop: "Desktop libraries (default)"
    onecore: "OneCore libraries"
    store: "Store (UWP) libraries"
    spectre: "Spectre-mitigated libraries"
}

const CARGO_XWIN_VERSIONS = {
    "16": "Visual Studio 2019"
    "17": "Visual Studio 2022"
}

const CARGO_XWIN_MSVC_TARGETS = {
    x86_64-pc-windows-msvc: "64-bit Windows"
    aarch64-pc-windows-msvc: "64-bit ARM Windows"
    i686-pc-windows-msvc: "32-bit Windows"
    arm64ec-pc-windows-msvc: "ARM64EC Windows"
    thumbv7a-pc-windows-msvc: "32-bit ARM Windows"
}

const CARGO_XWIN_CRATE_TYPES = {
    bin: "Executable"
    lib: "Rust library"
    rlib: "Rust static library"
    dylib: "Rust dynamic library"
    cdylib: "C dynamic library"
    staticlib: "C static library"
    proc-macro: "Procedural macro"
}

const CARGO_XWIN_BUILTIN_PROFILES = {
    dev: "Unoptimized, with debug info (default)"
    release: "Optimized"
    test: "For tests"
    bench: "For benchmarks"
}

def cargo-xwin-quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The Windows MSVC targets first, then every target rustc knows.
@refresh once
def cargo-xwin-targets []: nothing -> table<value: string, description: string> {
    let installed = cargo-xwin-quietly { ^rustup target list --installed } | lines
    let msvc = $CARGO_XWIN_MSVC_TARGETS | transpose value description | each {|t|
        {value: $t.value, description: (if $t.value in $installed { $"($t.description), installed" } else { $t.description })}
    }
    let others = cargo-xwin-quietly { ^rustc --print target-list } | lines | each {|t|
        {value: $t, description: (if $t in $installed { 'installed' } else { '' })}
    }
    $msvc ++ $others | uniq-by value
}

# The packages, targets and features of the workspace, from `cargo metadata`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-xwin-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-xwin-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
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
def cargo-xwin-profiles [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-empty) { 'Cargo.toml' } else { $manifest_path }
    let custom = if ($file | path exists) {
        try {
            open $file | get -o profile | default {} | transpose value cfg
            | each {|p| {value: $p.value, description: $"[profile.($p.value)]"} }
        } catch { [] }
    } else { [] }
    $custom ++ ($CARGO_XWIN_BUILTIN_PROFILES | transpose value description) | uniq-by value
}

# cargo's unstable `-Z` flags.
@refresh once
def cargo-xwin-unstable-flags []: nothing -> table<value: string, description: string> {
    cargo-xwin-quietly { ^cargo -Z help } | lines | parse --regex '^\s+-Z (?<value>\S+)\s+(?<description>.*)$'
}

# --- Value syntaxes -------------------------------------------------------------------------------

# A Visual Studio version: a major version, or `<major>.<minor>` such as `17.11`.
type cargo-xwin-ver = [major: string@$CARGO_XWIN_VERSIONS ("." minor: int)?]

# Features, separated by spaces or commas.
type cargo-xwin-feature-list = [
    feature: string@cargo-xwin-workspace.name(kind: feature)
    ((',' | ' ') feature: string@cargo-xwin-workspace.name(kind: feature))*
]

# Options of the test harness, after `--`.
type cargo-xwin-libtest-arg = (--nocapture
    | --show-output
    | --test-threads: int
    | --ignored
    | --include-ignored
    | --exact
    | --skip: string
    | --list
    | --quiet
    | --color: string@$CARGO_XWIN_COLORS
    | --format: string@[pretty terse json junit]
    | filter: string)

# The CRT and SDK to use
export type cargo-xwin-sdk-flags = (
    --cross-compiler: string@$CARGO_XWIN_COMPILERS  # Compiler to build C code with
    --xwin-arch*: list<string@$CARGO_XWIN_ARCHS>  # Architectures of the CRT and SDK to download
    --xwin-variant*: list<string@$CARGO_XWIN_VARIANTS>  # Variants of the CRT and SDK to download
    --xwin-version: cargo-xwin-ver  # Visual Studio version of the CRT and SDK
    --xwin-sdk-version: string  # Windows SDK version, as 10.0.22621
    --xwin-crt-version: string  # CRT version, as 14.40.17.10
    --xwin-cache-dir: directory  # Directory of the downloaded CRT and SDK
    --xwin-include-atl  # Include the Active Template Library
    --xwin-include-debug-libs  # Include the debug libraries
    --xwin-include-debug-symbols  # Include the debug symbols (PDBs)
)

# Cargo options
export type cargo-xwin-cargo-flags = (
    --target?*: string@cargo-xwin-targets  # Build for this target
    --release(-r)  # Build with the release profile
    --profile: string@cargo-xwin-profiles  # Build with this profile
    --features(-F)*: cargo-xwin-feature-list  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Build as much as possible, past errors
    --timings[=]: list<string@[html json]>  # Write a report of the build's timings
    --message-format*: list<string@$CARGO_XWIN_MESSAGE_FORMATS>  # Format of the diagnostics
    --manifest-path: path  # Path to Cargo.toml
    --ignore-rust-version  # Ignore the packages' `rust-version`
    --unit-graph  # Print the unit graph as JSON (unstable)
    --quiet(-q)  # Print no cargo log messages
    --verbose(-v)*  # More output (-vv for build scripts' output)
    --color: string@$CARGO_XWIN_COLORS  # When to color the output
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    --offline  # Don't access the network
    --config*: string  # Override a configuration value (KEY=VALUE) or add a config file
    -Z*: string@cargo-xwin-unstable-flags  # Unstable (nightly) cargo flag
    --help(-h)  # Print help
    ...cargo-xwin-sdk-flags
)

# Package and target selection
export type cargo-xwin-selection = (
    --package(-p)?*: string@cargo-xwin-workspace.name(kind: package)  # Only this package
    --workspace  # All packages of the workspace
    --exclude*: string@cargo-xwin-workspace.name(kind: package)  # Leave out this package
    --lib  # Only the library
    --bin?*: string@cargo-xwin-workspace.name(kind: bin)  # Only this binary
    --bins  # All binaries
    --example?*: string@cargo-xwin-workspace.name(kind: example)  # Only this example
    --examples  # All examples
    --test?*: string@cargo-xwin-workspace.name(kind: test)  # Only this integration test
    --tests  # All targets with `test = true`
    --bench?*: string@cargo-xwin-workspace.name(kind: bench)  # Only this benchmark
    --benches  # All targets with `bench = true`
    --all-targets  # All targets
)

# --- cargo xwin -----------------------------------------------------------------------------------

# cargo's commands for Windows MSVC targets.
export extern "cargo xwin" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Compile a package and its dependencies for Windows.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo xwin build(b)" [
    ...cargo-xwin-selection
    ...cargo-xwin-cargo-flags
    --artifact-dir: directory  # Copy the final artifacts to this directory (unstable)
    --future-incompat-report  # Report future-incompatible code in dependencies
]

# Check a package and its dependencies for errors.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo xwin check(c)" [
    ...cargo-xwin-selection
    ...cargo-xwin-cargo-flags
    --future-incompat-report  # Report future-incompatible code in dependencies
]

# Lint a package with Clippy.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo xwin clippy" [
    ...cargo-xwin-selection
    ...cargo-xwin-cargo-flags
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
export extern "cargo xwin doc" [
    --package(-p)?*: string@cargo-xwin-workspace.name(kind: package)  # Only this package
    --workspace  # All packages of the workspace
    --exclude*: string@cargo-xwin-workspace.name(kind: package)  # Leave out this package
    --lib  # Only the library
    --bin?*: string@cargo-xwin-workspace.name(kind: bin)  # Only this binary
    --bins  # All binaries
    --example?*: string@cargo-xwin-workspace.name(kind: example)  # Only this example
    --examples  # All examples
    ...cargo-xwin-cargo-flags
    --open  # Open the docs in a browser
    --no-deps  # Don't document the dependencies
    --document-private-items  # Document private items
]

# Print the environment variables that cross-compiling for Windows needs.
export extern "cargo xwin env" [
    ...cargo-xwin-cargo-flags
]

# Compile a package, passing extra options to rustc.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo xwin rustc" [
    ...cargo-xwin-selection
    ...cargo-xwin-cargo-flags
    --print: string  # Print compiler information instead of compiling
    --crate-type*: list<string@$CARGO_XWIN_CRATE_TYPES>  # Crate types to build
    --future-incompat-report  # Report future-incompatible code in dependencies
    --
    ...rustc_args: string  # Options for rustc
]

# Run a binary or example of the package (with Wine, as configured).
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--bin --example]
export extern "cargo xwin run(r)" [
    --package(-p)?: string@cargo-xwin-workspace.name(kind: package)  # Package with the target to run
    --bin?: string@cargo-xwin-workspace.name(kind: bin)  # Binary to run
    --example?: string@cargo-xwin-workspace.name(kind: example)  # Example to run
    ...cargo-xwin-cargo-flags
    --
    ...args: string  # Arguments of the program
]

# Run the unit and integration tests of a package (with Wine, as configured).
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo xwin test(t)" [
    testname?: string  # Only tests whose name contains this
    ...cargo-xwin-selection
    ...cargo-xwin-cargo-flags
    --doc  # Only the library's documentation tests
    --no-run  # Compile the tests without running them
    --no-fail-fast  # Run every test, whatever fails
    --future-incompat-report  # Report future-incompatible code in dependencies
    --
    ...harness_args: cargo-xwin-libtest-arg  # Options of the test harness
]

# Download what a compiler needs ahead of a build.
export extern "cargo xwin cache" [
    --help(-h)  # Print help
]

# Download the CRT and Windows SDK for clang-cl.
export extern "cargo xwin cache xwin" [
    ...cargo-xwin-sdk-flags
    --help(-h)  # Print help
]

# Download windows-msvc-sysroot for clang.
export extern "cargo xwin cache windows-msvc-sysroot" [
    --help(-h)  # Print help
]
