# Completions for cargo-msrv, which finds and verifies the Minimum Supported Rust Version of a
# crate, in the completion language.
# Load with `use cargo-msrv-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_MSRV_OUTPUT_FORMATS = {
    human: "Interactive human-readable progress output on stderr (default)"
    json: "Structured JSON event stream on stdout"
    minimal: "Minimal single-value MSRV output"
}

const CARGO_MSRV_LOG_TARGETS = {
    file: "Write tracing logs to cargo-msrv log file (default)"
    stdout: "Stream tracing logs to stdout"
}

const CARGO_MSRV_LOG_LEVELS = {
    trace: "Verbose trace-level internal logs"
    debug: "Debug-level logs"
    info: "Standard informational logs (default)"
    warn: "Warnings and errors only"
    error: "Errors only"
}

const CARGO_MSRV_RELEASE_SOURCES = {
    "rust-changelog": "Fetch release index from Rust RELEASES.md changelog (default)"
    "rust-dist": "Fetch release index from AWS S3 Rust dist manifest"
}

const CARGO_MSRV_LIST_VARIANTS = {
    "ordered-by-msrv": "Group dependencies ordered by their declared MSRV (default)"
    "direct-deps": "List direct dependencies and their declared MSRVs"
}

const CARGO_MSRV_COMPONENTS = {
    "rust-src": "Rust standard library source code"
    rustfmt: "Rust code formatter"
    clippy: "Rust lints collection"
    miri: "Rust mid-level IR interpreter"
    "llvm-tools": "LLVM binary utilities (llvm-profdata, llvm-cov, llvm-objdump)"
    "llvm-tools-preview": "Preview alias for llvm-tools"
    "rust-std": "Rust standard library for target"
    "rustc-dev": "Compiler internal libraries"
    "rust-analyzer": "Rust language server"
}

const CARGO_MSRV_EDITIONS_AND_RELEASES = {
    "2015": "Rust 2015 edition baseline (1.0.0)"
    "2018": "Rust 2018 edition baseline (1.31.0)"
    "2021": "Rust 2021 edition baseline (1.56.0)"
    "2024": "Rust 2024 edition baseline (1.85.0)"
    "1.56": "Rust 1.56 (2021 edition & package.rust-version)"
    "1.65": "Rust 1.65 (GATs & let-else)"
    "1.70": "Rust 1.70 (OnceLock & sparse registry default)"
    "1.75": "Rust 1.75 (async fn in traits)"
    "1.80": "Rust 1.80 (LazyLock & LazyCell)"
    "1.85": "Rust 1.85 (Rust 2024 edition)"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-msrv-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Locate workspace root upward from `--path`, `--manifest-path`, or `$env.PWD`.
def cargo-msrv-root [crate_path?: string, manifest_path?: string]: nothing -> string {
    mut at = if ($manifest_path | is-not-empty) {
        $env.PWD | path join $manifest_path | path dirname
    } else if ($crate_path | is-not-empty) {
        $env.PWD | path join $crate_path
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

# Workspace packages and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-msrv-workspace [
    --path: string
    --manifest-path: string
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let root = cargo-msrv-root $path $manifest_path
    let mpath = if ($manifest_path | is-not-empty) { $manifest_path } else { $root | path join Cargo.toml }
    let mflag = if ($mpath | path exists) { [--manifest-path $mpath] } else { [] }
    let meta = try {
        cargo-msrv-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let msrv_note = if ($p.rust_version? | is-not-empty) { $" · rust-version ($p.rust_version)" } else { "" }
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)($msrv_note)"}]
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg_row ++ $feat_rows
    } | flatten
}

# Candidate Rust versions from Cargo.toml `rust-version`, installed rustup toolchains, and common milestones.
@refresh --watch [Cargo.toml rust-toolchain rust-toolchain.toml]
def cargo-msrv-versions [
    --path: string
    --manifest-path: string
]: nothing -> table<value: string, description: string> {
    let root = cargo-msrv-root $path $manifest_path
    let manifest = $root | path join Cargo.toml
    let declared = if ($manifest | path exists) {
        let toml = try { open $manifest } catch { {} }
        let pkg_rv = $toml | get -o package."rust-version" | default ""
        let ws_rv = $toml | get -o workspace.package."rust-version" | default ""
        ([$pkg_rv $ws_rv] | where $it != "" | uniq | each {|v| {value: $v, description: "declared in Cargo.toml"} })
    } else { [] }
    let installed = cargo-msrv-quiet { ^rustup toolchain list }
    | lines
    | parse --regex '^(?<ver>\d+\.\d+(?:\.\d+)?)'
    | each {|r| {value: $r.ver, description: "installed rustup toolchain"} }
    let common = $CARGO_MSRV_EDITIONS_AND_RELEASES | transpose value description | where {|r| $r.value =~ '^1\.' }
    ($declared ++ $installed ++ $common) | uniq-by value
}

# Candidate `--min` versions (editions `2015`..`2024` or bare semver versions).
@refresh --watch [Cargo.toml]
def cargo-msrv-min-versions [
    --path: string
    --manifest-path: string
]: nothing -> table<value: string, description: string> {
    let editions = $CARGO_MSRV_EDITIONS_AND_RELEASES | transpose value description
    let versions = cargo-msrv-versions --path ($path | default "") --manifest-path ($manifest_path | default "")
    ($editions ++ $versions) | uniq-by value
}

# Installed and supported rustc target triples.
@refresh 5min
def cargo-msrv-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-msrv-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-msrv-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# Options of cargo msrv that every subcommand takes
type cargo-msrv-shared-flags = (
    --path: directory  # Path to crate or workspace root directory
    --manifest-path: path  # Path to Cargo.toml manifest
    --package(-p)*: string@cargo-msrv-workspace.name(kind: package)  # Package(s) to select in workspace
    --workspace(--all)                                           # Select all packages in the workspace
    --exclude*: string@cargo-msrv-workspace.name(kind: package)  # Exclude packages from workspace selection
    --output-format: string@$CARGO_MSRV_OUTPUT_FORMATS  # Format of the output for people
    --no-user-output  # Disable all user-facing progress and summary output
    --no-log  # Disable file/stdout diagnostic tracing logs
    --log-target: string@$CARGO_MSRV_LOG_TARGETS  # Where the logs go
    --log-level: string@$CARGO_MSRV_LOG_LEVELS  # Tracing severity level
    --target: string@cargo-msrv-targets  # Check compatibility against custom target triple
    --component*: string@$CARGO_MSRV_COMPONENTS | string  # Additional rustup component(s) to install per toolchain
    --help(-h)  # Print help
)

# Rust release search bounds and release index options
type cargo-msrv-release-flags = (
    --min(--minimum): string@cargo-msrv-min-versions  # Earliest Rust version or edition (e.g. 1.70 or 2021)
    --max(--maximum): string@cargo-msrv-versions  # Most recent Rust version to consider
    --include-all-patch-releases  # Test every patch release instead of only latest patch per minor
    --release-source: string@$CARGO_MSRV_RELEASE_SOURCES  # Where the list of Rust releases comes from
)

# Feature flags forwarded to default `cargo check` compatibility runs
type cargo-msrv-check-flags = (
    --features*: list<string@cargo-msrv-workspace.name(kind: feature)>  # Features to pass to default `cargo check`
    --all-features  # Pass `--all-features` to default `cargo check`
    --no-default-features  # Pass `--no-default-features` to default `cargo check`
)

# --- cargo msrv -----------------------------------------------------------------------------------

# Find, verify, inspect, and update a Rust crate's Minimum Supported Rust Version (MSRV).
@global
@at-most-one [--path --manifest-path]
@at-most-one [--output-format --no-user-output]
export extern "cargo msrv" [
    ...cargo-msrv-shared-flags
]

# Print cargo-msrv help or version information.
export extern "cargo msrv" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Binary-search or linear-search Rust releases to find the crate's MSRV.
@at-most-one [--bisect --linear]
@at-most-one [--path --manifest-path]
@at-most-one [--output-format --no-user-output]
export extern "cargo msrv find" [
    --bisect  # Binary-search Rust releases to locate the MSRV (default)
    --linear  # Search Rust releases linearly from newest to oldest
    --write-msrv  # Write discovered MSRV to `package.rust-version` in Cargo.toml
    --write-toolchain-file(--toolchain-file)  # Pin discovered MSRV in a `rust-toolchain` file
    --ignore-lockfile  # Temporarily move Cargo.lock aside during compatibility checks
    --no-check-feedback  # Hide compiler diagnostic output from failed toolchain checks
    ...cargo-msrv-release-flags
    ...cargo-msrv-check-flags
    --help(-h)  # Print help
    --
    ...command: string@command  # A check to run instead of `cargo check`, with `rustup run <toolchain>`
]

# List the MSRVs declared by direct or transitive dependencies.
@at-most-one [--path --manifest-path]
@at-most-one [--output-format --no-user-output]
export extern "cargo msrv list" [
    --variant: string@$CARGO_MSRV_LIST_VARIANTS  # How to group the dependencies
    --help(-h)  # Print help
]

# Show the MSRV currently declared in Cargo.toml (`package.rust-version` or `package.metadata.msrv`).
@at-most-one [--path --manifest-path]
@at-most-one [--output-format --no-user-output]
export extern "cargo msrv show" [
    --help(-h)  # Print help
]

# Set the crate's MSRV in Cargo.toml to a two- or three-component Rust version.
@at-most-one [--path --manifest-path]
@at-most-one [--output-format --no-user-output]
@example "Set the MSRV in `Cargo.toml` to a given Rust version" "cargo msrv set <version>"
export extern "cargo msrv set" [
    msrv: string@cargo-msrv-versions  # Two- or three-component Rust version to write as MSRV
    ...cargo-msrv-release-flags
    --help(-h)  # Print help
]

# Verify that the crate compiles cleanly under its declared (or `--rust-version`) MSRV.
@at-most-one [--path --manifest-path]
@at-most-one [--output-format --no-user-output]
export extern "cargo msrv verify" [
    --rust-version: string@cargo-msrv-versions  # Explicit Rust version to verify instead of Cargo.toml MSRV
    --ignore-lockfile  # Temporarily move Cargo.lock aside during verification
    --no-check-feedback  # Hide compiler error output on check failure
    ...cargo-msrv-release-flags
    ...cargo-msrv-check-flags
    --help(-h)  # Print help
    --
    ...command: string@command  # A check to run instead of `cargo check`, with `rustup run <toolchain>`
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
