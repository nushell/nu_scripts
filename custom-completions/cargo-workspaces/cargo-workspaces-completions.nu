# Completions for cargo-workspaces (`cargo workspaces`, `cargo ws`), which lists, versions and
# publishes the crates of a workspace, in the completion language.
# Load with `use cargo-workspaces-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_WS_BUMPS = {
    major: "Bump the major version"
    minor: "Bump the minor version"
    patch: "Bump the patch version"
    premajor: "Bump the major version and start a pre-release"
    preminor: "Bump the minor version and start a pre-release"
    prepatch: "Bump the patch version and start a pre-release"
    prerelease: "Bump the pre-release"
    skip: "Don't bump"
    custom: "Set the version given next"
}

# The crates of the workspace, from the manifests: the nearest one up, and the workspace's members.
def cargo-ws-crates []: nothing -> table<name: string, description: string> {
    mut at = $env.PWD
    mut chain = []
    loop {
        let manifest = $at | path join Cargo.toml
        if ($manifest | path exists) { $chain = ($chain | append $manifest) }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    if ($chain | is-empty) { return [] }
    let root = $chain | where {|m| try { (open --raw $m | from toml).workspace? != null } catch { false } } | last | default ($chain | first)
    let root_dir = $root | path dirname
    let members = try {
        open --raw $root | from toml | get -o workspace.members | default []
        | each {|pattern| glob ($root_dir | path join $pattern Cargo.toml) } | flatten
    } catch { [] }
    [$root] ++ $chain ++ $members | uniq | each {|m|
        try {
            let package = open --raw $m | from toml | get -o package
            if ($package.name? | is-empty) { [] } else { [{name: $package.name, description: ($m | path relative-to $root_dir)}] }
        } catch { [] }
    } | flatten | uniq-by name
}

# The output of git, or nothing when it fails or is missing.
def --wrapped cargo-ws-git [...args: string]: nothing -> list<string> {
    let run = try { ^git ...$args | complete } catch { return [] }
    if $run.exit_code == 0 { $run.stdout | lines } else { [] }
}

# The tags and branches of the repository.
def cargo-ws-refs []: nothing -> table<value: string, description: string> {
    let tags = cargo-ws-git tag --sort=-creatordate | each {|t| {value: $t, description: 'tag'} }
    let branches = cargo-ws-git for-each-ref '--format=%(refname:short)' refs/heads | each {|b| {value: $b, description: 'branch'} }
    $tags ++ $branches | uniq-by value
}

# The remotes of the repository.
def cargo-ws-remotes []: nothing -> list<string> {
    cargo-ws-git remote
}

# The registries of the cargo configs, and crates-io.
def cargo-ws-registries []: nothing -> table<value: string, description: string> {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let configured = [($home | path join config.toml) ('.cargo' | path join config.toml)] | where { path exists } | each {|f|
        try { open --raw $f | from toml | get -o registries | default {} | transpose value table | each {|r| {value: $r.value, description: ($r.table.index? | default '')} } } catch { [] }
    } | flatten
    [{value: crates-io, description: 'crates.io'}] ++ $configured | uniq-by value
}

# How to show a list of crates
type cargo-ws-list-flags = (
    --all(-a)  # Include private crates
    --long(-l)  # Show versions and paths
    --json  # Print JSON
)

# Which crates count as changed
type cargo-ws-change-flags = (
    --force: string  # Count the crates matching this glob as changed
    --ignore-changes: string  # Don't count changes to files matching this glob
    --since: string@cargo-ws-refs.value  # Look for changes since this ref (default: the last tag)
)

# Options of version and publish
type cargo-ws-version-flags = (
    ...cargo-ws-change-flags
    --pre-id: string  # Identifier of the pre-release, as alpha or rc
    --all(-a)  # Version private crates too
    --exact  # Require the workspace's own crates at exactly the new versions
    --yes(-y)  # Don't ask
    --no-git-commit  # Don't commit
    --allow-branch: string@cargo-ws-refs.value  # Branches a release may be made from (default: master)
    --amend  # Amend the last commit instead of making one
    --message(-m): string  # Commit message (default: Release %v)
    --no-git-tag  # Don't tag
    --no-individual-tags  # Don't tag each crate
    --no-global-tag  # Don't tag the workspace
    --tag-prefix: string  # Prefix of the workspace tag (default: v)
    --individual-tag-prefix: string  # Prefix of the crate tags (default: %n@)
    --no-git-push  # Don't push
    --git-remote: string@cargo-ws-remotes  # Remote to push to (default: origin)
)

# --- cargo workspaces -----------------------------------------------------------------------------

# Print help or the version.
export extern "cargo workspaces(ws)" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Manage the crates of a workspace.
export extern "cargo workspaces(ws)" [
    --manifest-path: path  # Cargo.toml of the workspace
    --verbose(-v)  # Say more
]

# List the crates of the workspace.
@at-most-one [--long --json]
export extern "cargo workspaces list(ls ll la)" [
    ...cargo-ws-list-flags
    --help(-h)  # Print help
]

# List the crates that changed since the last release.
@at-most-one [--long --json]
export extern "cargo workspaces changed" [
    ...cargo-ws-list-flags
    ...cargo-ws-change-flags
    --error-on-empty  # Fail when nothing changed
    --help(-h)  # Print help
]

# Bump the versions of the crates that changed.
@at-most-one [--no-git-commit --amend]
@at-most-one [--no-git-commit --message]
@at-most-one [--no-git-commit --allow-branch]
@at-most-one [--no-git-commit --no-git-tag]
@at-most-one [--no-git-commit --tag-prefix]
@at-most-one [--no-git-commit --individual-tag-prefix]
@at-most-one [--no-git-commit --no-individual-tags]
@at-most-one [--no-git-commit --no-global-tag]
@at-most-one [--no-git-commit --no-git-push]
@at-most-one [--no-git-commit --git-remote]
@at-most-one [--amend --message]
@at-most-one [--no-git-tag --tag-prefix]
@at-most-one [--no-git-tag --individual-tag-prefix]
@at-most-one [--no-git-tag --no-individual-tags]
@at-most-one [--no-individual-tags --individual-tag-prefix]
@at-most-one [--no-git-push --git-remote]
export extern "cargo workspaces version" [
    bump?: string@$CARGO_WS_BUMPS  # How to bump, or custom
    version?: string  # The version, after custom
    ...cargo-ws-version-flags
    --help(-h)  # Print help
]

# Bump the versions of the crates that changed and publish them.
@at-most-one [--no-git-commit --amend]
@at-most-one [--no-git-commit --message]
@at-most-one [--no-git-commit --allow-branch]
@at-most-one [--no-git-commit --no-git-tag]
@at-most-one [--no-git-commit --tag-prefix]
@at-most-one [--no-git-commit --individual-tag-prefix]
@at-most-one [--no-git-commit --no-individual-tags]
@at-most-one [--no-git-commit --no-global-tag]
@at-most-one [--no-git-commit --no-git-push]
@at-most-one [--no-git-commit --git-remote]
@at-most-one [--amend --message]
@at-most-one [--no-git-tag --tag-prefix]
@at-most-one [--no-git-tag --individual-tag-prefix]
@at-most-one [--no-git-tag --no-individual-tags]
@at-most-one [--no-individual-tags --individual-tag-prefix]
@at-most-one [--no-git-push --git-remote]
export extern "cargo workspaces publish" [
    bump?: string@$CARGO_WS_BUMPS  # How to bump, or custom
    version?: string  # The version, after custom
    ...cargo-ws-version-flags
    --publish-as-is(--from-git)  # Publish the crates as they are, without versioning
    --skip-published  # Skip the versions already published
    --no-verify  # Don't build the crates before publishing
    --allow-dirty  # Allow uncommitted changes
    --no-remove-dev-deps  # Keep the dev-dependencies
    --dry-run  # Check everything without publishing
    --token: string  # Registry token
    --registry: string@cargo-ws-registries  # Registry to publish to
    --locked  # Require Cargo.lock to stay unchanged
    --publish-interval: int  # Seconds to wait between crates
    --help(-h)  # Print help
]

# Run a command in each crate of the workspace.
export extern "cargo workspaces exec" [
    --no-bail  # Go on after a crate where the command fails
    --ignore: string  # Skip the crates matching this glob
    --ignore-private  # Skip private crates
    --help(-h)  # Print help
    ...command: string@command  # The command to run
]

# Create a crate in the workspace.
@at-most-one [--bin --lib]
export extern "cargo workspaces create" [
    path: directory  # Directory of the new crate
    --name: string  # Name of the crate (default: the directory's)
    --edition: string@[2015 2018 2021 2024]  # Edition of the crate
    --bin  # Make a binary crate
    --lib  # Make a library crate
    --help(-h)  # Print help
]

# Rename crates, or every crate by a pattern with %n.
@at-most-one [--from --all]
@at-most-one [--from --ignore]
export extern "cargo workspaces rename" [
    to: string  # New name, or a pattern where %n is the old name
    --from(-f): string@cargo-ws-crates.name  # Rename only this crate
    --all(-a)  # Rename private crates too
    --ignore: string  # Skip the crates matching this glob
    --help(-h)  # Print help
]

# Make a workspace of the crates under a directory.
export extern "cargo workspaces init" [
    path?: directory  # Root of the workspace (default: the current directory)
    --resolver: string@[1 2 3]  # Feature resolver of the workspace
    --help(-h)  # Print help
]

# List the crates in the order they'd be published.
@at-most-one [--long --json]
export extern "cargo workspaces plan" [
    --skip-published  # Leave out the versions already published
    --token: string  # Registry token
    --registry: string@cargo-ws-registries  # Registry to check
    --long(-l)  # Show versions and paths
    --json  # Print JSON
    --help(-h)  # Print help
]
