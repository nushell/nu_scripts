# Completions for cargo-auditable, which runs a cargo command and embeds the dependency list in the
# binaries it builds, in the completion language. Load with `use cargo-auditable-completions.nu *`.

# --- Sources -------------------------------------------------------------------

const CARGO_AUDITABLE_COLORS = {
    auto: "Color output automatically when connected to a terminal"
    always: "Always emit ANSI color escapes"
    never: "Disable colored output"
}

const CARGO_AUDITABLE_MSG_FORMATS = {
    human: "Human-readable compiler diagnostics"
    short: "Concise single-line compiler diagnostics"
    json: "Machine-readable JSON diagnostics"
    json-diagnostic-short: "JSON diagnostics with short rendered messages"
    json-diagnostic-rendered-ansi: "JSON diagnostics with ANSI-colored rendered text"
    json-render-diagnostics: "Emit JSON artifacts while Cargo renders diagnostics"
}

# A `--config` override (`KEY=VALUE` TOML assignment or path to an extra config TOML file).
type cargo-auditable-config = [key: string "=" value: string] | path

# A `crate[@version]` specifier for `cargo auditable install`.
type cargo-auditable-crate-spec = [crate: string ("@" version: string)?]

# --- Workspace & Toolchain Providers --------------------------------------------------------------

# Read the workspace or local `Cargo.toml` manifest safely.
def cargo-auditable-manifest [manifest_path?: string]: nothing -> record {
    let file = if ($manifest_path | is-not-empty) { $manifest_path } else { "Cargo.toml" }
    try { open $file | default {} } catch { {} }
}

# Workspace packages, binaries, examples, integration tests, benches, and features from `Cargo.toml`.
def cargo-auditable-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, description: string> {
    let root = cargo-auditable-manifest $manifest_path
    mut rows = []

    let pkg_name = $root | get -o package.name | default ""
    if $pkg_name != "" {
        $rows = ($rows | append {name: $pkg_name, kind: "package", description: "Root Cargo package"})
    }

    for member in ($root | get -o workspace.members | default []) {
        let matches = try { glob $"($member)/Cargo.toml" } catch { [] }
        for mf in $matches {
            let mdoc = try { open $mf | default {} } catch { {} }
            let mname = $mdoc | get -o package.name | default ""
            if $mname != "" {
                $rows = ($rows | append {name: $mname, kind: "package", description: $"Workspace member (($mf | path dirname))"})
            }
        }
    }

    for b in ($root | get -o bin | default []) {
        if ($b.name? | is-not-empty) {
            $rows = ($rows | append {name: $b.name, kind: "bin", description: "Binary target in Cargo.toml"})
        }
    }
    if ($pkg_name != "") and ("src/main.rs" | path exists) {
        $rows = ($rows | append {name: $pkg_name, kind: "bin", description: "Default binary target (src/main.rs)"})
    }
    for f in (try { glob "src/bin/*.rs" } catch { [] }) {
        $rows = ($rows | append {name: ($f | path parse | get stem), kind: "bin", description: "Binary target in src/bin/"})
    }

    for ex in ($root | get -o example | default []) {
        if ($ex.name? | is-not-empty) {
            $rows = ($rows | append {name: $ex.name, kind: "example", description: "Example target in Cargo.toml"})
        }
    }
    for f in (try { glob "examples/*.rs" } catch { [] }) {
        $rows = ($rows | append {name: ($f | path parse | get stem), kind: "example", description: "Example target in examples/"})
    }

    for t in ($root | get -o test | default []) {
        if ($t.name? | is-not-empty) {
            $rows = ($rows | append {name: $t.name, kind: "test", description: "Integration test in Cargo.toml"})
        }
    }
    for f in (try { glob "tests/*.rs" } catch { [] }) {
        $rows = ($rows | append {name: ($f | path parse | get stem), kind: "test", description: "Integration test in tests/"})
    }

    for bn in ($root | get -o bench | default []) {
        if ($bn.name? | is-not-empty) {
            $rows = ($rows | append {name: $bn.name, kind: "bench", description: "Benchmark target in Cargo.toml"})
        }
    }

    for feat in ($root | get -o features | default {} | columns) {
        $rows = ($rows | append {name: $feat, kind: "feature", description: "Crate feature in [features]"})
    }

    $rows | uniq-by name kind
}

# Built-in Cargo profiles plus custom `[profile.<name>]` sections in `Cargo.toml`.
def cargo-auditable-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let builtins = [
        {value: "dev", description: "Unoptimized debug profile (default)"}
        {value: "release", description: "Optimized release profile"}
        {value: "test", description: "Profile used by cargo test"}
        {value: "bench", description: "Profile used by cargo bench"}
    ]
    let custom = cargo-auditable-manifest $manifest_path
        | get -o profile | default {} | columns
        | where {|p| $p not-in ["dev" "release" "test" "bench"] }
        | each {|p| {value: $p, description: $"Custom [profile.($p)] in Cargo.toml"} }
    $builtins | append $custom
}

# Installed rustup/rustc compilation target triples, with common fallback targets.
@refresh once
def cargo-auditable-triples []: nothing -> table<value: string, description: string> {
    let common = [
        {value: "x86_64-unknown-linux-gnu", description: "64-bit Linux (glibc)"}
        {value: "x86_64-unknown-linux-musl", description: "64-bit Linux (static musl)"}
        {value: "aarch64-unknown-linux-gnu", description: "ARM64 Linux (glibc)"}
        {value: "aarch64-unknown-linux-musl", description: "ARM64 Linux (static musl)"}
        {value: "aarch64-apple-darwin", description: "Apple Silicon macOS"}
        {value: "x86_64-apple-darwin", description: "Intel macOS"}
        {value: "x86_64-pc-windows-msvc", description: "64-bit Windows (MSVC)"}
        {value: "aarch64-pc-windows-msvc", description: "ARM64 Windows (MSVC)"}
    ]
    let live = try {
        ^rustc --print target-list | lines | str trim | where ($it != "")
        | each {|t| {value: $t, description: "Target triple supported by rustc"} }
    } catch { [] }
    $common | append $live | uniq-by value
}

# --- Shared Option Spreads ------------------------------------------------------------------------

# cargo's global options
export type cargo-auditable-global-flags = (
    --verbose(-v)*  # Use verbose Cargo output (-vv very verbose)
    --quiet(-q)  # Do not print Cargo log messages
    --color: string@$CARGO_AUDITABLE_COLORS  # Control ANSI colored output
    --config*: cargo-auditable-config  # Override a Cargo configuration value (KEY=VALUE or path)
    -Z*: string  # Enable nightly-only Cargo unstable flags
    --locked  # Require Cargo.lock to remain unchanged
    --offline  # Run without accessing the network
    --frozen  # Equivalent to specifying both --locked and --offline
    --help(-h)  # Print help information
)

# Package and feature selection
export type cargo-auditable-feature-flags = (
    --package(-p)*: string@cargo-auditable-workspace.name(kind: package)  # Package(s) to build
    --workspace(--all)                                                # Operate on all packages in the workspace
    --exclude*: string@cargo-auditable-workspace.name(kind: package)  # Exclude specific packages from the workspace build
    --features(-F)*: list<string@cargo-auditable-workspace.name(kind: feature)>  # Space- or comma-separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
)

# Target selection and compilation options
export type cargo-auditable-compile-flags = (
    --lib  # Build only this package's library
    --bins  # Build all binary targets
    --bin?*: string@cargo-auditable-workspace.name(kind: bin)  # Build only the specified binary target
    --examples  # Build all example targets
    --example?*: string@cargo-auditable-workspace.name(kind: example)  # Build only the specified example target
    --tests  # Build all test targets
    --test?*: string@cargo-auditable-workspace.name(kind: test)  # Build only the specified integration test target
    --benches  # Build all benchmark targets
    --bench?*: string@cargo-auditable-workspace.name(kind: bench)  # Build only the specified benchmark target
    --all-targets  # Build all targets
    --release(-r)  # Build artifacts in release mode, with optimizations
    --profile: string@cargo-auditable-profiles.value  # Build artifacts with the specified Cargo profile
    --jobs(-j): int  # Number of parallel jobs, defaults to # of CPUs
    --keep-going  # Do not abort the build as soon as there is an error
    --target?*: string@cargo-auditable-triples.value  # Build for the target triple
    --target-dir: directory  # Directory for all generated artifacts
    --manifest-path: path  # Path to Cargo.toml
    --ignore-rust-version  # Ignore `rust-version` specification in packages
    --message-format*: string@$CARGO_AUDITABLE_MSG_FORMATS  # Error format for compiler messages
    --unit-graph  # Output build graph in JSON (unstable)
    --timings?: list<string@[html json]>  # Emit compilation timing report
)

# --- cargo auditable -----------------------------------------------------------------------------

# Wrap Cargo commands to embed compressed `.dep-v0` dependency audit lists in compiled Rust binaries.
@global [--verbose --quiet --color --config -Z --locked --offline --frozen]
@at-most-one [--quiet --verbose]
export extern "cargo auditable" [
    -C: directory@cwd  # Change to directory before invoking Cargo
    --version(-V)  # Print version information
    --list  # List installed Cargo subcommands
    ...cargo-auditable-global-flags
]

# Compile local packages with embedded `.dep-v0` audit metadata.
@at-most-one [--release --profile]
export extern "cargo auditable build(b)" [
    --artifact-dir: directory  # Copy final artifacts to this directory (unstable)
    --build-plan  # Output the build plan in JSON (unstable)
    --future-incompat-report  # Outputs a future incompatibility report at the end of the build
    ...cargo-auditable-feature-flags
    ...cargo-auditable-compile-flags
    ...cargo-auditable-global-flags
]

# Check a local package and all of its dependencies for errors under the auditable wrapper.
@at-most-one [--release --profile]
export extern "cargo auditable check(c)" [
    --future-incompat-report  # Outputs a future incompatibility report
    ...cargo-auditable-feature-flags
    ...cargo-auditable-compile-flags
    ...cargo-auditable-global-flags
]

# Run a binary or example of the local package built with embedded `.dep-v0` audit metadata.
@at-most-one [--release --profile]
@at-most-one [--bin --example]
export extern "cargo auditable run(r)" [
    --bin?: string@cargo-auditable-workspace.name(kind: bin)  # Name of the bin target to run
    --example?: string@cargo-auditable-workspace.name(kind: example)  # Name of the example target to run
    --package(-p)?: string@cargo-auditable-workspace.name(kind: package)  # Package with the target to run
    --release(-r)  # Build artifacts in release mode, with optimizations
    --profile: string@cargo-auditable-profiles.value  # Build artifacts with the specified Cargo profile
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Do not abort the build on first error
    --target?: string@cargo-auditable-triples.value  # Build for the target triple
    --target-dir: directory  # Directory for all generated artifacts
    --manifest-path: path  # Path to Cargo.toml
    --ignore-rust-version  # Ignore `rust-version` specification in packages
    --message-format*: string@$CARGO_AUDITABLE_MSG_FORMATS  # Error format for compiler messages
    --features(-F)*: list<string@cargo-auditable-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    ...cargo-auditable-global-flags
    --
    ...args: string  # Arguments passed to the executed binary
]

# Execute unit and integration tests built with embedded `.dep-v0` audit metadata.
@at-most-one [--release --profile]
export extern "cargo auditable test(t)" [
    testname?: string  # Only run tests containing this string in their names
    --doc  # Test only this library's documentation
    --no-run  # Compile, but don't run tests
    --no-fail-fast  # Run all tests regardless of failure
    --future-incompat-report  # Outputs a future incompatibility report
    ...cargo-auditable-feature-flags
    ...cargo-auditable-compile-flags
    ...cargo-auditable-global-flags
    --
    ...test_args: string  # Arguments passed to the test harness binary
]

# Execute benchmarks built with embedded `.dep-v0` audit metadata.
@at-most-one [--release --profile]
export extern "cargo auditable bench" [
    benchname?: string  # Only run benchmarks containing this string in their names
    --no-run  # Compile, but don't run benchmarks
    --no-fail-fast  # Run all benchmarks regardless of failure
    ...cargo-auditable-feature-flags
    ...cargo-auditable-compile-flags
    ...cargo-auditable-global-flags
    --
    ...bench_args: string  # Arguments passed to the benchmark harness
]

# Compile a package with embedded `.dep-v0` audit metadata and pass extra options to `rustc`.
@at-most-one [--release --profile]
export extern "cargo auditable rustc" [
    --print: string  # Output compiler information without compiling
    --crate-type*: string@[bin lib rlib dylib cdylib staticlib proc-macro]  # Comma-separated list of types of crates for the compiler to emit
    --future-incompat-report  # Outputs a future incompatibility report
    ...cargo-auditable-feature-flags
    ...cargo-auditable-compile-flags
    ...cargo-auditable-global-flags
    --
    ...rustc_args: string  # Extra flags passed to rustc
]

# Check a package with Clippy under the `cargo auditable` wrapper.
@at-most-one [--release --profile]
export extern "cargo auditable clippy" [
    --no-deps  # Run Clippy only on the given crate, without linting dependencies
    --fix  # Automatically apply lint suggestions
    --allow-dirty  # Fix code even if the working directory has changes
    --allow-staged  # Fix code even if the working directory has staged changes
    ...cargo-auditable-feature-flags
    ...cargo-auditable-compile-flags
    ...cargo-auditable-global-flags
    --
    ...clippy_args: string  # Extra lint flags (-W/-D/-A) passed to clippy-driver
]

# Install a Rust binary crate with embedded `.dep-v0` dependency audit metadata.
@at-most-one [--git --path]
@requires [--branch --tag --rev] [--git]
export extern "cargo auditable install" [
    ...crate: cargo-auditable-crate-spec  # Crate(s) to install (`crate` or `crate@version`)
    --version: string  # Specify a version to install
    --git: string  # Git URL to install the specified crate from
    --branch: string  # Branch to use when installing from git
    --tag: string  # Tag to use when installing from git
    --rev: string  # Specific commit to use when installing from git
    --path: directory  # Filesystem path to local crate to install
    --list  # List all installed packages and their versions
    --jobs(-j): int  # Number of parallel jobs
    --force(-f)  # Force overwriting existing crates or binaries
    --no-track  # Do not save tracking information
    --features(-F)*: list<string@cargo-auditable-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --profile: string@cargo-auditable-profiles.value  # Install artifacts with the specified Cargo profile
    --debug  # Build in debug mode (with the `dev` profile) instead of release
    --bin?*: string  # Install only this binary
    --bins  # Install all binaries
    --example?*: string  # Install only this example
    --examples  # Install all examples
    --target?: string@cargo-auditable-triples.value  # Build for the target triple
    --target-dir: directory  # Directory for all generated artifacts
    --root: directory  # Directory to install packages into
    --index: string  # Registry index URL to install from
    --registry: string  # Registry to use
    --ignore-rust-version  # Ignore `rust-version` specification in packages
    --message-format*: string@$CARGO_AUDITABLE_MSG_FORMATS  # Error format for compiler messages
    --timings?: list<string@[html json]>  # Emit compilation timing report
    ...cargo-auditable-global-flags
]

# Assemble the local package into a distributable `.crate` archive under `cargo auditable`.
export extern "cargo auditable package" [
    --list(-l)  # Print files included in a package without making one
    --no-verify  # Don't verify the contents by building them
    --no-metadata  # Ignore warnings about a lack of human-usable metadata
    --allow-dirty  # Allow dirty working directories to be packaged
    --exclude-lockfile  # Do not include Cargo.lock in the packaged `.crate`
    --target?: string@cargo-auditable-triples.value  # Build for the target triple
    --target-dir: directory  # Directory for all generated artifacts
    --package(-p)*: string@cargo-auditable-workspace.name(kind: package)  # Package(s) to assemble
    --workspace  # Assemble all packages in the workspace
    --exclude*: string@cargo-auditable-workspace.name(kind: package)  # Don't assemble specified packages
    --features(-F)*: list<string@cargo-auditable-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --manifest-path: path  # Path to Cargo.toml
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Do not abort the build on first error
    ...cargo-auditable-global-flags
]

# Upload a package to a registry under `cargo auditable`.
export extern "cargo auditable publish" [
    --dry-run  # Perform all checks without uploading
    --no-verify  # Don't verify the contents by building them
    --allow-dirty  # Allow dirty working directories to be packaged
    --token: string  # Token to use when uploading
    --index: string  # Registry index URL to upload the package to
    --registry: string  # Registry to upload the package to
    --target?: string@cargo-auditable-triples.value  # Build for the target triple
    --target-dir: directory  # Directory for all generated artifacts
    --package(-p)*: string@cargo-auditable-workspace.name(kind: package)  # Package(s) to publish
    --workspace  # Publish all packages in the workspace
    --exclude*: string@cargo-auditable-workspace.name(kind: package)  # Don't publish specified packages
    --features(-F)*: list<string@cargo-auditable-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --manifest-path: path  # Path to Cargo.toml
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Do not abort the build on first error
    ...cargo-auditable-global-flags
]
