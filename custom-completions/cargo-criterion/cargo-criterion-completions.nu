# Completions for cargo-criterion, the benchmark runner of Criterion.rs, written in the completion
# language. Load with `use cargo-criterion-completions.nu *`, or let `cargo criterion` load it.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_CRITERION_COLORS = {
    auto: "Color output when stderr is a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Disable ANSI color codes and line overwriting"
}

const CARGO_CRITERION_OUTPUT_FORMATS = {
    criterion: "Confidence intervals, throughput, and regression deltas (default)"
    quiet: "Confidence intervals without historical change comparisons"
    verbose: "Detailed statistical metrics and confidence intervals"
    bencher: "Emulate nightly libtest / bencher single-line format"
}

const CARGO_CRITERION_PLOTTING_BACKENDS = {
    gnuplot: "Render SVG/HTML charts using external gnuplot"
    plotters: "Render charts in pure Rust using the plotters crate"
    disabled: "Disable HTML and SVG chart generation"
}

const CARGO_CRITERION_MESSAGE_FORMATS = {
    json: "Emit machine-readable JSON benchmark records on stdout"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-criterion-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Locate workspace root upward from `--manifest-path` or `$env.PWD`.
def cargo-criterion-root [manifest_path?: string]: nothing -> string {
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

# Read `[[bench]]` targets directly from Cargo.toml manifests (and `benches/*.rs` auto-targets).
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-criterion-benches [
    --manifest-path: string
    --package(-p): list<string>
]: nothing -> table<value: string, package: string, description: string> {
    let root = cargo-criterion-root $manifest_path
    let root_toml_path = if ($manifest_path | is-not-empty) { $manifest_path } else { $root | path join Cargo.toml }
    if not ($root_toml_path | path exists) { return [] }
    let root_toml = try { open $root_toml_path } catch { {} }
    let member_globs = $root_toml | get -o workspace.members | default []
    let member_manifests = $member_globs | each {|g|
        try { glob (($root_toml_path | path dirname) | path join $g Cargo.toml) } catch { [] }
    } | flatten
    let manifests = ([$root_toml_path] ++ $member_manifests) | uniq | where ($it | path exists)
    $manifests | each {|m|
        let data = try { open $m } catch { {} }
        let pkg = $data | get -o package.name | default ""
        if ($pkg | is-empty) or (($package | is-not-empty) and ($pkg not-in $package)) {
            []
        } else {
            let explicit = $data.bench? | default [] | each {|b|
                let name = $b.name? | default ""
                if ($name | is-empty) {
                    null
                } else {
                    let harness = if (($b.harness? | default true) == false) { "harness = false" } else { "[[bench]]" }
                    {value: $name, package: $pkg, description: $"($pkg) · ($harness)"}
                }
            } | compact
            let bdir = ($m | path dirname) | path join benches
            let autodisc = if ($bdir | path exists) {
                try {
                    %ls $bdir | where type == file and ($it.name | str ends-with ".rs") | each {|f|
                        let stem = $f.name | path parse | get stem
                        {value: $stem, package: $pkg, description: $"($pkg) · benches/($stem).rs"}
                    }
                } catch { [] }
            } else { [] }
            ($explicit ++ $autodisc) | uniq-by value
        }
    } | flatten
}

# Workspace packages, non-bench targets, and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-criterion-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-criterion-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}]
        let target_rows = $p.targets? | default [] | each {|t|
            let raw = $t.kind? | default ["lib"] | first
            let kind = if $raw in ["bin" "example" "test" "bench"] { $raw } else { "lib" }
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) in ($p.name)"}
        }
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg_row ++ $target_rows ++ $feat_rows
    } | flatten
}

# Installed and supported rustc target triples.
@refresh 5min
def cargo-criterion-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-criterion-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-criterion-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# --- cargo criterion ------------------------------------------------------------------------------

# Print cargo-criterion help or version information.
export extern "cargo criterion" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Run, analyze and report the Criterion.rs benchmarks of a workspace.
@requires [--exclude] [--workspace]
export extern "cargo criterion" [
    filter?: string  # Only the benchmarks whose names match this regex
    --bench*: string@cargo-criterion-benches.value  # Benchmark only the named `[[bench]]` target
    --benches  # Benchmark all benchmark targets
    --lib  # Benchmark only this package's library
    --bin*: string@cargo-criterion-workspace.name(kind: bin)  # Benchmark only the named binary target
    --bins  # Benchmark all binary targets
    --example*: string@cargo-criterion-workspace.name(kind: example)  # Benchmark only the named example target
    --examples  # Benchmark all example targets
    --test*: string@cargo-criterion-workspace.name(kind: test)  # Benchmark only the named test target
    --tests  # Benchmark all test targets
    --all-targets  # Benchmark all targets
    --package(-p)*: string@cargo-criterion-workspace.name(kind: package)  # Package to run benchmarks for
    --workspace(--all)                                                # Benchmark all packages in the workspace
    --exclude*: string@cargo-criterion-workspace.name(kind: package)  # Exclude packages from workspace benchmark
    --features*: list<string@cargo-criterion-workspace.name(kind: feature)>  # Space or comma-separated features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --criterion-manifest-path: path  # Path to criterion.toml configuration file
    --output-format: string@$CARGO_CRITERION_OUTPUT_FORMATS  # CLI report format
    --plotting-backend: string@$CARGO_CRITERION_PLOTTING_BACKENDS  # Chart backend (gnuplot, plotters, disabled)
    --message-format: string@$CARGO_CRITERION_MESSAGE_FORMATS  # Machine-readable stdout message format (json)
    --history-id: string  # Run identifier (e.g. commit hash) shown in HTML history reports
    --history-description: string  # Run description (e.g. commit subject) shown in history reports
    --no-run  # Compile benchmark executables without running them
    --no-fail-fast  # Continue running remaining benchmark targets after a failure
    --debug  # Compile benchmarks with unoptimized `test` profile for quick checks
    --manifest-path: path  # Path to Cargo.toml
    --jobs(-j): int  # Number of parallel Cargo build jobs
    --target: string@cargo-criterion-targets  # Build benchmarks for target triple
    --target-dir: directory  # Directory for generated Cargo artifacts
    --color: string@$CARGO_CRITERION_COLORS  # Control ANSI color output
    --verbose(-v)*  # Verbose Cargo build output (-vv for build.rs output)
    --frozen  # Require Cargo.lock and cache are up to date
    --locked  # Require Cargo.lock is up to date
    --offline  # Run Cargo without accessing the network
    -Z*: string  # Unstable nightly-only flags passed to Cargo
    --help(-h)  # Print help
    --
    ...bench_args: string  # Arguments forwarded directly to Criterion benchmark binaries
]
