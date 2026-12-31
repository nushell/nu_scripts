# Completions for cargo-semver-checks, which finds semver violations in a crate's public API
# (`cargo semver-checks`), in the completion language.

const CARGO_SEMVER_CHECKS_COLORS = {
    auto: "Color when writing to a terminal (default)"
    always: "Always color"
    never: "Never color"
}

const CARGO_SEMVER_CHECKS_RELEASE_TYPES = {
    major: "Breaking changes are allowed"
    minor: "Additions are allowed, breaking changes aren't"
    patch: "Neither additions nor breaking changes are allowed"
}

const CARGO_SEMVER_CHECKS_Z_FLAGS = {
    help: "List the unstable flags and options"
    unstable-options: "Enable the unstable options"
}

# Some of the lints, for --explain.
const CARGO_SEMVER_CHECKS_LINTS = {
    constructible_struct_adds_field: "Constructible struct adds a new public field"
    constructible_struct_adds_private_field: "Exhaustive struct with public fields adds a private field"
    enum_marked_non_exhaustive: "Exhaustive public enum marked #[non_exhaustive]"
    enum_missing: "Public enum removed or renamed"
    enum_must_use_added: "Public enum marked #[must_use]"
    enum_variant_added: "Exhaustive public enum adds a new variant"
    enum_variant_missing: "Public enum variant removed or renamed"
    exported_function_changed_abi: "Exported function ABI changed"
    function_const_removed: "Public const fn lost `const` qualifier"
    function_missing: "Public function removed or renamed"
    function_parameter_count_changed: "Public function parameter count changed"
    function_unsafe_added: "Public safe function became `unsafe`"
    inherent_method_missing: "Public inherent method removed or renamed"
    module_missing: "Public module removed or renamed"
    pub_module_level_const_missing: "Public constant removed or renamed"
    struct_marked_non_exhaustive: "Public struct marked #[non_exhaustive]"
    struct_missing: "Public struct removed or renamed"
    struct_pub_field_missing: "Public struct field removed or made non-public"
    trait_method_added: "Trait without default impl adds a required method"
    trait_method_missing: "Public trait method removed or renamed"
    trait_missing: "Public trait removed or renamed"
    trait_unsafe_added: "Safe trait became `unsafe trait`"
    unit_struct_changed_kind: "Public unit struct changed to tuple or plain struct"
}

# The stdout of a command that succeeded, or nothing; rustup never installs a toolchain for it.
def cargo-semver-checks-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The workspace root above `--manifest-path` or the current directory.
def cargo-semver-checks-root [manifest_path?: string]: nothing -> string {
    mut at = if ($manifest_path | is-not-empty) {
        let joined = $env.PWD | path join $manifest_path
        if (($joined | path type) == "dir") { $joined } else { $joined | path dirname }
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
def cargo-semver-checks-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let root = cargo-semver-checks-root $manifest_path
    let mpath = if ($manifest_path | is-not-empty) {
        if (($manifest_path | path type) == "dir") { $manifest_path | path join Cargo.toml } else { $manifest_path }
    } else {
        $root | path join Cargo.toml
    }
    let mflag = if ($mpath | path exists) { [--manifest-path $mpath] } else { [] }
    let meta = try {
        cargo-semver-checks-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}]
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg_row ++ $feat_rows
    } | flatten
}

# Versions to compare with: the version tags of git and the version of Cargo.toml.
@refresh --watch [Cargo.toml]
def cargo-semver-checks-versions [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let root = cargo-semver-checks-root $manifest_path
    let manifest = $root | path join Cargo.toml
    let current_ver = if ($manifest | path exists) {
        let toml = try { open $manifest } catch { {} }
        let pv = $toml | get -o package.version | default ""
        let wv = $toml | get -o workspace.package.version | default ""
        ([$pv $wv] | where {|x| ($x | describe) == "string" and $x != "" } | each {|v| {value: $v, description: "version in Cargo.toml"} })
    } else { [] }
    let tag_vers = cargo-semver-checks-quiet { ^git -C $root tag --sort=-version:refname }
    | lines
    | parse --regex '^v?(?<ver>\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?)$'
    | each {|r| {value: $r.ver, description: "version from git tag"} }
    ($tag_vers ++ $current_ver) | uniq-by value
}

# Revisions to compare with: git tags, branches and HEAD.
@refresh 30sec
def cargo-semver-checks-git-refs [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let root = cargo-semver-checks-root $manifest_path
    let tags = cargo-semver-checks-quiet { ^git -C $root tag --sort=-creatordate }
    | lines
    | first 30
    | each {|t| {value: $t, description: "git tag"} }
    let branches = cargo-semver-checks-quiet { ^git -C $root for-each-ref --format=%(refname:short) refs/heads refs/remotes }
    | lines
    | where $it != "origin"
    | each {|b| {value: $b, description: "git branch"} }
    let heads = [
        {value: "HEAD", description: "current commit"}
        {value: "HEAD~1", description: "parent commit"}
    ]
    ($tags ++ $branches ++ $heads) | uniq-by value
}

# The target triples rustup knows, the installed ones marked.
@refresh 5min
def cargo-semver-checks-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-semver-checks-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-semver-checks-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# Options of every form
type cargo-semver-checks-flags = (
    --manifest-path: path  # Path to Cargo.toml of the crate or workspace
    --package(-p)*: string@cargo-semver-checks-workspace.name(kind: package)  # Check this package
    --workspace(--all)                                                    # Check every library package of the workspace
    --exclude*: string@cargo-semver-checks-workspace.name(kind: package)  # Don't check this package
    --release-type: string@$CARGO_SEMVER_CHECKS_RELEASE_TYPES  # Check against this kind of release
    --target: string@cargo-semver-checks-targets.value  # Build the rustdoc JSON for this target triple
    --color: string@$CARGO_SEMVER_CHECKS_COLORS  # When to color the output
    --verbose(-v)*  # More output (repeatable)
    --quiet(-q)*  # Less output (repeatable)
    -Z*: string@$CARGO_SEMVER_CHECKS_Z_FLAGS | string  # Unstable flag (`-Z help` lists them)
    --help(-h)  # Print help
)

# Options that pick the baseline and the features, when the crates are built from source
type cargo-semver-checks-source-flags = (
    --baseline-version: string@cargo-semver-checks-versions.value  # Compare with this version from the registry
    --baseline-rev: string@cargo-semver-checks-git-refs.value  # Compare with this git revision
    --baseline-root: directory  # Compare with the crate in this directory
    --default-features  # Only the default features, and those named
    --only-explicit-features  # Only the features named
    --all-features  # Every feature
    --features*: list<string@cargo-semver-checks-workspace.name(kind: feature)>  # Activate these features in both
    --baseline-features*: list<string@cargo-semver-checks-workspace.name(kind: feature)>  # Activate these features in the baseline
    --current-features*: list<string@cargo-semver-checks-workspace.name(kind: feature)>  # Activate these features in the current crate
)

# Options `-Z unstable-options` enables
type cargo-semver-checks-unstable-flags = (
    --witness-hints  # Print code that witnesses the breakage
    --consistency-check  # Check the lints against their witnesses
    --stability-aware  # Take rustdoc stability attributes into account
)

# Check a crate for semver violations against its last release, a git revision or a directory.
@at-most-one [--baseline-version --baseline-rev --baseline-root]
@at-most-one [--default-features --only-explicit-features --all-features]
@at-most-one [--verbose --quiet]
export extern "cargo semver-checks" [
    ...cargo-semver-checks-source-flags
    ...cargo-semver-checks-flags
]

# Check two rustdoc JSON files against each other.
@at-most-one [--verbose --quiet]
export extern "cargo semver-checks" [
    (--baseline-rustdoc(-b): path)  # Rustdoc JSON of the baseline
    --current-rustdoc(-c): path  # Rustdoc JSON of the current crate (default: build it)
    ...cargo-semver-checks-flags
]

# Report a bug, list the lints, explain one, or print help or the version.
export extern "cargo semver-checks" [
    (
        --bugreport  # Print what a bug report needs
        | --list  # List the lints and the version bump each needs
        | --explain: string@$CARGO_SEMVER_CHECKS_LINTS | string  # Explain this lint
        | --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# The unstable options of `cargo semver-checks`.
export extern "cargo semver-checks -Z unstable-options" [
    ...cargo-semver-checks-unstable-flags
]

# Check a crate for semver violations against its last release, a git revision or a directory.
@at-most-one [--baseline-version --baseline-rev --baseline-root]
@at-most-one [--default-features --only-explicit-features --all-features]
@at-most-one [--verbose --quiet]
export extern "cargo semver-checks check-release" [
    ...cargo-semver-checks-source-flags
    ...cargo-semver-checks-flags
]

# Check two rustdoc JSON files against each other.
@at-most-one [--verbose --quiet]
export extern "cargo semver-checks check-release" [
    (--baseline-rustdoc(-b): path)  # Rustdoc JSON of the baseline
    --current-rustdoc(-c): path  # Rustdoc JSON of the current crate (default: build it)
    ...cargo-semver-checks-flags
]

# The unstable options of `cargo semver-checks check-release`.
export extern "cargo semver-checks check-release -Z unstable-options" [
    ...cargo-semver-checks-unstable-flags
]
