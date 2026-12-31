# Completions for cargo-dinghy, which builds Rust code and runs it on phones, simulators and ssh
# devices, in the completion language. Load with `use cargo-dinghy-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_DINGHY_BUILTIN_PLATFORMS = {
    host: "Host native platform"
    "auto-android-aarch64": "Android ARM64 (aarch64-linux-android)"
    "auto-android-armv7": "Android ARMv7 (armv7-linux-androideabi)"
    "auto-android-i686": "Android x86 (i686-linux-android)"
    "auto-android-x86_64": "Android x86_64 (x86_64-linux-android)"
    "auto-ios-aarch64": "iOS ARM64 physical device (aarch64-apple-ios)"
    "auto-ios-aarch64-sim": "iOS ARM64 Simulator (aarch64-apple-ios-sim)"
    "auto-ios-x86_64": "iOS x86_64 Simulator (x86_64-apple-ios)"
}

# Locate `dinghy.toml` / `.dinghy.toml` files from PWD up to filesystem root plus `~/.dinghy.toml`.
def cargo-dinghy-configs []: nothing -> list<string> {
    mut at = $env.PWD
    mut found = []
    loop {
        for name in ["dinghy.toml" ".dinghy.toml"] {
            let p = $at | path join $name
            if ($p | path exists) { $found = ($found | append $p) }
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    for home_cfg in [($nu.home-dir | path join ".dinghy.toml") ($nu.home-dir | path join "dinghy.toml")] {
        if ($home_cfg | path exists) { $found = ($found | append $home_cfg) }
    }
    $found | uniq
}

# Platforms configured in `[platforms.<name>]` in `dinghy.toml` / `.dinghy.toml`, plus built-in platforms.
@refresh --watch [dinghy.toml .dinghy.toml ~/.dinghy.toml]
def cargo-dinghy-platforms []: nothing -> table<value: string, description: string> {
    let custom = cargo-dinghy-configs | each {|f|
        try {
            open $f | get -o platforms | default {} | transpose value cfg | each {|p|
                let triple = $p.cfg.rustc_triple? | default ""
                let src = $f | path basename
                {value: $p.value, description: (if ($triple | is-empty) { $"Configured in ($src)" } else { $"($triple) (($src))" })}
            }
        } catch { [] }
    } | flatten
    let builtins = $CARGO_DINGHY_BUILTIN_PLATFORMS | transpose value description
    ($custom ++ ($builtins | where value not-in ($custom | get -o value | default []))) | uniq-by value
}

# Overlays configured under `[platforms.<name>.overlays.<overlay>]` in `dinghy.toml` / `.dinghy.toml`.
@refresh --watch [dinghy.toml .dinghy.toml ~/.dinghy.toml]
def cargo-dinghy-overlays [--platform: string]: nothing -> table<value: string, description: string> {
    cargo-dinghy-configs | each {|f|
        try {
            open $f | get -o platforms | default {} | transpose plat cfg
            | where {|p| ($platform | is-empty) or ($p.plat == $platform) }
            | each {|p|
                ($p.cfg.overlays? | default {}) | columns | each {|ov|
                    {value: $ov, description: $"Overlay for platform ($p.plat)"}
                }
            } | flatten
        } catch { [] }
    } | flatten | uniq-by value
}

# Devices configured under `[ssh_devices.<name>]` and `[script_devices.<name>]` in `dinghy.toml` / `.dinghy.toml`.
@refresh --watch [dinghy.toml .dinghy.toml ~/.dinghy.toml]
def cargo-dinghy-devices []: nothing -> table<value: string, description: string> {
    cargo-dinghy-configs | each {|f|
        try {
            let d = open $f
            let ssh = ($d | get -o ssh_devices | default {} | transpose value cfg) | each {|dev|
                let host = $dev.cfg.hostname? | default "SSH device"
                let plat = $dev.cfg.platform? | default ""
                {value: $dev.value, description: ([$host $plat] | where $it != "" | str join " · ")}
            }
            let script = ($d | get -o script_devices | default {} | transpose value cfg) | each {|dev|
                let plat = $dev.cfg.platform? | default "Script device"
                {value: $dev.value, description: $"script_devices · ($plat)"}
            }
            $ssh ++ $script
        } catch { [] }
    } | flatten | uniq-by value
}

# Workspace packages, binaries, examples, tests, benches, and features from Cargo.toml.
@refresh --watch [Cargo.toml]
def cargo-dinghy-workspace []: nothing -> table<name: string, kind: string, description: string> {
    mut at = $env.PWD
    mut roots = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $roots = ($roots | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    let members = $roots | each {|m|
        let dir = $m | path dirname
        let globs = try { open $m | get -o workspace.members | default [] } catch { [] }
        $globs | each {|g| try { glob ($dir | path join $g "Cargo.toml") } catch { [] } } | flatten
    } | flatten
    (($roots ++ $members) | uniq) | each {|f|
        try {
            let dir = $f | path dirname
            let d = open $f
            let pkg = $d | get -o package.name | default ""
            let pkg_rows = if ($pkg | is-empty) { [] } else { [{name: $pkg, kind: package, description: "Workspace package"}] }
            let bin_rows = ($d | get -o bin | default []) | each {|b|
                if (($b.name? | default "") != "") { {name: $b.name, kind: bin, description: $"Binary in ($pkg)"} } else { null }
            } | compact
            let default_bin = if ($pkg | is-not-empty) and (($dir | path join "src/main.rs") | path exists) {
                [{name: $pkg, kind: bin, description: $"Default binary of ($pkg)"}]
            } else { [] }
            let ex_manifest = ($d | get -o example | default []) | each {|e|
                if (($e.name? | default "") != "") { {name: $e.name, kind: example, description: $"Example in ($pkg)"} } else { null }
            } | compact
            let ex_dir = $dir | path join "examples"
            let ex_fs = if ($ex_dir | path exists) {
                try {
                    %ls $ex_dir | where type == file and ($it.name | str ends-with ".rs") | each {|e|
                        {name: ($e.name | path parse | get stem), kind: example, description: $"Example in ($pkg)"}
                    }
                } catch { [] }
            } else { [] }
            let feat_rows = ($d | get -o features | default {} | columns) | each {|ft|
                {name: $ft, kind: feature, description: $"Feature of ($pkg)"}
            }
            $pkg_rows ++ $bin_rows ++ $default_bin ++ $ex_manifest ++ $ex_fs ++ $feat_rows
        } catch { [] }
    } | flatten | uniq-by name
}

# Environment variable assignment `KEY=VALUE` for target device
type cargo-dinghy-env = [key: string "=" value: string]

# Cargo options
export type cargo-dinghy-cargo-flags = (
    --package(-p)?*: string@cargo-dinghy-workspace.name(kind: package)  # Package to process
    --workspace  # Process all members of the workspace
    --exclude*: string@cargo-dinghy-workspace.name(kind: package)  # Exclude workspace packages
    --lib  # Process only the package library
    --bins  # Process all binaries
    --bin?*: string@cargo-dinghy-workspace.name(kind: bin)  # Process only the specified binary
    --examples  # Process all examples
    --example?*: string@cargo-dinghy-workspace.name(kind: example)  # Process only the specified example
    --tests  # Process all test targets
    --test*: string  # Process only the specified integration test
    --benches  # Process all benchmark targets
    --bench*: string  # Process only the specified benchmark
    --all-targets  # Process all targets
    --features(-F)*: list<string@cargo-dinghy-workspace.name(kind: feature)>  # Cargo features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build with the release profile
    --profile: string  # Build with the specified Cargo profile
    --jobs(-j): int  # Number of parallel build jobs
    --manifest-path: path  # Path to Cargo.toml
    --target-dir: directory  # Directory for generated artifacts
    --frozen  # Require Cargo.lock and cache are up to date
    --locked  # Require Cargo.lock is up to date
    --offline  # Run without accessing the network
)

# --- cargo dinghy ---------------------------------------------------------------------------------

# Build for and run on a device; dinghy's options come before the command.
export extern "cargo dinghy" [
    --platform(-p): string@cargo-dinghy-platforms  # Target Dinghy platform
    --device(-d): string@cargo-dinghy-devices  # Target device ID or substring hint
    --overlay(-o)*: string@cargo-dinghy-overlays  # Force build overlay (repeatable)
    --env(-e)*: cargo-dinghy-env  # Set environment variable on target device (`KEY=VALUE`)
    --cleanup(-c)  # Clean up target device run directory after completion
    --strip(-s)  # Strip executable symbols before transferring to target device
    --verbose(-v)*  # Increase logging verbosity
    --quiet(-q)*  # Decrease logging verbosity
]

export extern "cargo dinghy" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# List devices available for the selected platform.
export extern "cargo dinghy devices" [
    --help(-h)  # Print help
]

# List platforms available on this host.
export extern "cargo dinghy platforms" [
    --help(-h)  # Print help
]

# List all discovered and configured devices across every platform.
export extern "cargo dinghy all-devices" [
    --help(-h)  # Print help
]

# List all platforms known to Dinghy.
export extern "cargo dinghy all-platforms" [
    --help(-h)  # Print help
]

# List all built-in Dinghy subcommands.
export extern "cargo dinghy all-dinghy-subcommands" [
    --help(-h)  # Print help
]

# Cross-compile and execute tests on the selected target device.
export extern "cargo dinghy test" [
    testname?: string  # Only run tests matching this filter
    ...cargo-dinghy-cargo-flags
    --no-run  # Compile tests without running them on the device
    --no-fail-fast  # Run all tests regardless of failure
    --help(-h)  # Print help
    --
    ...test_args: string  # Arguments passed to the test binary on the target device
]

# Cross-compile and run a binary or example on the selected target device.
export extern "cargo dinghy run" [
    ...cargo-dinghy-cargo-flags
    --help(-h)  # Print help
    --
    ...args: string  # Arguments passed to the binary on the target device
]

# Cross-compile and run benchmarks on the selected target device.
export extern "cargo dinghy bench" [
    benchname?: string  # Only run benchmarks matching this filter
    ...cargo-dinghy-cargo-flags
    --no-run  # Compile benchmarks without running them on the device
    --no-fail-fast  # Run all benchmarks regardless of failure
    --help(-h)  # Print help
    --
    ...bench_args: string  # Arguments passed to the benchmark binary on the target device
]

# Cross-compile artifacts for the selected Dinghy platform.
export extern "cargo dinghy build" [
    ...cargo-dinghy-cargo-flags
    --help(-h)  # Print help
]

# Check cross-compilation for the selected Dinghy platform.
export extern "cargo dinghy check" [
    ...cargo-dinghy-cargo-flags
    --help(-h)  # Print help
]

# Start an LLDB debug proxy for the target device.
export extern "cargo dinghy lldbproxy" [
    --help(-h)  # Print help
]
