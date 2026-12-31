# Completions for cargo-codspeed, which builds and runs benchmarks for CodSpeed, written in the
# completion language. Load with `use cargo-codspeed-completions.nu *`, or let `cargo codspeed` load it.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_CODSPEED_MODES = {
    simulation: "CPU simulation / Valgrind instruction instrumentation (default)"
    instrumentation: "Alias for simulation mode"
    walltime: "Real-time wall-clock execution measurement"
    memory: "Heap and allocation memory profiling mode"
    telemetry: "Single-pass telemetry export build mode"
}

const CARGO_CODSPEED_BUILTIN_PROFILES = {
    bench: "Cargo benchmark profile (default)"
    release: "Optimized release profile"
    dev: "Unoptimized debug profile"
    test: "Cargo test profile"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-codspeed-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Locate workspace root upward from `$env.PWD`.
def cargo-codspeed-root []: nothing -> string {
    mut at = $env.PWD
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

# Workspace packages, `[[bench]]` targets, and features from Cargo.toml / `cargo metadata`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-codspeed-workspace []: nothing -> table<name: string, kind: string, package: string, description: string> {
    let meta = try {
        cargo-codspeed-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}]
        let bench_rows = $p.targets? | default [] | where {|t| "bench" in ($t.kind? | default []) } | each {|t|
            {name: $t.name, kind: "bench", package: $p.name, description: $"bench in ($p.name)"}
        }
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg_row ++ $bench_rows ++ $feat_rows
    } | flatten
}

# Cargo profiles from workspace Cargo.toml plus built-ins.
@refresh --watch [Cargo.toml]
def cargo-codspeed-profiles []: nothing -> table<value: string, description: string> {
    let manifest = (cargo-codspeed-root) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_CODSPEED_BUILTIN_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Shared package and benchmark target selection flags
type cargo-codspeed-selection-flags = (
    --package(-p)*: string@cargo-codspeed-workspace.name(kind: package)  # Package to select
    --workspace  # Select all packages in the workspace
    --exclude*: string@cargo-codspeed-workspace.name(kind: package)  # Exclude package (requires --workspace)
    --bench*: string@cargo-codspeed-workspace.name(kind: bench)  # Benchmark target (`[[bench]]` with `harness = false`)
    --quiet(-q)  # Suppress Cargo log messages
    --help(-h)  # Print help
)

# --- cargo codspeed -------------------------------------------------------------------------------

# Build and run CodSpeed-instrumented Rust benchmark suites.
@global
export extern "cargo codspeed" [
    --quiet(-q)  # Suppress Cargo log messages
]

# Print cargo-codspeed help or version information.
export extern "cargo codspeed" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Compile CodSpeed benchmark targets into `target/codspeed/<mode>/`.
@requires [--exclude] [--workspace]
export extern "cargo codspeed build" [
    --measurement-mode(-m)*: list<string@$CARGO_CODSPEED_MODES>  # Measurement modes to build for
    --features(-F): list<string@cargo-codspeed-workspace.name(kind: feature)>  # Space or comma-separated features to activate
    --all-features  # Activate all available features of selected packages
    --no-default-features  # Do not activate the default feature
    --jobs(-j): int  # Number of parallel Cargo build jobs
    --profile: string@cargo-codspeed-profiles  # Cargo profile to build benchmarks with (default: bench)
    --locked  # Require Cargo.lock is up to date
    --offline  # Run without accessing the network
    --frozen  # Require Cargo.lock and cache are up to date
    ...cargo-codspeed-selection-flags
]

# Execute previously built CodSpeed benchmark targets.
@requires [--exclude] [--workspace]
export extern "cargo codspeed run" [
    filter?: string  # Only the benchmarks whose name matches this regex
    --measurement-mode(-m): string@$CARGO_CODSPEED_MODES  # Measurement mode to execute
    ...cargo-codspeed-selection-flags
    --
    ...bench_args: string  # Extra arguments forwarded to each benchmark executable
]
