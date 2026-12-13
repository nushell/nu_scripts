# Completions for cargo-license, which lists the licenses of a crate's dependencies
# (`cargo license`), in the completion language.

const CARGO_LICENSE_COLORS = {
    auto: "Color when writing to a terminal (default)"
    always: "Always color"
    never: "Never color"
}

# The features of Cargo.toml and of its workspace members.
@refresh --watch [Cargo.toml]
def cargo-license-features [
    --manifest-path: string  # Path to Cargo.toml
    --current-dir: string  # Directory to run `cargo metadata` in
]: nothing -> list<string> {
    let m = if ($manifest_path | is-not-empty) {
        $manifest_path
    } else if ($current_dir | is-not-empty) {
        $current_dir | path join Cargo.toml
    } else {
        $env.PWD | path join Cargo.toml
    }
    if not ($m | path exists) { return [] }
    let root_dir = $m | path expand | path dirname
    let doc = try { open --raw $m | from toml } catch { {} }
    let direct = ($doc | get -o features) | default {} | columns
    let members = ($doc.workspace?.members? | default [])
        | each {|pat| try { glob ($root_dir | path join $pat | path join Cargo.toml) } catch { [] } }
        | flatten
        | each {|sub| try { open --raw $sub | from toml | get -o features | default {} | columns } catch { [] } }
        | flatten
    ($direct ++ $members) | uniq
}

# The target triples rustc knows.
@refresh once
def cargo-license-targets []: nothing -> list<string> {
    let out = try { ^rustc --print target-list | complete } catch { return [] }
    if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
}

# List the licenses of the dependencies.
@at-most-one [--tsv --json --gitlab]
export extern "cargo license" [
    --manifest-path: path  # Path to Cargo.toml
    --current-dir: directory  # Directory to run `cargo metadata` in
    --authors(-a)  # Show the authors of each crate
    --do-not-bundle(-d)  # One line per crate, not grouped by license
    --tsv(-t)  # Detailed output as tab-separated values
    --json(-j)  # Detailed output as JSON
    --gitlab  # Output a GitLab license scanning report
    --avoid-dev-deps  # Leave out dev-dependencies
    --avoid-build-deps  # Leave out build-dependencies
    --avoid-proc-macros  # Leave out proc-macro crates
    --features*: string@cargo-license-features  # Features to activate (space-separated)
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --direct-deps-only  # Only the root package and its direct dependencies
    --root-only  # Only the root package
    --filter-platform: string@cargo-license-targets  # Only dependencies of this target triple
    --color: string@$CARGO_LICENSE_COLORS  # When to color the output
    --version(-V)  # Print the version
    --help(-h)  # Print help
]
