# Completions for cargo-c, which builds and installs C libraries, headers and pkg-config files from
# Rust crates (`cargo capi`, and the older `cargo cbuild`, `cinstall` and `ctest`), in the completion
# language. Load with `use cargo-c-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_C_LIBRARY_TYPES = {
    cdylib: "C-compatible dynamic shared library (.so / .dylib / .dll)"
    staticlib: "C-compatible static archive (.a / .lib)"
}

const CARGO_C_COLORS = {
    auto: "Color output when attached to a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Disable colored output"
}

const CARGO_C_MESSAGE_FORMATS = {
    human: "Human-readable diagnostics (default)"
    short: "Concise one-line human-readable diagnostics"
    json: "Machine-readable JSON messages on stdout"
    "json-diagnostic-short": "JSON messages with short rendered diagnostics"
    "json-diagnostic-rendered-ansi": "JSON messages with ANSI-colored diagnostics"
    "json-render-diagnostics": "JSON artifacts with Cargo-rendered diagnostics"
}

const CARGO_C_BUILTIN_PROFILES = {
    dev: "Unoptimized debug profile (default for cbuild/ctest)"
    release: "Optimized release profile (default for cinstall)"
    test: "Test compilation profile"
    bench: "Benchmark compilation profile"
}

def cargo-c-quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# Workspace packages, targets, and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-c-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-c-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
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
def cargo-c-profiles [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-empty) { 'Cargo.toml' } else { $manifest_path }
    let custom = if ($file | path exists) {
        try {
            open $file | get -o profile | default {} | transpose value cfg
            | each {|p| {value: $p.value, description: $"[profile.($p.value)] in ($file)"} }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_C_BUILTIN_PROFILES | transpose value description
    ($custom ++ $builtins) | uniq-by value
}

# Target triples known to rustc.
@refresh once
def cargo-c-targets []: nothing -> table<value: string, description: string> {
    let installed = cargo-c-quietly { ^rustup target list --installed } | lines
    cargo-c-quietly { ^rustc --print target-list } | lines | each {|t|
        {value: $t, description: (if $t in $installed { 'installed' } else { '' })}
    }
}

# Unstable Cargo `-Z` flags.
@refresh once
def cargo-c-unstable-flags []: nothing -> table<value: string, description: string> {
    let out = cargo-c-quietly { ^cargo -Z help }
    $out | lines | parse --regex '^\s+-Z (?<value>\S+)\s+(?<description>.*)$'
}

# --- Value syntaxes -------------------------------------------------------------------------------

# Features, separated by spaces or commas.
type cargo-c-feature-list = [
    feature: string@cargo-c-workspace.name(kind: feature)
    ((',' | ' ') feature: string@cargo-c-workspace.name(kind: feature))*
]

# Test harness arguments after `--`.
type cargo-c-libtest-arg = (--nocapture
    | --show-output
    | --test-threads: int
    | --ignored
    | --include-ignored
    | --exact
    | --skip: string
    | --list
    | --quiet
    | --color: string@$CARGO_C_COLORS
    | filter: string)

# Installation layout and C linking options
export type cargo-c-layout-flags = (
    --destdir: directory  # Staging root directory prepended to installation paths (`DESTDIR`)
    --prefix: directory  # Installation prefix directory (default: `/usr/local`)
    --libdir: directory  # Directory for installing generated C libraries (default: `lib`)
    --includedir: directory  # Directory for installing generated `.h` C headers (default: `include`)
    --bindir: directory  # Directory for installing generated executables (default: `bin`)
    --pkgconfigdir: directory  # Directory for installing pkg-config `.pc` files (default: `{libdir}/pkgconfig`)
    --datarootdir: directory  # Directory for installing read-only shared data (default: `share`)
    --datadir: directory  # Directory for installing application-specific read-only data
    --library-type*: string@$CARGO_C_LIBRARY_TYPES  # Build only this C library kind (`cdylib` or `staticlib`)
    --crt-static  # Statically embed the C runtime into the built library
    --meson-paths  # Use Linux/Meson library naming conventions on Windows
    --dlltool: path  # Path to `dlltool` executable for `windows-gnu` targets (deprecated)
)

# Cargo options
export type cargo-c-cargo-flags = (
    --package(-p)?*: string@cargo-c-workspace.name(kind: package)  # Workspace package(s) to process
    --workspace  # Process all packages in the workspace
    --exclude*: string@cargo-c-workspace.name(kind: package)  # Exclude package(s) from workspace operation
    --lib  # Build only the package's library
    --bin?*: string@cargo-c-workspace.name(kind: bin)  # Build only the specified binary
    --bins  # Build all binaries
    --example?*: string@cargo-c-workspace.name(kind: example)  # Build only the specified example
    --examples  # Build all examples
    --test?*: string@cargo-c-workspace.name(kind: test)  # Build only the specified test target
    --tests  # Build all test targets
    --bench?*: string@cargo-c-workspace.name(kind: bench)  # Build only the specified bench target
    --benches  # Build all bench targets
    --all-targets  # Build all targets
    --features(-F)*: cargo-c-feature-list  # Space- or comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build optimized artifacts with the release profile
    --profile: string@cargo-c-profiles  # Build artifacts with the specified Cargo profile
    --target*: string@cargo-c-targets  # Target triple(s) to compile for
    --target-dir: directory  # Directory for generated build artifacts
    --manifest-path: path  # Path to Cargo.toml
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Do not abort build on the first error
    --message-format*: list<string@$CARGO_C_MESSAGE_FORMATS>  # Diagnostic output format
    --verbose(-v)*  # Use verbose output (-vv for build.rs output)
    --quiet(-q)  # Do not print Cargo log messages
    --color: string@$CARGO_C_COLORS  # Control colored output
    --frozen  # Require Cargo.lock and cache to be up to date
    --locked  # Require Cargo.lock to remain unchanged
    --offline  # Run without accessing the network
    --config*: string  # Override a Cargo configuration value (KEY=VALUE or path)
    -Z*: string@cargo-c-unstable-flags  # Unstable nightly Cargo flag
    --help(-h)  # Print help
)

# --- cargo cbuild / cinstall / ctest --------------------------------------------------------------

# Build C-ABI shared/static libraries, `cbindgen` `.h` headers, and pkg-config `.pc` files.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo cbuild" [
    ...cargo-c-layout-flags
    ...cargo-c-cargo-flags
]

# Build and install C-ABI libraries, headers, and pkg-config `.pc` files into `--destdir` / `--prefix`.
@at-most-one [--verbose --quiet]
@at-most-one [--debug --release --profile]
export extern "cargo cinstall" [
    --debug  # Build with the debug (`dev`) profile instead of `release`
    --path: path  # Alias for `--manifest-path`
    ...cargo-c-layout-flags
    ...cargo-c-cargo-flags
]

# Build and test the crate's C-ABI library and test suite.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo ctest" [
    testname?: string  # Only run tests containing this string in their names
    --no-run  # Compile tests without running them
    --no-fail-fast  # Run all tests regardless of failure
    ...cargo-c-layout-flags
    ...cargo-c-cargo-flags
    --
    ...args: cargo-c-libtest-arg  # Arguments forwarded to the test binary
]

# --- cargo capi -----------------------------------------------------------------------------------

# Build, test, or install the crate C-API.
export extern "cargo capi" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Build the crate C-API libraries, C headers, and `.pc` files.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo capi build" [
    ...cargo-c-layout-flags
    ...cargo-c-cargo-flags
]

# Build and install the crate C-API libraries, C headers, and `.pc` files.
@at-most-one [--verbose --quiet]
@at-most-one [--debug --release --profile]
export extern "cargo capi install" [
    --debug  # Build with the debug (`dev`) profile instead of `release`
    --path: path  # Alias for `--manifest-path`
    ...cargo-c-layout-flags
    ...cargo-c-cargo-flags
]

# Build and test the crate C-API.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
export extern "cargo capi test" [
    testname?: string  # Only run tests containing this string in their names
    --no-run  # Compile tests without running them
    --no-fail-fast  # Run all tests regardless of failure
    ...cargo-c-layout-flags
    ...cargo-c-cargo-flags
    --
    ...args: cargo-c-libtest-arg  # Arguments forwarded to the test binary
]
