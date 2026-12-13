# Completions for cargo-insta, the snapshot testing tool of insta, written in the completion
# language. Load with `use cargo-insta-completions.nu *`, or let `cargo insta` load it.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_INSTA_COLORS = {
    auto: "Color output when connected to a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Never emit ANSI color codes"
}

const CARGO_INSTA_TEST_RUNNERS = {
    auto: "Detect cargo-nextest or fall back to cargo test (default)"
    "cargo-test": "Run snapshot tests with cargo test"
    nextest: "Run snapshot tests with cargo nextest"
}

const CARGO_INSTA_UNREFERENCED = {
    auto: "Reject in CI and ignore locally"
    reject: "Fail if unreferenced snapshots exist"
    error: "Alias for reject"
    delete: "Delete unreferenced snapshot files after passing run"
    warn: "Emit a warning for unreferenced snapshots"
    ignore: "Do not check for unreferenced snapshots (default)"
}

const CARGO_INSTA_CARGO_PROFILES = {
    dev: "Unoptimized debug profile"
    release: "Optimized release profile"
    test: "Cargo test profile (default)"
    bench: "Cargo benchmark profile"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-insta-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Resolve workspace root from `--workspace-root`, `--manifest-path`, or nearest upward Cargo.toml.
def cargo-insta-root [workspace_root?: string, manifest_path?: string]: nothing -> string {
    if ($workspace_root | is-not-empty) {
        return ($env.PWD | path join $workspace_root)
    }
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

# Read `.config/insta.yaml`, `insta.yaml`, or `.insta.yaml` from the workspace root.
def cargo-insta-tool-config [root: string]: nothing -> record {
    for rel in [[".config" "insta.yaml"] ["insta.yaml"] [".insta.yaml"]] {
        let p = $rel | reduce --fold $root {|seg, acc| $acc | path join $seg }
        if ($p | path exists) {
            let parsed = try { open $p } catch { {} }
            if (($parsed | describe) | str starts-with "record") {
                return ($parsed | insert _path $p)
            }
        }
    }
    {}
}

# Workspace packages, targets, and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-insta-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-insta-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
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

# Cargo profiles from Cargo.toml plus built-ins.
@refresh --watch [Cargo.toml]
def cargo-insta-profiles [
    --workspace-root: string
    --manifest-path: string
]: nothing -> table<value: string, description: string> {
    let root = cargo-insta-root $workspace_root $manifest_path
    let manifest = $root | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_INSTA_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Nextest profiles from `.config/nextest.toml` / `nextest.toml` for `--nextest-profile`.
@refresh --watch [.config/nextest.toml nextest.toml Cargo.toml]
def cargo-insta-nextest-profiles [
    --workspace-root: string
    --manifest-path: string
]: nothing -> table<value: string, description: string> {
    let root = cargo-insta-root $workspace_root $manifest_path
    mut custom = []
    for rel in [[".config" "nextest.toml"] ["nextest.toml"]] {
        let p = $rel | reduce --fold $root {|seg, acc| $acc | path join $seg }
        if ($p | path exists) {
            $custom = (try {
                open $p | get -o profile | default {} | transpose value cfg | each {|r|
                    {value: $r.value, description: $"[profile.($r.value)] in ($p | path basename)"}
                }
            } catch { [] })
            break
        }
    }
    let builtins = [{value: "default", description: "Default nextest profile"} {value: "ci", description: "CI nextest profile"}]
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Pending snapshot files (`.snap.new` and `.pending-snap`), honoring `insta.yaml` / `.config/insta.yaml`.
@refresh --watch [.config/insta.yaml insta.yaml .insta.yaml Cargo.toml]
def cargo-insta-pending [
    --workspace-root: string
    --manifest-path: string
    --extensions(-e): list<string>
]: nothing -> table<value: string, description: string> {
    let root = cargo-insta-root $workspace_root $manifest_path
    let cfg = cargo-insta-tool-config $root
    let include_hidden = $cfg | get -o review.include_hidden | default false
    let exts = if ($extensions | is-empty) { ["snap"] } else { $extensions }
    let files = $exts | each {|ext|
        let pat_new = $root | path join "**" $"*.($ext).new"
        let pat_inline = $root | path join "**" ".*.pending-snap"
        (try { glob $pat_new } catch { [] }) ++ (try { if $include_hidden { glob $pat_inline } else { [] } } catch { [] })
    } | flatten | uniq
    $files | where {|f| not ($f | str contains "/target/") } | each {|f|
        let rel = try { $f | path relative-to $root } catch { $f }
        let clean = $rel | str replace --regex '\.new$' ''
        {value: $clean, description: $"pending snapshot (($rel | path basename))"}
    } | uniq-by value
}

# Committed snapshot files (`.snap` or `--extensions`), honoring `insta.yaml` / `.config/insta.yaml`.
@refresh --watch [.config/insta.yaml insta.yaml .insta.yaml Cargo.toml]
def cargo-insta-snapshots [
    --workspace-root: string
    --manifest-path: string
    --extensions(-e): list<string>
]: nothing -> table<value: string, description: string> {
    let root = cargo-insta-root $workspace_root $manifest_path
    let exts = if ($extensions | is-empty) { ["snap"] } else { $extensions }
    $exts | each {|ext|
        try { glob ($root | path join "**" $"*.($ext)") } catch { [] }
    } | flatten | uniq
    | where {|f| not ($f | str contains "/target/") }
    | each {|f|
        let rel = try { $f | path relative-to $root } catch { $f }
        {value: $rel, description: $"snapshot (($rel | path dirname))"}
    }
}

# Installed and supported rustc target triples.
@refresh 5min
def cargo-insta-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-insta-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-insta-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# Snapshot location and workspace discovery options
type cargo-insta-target-flags = (
    --manifest-path: path  # Path to Cargo.toml
    --workspace-root: directory  # Explicit path to the workspace root
    --extensions(-e)*: list<string>  # Snapshot file extensions to consider (default: snap)
    --workspace(--all)               # Operate on all packages in the workspace
    --include-ignored(--no-ignore)  # Also walk into gitignored paths
    --include-hidden  # Also walk into hidden paths
    --color: string@$CARGO_INSTA_COLORS  # Control ANSI color output
    --help(-h)  # Print help
)

# Snapshot filter and quiet flags for review/accept/reject
type cargo-insta-process-flags = (
    --snapshot*: string@cargo-insta-pending  # Only this snapshot (path, or file:line of an inline one)
    --quiet(-q)  # Suppress stdout messages
    ...cargo-insta-target-flags
)

# --- cargo insta ----------------------------------------------------------------------------------

# Manage and review insta test snapshots.
@global
export extern "cargo insta" [
    --color: string@$CARGO_INSTA_COLORS  # Control ANSI color output
]

# Print cargo-insta help or version information.
export extern "cargo insta" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Run tests and optionally review, accept, or assert snapshots.
@at-most-one [--accept --check --review]
@at-most-one [--release --profile]
@at-most-one [--test-runner-fallback --no-test-runner-fallback]
export extern "cargo insta test" [
    --accept  # Accept all new/updated snapshots after running tests
    --check  # Assert snapshots match without writing pending files
    --review  # Launch interactive review after tests finish
    --accept-unseen  # Automatically accept newly created snapshots
    --keep-pending  # Do not clean existing pending snapshots before test run
    --force-update-snapshots  # Rewrite all snapshots even when matching (implies --accept)
    --unreferenced: string@$CARGO_INSTA_UNREFERENCED  # Action for unreferenced snapshots (or from insta.yaml)
    --delete-unreferenced-snapshots  # Delete unreferenced snapshots (deprecated: --unreferenced delete)
    --glob-filter*: string  # Filter patterns applied to insta::glob! inputs
    --require-full-match  # Require snapshot metadata as well as body to match
    --fail-fast  # Stop test run on first failure
    --no-quiet(-Q)  # Do not pass -q to the underlying test runner
    --test-runner: string@$CARGO_INSTA_TEST_RUNNERS  # Test runner to execute (or test.runner in insta.yaml)
    --test-runner-fallback?: bool  # Fall back to cargo test when nextest is unavailable
    --no-test-runner-fallback  # Do not fall back to cargo test when nextest is unavailable
    --no-force-pass  # Disable force-passing failing snapshot assertions
    --disable-nextest-doctest(--dnd)  # Skip separate doctest pass when running with nextest
    --package(-p)*: string@cargo-insta-workspace.name(kind: package)  # Package to run tests for
    --exclude*: string@cargo-insta-workspace.name(kind: package)  # Exclude package from workspace test run
    --lib  # Test only the package's library unit tests
    --bin: string@cargo-insta-workspace.name(kind: bin)  # Test only the named binary
    --bins  # Test all binary targets
    --example: string@cargo-insta-workspace.name(kind: example)  # Test only the named example
    --examples  # Test all example targets
    --test*: string@cargo-insta-workspace.name(kind: test)  # Test only the named integration test target
    --tests  # Test all test targets
    --all-targets  # Test all targets (excluding doctests)
    --features(-F): list<string@cargo-insta-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --jobs(-j): int  # Number of parallel test jobs
    --release(-r)  # Build test artifacts in release mode
    --profile: string@cargo-insta-profiles  # Build test artifacts with the named Cargo profile
    --nextest-profile: string@cargo-insta-nextest-profiles  # nextest profile (with --test-runner nextest)
    --target: string@cargo-insta-targets  # Build for the given target triple
    ...cargo-insta-target-flags
    --
    ...cargo_options: string  # Extra arguments forwarded to cargo test / nextest
]

# Review the pending snapshots, one at a time.
export extern "cargo insta review(verify)" [
    ...cargo-insta-process-flags
]

# Accept the pending snapshots.
export extern "cargo insta accept(approve)" [
    ...cargo-insta-process-flags
]

# Reject the pending snapshots.
export extern "cargo insta reject" [
    ...cargo-insta-process-flags
]

# List the pending snapshots.
export extern "cargo insta pending-snapshots" [
    --as-json  # As JSON
    ...cargo-insta-target-flags
]

# Show a snapshot.
export extern "cargo insta show" [
    snapshot: path@cargo-insta-snapshots  # Path to the snapshot (.snap) file to display
    ...cargo-insta-target-flags
]
