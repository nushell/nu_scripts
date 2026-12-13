# Completions for cargo-chef, which caches a Rust project's dependencies as a Docker layer, in the
# completion language. Load with `use cargo-chef-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_CHEF_BUILTIN_PROFILES = {
    dev: "Unoptimized debug profile (default)"
    release: "Optimized release profile (also --release)"
    test: "Test compilation profile"
    bench: "Benchmark compilation profile"
}

def cargo-chef-quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# Workspace packages, binary targets, and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-chef-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-chef-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg = [{name: $p.name, kind: package, package: $p.name, description: $"package v($p.version)"}]
        let bins = $p.targets | where {|t| 'bin' in $t.kind } | each {|t|
            {name: $t.name, kind: bin, package: $p.name, description: $"bin · ($p.name)"}
        }
        let feats = $p.features | transpose name enables | each {|f|
            {name: $f.name, kind: feature, package: $p.name, description: $"feature · ($p.name)"}
        }
        $pkg ++ $bins ++ $feats
    } | flatten
}

# Build profiles from `[profile.*]` in Cargo.toml plus built-in Cargo profiles.
@refresh --watch [Cargo.toml]
def cargo-chef-profiles [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let file = if ($manifest_path | is-empty) { 'Cargo.toml' } else { $manifest_path }
    let custom = if ($file | path exists) {
        try {
            open $file | get -o profile | default {} | transpose value cfg
            | each {|p| {value: $p.value, description: $"[profile.($p.value)] in ($file)"} }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_CHEF_BUILTIN_PROFILES | transpose value description
    ($custom ++ $builtins) | uniq-by value
}

# Target triples known to rustc, marking installed targets.
@refresh once
def cargo-chef-targets []: nothing -> table<value: string, description: string> {
    let installed = cargo-chef-quietly { ^rustup target list --installed } | lines
    cargo-chef-quietly { ^rustc --print target-list } | lines | each {|t|
        {value: $t, description: (if $t in $installed { 'installed' } else { '' })}
    }
}

# --- cargo chef -----------------------------------------------------------------------------------

export extern "cargo chef" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Compute the minimal dependency skeleton and emit a recipe.json file.
export extern "cargo chef prepare" [
    --recipe-path: path  # Output path for the computed recipe JSON (default: recipe.json)
    --bin: string@cargo-chef-workspace.name(kind: bin)  # Restrict recipe to workspace members required by this binary
    --help(-h)  # Print help
]

# Re-hydrate a skeleton from recipe.json and compile dependencies for caching.
@at-most-one [--release --profile]
@at-most-one [--check --zigbuild --no-build]
@at-most-one [--workspace --package]
export extern "cargo chef cook" [
    --recipe-path: path  # Input recipe JSON path to cook (default: recipe.json)
    --profile: string@cargo-chef-profiles  # Build artifacts with the specified Cargo profile
    --release  # Build dependencies in release mode
    --check  # Run `cargo check` instead of `cargo build`
    --zigbuild  # Run `cargo zigbuild` instead of `cargo build`
    --no-build  # Materialize the workspace skeleton without running `cargo build`
    --target*: string@cargo-chef-targets  # Build for the specified target triple (repeatable)
    --target-dir: directory  # Directory for generated build artifacts
    --features*: list<string@cargo-chef-workspace.name(kind: feature)>  # Comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --package(-p)*: string@cargo-chef-workspace.name(kind: package)  # Specific workspace package(s) to cook
    --workspace  # Cook all members in the workspace
    --bin*: string@cargo-chef-workspace.name(kind: bin)  # Cook only dependencies for the specified binary
    --bins  # Cook all binary targets and ignore other targets
    --benches  # Cook all benchmark targets
    --tests  # Cook all test targets
    --examples  # Cook all example targets
    --all-targets  # Cook all targets (--tests --benches --examples)
    --no-std  # Cook using a `#![no_std]` skeleton stub
    --manifest-path: path  # Path to Cargo.toml
    --jobs(-j): int  # Number of parallel compilation jobs
    --timings  # Emit Cargo build timing report
    --offline  # Run without accessing the network
    --locked  # Require Cargo.lock to be up to date
    --frozen  # Require Cargo.lock and Cargo cache to be up to date
    --verbose(-v)  # Enable verbose Cargo output
    --help(-h)  # Print help
]
