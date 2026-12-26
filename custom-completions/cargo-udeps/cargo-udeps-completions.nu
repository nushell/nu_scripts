# Completions for cargo-udeps, which finds unused dependencies by building the crate
# (`cargo udeps`, nightly), in the completion language.

const CARGO_UDEPS_COLORS = {
    auto: "Color when writing to a terminal"
    always: "Always color"
    never: "Never color"
}

const CARGO_UDEPS_MESSAGE_FORMATS = {
    human: "Human-readable diagnostics (default)"
    short: "One-line diagnostics"
    json: "JSON diagnostics"
}

const CARGO_UDEPS_OUTPUTS = {
    human: "Human-readable report (default)"
    json: "JSON report"
}

const CARGO_UDEPS_PROFILES = {
    dev: "Unoptimized, with debug info (default)"
    release: "Optimized"
    test: "For tests"
    bench: "For benchmarks"
}

# The manifests of the workspace around `--manifest-path` or the current directory.
def cargo-udeps-manifests [manifest_path?: string]: nothing -> list<string> {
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

# The packages, targets (`bin`, `example`, `test`, `bench`) and features of the workspace.
@refresh --watch [Cargo.toml]
def cargo-udeps-workspace [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<name: string, kind: string, description: string> {
    cargo-udeps-manifests $manifest_path
    | each {|m|
        try {
            let doc = open --raw $m | from toml
            let dir = $m | path dirname
            let pkg = $doc.package?.name? | default ''
            let pkg_rows = if ($pkg | is-not-empty) { [{name: $pkg, kind: package, description: ($m | path relative-to $env.PWD | default $m)}] } else { [] }
            let bins = ($doc.bin? | default []) | where {|t| $t.name? | is-not-empty } | each {|t| {name: $t.name, kind: bin, description: $"binary of ($pkg)"} }
            let main_bin = if ($pkg | is-not-empty) and ($bins | is-empty) and (($dir | path join src main.rs) | path exists) {
                [{name: $pkg, kind: bin, description: $"binary of ($pkg)"}]
            } else { [] }
            let scan = {|subdir, kind|
                let p = $dir | path join $subdir
                if ($p | path exists) {
                    try { glob ($p | path join '*.rs') | each {|f| {name: ($f | path parse | get stem), kind: $kind, description: $"($kind) of ($pkg)"} } } catch { [] }
                } else { [] }
            }
            let features = ($doc.features? | default {} | columns) | each {|f| {name: $f, kind: feature, description: $"feature of ($pkg)"} }
            $pkg_rows ++ $bins ++ $main_bin ++ (do $scan examples example) ++ (do $scan tests test) ++ (do $scan benches bench) ++ $features
        } catch { [] }
    }
    | flatten
    | uniq
}

# The built-in profiles and the `[profile.*]` of the manifests.
@refresh --watch [Cargo.toml]
def cargo-udeps-profiles [
    --manifest-path: string  # Path to Cargo.toml
]: nothing -> table<value: string, description: string> {
    let custom = cargo-udeps-manifests $manifest_path
        | each {|m|
            try { open --raw $m | from toml | get -o profile | default {} | columns | each {|p| {value: $p, description: 'custom profile'} } } catch { [] }
        }
        | flatten
    ($CARGO_UDEPS_PROFILES | transpose value description) ++ $custom | uniq-by value
}

# The target triples rustc knows.
@refresh once
def cargo-udeps-targets []: nothing -> list<string> {
    let out = try { ^rustc --print target-list | complete } catch { return [] }
    if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
}

# Find the unused dependencies of the workspace (needs a nightly toolchain).
@at-most-one [--package --workspace --all]
@at-most-one [--release --profile]
@at-most-one [--all-features --no-default-features]
@at-most-one [--verbose --quiet]
export extern "cargo udeps" [
    --package(-p)*: string@cargo-udeps-workspace.name(kind: package)  # Check this package
    --workspace  # Check every package of the workspace
    --all  # Same as --workspace (deprecated)
    --exclude*: string@cargo-udeps-workspace.name(kind: package)  # Don't check this package
    --jobs(-j): int  # Number of parallel jobs
    --lib  # Only the library
    --bin?*: string@cargo-udeps-workspace.name(kind: bin)  # Only this binary
    --bins  # All binaries
    --example?*: string@cargo-udeps-workspace.name(kind: example)  # Only this example
    --examples  # All examples
    --test?*: string@cargo-udeps-workspace.name(kind: test)  # Only this integration test
    --tests  # All tests
    --bench?*: string@cargo-udeps-workspace.name(kind: bench)  # Only this benchmark
    --benches  # All benchmarks
    --all-targets  # All targets
    --release  # Build with the release profile
    --profile: string@cargo-udeps-profiles.value  # Build with this profile
    --features*: list<string@cargo-udeps-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the `default` feature
    --target: string@cargo-udeps-targets  # Build for this target triple
    --target-dir: directory  # Directory for the build artifacts
    --manifest-path: path  # Path to Cargo.toml
    --message-format*: string@$CARGO_UDEPS_MESSAGE_FORMATS  # Format of the compiler's diagnostics
    --output: string@$CARGO_UDEPS_OUTPUTS  # Format of the report
    --backend: string@[depinfo]  # How to find the unused dependencies
    --keep-going  # Build as much as possible after an error
    --color: string@$CARGO_UDEPS_COLORS  # When to color the output
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    --offline  # Run without accessing the network
    --quiet(-q)  # No output on stdout
    --verbose(-v)*  # Verbose output (`-vv`: also build.rs output)
    --version(-V)  # Print the version
    --help(-h)  # Print help
]
