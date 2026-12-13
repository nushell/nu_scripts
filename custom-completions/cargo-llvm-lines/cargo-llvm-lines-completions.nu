# Completions for cargo-llvm-lines, which counts the LLVM IR lines of each generic function, in the
# completion language.
# Load with `use cargo-llvm-lines-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_LLVM_LINES_SORT_ORDERS = {
    lines: "Most LLVM IR lines first (default)"
    copies: "Most monomorphized copies first"
    name: "By function name"
}

const CARGO_LLVM_LINES_COLORS = {
    auto: "Colour on a terminal (default)"
    always: "Always colour"
    never: "Never colour"
}

const CARGO_LLVM_LINES_CARGO_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized"
    test: "Test profile"
    bench: "Benchmark profile"
}

# Run an external command quietly and return its stdout when it succeeds.
def cargo-llvm-lines-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The workspace root above `--manifest-path` or the working directory.
def cargo-llvm-lines-root [manifest_path?: string]: nothing -> string {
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

# Workspace packages, targets and features, from `cargo metadata --no-deps --offline`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-llvm-lines-workspace [
    --manifest-path(-m): string
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-llvm-lines-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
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
def cargo-llvm-lines-profiles [--manifest-path(-m): string]: nothing -> table<value: string, description: string> {
    let manifest = (cargo-llvm-lines-root $manifest_path) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_LLVM_LINES_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Target triples: installed and available from rustup, or rustc's list.
@refresh 5min
def cargo-llvm-lines-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-llvm-lines-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-llvm-lines-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# --- cargo llvm-lines -----------------------------------------------------------------------------

# Print help or the version.
export extern "cargo llvm-lines" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Count the LLVM IR lines and monomorphized copies of each generic function.
@at-most-one [--lib --bin --example --test --bench]
@at-most-one [--release --profile]
export extern "cargo llvm-lines" [
    --sort(-s): string@$CARGO_LLVM_LINES_SORT_ORDERS  # Sort order
    --filter: string  # Only functions matching this regex
    --files(-f)*: path  # Analyze these .ll files instead of building
    --package(-p): string@cargo-llvm-lines-workspace.name(kind: package)  # Package to analyze
    --lib  # Analyze the library
    --bin: string@cargo-llvm-lines-workspace.name(kind: bin)  # Analyze this binary
    --example: string@cargo-llvm-lines-workspace.name(kind: example)  # Analyze this example
    --test: string@cargo-llvm-lines-workspace.name(kind: test)  # Analyze this integration test
    --bench: string@cargo-llvm-lines-workspace.name(kind: bench)  # Analyze this benchmark
    --features(-F)*: list<string@cargo-llvm-lines-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the default feature
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Build as much as possible after an error
    --release  # Build with the release profile
    --profile: string@cargo-llvm-lines-profiles  # Build with this profile
    --target: string@cargo-llvm-lines-targets  # Build for this target triple
    --target-dir: directory  # Directory for build artifacts
    --manifest-path(-m): path  # Path to Cargo.toml
    --ignore-rust-version  # Ignore the packages' rust-version
    --locked  # Require Cargo.lock to be up to date
    --offline  # Run without network access
    --frozen  # Require Cargo.lock and the cache to be up to date
    --config*: string  # Override a Cargo configuration value (KEY=VALUE)
    -Z*: string  # Unstable (nightly-only) cargo flag
    --color: string@$CARGO_LLVM_LINES_COLORS  # When to colour the output
    --verbose  # Print the underlying `cargo rustc` command
    --quiet(-q)  # Don't print cargo's log
    --help(-h)  # Print help
    --
    ...rustc_args: string  # Flags passed on to rustc
]
