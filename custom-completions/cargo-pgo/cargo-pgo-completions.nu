# Completions for cargo-pgo, which builds with profile-guided optimization (PGO) and LLVM BOLT, in
# the completion language.
# Load with `use cargo-pgo-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_PGO_COMMANDS = {
    build: "cargo build --release (default)"
    test: "cargo test --release"
    run: "cargo run --release"
    bench: "cargo bench"
}

const CARGO_PGO_CARGO_PROFILES = {
    release: "Optimized (default)"
    bench: "Benchmark profile"
    dev: "Unoptimized debug profile"
    test: "Test profile"
}

# Run an external command quietly and return its stdout when it succeeds.
def cargo-pgo-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The workspace root above the working directory.
def cargo-pgo-root []: nothing -> string {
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

# Workspace packages, targets and features, from `cargo metadata --no-deps --offline`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-pgo-workspace []: nothing -> table<name: string, kind: string, package: string, description: string> {
    let meta = try {
        cargo-pgo-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never } | from json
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

# The profiles of Cargo.toml, and cargo's own.
@refresh --watch [Cargo.toml]
def cargo-pgo-profiles []: nothing -> table<value: string, description: string> {
    let manifest = (cargo-pgo-root) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_PGO_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Target triples: installed and available from rustup, or rustc's list.
@refresh 5min
def cargo-pgo-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-pgo-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-pgo-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# A cargo argument after `--`, which cargo-pgo passes on to cargo
type cargo-pgo-forwarded-arg = (--package(-p): string@cargo-pgo-workspace.name(kind: package)
    | --workspace
    | --exclude: string@cargo-pgo-workspace.name(kind: package)
    | --bin: string@cargo-pgo-workspace.name(kind: bin)
    | --bins
    | --example: string@cargo-pgo-workspace.name(kind: example)
    | --examples
    | --test: string@cargo-pgo-workspace.name(kind: test)
    | --tests
    | --bench: string@cargo-pgo-workspace.name(kind: bench)
    | --benches
    | --lib
    | --all-targets
    | --features(-F): list<string@cargo-pgo-workspace.name(kind: feature)>
    | --all-features
    | --no-default-features
    | --release(-r)
    | --profile: string@cargo-pgo-profiles
    | --target: string@cargo-pgo-targets
    | --target-dir: directory
    | --manifest-path: path
    | --jobs(-j): int
    | --locked
    | --frozen
    | --offline
    | --config: string
    | -Z: string
    | --verbose(-v)
    | --quiet(-q)
    | arg: string)

# --- cargo pgo ------------------------------------------------------------------------------------

# Build Rust programs with profile-guided optimization (PGO) and LLVM BOLT.
export extern "cargo pgo" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )?
]

# Check that rustc, llvm-profdata and llvm-bolt are ready.
export extern "cargo pgo info" [
    --help(-h)  # Print help
]

# Remove the gathered profiles and intermediate files.
export extern "cargo pgo clean" [
    --profiles-dir: directory  # Directory of the profiles to remove
    --help(-h)  # Print help
]

# Run a cargo command built with PGO instrumentation.
export extern "cargo pgo instrument" [
    command?: string@$CARGO_PGO_COMMANDS  # Cargo command to instrument (default: build)
    --keep-profiles  # Keep the profiles of earlier runs
    --profiles-dir: directory  # Directory for the gathered profiles
    --help(-h)  # Print help
    --
    ...cargo_args: cargo-pgo-forwarded-arg  # Arguments for cargo
]

# Build with PGO instrumentation (`cargo pgo instrument build`).
export extern "cargo pgo build" [
    --keep-profiles  # Keep the profiles of earlier runs
    --profiles-dir: directory  # Directory for the gathered profiles
    --help(-h)  # Print help
    --
    ...cargo_args: cargo-pgo-forwarded-arg  # Arguments for cargo build
]

# Run the tests with PGO instrumentation, gathering profiles.
export extern "cargo pgo test" [
    --keep-profiles  # Keep the profiles of earlier runs
    --profiles-dir: directory  # Directory for the gathered profiles
    --help(-h)  # Print help
    --
    ...cargo_args: cargo-pgo-forwarded-arg  # Arguments for cargo test
]

# Run the program with PGO instrumentation, gathering profiles.
export extern "cargo pgo run" [
    --keep-profiles  # Keep the profiles of earlier runs
    --profiles-dir: directory  # Directory for the gathered profiles
    --help(-h)  # Print help
    --
    ...cargo_args: cargo-pgo-forwarded-arg  # Arguments for cargo run
]

# Run the benchmarks with PGO instrumentation, gathering profiles.
export extern "cargo pgo bench" [
    --keep-profiles  # Keep the profiles of earlier runs
    --profiles-dir: directory  # Directory for the gathered profiles
    --help(-h)  # Print help
    --
    ...cargo_args: cargo-pgo-forwarded-arg  # Arguments for cargo bench
]

# Merge the gathered profiles and build with them.
export extern "cargo pgo optimize" [
    command?: string@$CARGO_PGO_COMMANDS  # Cargo command to run with the profiles (default: build)
    --profiles-dir: directory  # Directory of the gathered profiles
    --help(-h)  # Print help
    --
    ...cargo_args: cargo-pgo-forwarded-arg  # Arguments for cargo
]

# --- cargo pgo bolt -------------------------------------------------------------------------------

# Optimize the layout of a binary with LLVM BOLT.
export extern "cargo pgo bolt" [
    --help(-h)  # Print help
]

# Build a binary instrumented by BOLT, to gather its profiles.
export extern "cargo pgo bolt build" [
    --with-pgo  # Instrument a binary optimized with the PGO profiles
    --keep-profiles  # Keep the profiles of earlier runs
    --bolt-args: string  # Flags for llvm-bolt, instead of the defaults
    --help(-h)  # Print help
    --
    ...cargo_args: cargo-pgo-forwarded-arg  # Arguments for cargo build
]

# Merge the BOLT profiles and optimize the binary with them.
export extern "cargo pgo bolt optimize" [
    --with-pgo  # Optimize a binary built with the PGO profiles
    --bolt-args: string  # Flags for llvm-bolt, instead of the defaults
    --help(-h)  # Print help
    --
    ...cargo_args: cargo-pgo-forwarded-arg  # Arguments for cargo build
]
