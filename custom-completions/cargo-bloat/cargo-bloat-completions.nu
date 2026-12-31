# Completions for cargo-bloat, which finds what takes space in a Rust binary, in the completion
# language.
# Load with `use cargo-bloat-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_BLOAT_FORMATS = {
    table: "A table (default)"
    json: "JSON"
}

const CARGO_BLOAT_SECTIONS = {
    ".text": "Code (default)"
    ".rodata": "Read-only data"
    ".data": "Initialized data"
    ".data.rel.ro": "Relocated read-only data (vtables, function pointers)"
    ".bss": "Zero-initialized data"
}

const CARGO_BLOAT_CARGO_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized"
    test: "Test profile"
    bench: "Benchmark profile"
}

# Run an external command quietly and return its stdout when it succeeds.
def cargo-bloat-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The workspace root above `--manifest-path` or the working directory.
def cargo-bloat-root [manifest_path?: string]: nothing -> string {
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

# Workspace packages, targets, features and dependencies, from `cargo metadata --no-deps --offline`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-bloat-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-bloat-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    let ws_rows = $meta.packages? | default [] | each {|p|
        let pkg_row = [
            {name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}
            {name: ($p.name | str replace --all "-" "_"), kind: "crate", package: $p.name, description: $"workspace crate ($p.name)"}
        ]
        let target_rows = $p.targets? | default [] | each {|t|
            let raw = $t.kind? | default ["lib"] | first
            let kind = if $raw in ["bin" "example" "test"] { $raw } else { "lib" }
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) in ($p.name)"}
        }
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        let dep_rows = $p.dependencies? | default [] | each {|d|
            let cname = ($d.rename? | default $d.name) | str replace --all "-" "_"
            {name: $cname, kind: "crate", package: $p.name, description: $"dependency of ($p.name)"}
        }
        $pkg_row ++ $target_rows ++ $feat_rows ++ $dep_rows
    } | flatten
    let std_rows = [std core alloc proc_macro] | each {|s| {name: $s, kind: "crate", package: $s, description: "Rust standard library crate"} }
    $ws_rows ++ $std_rows
}

# The profiles of Cargo.toml, and cargo's own.
@refresh --watch [Cargo.toml]
def cargo-bloat-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifest = (cargo-bloat-root $manifest_path) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_BLOAT_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Target triples: installed and available from rustup, or rustc's list.
@refresh 5min
def cargo-bloat-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-bloat-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-bloat-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# --- cargo bloat ----------------------------------------------------------------------------------

# Print help or the version.
export extern "cargo bloat" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Show which functions and crates take the most space in a binary or library.
@at-most-one [--lib --bin --example --test]
@at-most-one [--release --profile]
export extern "cargo bloat" [
    --crates  # Sum the sizes per crate instead of per function
    --filter: string@cargo-bloat-workspace.name(kind: crate)  # Only functions of this crate, or matching this regex
    --split-std  # Split std into core, alloc, std and the rest
    --symbols-section: string@$CARGO_BLOAT_SECTIONS | string  # Section to analyze (default: .text)
    --no-relative-size  # Hide the File and .text percentage columns
    --full-fn  # Print full function names, with their hashes
    -n: int  # How many entries to print (0: all; default: 20)
    --wide(-w)  # Don't truncate long function names
    --message-format: string@$CARGO_BLOAT_FORMATS  # Output format
    --package(-p): string@cargo-bloat-workspace.name(kind: package)  # Package to build
    --lib  # Analyze the library (a dylib or cdylib)
    --bin: string@cargo-bloat-workspace.name(kind: bin)  # Analyze this binary
    --example: string@cargo-bloat-workspace.name(kind: example)  # Analyze this example
    --test: string@cargo-bloat-workspace.name(kind: test)  # Analyze this integration test
    --release  # Build with the release profile
    --profile: string@cargo-bloat-profiles  # Build with this profile
    --features: list<string@cargo-bloat-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the default feature
    --jobs(-j): int  # Number of parallel jobs
    --target: string@cargo-bloat-targets  # Build for this target triple
    --target-dir: directory  # Directory for build artifacts
    --manifest-path: path  # Path to Cargo.toml
    --config: string  # Override a Cargo configuration value (KEY=VALUE)
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    -Z*: string  # Unstable (nightly-only) cargo flag
    --verbose(-v)  # Print the cargo commands
    --help(-h)  # Print help
]
