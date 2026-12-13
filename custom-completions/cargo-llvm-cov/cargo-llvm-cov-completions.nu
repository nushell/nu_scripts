# Completions for cargo-llvm-cov, LLVM source-based code coverage for Rust, written in the
# completion language. Load with `use cargo-llvm-cov-completions.nu *`, or let `cargo llvm-cov` load it.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_LLVM_COV_COLORS = {
    auto: "Color output when connected to a terminal (default)"
    always: "Always emit ANSI color codes"
    never: "Never emit ANSI color codes"
}

const CARGO_LLVM_COV_FAILURE_MODES = {
    any: "Fail if any profraw profile cannot be merged (default)"
    all: "Fail only if all profraw profiles fail to merge"
}

const CARGO_LLVM_COV_CARGO_PROFILES = {
    dev: "Unoptimized debug profile"
    release: "Optimized release profile"
    test: "Cargo test profile (default)"
    bench: "Cargo benchmark profile"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-llvm-cov-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Locate the workspace root upward from `--manifest-path` or `$env.PWD`.
def cargo-llvm-cov-root [manifest_path?: string]: nothing -> string {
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

# Workspace packages, targets, features, and dependencies from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-llvm-cov-workspace [
    --manifest-path(-m): string
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-llvm-cov-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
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
        let dep_rows = $p.dependencies? | default [] | each {|d|
            let dname = $d.rename? | default $d.name
            {name: $dname, kind: "dependency", package: $p.name, description: $"dependency of ($p.name) (($d.req? | default '*'))"}
        }
        $pkg_row ++ $target_rows ++ $feat_rows ++ $dep_rows
    } | flatten
}

# Cargo profiles from Cargo.toml plus built-ins.
@refresh --watch [Cargo.toml]
def cargo-llvm-cov-profiles [--manifest-path(-m): string]: nothing -> table<value: string, description: string> {
    let root = cargo-llvm-cov-root $manifest_path
    let manifest = $root | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_LLVM_COV_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Nextest profiles from `.config/nextest.toml` / `nextest.toml` for `cargo llvm-cov nextest --profile`.
@refresh --watch [.config/nextest.toml nextest.toml Cargo.toml]
def cargo-llvm-cov-nextest-profiles [--manifest-path(-m): string]: nothing -> table<value: string, description: string> {
    let root = cargo-llvm-cov-root $manifest_path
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

# Installed and supported rustc target triples.
@refresh 5min
def cargo-llvm-cov-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-llvm-cov-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-llvm-cov-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# HTML coverage watermark percentages `HIGH,LOW` (0 <= LOW < HIGH <= 100)
type cargo-llvm-cov-watermark = [high: number "," low: number]

# Common manifest, verbosity, and color options
type cargo-llvm-cov-common-flags = (
    --manifest-path(-m): path  # Path to Cargo.toml
    --color: string@$CARGO_LLVM_COV_COLORS  # Control ANSI color output
    --verbose(-v)*  # Use verbose output (-vv/-vvv forwards to Cargo)
    --quiet(-q)  # Suppress Cargo log output
    --frozen  # Require Cargo.lock and cache are up to date
    --locked  # Require Cargo.lock is up to date
    --offline  # Run without accessing the network
    -Z*: string  # Unstable nightly-only Cargo flags
    --help(-h)  # Print help
)

# Coverage report format, threshold, and filtering options
type cargo-llvm-cov-report-flags = (
    --json  # Export coverage data in llvm-cov JSON format
    --lcov  # Export coverage data in LCOV info format
    --cobertura  # Export coverage data in Cobertura XML format
    --codecov  # Export coverage data in Codecov Custom Coverage JSON format
    --text  # Generate line-by-line plain-text coverage report
    --html  # Generate HTML coverage report (default: target/llvm-cov/html)
    --open  # Generate HTML coverage report and open it in a browser
    --summary-only  # Export per-file summary metrics only
    --output-path: path  # Output file path (with --json, --lcov, --cobertura, --codecov, --text)
    --output-dir: directory  # Output directory (with --html, --open, --text)
    --failure-mode: string@$CARGO_LLVM_COV_FAILURE_MODES  # Profile merge failure policy (any or all)
    --ignore-filename-regex: string  # Skip source files matching regular expression
    --no-default-ignore-filename-regex(--disable-default-ignore-filename-regex)  # Don't skip the files the default regex skips
    --show-instantiations  # Show generic and macro instantiations in report
    --hide-instantiations  # Hide generic and macro instantiations (default)
    --include-examples  # Keep examples/ directories in coverage report
    --include-build-script  # Include build.rs build scripts in coverage report
    --skip-functions  # Omit per-function coverage breakdown
    --show-missing-lines  # List uncovered line numbers in summary output
    --coverage-watermark: cargo-llvm-cov-watermark  # Coverage thresholds of the HTML report, as HIGH,LOW
    --fail-under-functions: number  # Fail if total function coverage is below MIN percent
    --fail-under-lines: number  # Fail if total line coverage is below MIN percent
    --fail-under-file-lines: number  # Fail if any file's line coverage is below MIN percent
    --fail-under-regions: number  # Fail if total region coverage is below MIN percent
    --fail-uncovered-lines: int  # Fail if total uncovered lines exceed MAX
    --fail-uncovered-regions: int  # Fail if total uncovered regions exceed MAX
    --fail-uncovered-functions: int  # Fail if total uncovered functions exceed MAX
    --dep-coverage*: list<string@cargo-llvm-cov-workspace.name(kind: dependency)>  # Measure coverage of named dependency instead of workspace
    --branch  # Enable branch coverage instrumentation (nightly)
    --mcdc  # Enable MC/DC coverage instrumentation (nightly)
    --remap-path-prefix  # Show paths relative to the workspace root
)

# Instrumentation build and target flags shared across test-running commands
type cargo-llvm-cov-build-flags = (
    --package(-p)*: string@cargo-llvm-cov-workspace.name(kind: package)  # Package to run coverage for
    --workspace(--all)                                               # Test all packages in the workspace
    --exclude*: string@cargo-llvm-cov-workspace.name(kind: package)  # Exclude package from build and report
    --exclude-from-test*: string@cargo-llvm-cov-workspace.name(kind: package)  # Exclude package from test execution only
    --exclude-from-report*: string@cargo-llvm-cov-workspace.name(kind: package)  # Exclude package from coverage report only
    --lib  # Test only the package's library unit tests
    --bin*: string@cargo-llvm-cov-workspace.name(kind: bin)  # Test only the named binary target
    --bins  # Test all binary targets
    --example*: string@cargo-llvm-cov-workspace.name(kind: example)  # Test only the named example target
    --examples  # Test all example targets
    --test*: string@cargo-llvm-cov-workspace.name(kind: test)  # Test only the named integration test target
    --tests  # Test all unit and integration test targets
    --bench*: string@cargo-llvm-cov-workspace.name(kind: bench)  # Test only the named benchmark target
    --benches  # Test all benchmark targets
    --all-targets  # Test all targets
    --features(-F)*: list<string@cargo-llvm-cov-workspace.name(kind: feature)>  # Space or comma-separated features to enable
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --jobs(-j): int  # Number of parallel build jobs
    --release(-r)  # Build artifacts in release mode
    --target: string@cargo-llvm-cov-targets  # Build for the given target triple
    --coverage-target-only  # Instrument only the --target triple (skip host build scripts/proc-macros)
    --coverage-host-only  # Instrument only host build scripts and proc-macros
    --include-ffi  # Merge C/C++ Clang coverage linked via FFI
    --continuous-mode  # Sync coverage counters continuously (`%c` profraw mode)
    --no-cfg-coverage  # Do not pass `--cfg coverage` during compilation
    --no-cfg-coverage-nightly  # Do not pass `--cfg coverage_nightly` on nightly
    --no-rustc-wrapper  # Do not use cargo-llvm-cov's RUSTC_WRAPPER
    --no-clean  # Skip cleaning stale coverage build artifacts
    --ignore-run-fail  # Generate report even if tests exit non-zero
    --no-fail-fast  # Run all tests regardless of failure
    --keep-going  # Build as many targets as possible rather than aborting on first error
    --ignore-rust-version  # Ignore package rust-version MSRV field
)

# --- cargo llvm-cov -------------------------------------------------------------------------------

# Run tests with LLVM source-based coverage instrumentation and generate a report.
@at-most-one [--json --lcov --cobertura --codecov --text --html]
@at-most-one [--json --lcov --cobertura --codecov --text --open]
@at-most-one [--output-path --output-dir]
@at-most-one [--output-path --html]
@at-most-one [--output-path --open]
@at-most-one [--output-dir --json]
@at-most-one [--output-dir --lcov]
@at-most-one [--output-dir --cobertura]
@at-most-one [--output-dir --codecov]
@at-most-one [--summary-only --html]
@at-most-one [--summary-only --open]
@at-most-one [--skip-functions --html]
@at-most-one [--package --workspace --all]
@at-most-one [--branch --mcdc]
@at-most-one [--coverage-target-only --coverage-host-only]
@at-most-one [--no-report --no-run]
@at-most-one [--no-clean --no-report]
@at-most-one [--no-clean --no-run]
@at-most-one [--ignore-run-fail --no-fail-fast]
@requires [--coverage-watermark] [--html --open]
@requires [--coverage-target-only] [--target]
@requires [--exclude --exclude-from-test] [--workspace --all]
export extern "cargo llvm-cov" [
    ...filters: string  # Test name filters forwarded to cargo test
    --doctests  # Include documentation tests in coverage (nightly)
    --doc  # Test only library documentation tests
    --no-report  # Run instrumented tests without generating a report
    --no-run  # Generate report without running tests (deprecated: use `report`)
    --profile: string@cargo-llvm-cov-profiles  # Build artifacts with the named Cargo profile
    ...cargo-llvm-cov-build-flags
    ...cargo-llvm-cov-report-flags
    ...cargo-llvm-cov-common-flags
    --
    ...test_args: string  # Arguments passed to the test binaries
]

# Print cargo-llvm-cov help or version information.
export extern "cargo llvm-cov" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Run `cargo test` under LLVM coverage instrumentation and generate a report.
@at-most-one [--json --lcov --cobertura --codecov --text --html]
@at-most-one [--json --lcov --cobertura --codecov --text --open]
@at-most-one [--output-path --output-dir]
@at-most-one [--output-path --html]
@at-most-one [--output-path --open]
@at-most-one [--summary-only --html]
@at-most-one [--summary-only --open]
@at-most-one [--package --workspace --all]
@at-most-one [--branch --mcdc]
@at-most-one [--coverage-target-only --coverage-host-only]
@at-most-one [--no-clean --no-report]
@at-most-one [--ignore-run-fail --no-fail-fast]
@requires [--coverage-watermark] [--html --open]
@requires [--coverage-target-only] [--target]
@requires [--exclude --exclude-from-test] [--workspace --all]
export extern "cargo llvm-cov test" [
    ...filters: string  # Test name filters forwarded to cargo test
    --doctests  # Include documentation tests in coverage (nightly)
    --doc  # Test only library documentation tests
    --no-report  # Run instrumented tests without generating a report
    --profile: string@cargo-llvm-cov-profiles  # Build artifacts with the named Cargo profile
    ...cargo-llvm-cov-build-flags
    ...cargo-llvm-cov-report-flags
    ...cargo-llvm-cov-common-flags
    --
    ...test_args: string  # Arguments passed to the test binaries
]

# Run a binary or example under LLVM coverage instrumentation and generate a report.
@at-most-one [--json --lcov --cobertura --codecov --text --html]
@at-most-one [--json --lcov --cobertura --codecov --text --open]
@at-most-one [--output-path --output-dir]
@at-most-one [--output-path --html]
@at-most-one [--output-path --open]
@at-most-one [--summary-only --html]
@at-most-one [--summary-only --open]
@at-most-one [--bin --example]
@at-most-one [--branch --mcdc]
@at-most-one [--coverage-target-only --coverage-host-only]
@at-most-one [--no-clean --no-report]
@requires [--coverage-watermark] [--html --open]
@requires [--coverage-target-only] [--target]
export extern "cargo llvm-cov run" [
    --package(-p): string@cargo-llvm-cov-workspace.name(kind: package)  # Package with the target to run
    --bin: string@cargo-llvm-cov-workspace.name(kind: bin)  # Run the named binary target
    --example: string@cargo-llvm-cov-workspace.name(kind: example)  # Run the named example target
    --exclude-from-report*: string@cargo-llvm-cov-workspace.name(kind: package)  # Exclude package from coverage report
    --features(-F)*: list<string@cargo-llvm-cov-workspace.name(kind: feature)>  # Space or comma-separated features to enable
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --jobs(-j): int  # Number of parallel build jobs
    --release(-r)  # Build binary in release mode
    --profile: string@cargo-llvm-cov-profiles  # Build artifacts with the named Cargo profile
    --target: string@cargo-llvm-cov-targets  # Build for the given target triple
    --coverage-target-only  # Instrument only the --target triple
    --coverage-host-only  # Instrument only host build scripts and proc-macros
    --include-ffi  # Merge C/C++ Clang coverage linked via FFI
    --continuous-mode  # Sync coverage counters continuously
    --no-cfg-coverage  # Do not pass `--cfg coverage`
    --no-cfg-coverage-nightly  # Do not pass `--cfg coverage_nightly`
    --no-rustc-wrapper  # Do not use cargo-llvm-cov's RUSTC_WRAPPER
    --no-clean  # Skip cleaning stale coverage build artifacts
    --no-report  # Run binary without generating a coverage report
    --ignore-run-fail  # Generate report even if binary exits non-zero
    --keep-going  # Build as many units as possible
    --ignore-rust-version  # Ignore package rust-version MSRV field
    ...cargo-llvm-cov-report-flags
    ...cargo-llvm-cov-common-flags
    --
    ...args: string  # Arguments passed to the executed binary or example
]

# Run `cargo nextest run` under LLVM coverage instrumentation and generate a report.
@at-most-one [--json --lcov --cobertura --codecov --text --html]
@at-most-one [--json --lcov --cobertura --codecov --text --open]
@at-most-one [--output-path --output-dir]
@at-most-one [--output-path --html]
@at-most-one [--output-path --open]
@at-most-one [--summary-only --html]
@at-most-one [--summary-only --open]
@at-most-one [--package --workspace --all]
@at-most-one [--branch --mcdc]
@at-most-one [--coverage-target-only --coverage-host-only]
@at-most-one [--no-report --no-run]
@at-most-one [--no-clean --no-report]
@at-most-one [--no-clean --no-run]
@at-most-one [--ignore-run-fail --no-fail-fast]
@requires [--coverage-watermark] [--html --open]
@requires [--coverage-target-only] [--target]
@requires [--exclude --exclude-from-test] [--workspace --all]
export extern "cargo llvm-cov nextest" [
    ...filters: string  # Test name filters forwarded to cargo nextest run
    --archive-file: path  # Run tests from a prebuilt nextest archive
    --profile: string@cargo-llvm-cov-nextest-profiles  # Nextest profile from .config/nextest.toml
    --cargo-profile: string@cargo-llvm-cov-profiles  # Cargo build profile
    --no-report  # Run instrumented tests without generating a report
    --no-run  # Compile without running tests
    --filterset(-E)*: string  # Nextest filterset expression forwarded to nextest
    --retries: int  # Retries for failing tests forwarded to nextest
    --test-threads: int  # Concurrent nextest threads
    --no-capture  # Run tests serially without capturing output
    ...cargo-llvm-cov-build-flags
    ...cargo-llvm-cov-report-flags
    ...cargo-llvm-cov-common-flags
    --
    ...test_args: string  # Emulated libtest flags forwarded after `--`
]

# Build and archive coverage-instrumented test binaries with `cargo nextest archive`.
@at-most-one [--package --workspace --all]
@at-most-one [--branch --mcdc]
@at-most-one [--coverage-target-only --coverage-host-only]
@requires [--coverage-target-only] [--target]
@requires [--exclude --exclude-from-test] [--workspace --all]
export extern "cargo llvm-cov nextest-archive" [
    --archive-file: path  # Destination path for the nextest .tar.zst archive
    --profile: string@cargo-llvm-cov-nextest-profiles  # Nextest profile from .config/nextest.toml
    --cargo-profile: string@cargo-llvm-cov-profiles  # Cargo build profile
    ...cargo-llvm-cov-build-flags
    --branch  # Enable branch coverage instrumentation (nightly)
    --mcdc  # Enable MC/DC coverage instrumentation (nightly)
    --remap-path-prefix  # Remap workspace root paths
    ...cargo-llvm-cov-common-flags
]

# Generate a coverage report from previously collected `.profraw` data.
@at-most-one [--json --lcov --cobertura --codecov --text --html]
@at-most-one [--json --lcov --cobertura --codecov --text --open]
@at-most-one [--output-path --output-dir]
@at-most-one [--output-path --html]
@at-most-one [--output-path --open]
@at-most-one [--output-dir --json]
@at-most-one [--output-dir --lcov]
@at-most-one [--output-dir --cobertura]
@at-most-one [--output-dir --codecov]
@at-most-one [--summary-only --html]
@at-most-one [--summary-only --open]
@at-most-one [--skip-functions --html]
@at-most-one [--package --workspace]
@requires [--coverage-watermark] [--html --open]
export extern "cargo llvm-cov report" [
    --doctests  # Include documentation test binaries in report (nightly)
    --package(-p)*: string@cargo-llvm-cov-workspace.name(kind: package)  # Include only named package in report
    --workspace(--all)                                               # Include all workspace members
    --exclude*: string@cargo-llvm-cov-workspace.name(kind: package)  # Exclude package from report
    --object*: path  # Additional instrumented binary/object file to include
    --nextest-archive-file: path  # Read instrumented binaries from a nextest archive
    --release(-r)  # Read release-profile build artifacts
    --profile: string@cargo-llvm-cov-profiles  # Read artifacts from the named Cargo profile
    --target: string@cargo-llvm-cov-targets  # Target triple whose coverage artifacts to report
    ...cargo-llvm-cov-report-flags
    ...cargo-llvm-cov-common-flags
]

# Remove coverage artifacts and `.profraw` files generated by cargo-llvm-cov.
@at-most-one [--package --workspace]
export extern "cargo llvm-cov clean" [
    --workspace(--all)                                                   # Clean artifacts for workspace crates only (fast recompile cleanup)
    --package(-p)*: string@cargo-llvm-cov-workspace.name(kind: package)  # Clean artifacts for specific package
    --profraw-only  # Remove only .profraw/.profdata files
    --release(-r)  # Clean release-profile artifacts
    --profile: string@cargo-llvm-cov-profiles  # Clean artifacts for the named Cargo profile
    --target: string@cargo-llvm-cov-targets  # Clean artifacts for the given target triple
    ...cargo-llvm-cov-common-flags
]

# Print environment variables required to compile with LLVM coverage instrumentation.
export extern "cargo llvm-cov show-env" [
    (
        --sh(--export-prefix)  # Emit POSIX Bourne shell `export KEY=VALUE` statements
        | --pwsh(--with-pwsh-env-prefix)  # Emit PowerShell `$env:KEY="VALUE"` statements
        | --cmd  # Emit Windows cmd.exe `set KEY=VALUE` statements
        | --csh  # Emit csh/tcsh `setenv KEY 'VALUE'` statements
        | --fish  # Emit fish `set -gx KEY VALUE` statements
        | --nu  # Emit Nushell `$env.KEY = VALUE` statements
        | --xonsh  # Emit xonsh `$KEY = 'VALUE'` statements
    )?
    --doctests  # Include RUSTDOCFLAGS for doctest coverage
    --release(-r)  # Configure environment for release profile
    --profile: string@cargo-llvm-cov-profiles  # Configure environment for named Cargo profile
    --target: string@cargo-llvm-cov-targets  # Configure environment for target triple
    --coverage-target-only  # Instrument only the --target triple
    --coverage-host-only  # Instrument only host proc-macros/build scripts
    --include-ffi  # Include C/C++ Clang coverage flags
    --continuous-mode  # Configure `%c` continuous counter mode
    --no-cfg-coverage  # Omit `--cfg coverage`
    --no-cfg-coverage-nightly  # Omit `--cfg coverage_nightly`
    --no-rustc-wrapper  # Omit RUSTC_WRAPPER
    --dep-coverage*: list<string@cargo-llvm-cov-workspace.name(kind: dependency)>  # Instrument named dependency
    --branch  # Enable branch coverage flags (nightly)
    --mcdc  # Enable MC/DC coverage flags (nightly)
    --remap-path-prefix  # Include --remap-path-prefix for workspace root
    ...cargo-llvm-cov-common-flags
]
