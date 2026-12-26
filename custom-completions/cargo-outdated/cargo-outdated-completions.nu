# Completions for cargo-outdated, which shows the dependencies with newer versions
# (`cargo outdated`), in the completion language. Completion reads only the manifests and
# Cargo.lock; it never asks a registry.

const CARGO_OUTDATED_FORMATS = {
    list: "Table (default)"
    json: "JSON"
}

const CARGO_OUTDATED_COLORS = {
    auto: "Color when writing to a terminal (default)"
    always: "Always color"
    never: "Never color"
}

# The manifests of the workspace around `--manifest-path` or the current directory.
def cargo-outdated-manifests [manifest_path?: string]: nothing -> list<string> {
    mut at = if ($manifest_path | is-not-empty) { $manifest_path | path expand | path dirname } else { $env.PWD }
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

# The packages of the workspace.
@refresh --watch [Cargo.toml]
def cargo-outdated-packages [
    --manifest-path(-m): string  # Path to Cargo.toml
]: nothing -> table<name: string, description: string> {
    cargo-outdated-manifests $manifest_path
    | each {|m|
        try {
            let doc = open --raw $m | from toml
            if ($doc.package?.name? | is-not-empty) {
                [{name: $doc.package.name, description: ($m | path relative-to $env.PWD | default $m)}]
            } else { [] }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# The dependencies of the manifests and of Cargo.lock.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-outdated-deps [
    --manifest-path(-m): string  # Path to Cargo.toml
]: nothing -> table<name: string, description: string> {
    let from_toml = cargo-outdated-manifests $manifest_path
        | each {|m|
            try {
                let doc = open --raw $m | from toml
                let pkg = $doc.package?.name? | default 'workspace'
                [
                    ($doc | get -o dependencies) ($doc | get -o dev-dependencies)
                    ($doc | get -o build-dependencies) ($doc | get -o workspace.dependencies)
                ]
                | each {|section| $section | default {} | columns }
                | flatten
                | uniq
                | each {|d| {name: $d, description: $"dependency of ($pkg)"} }
            } catch { [] }
        }
        | flatten
    let lock = if ($manifest_path | is-not-empty) { $manifest_path | path expand | path dirname | path join Cargo.lock } else { 'Cargo.lock' }
    let from_lock = if ($lock | path exists) {
        try {
            open --raw $lock | from toml | get -o package | default []
            | each {|p| {name: $p.name, description: $"locked v($p.version)"} }
        } catch { [] }
    } else { [] }
    ($from_toml ++ $from_lock) | uniq-by name
}

# The features of the workspace's manifests.
@refresh --watch [Cargo.toml]
def cargo-outdated-features [
    --manifest-path(-m): string  # Path to Cargo.toml
]: nothing -> table<name: string, description: string> {
    cargo-outdated-manifests $manifest_path
    | each {|m|
        try {
            let doc = open --raw $m | from toml
            let pkg = $doc.package?.name? | default 'workspace'
            ($doc | get -o features | default {} | columns) | each {|f| {name: $f, description: $"feature of ($pkg)"} }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# Show the dependencies that have newer versions.
@at-most-one [--verbose --quiet]
export extern "cargo outdated" [
    --format: string@$CARGO_OUTDATED_FORMATS  # Output format
    --color: string@$CARGO_OUTDATED_COLORS  # When to color the output
    --features*: list<string@cargo-outdated-features.name>  # Features to activate
    --ignore(-i)*: list<string@cargo-outdated-deps.name>  # Leave these dependencies out of the output
    --exclude(-x)*: list<string@cargo-outdated-deps.name>  # Leave these dependencies out of the build
    --manifest-path(-m): path  # Path to Cargo.toml
    --packages(-p)*: list<string@cargo-outdated-packages.name>  # Check only these packages
    --root(-r): string@cargo-outdated-packages.name  # Package to treat as the root
    --depth(-d): int  # How deep in the dependency tree to look
    --root-deps-only(-R)  # Only the root's direct dependencies (same as --depth 1)
    --workspace(-w)  # Check every member of the workspace
    --aggressive(-a)  # Also consider pre-release versions
    --ignore-external-rel(-e)  # Ignore path dependencies outside the workspace
    --exit-code: int  # Exit with this code when something is outdated
    --offline(-o)  # Run without accessing the network
    --quiet(-q)  # Suppress cargo's warnings
    --verbose(-v)*  # Verbose output (repeatable)
    --version(-V)  # Print the version
    --help(-h)  # Print help
]
