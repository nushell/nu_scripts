# Completions for cargo-public-api, which lists and diffs the public API of a library crate
# (`cargo public-api`), in the completion language.

const CARGO_PUBLIC_API_COLORS = {
    auto: "Color when writing to a terminal (default)"
    always: "Always color (default when --color is alone)"
    never: "Never color"
}

const CARGO_PUBLIC_API_OMIT = {
    blanket-impls: "Blanket implementations (`impl<T> Any for T`)"
    auto-trait-impls: "Auto trait implementations (`Send`, `Sync`, `Unpin`)"
    auto-derived-impls: "Derived implementations (`Clone`, `Debug`, ...)"
}

const CARGO_PUBLIC_API_DENY = {
    all: "Fail on any change"
    added: "Fail on additions"
    changed: "Fail on changes"
    removed: "Fail on removals"
}

const CARGO_PUBLIC_API_CAP_LINTS = {
    allow: "Allow every lint"
    warn: "Lints warn at most"
    deny: "Lints deny at most"
    forbid: "Lints forbid at most"
}

# The stdout of a command that succeeded, or nothing; rustup never installs a toolchain for it.
def cargo-public-api-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The workspace root above `--manifest-path` or the current directory.
def cargo-public-api-root [manifest_path?: string]: nothing -> string {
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

# The packages and features of the workspace, from `cargo metadata --no-deps --offline`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-public-api-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-public-api-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}]
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg_row ++ $feat_rows
    } | flatten
}

# What `diff` can compare with: `latest`, versions from git tags and Cargo.toml, and git ranges.
@refresh 30sec
def cargo-public-api-diff-refs [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let root = cargo-public-api-root $manifest_path
    let latest_row = [{value: "latest", description: "The latest published version"}]
    let manifest = $root | path join Cargo.toml
    let manifest_ver = if ($manifest | path exists) {
        let toml = try { open $manifest } catch { {} }
        let pv = $toml | get -o package.version | default ""
        if (($pv | describe) == "string" and $pv != "") {
            [{value: $pv, description: "The version of Cargo.toml"}]
        } else { [] }
    } else { [] }
    let tags = cargo-public-api-quiet { ^git -C $root tag --sort=-version:refname }
    | lines
    | first 20
    let tag_versions = $tags
    | parse --regex '^v?(?<ver>\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)$'
    | each {|r| {value: $r.ver, description: "Version of a git tag"} }
    let tag_ranges = $tags
    | first 8
    | each {|t| {value: $"($t)..HEAD", description: $"From ($t) to HEAD"} }
    let head_range = [{value: "HEAD~1..HEAD", description: "The last commit"}]
    ($latest_row ++ $manifest_ver ++ $tag_versions ++ $tag_ranges ++ $head_range) | uniq-by value
}

# The target triples rustup knows, the installed ones marked.
@refresh 5min
def cargo-public-api-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-public-api-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-public-api-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# List the public API of a library crate; the options also follow `diff`.
@global
export extern "cargo public-api" [
    --manifest-path: path  # Path to Cargo.toml
    --package(-p): string@cargo-public-api-workspace.name(kind: package)  # Package to list
    --omit*: list<string@$CARGO_PUBLIC_API_OMIT>  # Leave out these kinds of items
    --simplified(-s)*  # Leave out blanket (-s), auto trait (-ss) and derived (-sss) impls
    --features(-F)*: list<string@cargo-public-api-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --target: string@cargo-public-api-targets.value  # Build the rustdoc JSON for this target triple
    --color?: string@$CARGO_PUBLIC_API_COLORS  # When to color the output
    --rustdoc-json: path  # List the API of this rustdoc JSON file
    --target-dir: directory  # Directory for the build artifacts
    --cap-lints: string@$CARGO_PUBLIC_API_CAP_LINTS  # Cap the lints of the rustdoc build
    --debug-processing  # Show how the rustdoc JSON is processed
    --debug-sorting  # Show the sorting prefixes of the items
]

# Print help or the version.
export extern "cargo public-api" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Diff the public API against a release, a git range, or between two rustdoc JSON files.
export extern "cargo public-api diff" [
    from?: string@cargo-public-api-diff-refs.value | path  # `latest`, a version, `rev1..rev2` or a rustdoc JSON file
    to?: string@cargo-public-api-diff-refs.value | path  # A second version or rustdoc JSON file
    --deny*: string@$CARGO_PUBLIC_API_DENY  # Fail on this kind of change
    --force  # Check out the revisions even if the working tree is dirty
    --help(-h)  # Print help
]
