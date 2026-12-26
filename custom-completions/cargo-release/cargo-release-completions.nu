# Completions for cargo-release (`cargo release` and its steps), which bumps, commits, publishes,
# tags and pushes a release, in the completion language.
# Load with `use cargo-release-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_RELEASE_LEVELS = {
    major: "Bump the major version"
    minor: "Bump the minor version"
    patch: "Bump the patch version"
    release: "Drop the pre-release part"
    rc: "Bump or start the -rc.N pre-release"
    beta: "Bump or start the -beta.N pre-release"
    alpha: "Bump or start the -alpha.N pre-release"
}

# The release config: the file --config names, else the nearest release.toml, else the
# `metadata.release` table of the nearest Cargo.toml.
def cargo-release-config [config?: string]: nothing -> record {
    if ($config | is-not-empty) {
        return (if ($config | path exists) { try { open --raw $config | from toml } catch { {} } } else { {} })
    }
    mut at = $env.PWD
    loop {
        let file = $at | path join release.toml
        if ($file | path exists) { return (try { open --raw $file | from toml } catch { {} }) }
        let manifest = $at | path join Cargo.toml
        if ($manifest | path exists) {
            let doc = try { open --raw $manifest | from toml } catch { {} }
            let meta = $doc | get -o workspace.metadata.release | default ($doc | get -o package.metadata.release)
            if $meta != null { return $meta }
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    {}
}

# The packages of the workspace, from the manifests: the nearest one up, and the workspace's members.
def cargo-release-packages []: nothing -> table<name: string, description: string> {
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

# The features of Cargo.toml, and the `enable-features` of the release config.
def cargo-release-features [--config(-c): string]: nothing -> list<string> {
    let configured = cargo-release-config $config | get -o enable-features | default []
    let declared = if ('Cargo.toml' | path exists) { try { open --raw Cargo.toml | from toml | get -o features | default {} | columns } catch { [] } } else { [] }
    $configured ++ $declared | uniq
}

# The output of git, or nothing when it fails or is missing.
def --wrapped cargo-release-git [...args: string]: nothing -> list<string> {
    let run = try { ^git ...$args | complete } catch { return [] }
    if $run.exit_code == 0 { $run.stdout | lines } else { [] }
}

# The `allow-branch` globs of the release config, and the local branches.
def cargo-release-branches [--config(-c): string]: nothing -> list<string> {
    let configured = cargo-release-config $config | get -o allow-branch | default []
    $configured ++ (cargo-release-git for-each-ref '--format=%(refname:short)' refs/heads) | uniq
}

# The tags of the repository, the newest first.
def cargo-release-tags []: nothing -> list<string> {
    cargo-release-git tag --sort=-creatordate
}

# The remotes of the repository, after the `push-remote` of the release config.
def cargo-release-remotes [--config(-c): string]: nothing -> list<string> {
    let remote = cargo-release-config $config | get -o push-remote
    let configured = if ($remote | is-empty) { [] } else { [$remote] }
    $configured ++ (cargo-release-git remote) | uniq
}

# The registries of the cargo configs, and crates-io.
def cargo-release-registries []: nothing -> table<value: string, description: string> {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let configured = [($home | path join config.toml) ('.cargo' | path join config.toml)] | where { path exists } | each {|f|
        try { open --raw $f | from toml | get -o registries | default {} | transpose value table | each {|r| {value: $r.value, description: ($r.table.index? | default '')} } } catch { [] }
    } | flatten
    [{value: crates-io, description: 'crates.io'}] ++ $configured | uniq-by value
}

# Which packages to release
type cargo-release-workspace-flags = (
    --manifest-path: path  # Cargo.toml of the workspace
    --package(-p)*: string@cargo-release-packages.name  # Package to release
    --workspace  # Release every package of the workspace
    --all  # Same as --workspace (deprecated)
    --exclude*: string@cargo-release-packages.name  # Package to leave out
)

# Where the config comes from
type cargo-release-config-file-flags = (
    --config(-c): path  # Release config to use
    --isolated  # Ignore the release configs of the project and the user
    -Z*: string@[workspace-publish]  # Unstable feature to enable
    --allow-branch*: list<string@cargo-release-branches>  # Branches a release may be made from
)

# Options of each step
type cargo-release-step-flags = (
    ...cargo-release-config-file-flags
    --execute(-x)  # Do it, instead of a dry run
    --no-confirm  # Don't ask before doing it
)

# Options of the commit step
type cargo-release-commit-flags = (
    --[no-]sign-commit  # Sign the commit
)

# Options of the publish step
type cargo-release-publish-flags = (
    --[no-]publish  # Publish to the registry
    --registry: string@cargo-release-registries  # Registry to publish to
    --[no-]verify  # Build the package before publishing it
    --features*: list<string@cargo-release-features>  # Features to build with
    --all-features  # Build with every feature
    --target: string  # Target to build for
)

# Options of the tag step
type cargo-release-tag-flags = (
    --[no-]tag  # Tag the release
    --[no-]sign-tag  # Sign the tag
    --tag-prefix: string  # Prefix of the tag name
    --tag-name: string  # Template of the tag name, as {{prefix}}v{{version}}
)

# Options of the push step
type cargo-release-push-flags = (
    --[no-]push  # Push the commit and the tag
    --push-remote: string@cargo-release-remotes  # Remote to push to (default: origin)
)

# Options that override the release config
type cargo-release-config-flags = (
    ...cargo-release-config-file-flags
    --[no-]sign  # Sign the commit and the tag
    --dependent-version: string@[upgrade fix]  # How to update the version requirements of dependents
    --certs-source: string@[webpki native]  # Root certificates for talking to the registry
    ...cargo-release-commit-flags
    ...cargo-release-publish-flags
    ...cargo-release-tag-flags
    ...cargo-release-push-flags
)

# --- cargo release --------------------------------------------------------------------------------

# Release packages: bump, commit, publish, tag and push.
@global [--quiet --verbose]
export extern "cargo release" [
    level?: string@$CARGO_RELEASE_LEVELS | string  # Level to bump, or the new version
    --metadata(-m): string  # Build metadata to add to the version
    --execute(-x)  # Do it, instead of a dry run
    --no-confirm  # Don't ask before doing it
    --prev-tag-name: string@cargo-release-tags  # Tag of the previous release
    ...cargo-release-workspace-flags
    ...cargo-release-config-flags
    --quiet(-q)*  # Say less
    --verbose(-v)*  # Say more
    --help(-h)  # Print help
    --version(-V)  # Print the version
]

# Release the packages whose version isn't published yet.
@global [--quiet --verbose]
export extern "cargo release" [
    --unpublished  # Release the packages whose version isn't published yet
    --execute(-x)  # Do it, instead of a dry run
    --no-confirm  # Don't ask before doing it
    --prev-tag-name: string@cargo-release-tags  # Tag of the previous release
    ...cargo-release-workspace-flags
    ...cargo-release-config-flags
    --quiet(-q)*  # Say less
    --verbose(-v)*  # Say more
    --help(-h)  # Print help
    --version(-V)  # Print the version
]

# Print the commits since the last release.
export extern "cargo release changes" [
    ...cargo-release-workspace-flags
    ...cargo-release-config-file-flags
    --prev-tag-name: string@cargo-release-tags  # Tag of the previous release
]

# Bump the versions of the packages.
export extern "cargo release version" [
    level: string@$CARGO_RELEASE_LEVELS | string  # Level to bump, or the new version
    --metadata(-m): string  # Build metadata to add to the version
    ...cargo-release-workspace-flags
    ...cargo-release-step-flags
]

# Update the files the config's pre-release-replacements name.
export extern "cargo release replace" [
    --unpublished  # Only the packages whose version isn't published yet
    ...cargo-release-workspace-flags
    ...cargo-release-step-flags
]

# Run the config's pre-release-hook.
export extern "cargo release hook" [
    --unpublished  # Only the packages whose version isn't published yet
    ...cargo-release-workspace-flags
    ...cargo-release-step-flags
]

# Commit the changes of the release.
export extern "cargo release commit" [
    --manifest-path: path  # Cargo.toml of the workspace
    ...cargo-release-step-flags
    ...cargo-release-commit-flags
]

# Publish the packages to the registry.
export extern "cargo release publish" [
    ...cargo-release-workspace-flags
    ...cargo-release-step-flags
    ...cargo-release-publish-flags
]

# Set the owners of the packages on the registry.
export extern "cargo release owner" [
    ...cargo-release-workspace-flags
    ...cargo-release-step-flags
]

# Tag the release.
export extern "cargo release tag" [
    ...cargo-release-workspace-flags
    ...cargo-release-step-flags
    ...cargo-release-tag-flags
]

# Push the commit and the tags.
export extern "cargo release push" [
    ...cargo-release-workspace-flags
    ...cargo-release-step-flags
    ...cargo-release-push-flags
]

# Print the release config as it applies.
export extern "cargo release config" [
    --output(-o): path  # File to write to (default: stdout)
    --manifest-path: path  # Cargo.toml of the workspace
    ...cargo-release-config-flags
]
