# Completions for cargo-depgraph, which draws a crate's dependency graph as Graphviz DOT
# (`cargo depgraph`), in the completion language.

# The stdout of a command that succeeded, or nothing; rustup never installs a toolchain for it.
def cargo-depgraph-quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# The packages and features of the workspace, from `cargo metadata --no-deps --offline`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-depgraph-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, description: string> {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-depgraph-quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg = [{name: $p.name, kind: package, description: $"workspace crate v($p.version)"}]
        let feats = $p.features | columns | each {|f| {name: $f, kind: feature, description: $"feature of ($p.name)"} }
        $pkg ++ $feats
    } | flatten
}

# The workspace's crates and the locked dependencies of Cargo.lock.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-depgraph-packages [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let ws = cargo-depgraph-workspace --manifest-path ($manifest_path | default '')
        | where kind == package
        | each {|p| {value: $p.name, description: $p.description} }
    let lock = if ($manifest_path | is-empty) { 'Cargo.lock' } else { $manifest_path | path dirname | path join Cargo.lock }
    let locked = if ($lock | path exists) {
        try {
            open --raw $lock | from toml | get -o package | default []
            | each {|p| {value: $p.name, description: $"dependency v($p.version)"} }
        } catch { [] }
    } else { [] }
    ($ws ++ $locked) | uniq-by value
}

# The target triples rustc knows, the installed ones marked.
@refresh once
def cargo-depgraph-targets []: nothing -> table<value: string, description: string> {
    let installed = cargo-depgraph-quietly { ^rustup target list --installed } | lines
    cargo-depgraph-quietly { ^rustc --print target-list } | lines | each {|t|
        {value: $t, description: (if $t in $installed { 'installed' } else { '' })}
    }
}

# The unstable `-Z` flags of the active cargo (nightly only).
@refresh once
def cargo-depgraph-unstable-flags []: nothing -> table<value: string, description: string> {
    cargo-depgraph-quietly { ^cargo -Z help } | lines | parse --regex '^\s+-Z (?<value>\S+)\s+(?<description>.*)$'
}

# Features, separated by spaces or commas.
type cargo-depgraph-features = [
    feature: string@cargo-depgraph-workspace.name(kind: feature)
    ((',' | ' ') feature: string@cargo-depgraph-workspace.name(kind: feature))*
]

# Print the dependency graph of the workspace as Graphviz DOT.
@at-most-one [--all-features --no-default-features]
export extern "cargo depgraph" [
    --all-deps  # Include normal, build, dev and target-specific dependencies
    --build-deps  # Include build-dependencies
    --dev-deps  # Include dev-dependencies
    --target-deps  # Include target-specific (`cfg`) dependencies
    --dedup-transitive-deps  # Drop direct edges a transitive path of the same kind implies
    --root*: list<string@cargo-depgraph-workspace.name(kind: package)>  # Start from these workspace crates (default: all)
    --workspace-only  # Leave out every crate outside the workspace
    --focus*: list<string@cargo-depgraph-packages>  # Only these crates, their dependents and the paths between
    --include*: list<string@cargo-depgraph-packages>  # Only these crates
    --hide*: list<string@cargo-depgraph-packages>  # Hide these crates, keeping what they pull in
    --exclude*: list<string@cargo-depgraph-packages>  # Leave out these crates and what only they pull in
    --depth: int  # Maximum depth from the roots
    --features*: cargo-depgraph-features  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --filter-platform*: string@cargo-depgraph-targets  # Only dependencies of this target triple
    --manifest-path: path  # Path to Cargo.toml
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    --offline  # Run without accessing the network
    -Z*: string@cargo-depgraph-unstable-flags  # Unstable (nightly-only) cargo flag
    --help(-h)  # Print help
    --version(-V)  # Print the version
]
