# Completions for cargo-ndk, which builds Rust crates for Android with the NDK, in the completion
# language. Load with `use cargo-ndk-completions.nu *`.
#
# cargo-ndk's own options come before the cargo command, as in
# `cargo ndk -t arm64-v8a -o jniLibs build --release`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_NDK_TARGETS = {
    "arm64-v8a": "64-bit ARMv8-A Android ABI (aarch64-linux-android)"
    "armeabi-v7a": "32-bit ARMv7-A Android ABI (armv7-linux-androideabi)"
    x86_64: "64-bit x86-64 Android ABI (x86_64-linux-android)"
    x86: "32-bit x86 Android ABI (i686-linux-android)"
    "aarch64-linux-android": "Rust triple for arm64-v8a"
    "armv7-linux-androideabi": "Rust triple for armeabi-v7a"
    "x86_64-linux-android": "Rust triple for x86_64"
    "i686-linux-android": "Rust triple for x86"
}

const CARGO_NDK_PLATFORMS = {
    "21": "Android 5.0 (default)"
    "22": "Android 5.1 (Lollipop MR1)"
    "23": "Android 6.0 (Marshmallow)"
    "24": "Android 7.0 (Nougat)"
    "25": "Android 7.1 (Nougat MR1)"
    "26": "Android 8.0 (Oreo)"
    "27": "Android 8.1 (Oreo MR1)"
    "28": "Android 9 (Pie)"
    "29": "Android 10 (Q)"
    "30": "Android 11 (R)"
    "31": "Android 12 (S)"
    "32": "Android 12L (S_V2)"
    "33": "Android 13 (Tiramisu)"
    "34": "Android 14 (UpsideDownCake)"
    "35": "Android 15 (VanillaIceCream)"
    "36": "Android 16 (Baklava)"
}

const CARGO_NDK_COLORS = {
    auto: "Color output when attached to a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Disable colored output"
}

const CARGO_NDK_BUILTIN_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized release profile"
    test: "Test compilation profile"
    bench: "Benchmark compilation profile"
}

def cargo-ndk-quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# Workspace packages, targets, and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-ndk-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-ndk-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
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
def cargo-ndk-profiles [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-empty) { 'Cargo.toml' } else { $manifest_path }
    let custom = if ($file | path exists) {
        try {
            open $file | get -o profile | default {} | transpose value cfg
            | each {|p| {value: $p.value, description: $"[profile.($p.value)] in ($file)"} }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_NDK_BUILTIN_PROFILES | transpose value description
    ($custom ++ $builtins) | uniq-by value
}

# Features, separated by spaces or commas.
type cargo-ndk-feature-list = [
    feature: string@cargo-ndk-workspace.name(kind: feature)
    ((',' | ' ') feature: string@cargo-ndk-workspace.name(kind: feature))*
]

# Cargo options
export type cargo-ndk-cargo-flags = (
    --package(-p)?*: string@cargo-ndk-workspace.name(kind: package)  # Workspace package(s) to compile
    --workspace  # Compile all members of the workspace
    --exclude*: string@cargo-ndk-workspace.name(kind: package)  # Exclude package(s) from workspace build
    --lib  # Build only the package's library (`cdylib`)
    --bin?*: string@cargo-ndk-workspace.name(kind: bin)  # Build only the specified binary
    --bins  # Build all binaries
    --example?*: string@cargo-ndk-workspace.name(kind: example)  # Build only the specified example
    --examples  # Build all examples
    --test?*: string@cargo-ndk-workspace.name(kind: test)  # Build only the specified integration test
    --tests  # Build all test targets
    --bench?*: string@cargo-ndk-workspace.name(kind: bench)  # Build only the specified benchmark
    --benches  # Build all benchmark targets
    --all-targets  # Build all targets
    --features(-F)*: cargo-ndk-feature-list  # Space- or comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build optimized artifacts with the release profile
    --profile: string@cargo-ndk-profiles  # Build with the specified Cargo profile
    --target-dir: directory  # Directory for generated build artifacts
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Continue building as many crates as possible on error
    --locked  # Require Cargo.lock to remain unchanged
    --frozen  # Require Cargo.lock and cache to be up to date
    --offline  # Run without accessing the network
    --config*: string  # Override a Cargo configuration value (KEY=VALUE or path)
)

# --- cargo ndk ------------------------------------------------------------------------------------

# Build a Rust crate for Android with the NDK; its own options come before the cargo command.
export extern "cargo ndk" [
    --target(-t)*: list<string@$CARGO_NDK_TARGETS>  # Android ABI or Rust target to build for
    --platform(-P): int@$CARGO_NDK_PLATFORMS | int  # Android API level to build for (default 21)
    --output-dir(-o): directory  # Copy the libraries into this jniLibs directory, by ABI
    --bindgen  # Set BINDGEN_EXTRA_CLANG_ARGS for the NDK's sysroot
    --link-builtins  # Link the clang builtins library
    --link-libcxx-shared  # Link libc++_shared and copy it to the output directory
    --no-strip  # Don't strip the libraries copied to the output directory
    --manifest-path: path  # Path to Cargo.toml
    --help(-h)  # Print help
    --version(-V)  # Print the version
]

# Build Android NDK libraries (`cdylib`) or binaries via `cargo build`.
@at-most-one [--release --profile]
export extern "cargo ndk build(b)" [
    ...cargo-ndk-cargo-flags
]

# Type-check Rust crates against Android NDK targets via `cargo check`.
@at-most-one [--release --profile]
export extern "cargo ndk check(c)" [
    ...cargo-ndk-cargo-flags
]

# Build and run tests for Android NDK targets via `cargo test`.
@at-most-one [--release --profile]
export extern "cargo ndk test(t)" [
    testname?: string  # Run only tests containing this string
    --no-run  # Compile tests without running them
    --no-fail-fast  # Run all tests regardless of failure
    ...cargo-ndk-cargo-flags
    --
    ...harness_args: string  # Arguments passed to the test binary
]

# Build and run an Android binary via `cargo run`.
@at-most-one [--release --profile]
export extern "cargo ndk run(r)" [
    ...cargo-ndk-cargo-flags
    --
    ...args: string  # Arguments passed to the executed binary
]

# Build and run benchmarks for Android NDK targets via `cargo bench`.
export extern "cargo ndk bench" [
    benchname?: string  # Run only benchmarks containing this string
    --no-run  # Compile benchmarks without running them
    ...cargo-ndk-cargo-flags
    --
    ...harness_args: string  # Arguments passed to the benchmark binary
]

# Run Clippy lints for Android NDK targets via `cargo clippy`.
@at-most-one [--release --profile]
export extern "cargo ndk clippy" [
    --no-deps  # Run Clippy only on the given crate
    --fix  # Automatically apply lint suggestions
    --allow-dirty  # Fix code even with uncommitted changes
    --allow-staged  # Fix code even with staged changes
    ...cargo-ndk-cargo-flags
    --
    ...clippy_args: string  # Extra lint flags forwarded to clippy-driver
]

# Compile a package for Android NDK and pass extra flags to rustc.
@at-most-one [--release --profile]
export extern "cargo ndk rustc" [
    ...cargo-ndk-cargo-flags
    --
    ...rustc_args: string  # Extra flags passed directly to rustc
]

# Build documentation for Android NDK targets via `cargo doc`.
@at-most-one [--release --profile]
export extern "cargo ndk doc" [
    --no-deps  # Do not build documentation for dependencies
    --document-private-items  # Document private items
    --open  # Open documentation in a browser
    ...cargo-ndk-cargo-flags
]

# Print Android NDK cross-compilation environment variables for shell or JSON export.
@at-most-one [--powershell --json]
export extern "cargo ndk-env" [
    --target(-t): string@$CARGO_NDK_TARGETS  # Android ABI or Rust target
    --platform(-P): int@$CARGO_NDK_PLATFORMS | int  # Android API level (default 21)
    --link-builtins  # Include Clang builtins linker flags
    --link-libcxx-shared  # Include `libc++_shared` linker flags
    --powershell  # Format environment export lines for PowerShell
    --json  # Emit environment variables as pretty-printed JSON
    --quiet(-q)  # Suppress status output
    --verbose(-v)*  # Enable verbose output
    --color: string@$CARGO_NDK_COLORS  # Control colored output
    --help(-h)  # Print help
    --version(-V)  # Print version
]
