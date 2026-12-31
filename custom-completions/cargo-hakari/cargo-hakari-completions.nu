# Completions for cargo-hakari, which manages a workspace-hack crate (`cargo hakari`), in the
# completion language.

const CARGO_HAKARI_COLORS = {
    auto: "Color when writing to a terminal (default)"
    always: "Always color"
    never: "Never color"
}

# The workspace root, its manifest, and its `.config/hakari.toml` (or `hakari.toml`).
def cargo-hakari-context []: nothing -> record {
    mut at = $env.PWD
    mut chain = []
    loop {
        let m = $at | path join Cargo.toml
        if ($m | path exists) { $chain = ($chain | append $m) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    let root_manifest = if ($chain | is-empty) {
        ''
    } else {
        $chain
        | where {|m| (try { (open --raw $m | from toml).workspace? != null } catch { false }) }
        | last
        | default ($chain | first)
    }
    let root_dir = if ($root_manifest | is-empty) { $env.PWD } else { $root_manifest | path dirname }
    let cfg_file = [
        ($root_dir | path join .config hakari.toml)
        ($root_dir | path join hakari.toml)
    ] | where { path exists } | first | default ''
    let cfg = if ($cfg_file | is-not-empty) {
        try { open --raw $cfg_file | from toml } catch { {} }
    } else {
        {}
    }
    {root_dir: $root_dir, root_manifest: $root_manifest, cfg_file: $cfg_file, cfg: $cfg}
}

# The workspace members, with what hakari.toml says of them.
@refresh --watch [Cargo.toml .config/hakari.toml hakari.toml]
def cargo-hakari-packages []: nothing -> table<name: string, manifest: string, description: string> {
    let ctx = cargo-hakari-context
    if ($ctx.root_manifest | is-empty) { return [] }
    let hack_pkg = ($ctx.cfg | get -o hakari-package) | default ''
    let trav_excl = ($ctx.cfg | get -o traversal-excludes.workspace-members) | default []
    let final_excl = ($ctx.cfg | get -o final-excludes.workspace-members) | default []
    let root_doc = try { open --raw $ctx.root_manifest | from toml } catch { {} }
    let member_manifests = ($root_doc.workspace?.members? | default [])
        | each {|pat| try { glob ($ctx.root_dir | path join $pat | path join Cargo.toml) } catch { [] } }
        | flatten
    ([$ctx.root_manifest] ++ $member_manifests)
    | uniq
    | where { path exists }
    | each {|m|
        try {
            let doc = open --raw $m | from toml
            let name = $doc.package?.name? | default ''
            if ($name | is-empty) {
                []
            } else {
                let role = if $name == $hack_pkg {
                    'hakari-package'
                } else if ($name in $trav_excl) {
                    'excluded from traversal'
                } else if ($name in $final_excl) {
                    'excluded from the hack'
                } else {
                    'workspace crate'
                }
                [{name: $name, manifest: $m, description: $"($role), ($m | path relative-to $ctx.root_dir | default $m)"}]
            }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# The dependencies of the workspace-hack crate (or, before it exists, of Cargo.lock).
@refresh --watch [Cargo.toml Cargo.lock .config/hakari.toml hakari.toml]
def cargo-hakari-hack-deps []: nothing -> table<name: string, description: string> {
    let ctx = cargo-hakari-context
    let hack_pkg = ($ctx.cfg | get -o hakari-package) | default ''
    let pkgs = cargo-hakari-packages
    let hack_manifest = if ($hack_pkg | is-not-empty) {
        $pkgs | where name == $hack_pkg | get -o 0.manifest | default ''
    } else {
        ''
    }
    if ($hack_manifest | is-not-empty) and ($hack_manifest | path exists) {
        let doc = try { open --raw $hack_manifest | from toml } catch { {} }
        let base = ((($doc | get -o dependencies) | default {} | columns)
            ++ (($doc | get -o build-dependencies) | default {} | columns))
            | each {|d| {name: $d, description: $"in ($hack_pkg)"} }
        let target_deps = (($doc | get -o target) | default {} | transpose cfg tbl)
            | each {|t|
                ((($t.tbl | get -o dependencies) | default {} | columns)
                ++ (($t.tbl | get -o build-dependencies) | default {} | columns))
                | each {|d| {name: $d, description: $"in ($hack_pkg) [target.($t.cfg)]"} }
            }
            | flatten
        let rows = ($base ++ $target_deps) | uniq-by name
        if ($rows | is-not-empty) { return $rows }
    }
    let lock = $ctx.root_dir | path join Cargo.lock
    let ws_names = $pkgs | get name
    if ($lock | path exists) {
        return (try {
            open --raw $lock | from toml | get -o package | default []
            | where {|p| $p.name not-in $ws_names }
            | each {|p| {name: $p.name, description: $"locked v($p.version)"} }
            | uniq-by name
        } catch { [] })
    }
    []
}

# The registries of ~/.cargo/config.toml and ./.cargo/config.toml.
@refresh --watch [.cargo/config.toml]
def cargo-hakari-registries []: nothing -> list<string> {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let regs = [($home | path join config.toml) ('.cargo' | path join config.toml)]
        | where { path exists }
        | each {|f| try { open --raw $f | from toml | get -o registries | default {} | columns } catch { [] } }
        | flatten
    [crates-io] ++ $regs | uniq
}

# Manage the workspace-hack crate; the options also follow the subcommands.
@global
@at-most-one [--quiet --verbose]
export extern "cargo hakari" [
    --quiet(-q)  # Print less
    --verbose(-v)  # Print more
    --color: string@$CARGO_HAKARI_COLORS  # When to color the output
]

# Print help or the version.
export extern "cargo hakari" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Create a workspace-hack crate.
@at-most-one [--dry-run --yes]
export extern "cargo hakari init" [
    path: directory  # Where to create it, relative to the workspace root
    --package-name(-p): string  # Name of the crate (default: the directory's)
    --skip-config  # Don't write .config/hakari.toml
    --dry-run(-n)  # Print what would be done (exits 1 if something would change)
    --yes(-y)  # Don't ask for confirmation
    --help(-h)  # Print help
]

# Write the workspace-hack crate's Cargo.toml.
export extern "cargo hakari generate" [
    --diff  # Print a diff instead (exits 1 if there is one)
    --help(-h)  # Print help
]

# Check that the workspace-hack crate unifies every feature.
export extern "cargo hakari verify" [
    --help(-h)  # Print help
]

# Make the workspace's crates depend on the workspace-hack crate.
@at-most-one [--dry-run --yes]
export extern "cargo hakari manage-deps" [
    --package(-p)*: string@cargo-hakari-packages.name  # Only this crate
    --dry-run(-n)  # Print the changes (exits 1 if there are some)
    --yes(-y)  # Don't ask for confirmation
    --help(-h)  # Print help
]

# Remove the workspace-hack dependency from the workspace's crates.
@at-most-one [--dry-run --yes]
export extern "cargo hakari remove-deps" [
    --package(-p)*: string@cargo-hakari-packages.name  # Only this crate
    --dry-run(-n)  # Print the changes (exits 1 if there are some)
    --yes(-y)  # Don't ask for confirmation
    --help(-h)  # Print help
]

# Empty the workspace-hack crate's dependencies.
export extern "cargo hakari disable" [
    --diff  # Print a diff instead (exits 1 if there is one)
    --help(-h)  # Print help
]

# Explain why a dependency is in the workspace-hack crate.
export extern "cargo hakari explain" [
    dep: string@cargo-hakari-hack-deps.name  # Dependency to explain
    --help(-h)  # Print help
]

# Publish a crate without its workspace-hack dependency. The arguments after the package go
# to `cargo publish`; these are the usual ones.
export extern "cargo hakari publish" [
    --package(-p): string@cargo-hakari-packages.name  # Crate to publish
    --dry-run(-n)  # Check everything without uploading
    --no-verify  # Don't build the crate to check it
    --allow-dirty  # Allow uncommitted changes
    --token: string  # Registry token
    --index: string  # Registry index URL
    --registry: string@cargo-hakari-registries  # Registry to publish to
    --target: string  # Target triple to build for
    --target-dir: directory  # Directory for the build artifacts
    --features*: list<string>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --jobs(-j): int  # Number of parallel jobs
    --keep-going  # Build as much as possible after an error
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --frozen  # Same as --locked and --offline
    ...args: string  # Other arguments of `cargo publish`
    --help(-h)  # Print help
]
