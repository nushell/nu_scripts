# Completions for cargo-mutants, mutation testing for Rust, written in the completion language.
# Load with `use cargo-mutants-completions.nu *`, or let `cargo mutants` load it.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_MUTANTS_COLORS = {
    auto: "Detect terminal color support automatically (default)"
    always: "Always emit ANSI colors"
    never: "Never emit ANSI colors"
}

const CARGO_MUTANTS_ANNOTATIONS = {
    auto: "Emit GitHub Actions annotations when GITHUB_ACTION is set (default)"
    github: "Always emit GitHub Actions workflow annotations"
    none: "Do not emit CI annotations"
}

const CARGO_MUTANTS_BASELINES = {
    run: "Verify tests pass on an unmutated tree first (default)"
    skip: "Skip baseline test run and assume unmutated tests pass"
}

const CARGO_MUTANTS_TEST_TOOLS = {
    cargo: "Run test suites with cargo test (default)"
    nextest: "Run test suites with cargo nextest"
}

const CARGO_MUTANTS_SHARDING = {
    slice: "Assign contiguous mutant slices to each shard for build locality (default)"
    "round-robin": "Assign mutant i to shard i % n for uniform distribution"
}

const CARGO_MUTANTS_LEVELS = {
    trace: "Verbose trace-level diagnostics"
    debug: "Debug-level internal diagnostics"
    info: "Standard informational output (default)"
    warn: "Warnings and errors only"
    error: "Errors only"
}

const CARGO_MUTANTS_SCHEMAS = {
    config: "JSON Schema for .cargo/mutants.toml"
}

const CARGO_MUTANTS_SHELLS = {
    bash: "Bourne Again SHell"
    elvish: "Elvish shell"
    fish: "Friendly Interactive SHell"
    powershell: "PowerShell"
    zsh: "Z shell"
}

const CARGO_MUTANTS_CARGO_PROFILES = {
    mutants: "Recommended custom [profile.mutants] in Cargo.toml"
    dev: "Unoptimized debug profile"
    release: "Optimized release profile"
    test: "Cargo test profile (default)"
    bench: "Cargo benchmark profile"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-mutants-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# Locate workspace root upward from `--dir`, `--manifest-path`, or `$env.PWD`.
def cargo-mutants-root [dir?: string, manifest_path?: string]: nothing -> string {
    mut at = if ($manifest_path | is-not-empty) {
        $env.PWD | path join $manifest_path | path dirname
    } else if ($dir | is-not-empty) {
        $env.PWD | path join $dir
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

# Parse `.cargo/mutants.toml` (or explicit `--config` path).
def cargo-mutants-read-config [dir?: string, manifest_path?: string, config?: string]: nothing -> record {
    let cfg_path = if ($config | is-not-empty) {
        $env.PWD | path join $config
    } else {
        (cargo-mutants-root $dir $manifest_path) | path join ".cargo" "mutants.toml"
    }
    if ($cfg_path | path exists) {
        try { open $cfg_path } catch { {} }
    } else {
        {}
    }
}

# Workspace packages and features from `cargo metadata --no-deps`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-mutants-workspace [
    --dir(-d): string
    --manifest-path: string
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let root = cargo-mutants-root $dir $manifest_path
    let mpath = if ($manifest_path | is-not-empty) { $manifest_path } else { $root | path join Cargo.toml }
    let mflag = if ($mpath | path exists) { [--manifest-path $mpath] } else { [] }
    let meta = try {
        cargo-mutants-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}]
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg_row ++ $feat_rows
    } | flatten
}

# Cargo profiles from Cargo.toml, `.cargo/mutants.toml`, and built-in profiles.
@refresh --watch [.cargo/mutants.toml Cargo.toml]
def cargo-mutants-profiles [
    --dir(-d): string
    --manifest-path: string
    --config: string
]: nothing -> table<value: string, description: string> {
    let root = cargo-mutants-root $dir $manifest_path
    let manifest = $root | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value body | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let mcfg = cargo-mutants-read-config $dir $manifest_path $config
    let cfg_prof = if ($mcfg.profile? | is-not-empty) {
        [{value: $mcfg.profile, description: "profile configured in .cargo/mutants.toml"}]
    } else { [] }
    let builtins = $CARGO_MUTANTS_CARGO_PROFILES | transpose value description
    ($cfg_prof ++ $custom ++ $builtins) | uniq-by value
}

# Function names from `skip_calls` in `.cargo/mutants.toml` plus built-in defaults.
@refresh --watch [.cargo/mutants.toml Cargo.toml]
def cargo-mutants-skip-calls [
    --dir(-d): string
    --manifest-path: string
    --config: string
]: nothing -> table<value: string, description: string> {
    let mcfg = cargo-mutants-read-config $dir $manifest_path $config
    let configured = $mcfg.skip_calls? | default [] | each {|fn_name|
        {value: $fn_name, description: "skip_calls in .cargo/mutants.toml"}
    }
    ($configured ++ [{value: "with_capacity", description: "Built-in default skipped call"}]) | uniq-by value
}

# Error expressions from `error_values` in `.cargo/mutants.toml`.
@refresh --watch [.cargo/mutants.toml Cargo.toml]
def cargo-mutants-errors [
    --dir(-d): string
    --manifest-path: string
    --config: string
]: nothing -> table<value: string, description: string> {
    let mcfg = cargo-mutants-read-config $dir $manifest_path $config
    $mcfg.error_values? | default [] | each {|expr|
        {value: $expr, description: "error_values in .cargo/mutants.toml"}
    }
}

# File globs and regexes configured in `.cargo/mutants.toml`.
@refresh --watch [.cargo/mutants.toml Cargo.toml]
def cargo-mutants-config-filters [
    --dir(-d): string
    --manifest-path: string
    --config: string
]: nothing -> table<value: string, kind: string, description: string> {
    let mcfg = cargo-mutants-read-config $dir $manifest_path $config
    let ex_g = $mcfg.examine_globs? | default [] | each {|g| {value: $g, kind: "examine-glob", description: "examine_globs in .cargo/mutants.toml"} }
    let xc_g = $mcfg.exclude_globs? | default [] | each {|g| {value: $g, kind: "exclude-glob", description: "exclude_globs in .cargo/mutants.toml"} }
    let ex_r = $mcfg.examine_re? | default [] | each {|r| {value: $r, kind: "examine-re", description: "examine_re in .cargo/mutants.toml"} }
    let xc_r = $mcfg.exclude_re? | default [] | each {|r| {value: $r, kind: "exclude-re", description: "exclude_re in .cargo/mutants.toml"} }
    $ex_g ++ $xc_g ++ $ex_r ++ $xc_r
}

# A shard `K/N`, counting from 0: `0/4`.
type cargo-mutants-shard = [k: int "/" n: int]

# --- cargo mutants --------------------------------------------------------------------------------

# Print cargo-mutants help, version, shell completions, or config JSON schema.
export extern "cargo mutants" [
    (
        --help(-h)  # Print help
        | --version  # Print version and exit
        | --completions: string@$CARGO_MUTANTS_SHELLS  # Generate shell completions and exit
        | --emit-schema: string@$CARGO_MUTANTS_SCHEMAS  # Emit JSON Schema for .cargo/mutants.toml and exit
    )
]

# Find inadequately-tested Rust code by injecting source mutations and running tests.
@at-most-one [--config --no-config]
@at-most-one [--dir --manifest-path]
@at-most-one [--shuffle --no-shuffle]
@at-most-one [--timeout --timeout-multiplier]
@at-most-one [--build-timeout --build-timeout-multiplier]
@at-most-one [--in-place --jobs]
@at-most-one [--in-place --copy-target]
@at-most-one [--in-place --gitignore]
@at-most-one [--in-place --no-copy-target]
@requires [--sharding] [--shard]
export extern "cargo mutants" [
    --dir(-d): directory  # Rust crate or workspace directory to examine
    --manifest-path: path  # Path to Cargo.toml of package or workspace to mutate
    --config: path  # Read configuration from file instead of .cargo/mutants.toml
    --no-config  # Do not read .cargo/mutants.toml
    --package(-p)*: string@cargo-mutants-workspace.name(kind: package)  # Only generate mutants in these packages
    --workspace  # Generate mutants across every package in the workspace
    --file(-f)*: string@cargo-mutants-config-filters.value(kind: examine-glob) | glob  # Only mutate the source files matching this glob
    --exclude(-e)*: string@cargo-mutants-config-filters.value(kind: exclude-glob) | glob  # Don't mutate the source files matching this glob
    --re(-F --regex --examine-regex --examine-re)*: string                                # Regex matching mutant names to examine
    --exclude-re(-E --exclude-regex)*: string  # Regex matching mutant names to skip
    --in-diff(-D): path  # Mutate only lines touched by unified diff file
    --iterate  # Skip mutants already caught in previous runs
    --skip-calls*: list<string@cargo-mutants-skip-calls>  # Skip mutating calls to named functions/methods
    --skip-calls-defaults: bool  # Include built-in skip_calls defaults (true or false)
    --error*: string@cargo-mutants-errors  # Error expression to inject into Result-returning functions
    --test-tool: string@$CARGO_MUTANTS_TEST_TOOLS  # Test runner tool (cargo or nextest)
    --test-package*: list<string@cargo-mutants-workspace.name(kind: package)>  # Packages whose tests to execute for each mutant
    --test-workspace: bool  # Run all workspace tests for each mutant (true or false)
    --baseline: string@$CARGO_MUTANTS_BASELINES  # Baseline test strategy on unmutated tree (run or skip)
    --check  # Run `cargo check` on generated mutants without running tests
    --list  # List generated mutants without building or testing
    --list-files  # List candidate source files without mutating
    --jobs(-j): int  # Run this many mutant build/test jobs in parallel
    --jobserver: bool  # Enable GNU jobserver across child processes (true or false)
    --jobserver-tasks: int  # Maximum concurrent jobserver tasks across child processes
    --shard: cargo-mutants-shard  # Run only shard K/N of generated mutants (e.g. 0/4)
    --sharding: string@$CARGO_MUTANTS_SHARDING  # Sharding strategy with --shard (slice or round-robin)
    --shuffle  # Test mutants in random order
    --no-shuffle  # Test mutants in deterministic source order
    --timeout(-t): number  # Maximum test run time in seconds
    --timeout-multiplier: number  # Test timeout multiplier relative to baseline test duration
    --minimum-test-timeout: number  # Floor in seconds on auto-computed test timeout
    --build-timeout: number  # Maximum cargo build time in seconds
    --build-timeout-multiplier: number  # Build timeout multiplier relative to baseline build duration
    --cargo-arg(-C)*: string  # Argument for every cargo command, as -C --offline
    --cargo-test-arg*: string  # Additional argument passed to cargo test
    --profile: string@cargo-mutants-profiles  # Cargo profile used to build mutants
    --cap-lints: bool  # Pass `--cap-lints=allow` to rustc so warnings don't kill mutants (true or false)
    --features*: list<string@cargo-mutants-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the default feature
    --in-place  # Mutate and test the source tree in place instead of copying
    --copy-target: bool  # Copy /target directory into scratch build trees (true or false)
    --no-copy-target  # Deprecated alias for --copy-target=false
    --copy-vcs(--copy-git): bool  # Copy .git and other VCS directories into build trees (true or false)
    --gitignore: bool  # Exclude gitignored files when copying tree (true or false)
    --output(-o): directory  # Parent directory in which to create mutants.out
    --caught(-v)  # Also print mutants that were caught by tests
    --unviable(-V)  # Also print mutants that failed to compile
    --all-logs  # Print full Cargo output for all builds and tests
    --emit-diffs(--diff)  # Include unified diffs of mutations in `--list` output
    --json  # Emit `--list` output in JSON format
    --line-col: bool  # Show line and column numbers in `--list` output (true or false)
    --no-times  # Omit elapsed times and tree sizes from output
    --colors: string@$CARGO_MUTANTS_COLORS  # Control ANSI color output
    --annotations: string@$CARGO_MUTANTS_ANNOTATIONS  # Emit CI review annotations (auto, github, none)
    --leak-dirs  # Retain temporary mutant build directories for debugging
    --level(-L): string@$CARGO_MUTANTS_LEVELS  # Minimum stdout trace log level
    --help(-h)  # Print help
    --
    ...cargo_test_args: string  # Extra arguments forwarded after `--` to cargo test
]
