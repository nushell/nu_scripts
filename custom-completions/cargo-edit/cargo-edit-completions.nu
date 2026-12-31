# Completions for cargo-edit's `cargo upgrade` and `cargo set-version`, in the completion
# language. (`cargo add` and `cargo remove` are cargo's own now.)

const CARGO_EDIT_UPGRADE_MODES = {
    allow: "Upgrade these requirements"
    ignore: "Leave these requirements"
}

const CARGO_EDIT_BUMP_LEVELS = {
    major: "Increment the major version (X.0.0)"
    minor: "Increment the minor version (x.Y.0)"
    patch: "Increment the patch version, or drop the pre-release"
    release: "Drop the pre-release"
    rc: "Increment or start a release candidate"
    beta: "Increment or start a beta"
    alpha: "Increment or start an alpha"
}

# The manifests of the workspace around `--manifest-path` or the current directory.
def cargo-edit-manifests [manifest_path?: string]: nothing -> list<string> {
    mut at = if ($manifest_path | is-empty) {
        $env.PWD
    } else if ($manifest_path | str ends-with 'Cargo.toml') {
        $manifest_path | path expand | path dirname
    } else {
        $manifest_path | path expand
    }
    mut chain = []
    loop {
        let candidate = $at | path join Cargo.toml
        if ($candidate | path exists) { $chain = ($chain | append $candidate) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    if ($chain | is-empty) { return [] }
    let root = $chain
        | where {|m| (try { (open --raw $m | from toml).workspace? != null } catch { false }) }
        | last
        | default ($chain | first)
    let root_dir = $root | path dirname
    let members = try {
        let doc = open --raw $root | from toml
        ($doc.workspace?.members? | default [])
        | each {|pat| try { glob ($root_dir | path join $pat | path join Cargo.toml) } catch { [] } }
        | flatten
    } catch { [] }
    ([$root] ++ $chain ++ $members) | uniq | where { path exists }
}

# The packages of the workspace, with their versions.
@refresh --watch [Cargo.toml]
def cargo-edit-packages [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, description: string> {
    cargo-edit-manifests $manifest_path
    | each {|m|
        try {
            let doc = open --raw $m | from toml
            if ($doc.package?.name? | is-not-empty) {
                let ver = $doc.package.version?
                let ver = if ($ver | describe) == 'string' { $"v($ver)" } else { 'workspace version' }
                [{name: $doc.package.name, description: $"($ver), ($m | path relative-to $env.PWD | default $m)"}]
            } else { [] }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# The dependencies the workspace's manifests declare.
@refresh --watch [Cargo.toml]
def cargo-edit-deps [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<dep: string, description: string> {
    cargo-edit-manifests $manifest_path
    | each {|m|
        try {
            let doc = open --raw $m | from toml
            let pkg = $doc.package?.name? | default 'workspace'
            let tables = [
                ($doc | get -o dependencies) ($doc | get -o dev-dependencies)
                ($doc | get -o build-dependencies) ($doc | get -o workspace.dependencies)
            ] ++ ($doc | get -o target | default {} | values | each {|t| [$t.dependencies? $t.dev-dependencies? $t.build-dependencies?] } | flatten)
            $tables | each {|tbl|
                $tbl | default {} | transpose dep spec | each {|row|
                    let req = if ($row.spec | describe) == 'string' { $row.spec } else { $row.spec.version? | default ($row.spec.path? | default ($row.spec.git? | default '*')) }
                    {dep: $row.dep, description: $"($pkg): ($req)"}
                }
            } | flatten
        } catch { [] }
    }
    | flatten
    | uniq-by dep
}

# `NAME[@VERSION]` of a dependency.
type cargo-edit-upgrade-spec = [dep: string@cargo-edit-deps.dep ("@" version: string)?]

# Upgrade the version requirements of the dependencies in Cargo.toml and update Cargo.lock.
@at-most-one [--rust-version --ignore-rust-version]
export extern "cargo upgrade" [
    --package(-p)*: cargo-edit-upgrade-spec  # Upgrade only this dependency (`name[@version]`)
    --exclude*: string@cargo-edit-deps.dep  # Don't upgrade this dependency
    --compatible?: string@$CARGO_EDIT_UPGRADE_MODES  # Upgrade to the latest compatible version (default: allow)
    --incompatible(-i)?: string@$CARGO_EDIT_UPGRADE_MODES  # Upgrade to the latest incompatible version (alone: allow)
    --pinned?: string@$CARGO_EDIT_UPGRADE_MODES  # Upgrade pinned requirements too (alone: allow)
    --recursive?: bool  # Also update the locked dependencies of the upgraded ones (default: true)
    --dry-run(-n)  # Print the changes without making them
    --manifest-path: path  # Path to Cargo.toml
    --rust-version: string  # Use this rust-version (MSRV) instead of the manifests'
    --ignore-rust-version  # Ignore the rust-version of the manifests
    --offline  # Run without accessing the network
    --locked  # Require Cargo.toml and Cargo.lock to remain unchanged
    --verbose(-v)*  # Verbose output (repeatable)
    -Z*: string  # Unstable (nightly-only) flag
    --version(-V)  # Print the version
    --help(-h)  # Print help
]

# Set the version of the packages in Cargo.toml.
@at-most-one [--package --workspace --all]
export extern "cargo set-version" [
    (
        version: string  # Version to set
        | --bump: string@$CARGO_EDIT_BUMP_LEVELS  # Part of the version to increment
    )?
    --metadata(-m): string  # Build metadata of the version (`+build.1`)
    --manifest-path: path  # Path to Cargo.toml
    --package(-p)*: string@cargo-edit-packages.name  # Set the version of this package
    --workspace  # Set the version of every package of the workspace
    --all  # Same as --workspace (deprecated)
    --exclude*: string@cargo-edit-packages.name  # Don't change this package
    --dry-run(-n)  # Print the changes without making them
    --offline  # Run without accessing the network
    --locked  # Require Cargo.lock to be up to date
    -Z*: string  # Unstable (nightly-only) flag
    --version(-V)  # Print the version
    --help(-h)  # Print help
]
