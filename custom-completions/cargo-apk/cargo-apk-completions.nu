# Completions for cargo-apk, which builds Android APKs from Rust crates (deprecated upstream in
# favour of xbuild), in the completion language. Load with `use cargo-apk-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_APK_TARGETS = {
    "aarch64-linux-android": "64-bit ARMv8-A Android (arm64-v8a)"
    "armv7-linux-androideabi": "32-bit ARMv7-A Android (armeabi-v7a)"
    "x86_64-linux-android": "64-bit x86_64 Android"
    "i686-linux-android": "32-bit x86 Android"
}

const CARGO_APK_BUILTIN_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized release profile"
    test: "Test compilation profile"
    bench: "Benchmark compilation profile"
}

def cargo-apk-quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# Workspace packages, targets, and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-apk-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-apk-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg = [{name: $p.name, kind: package, package: $p.name, description: $"package v($p.version)"}]
        let targets = $p.targets | each {|t|
            let k = $t.kind | first
            let kind = if $k in ['bin' 'example' 'test'] { $k } else { 'lib' }
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) · ($p.name)"}
        }
        let feats = $p.features | transpose name enables | each {|f|
            {name: $f.name, kind: feature, package: $p.name, description: $"feature · ($p.name)"}
        }
        $pkg ++ $targets ++ $feats
    } | flatten
}

# Build profiles from Cargo.toml plus built-in profiles.
@refresh --watch [Cargo.toml]
def cargo-apk-profiles [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-empty) { 'Cargo.toml' } else { $manifest_path }
    let custom = if ($file | path exists) {
        try {
            open $file | get -o profile | default {} | transpose value cfg
            | each {|p| {value: $p.value, description: $"[profile.($p.value)] in ($file)"} }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_APK_BUILTIN_PROFILES | transpose value description
    ($custom ++ $builtins) | uniq-by value
}

# Connected Android devices from `adb devices`.
@refresh 10sec
def cargo-apk-adb-devices []: nothing -> table<value: string, description: string> {
    cargo-apk-quietly { ^adb devices -l } | lines | skip 1
    | where {|l| not ($l | str trim | is-empty) }
    | parse --regex '^(?<value>\S+)\s+(?<description>.+)$'
}

# Features, separated by spaces or commas.
type cargo-apk-feature-list = [
    feature: string@cargo-apk-workspace.name(kind: feature)
    ((',' | ' ') feature: string@cargo-apk-workspace.name(kind: feature))*
]

# Options of every `cargo apk` command
export type cargo-apk-common-flags = (
    --device(-d): string@cargo-apk-adb-devices  # Target ADB device serial (from `adb devices`)
    --package(-p)?*: string@cargo-apk-workspace.name(kind: package)  # Package to build
    --workspace(--all)                                          # Build all packages in the workspace
    --exclude*: string@cargo-apk-workspace.name(kind: package)  # Exclude package(s) from the build
    --lib  # Build only the package's library
    --bin?*: string@cargo-apk-workspace.name(kind: bin)  # Build only the specified binary
    --bins  # Build all binaries
    --example?*: string@cargo-apk-workspace.name(kind: example)  # Build only the specified example
    --examples  # Build all examples
    --release(-r)  # Build artifacts in release mode with optimizations
    --profile: string@cargo-apk-profiles  # Build artifacts with the specified profile
    --features(-F)*: cargo-apk-feature-list  # Space- or comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --target: string@$CARGO_APK_TARGETS  # Android Rust target triple to compile for
    --target-dir: directory  # Directory for generated build artifacts
    --manifest-path: path  # Path to Cargo.toml
    --quiet(-q)  # Suppress stdout build status output
    --help(-h)  # Print help
)

# --- cargo apk ------------------------------------------------------------------------------------

export extern "cargo apk" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Compile the current package and assemble an Android `.apk`.
@at-most-one [--release --profile]
export extern "cargo apk build(b)" [
    ...cargo-apk-common-flags
]

# Analyze the current package under the Android NDK environment without assembling an `.apk`.
@at-most-one [--release --profile]
export extern "cargo apk check(c)" [
    ...cargo-apk-common-flags
]

# Build, install, and launch a binary or example `.apk` on a connected Android device.
@at-most-one [--release --profile]
export extern "cargo apk run(r)" [
    --no-logcat(-n)  # Do not print or follow `adb logcat` after launching the app
    ...cargo-apk-common-flags
]

# Start a `ndk-gdb` debugging session attached to an ADB device with native symbols loaded.
@at-most-one [--release --profile]
export extern "cargo apk gdb" [
    ...cargo-apk-common-flags
]

# Print the version of cargo-apk.
export extern "cargo apk version" [
    --help(-h)  # Print help
]
