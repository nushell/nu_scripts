# Completions for cargo-geiger, which counts the unsafe code of a crate and its dependencies
# (`cargo geiger`), in the completion language.

const CARGO_GEIGER_COLORS = {
    auto: "Color when writing to a terminal"
    always: "Always color"
    never: "Never color"
}

const CARGO_GEIGER_OUTPUT_FORMATS = {
    Utf8: "Dependency tree with UTF-8 symbols (default)"
    Ascii: "Dependency tree with ASCII symbols"
    GitHubMarkdown: "GitHub-flavored Markdown"
    Json: "JSON report"
    Ratio: "Ratio of unsafe expressions"
}

# The workspace's crates and the locked dependencies of Cargo.lock.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-geiger-packages [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    mut at = if ($manifest_path | is-not-empty) { $manifest_path | path expand | path dirname } else { $env.PWD }
    mut items = []
    loop {
        let m = $at | path join Cargo.toml
        if ($m | path exists) {
            let doc = try { open --raw $m | from toml } catch { {} }
            if ($doc.package?.name? | is-not-empty) {
                $items = ($items | append {value: $doc.package.name, description: "workspace crate"})
            }
            for pat in ($doc.workspace?.members? | default []) {
                for sub in (try { glob ($at | path join $pat | path join Cargo.toml) } catch { [] }) {
                    let sdoc = try { open --raw $sub | from toml } catch { {} }
                    if ($sdoc.package?.name? | is-not-empty) {
                        $items = ($items | append {value: $sdoc.package.name, description: "workspace member"})
                    }
                }
            }
        }
        let lock = $at | path join Cargo.lock
        if ($lock | path exists) {
            let locked = try {
                open --raw $lock | from toml | get -o package | default []
                | each {|p| {value: $p.name, description: $"v($p.version)"} }
            } catch { [] }
            $items = ($items ++ $locked)
            break
        }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    $items | uniq-by value
}

# The features of Cargo.toml and of its workspace members.
@refresh --watch [Cargo.toml]
def cargo-geiger-features [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> list<string> {
    let m = if ($manifest_path | is-not-empty) { $manifest_path } else { ($env.PWD | path join Cargo.toml) }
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
def cargo-geiger-targets []: nothing -> list<string> {
    let out = try { ^rustc --print target-list | complete } catch { return [] }
    if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
}

# Count the unsafe code of a crate and its dependencies.
@at-most-one [--target --all-targets]
@at-most-one [--no-indent --prefix-depth]
@at-most-one [--verbose --quiet]
export extern "cargo geiger" [
    --package(-p): string@cargo-geiger-packages.value  # Package to start the tree at
    --features: string@cargo-geiger-features  # Features to activate (space-separated)
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --target: string@cargo-geiger-targets  # Only dependencies of this target triple
    --all-targets  # Dependencies of every target
    --manifest-path: path  # Path to Cargo.toml
    --invert(-i)  # Invert the tree
    --no-indent  # Print a flat list
    --prefix-depth  # Start each line with its depth in the tree
    --all(-a)  # Don't deduplicate repeated dependencies
    --format: string  # How to print each dependency (`{p}`, `{l}`, `{r}`)
    --output-format: string@$CARGO_GEIGER_OUTPUT_FORMATS  # Format of the report
    --update-readme  # Write the report into README.md
    --readme-path: path  # README.md to update
    --section-name: string  # Section of README.md to update
    --include-tests  # Count unsafe code in tests too
    --build-dependencies  # Also scan build-dependencies
    --dev-dependencies  # Also scan dev-dependencies
    --all-dependencies  # Scan normal, build and dev-dependencies
    --forbid-only(-f)  # Only check entry points for `#![forbid(unsafe_code)]`, without building
    --verbose(-v)*  # Verbose output (`-vv`: also build.rs output)
    --quiet(-q)  # Print only the tree
    --color: string@$CARGO_GEIGER_COLORS  # When to color the output
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    --offline  # Run without accessing the network
    -Z*: string  # Unstable (nightly-only) cargo flag
    --version(-V)  # Print the version
    --help(-h)  # Print help
]
