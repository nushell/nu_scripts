# Completions for cargo-careful, which runs Rust code against a standard library built with extra
# checks for undefined behaviour, in the completion language. Load with `use cargo-careful-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_CAREFUL_SANITIZERS = {
    address: "AddressSanitizer memory error detector (default when omitted)"
    leak: "LeakSanitizer memory leak detector"
    memory: "MemorySanitizer uninitialized read detector"
    thread: "ThreadSanitizer data race detector"
    hwaddress: "Hardware-assisted AddressSanitizer (AArch64)"
    cfi: "Control Flow Integrity sanitizer"
    kcfi: "Kernel Control Flow Integrity sanitizer"
    memtag: "ARM Memory Tagging Extension sanitizer"
    safestack: "SafeStack return-address protection"
    "shadow-call-stack": "ShadowCallStack return-address protection"
}

const CARGO_CAREFUL_COLORS = {
    auto: "Color output on a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Never emit ANSI color codes"
}

const CARGO_CAREFUL_CARGO_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized release profile"
    test: "Cargo test profile"
    bench: "Cargo benchmark profile"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-careful-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Locate workspace root upward from `--manifest-path` or `$env.PWD`.
def cargo-careful-root [manifest_path?: string]: nothing -> string {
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

# Workspace packages, targets, and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-careful-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-careful-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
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
        $pkg_row ++ $target_rows ++ $feat_rows
    } | flatten
}

# Cargo profiles from Cargo.toml plus built-ins.
@refresh --watch [Cargo.toml]
def cargo-careful-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifest = (cargo-careful-root $manifest_path) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_CAREFUL_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Installed and supported rustc target triples.
@refresh 5min
def cargo-careful-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-careful-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-careful-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# Sysroot and cargo options
export type cargo-careful-common-flags = (
    -Zcareful-sanitizer[=]: string@$CARGO_CAREFUL_SANITIZERS  # Build careful sysroot and crate with sanitizer (default: address)
    --target: string@cargo-careful-targets  # Target triple for careful sysroot and build
    --manifest-path: path  # Path to Cargo.toml
    --target-dir: directory  # Directory for generated Cargo artifacts
    --config*: string  # Override a Cargo configuration KEY=VALUE
    --color: string@$CARGO_CAREFUL_COLORS  # Control ANSI color output
    --frozen  # Require Cargo.lock and cache are up to date
    --locked  # Require Cargo.lock is up to date
    --offline  # Run Cargo without accessing the network
    -v*  # Show careful sysroot build output and executed Cargo command
    --quiet(-q)  # Suppress Cargo log output
    --help(-h)  # Print help
)

# Package, target and feature selection
export type cargo-careful-build-flags = (
    --package(-p)?*: string@cargo-careful-workspace.name(kind: package)  # Package to select
    --workspace  # Build or test all packages in the workspace
    --exclude*: string@cargo-careful-workspace.name(kind: package)  # Exclude package from workspace operation
    --lib  # Target only the package's library
    --bin?*: string@cargo-careful-workspace.name(kind: bin)  # Target the named binary
    --bins  # Target all binaries
    --example?*: string@cargo-careful-workspace.name(kind: example)  # Target the named example
    --examples  # Target all examples
    --test?*: string@cargo-careful-workspace.name(kind: test)  # Target the named integration test
    --tests  # Target all tests
    --bench?*: string@cargo-careful-workspace.name(kind: bench)  # Target the named benchmark
    --benches  # Target all benchmarks
    --all-targets  # Target all buildable targets
    --features(-F)*: list<string@cargo-careful-workspace.name(kind: feature)>  # Space or comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --release(-r)  # Build in release mode (keeps careful debug assertions & UB checks enabled)
    --profile: string@cargo-careful-profiles  # Build with the named Cargo profile
    --jobs(-j): int  # Number of parallel Cargo build jobs
    -Z*: string  # Additional nightly Cargo flags
)

# --- cargo careful --------------------------------------------------------------------------------

# Run cargo commands against a standard library built with extra checks.
export extern "cargo careful" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Build and cache the careful standard library sysroot without running a Cargo build.
export extern "cargo careful setup" [
    ...cargo-careful-common-flags
]

# Build and run a binary or example with the careful sysroot and extra UB checks.
@at-most-one [--release --profile]
export extern "cargo careful run(r)" [
    --package(-p)?: string@cargo-careful-workspace.name(kind: package)  # Package with the target to run
    --bin?: string@cargo-careful-workspace.name(kind: bin)  # Binary to run
    --example?: string@cargo-careful-workspace.name(kind: example)  # Example to run
    --features(-F)*: list<string@cargo-careful-workspace.name(kind: feature)>  # Space or comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --release(-r)  # Build in release mode with careful UB checks
    --profile: string@cargo-careful-profiles  # Build with the named Cargo profile
    --jobs(-j): int  # Number of parallel Cargo build jobs
    -Z*: string  # Additional nightly Cargo flags
    ...cargo-careful-common-flags
    --
    ...args: string  # Arguments passed to the executed binary
]

# Build and run tests with the careful sysroot and extra UB checks.
@at-most-one [--release --profile]
export extern "cargo careful test(t)" [
    testname?: string  # Run only tests containing this filter string
    --doc  # Test only library documentation examples
    --no-run  # Compile careful test binaries without running them
    --no-fail-fast  # Run all tests regardless of failure
    ...cargo-careful-build-flags
    ...cargo-careful-common-flags
    --
    ...test_args: string  # Arguments forwarded to the libtest harness
]

# Compile targets with the careful sysroot and extra UB checks.
@at-most-one [--release --profile]
export extern "cargo careful build(b)" [
    ...cargo-careful-build-flags
    ...cargo-careful-common-flags
]

# Run `cargo rustc` with the careful sysroot and extra UB checks.
@at-most-one [--release --profile]
export extern "cargo careful rustc" [
    ...cargo-careful-build-flags
    ...cargo-careful-common-flags
    --
    ...rustc_args: string  # Extra flags passed to rustc
]

# Run `cargo nextest` verbs (`run`, `list`, `archive`) with the careful sysroot.
export extern "cargo careful nextest" [
    verb: string@[run list archive]  # nextest command to run
    ...filters: string  # Test filters
    ...cargo-careful-build-flags
    ...cargo-careful-common-flags
    --
    ...harness_args: string  # Emulated libtest arguments forwarded to nextest
]
