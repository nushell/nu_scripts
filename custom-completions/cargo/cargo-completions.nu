# Completions for cargo, the Rust package manager (and cargo-nextest), in the completion language.
# Originally written by lukexor, improved by @Dan-Gamin.
# Load with `use cargo-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const COLORS = [
    [value description];
    [auto "Colour when the output is a terminal (default)"]
    [always "Always colour the output"]
    [never "Never colour the output"]
]

const MESSAGE_FORMATS = [
    [value description];
    [human "Human-readable text (default)"]
    [short "Short, one-line human-readable messages"]
    [json "JSON messages on stdout, one per line"]
    [json-diagnostic-short "JSON, with the rendered diagnostic in short form"]
    [json-diagnostic-rendered-ansi "JSON, with the rendered diagnostic in ANSI colours"]
    [json-render-diagnostics "JSON for cargo's messages, diagnostics rendered by cargo"]
]

const BUILTIN_PROFILES = [
    [value description];
    [dev "Unoptimized, with debug info (the default)"]
    [release "Optimized (also: --release)"]
    [test "Used by cargo test (inherits dev)"]
    [bench "Used by cargo bench (inherits release)"]
]

const EDITIONS = [
    [value description];
    ['2015' "Rust 2015"]
    ['2018' "Rust 2018"]
    ['2021' "Rust 2021"]
    ['2024' "Rust 2024 (default for new packages)"]
]

const VCS = [
    [value description];
    [git "Initialize a git repository (default)"]
    [hg "Initialize a Mercurial repository"]
    [pijul "Initialize a Pijul repository"]
    [fossil "Initialize a Fossil repository"]
    [none "Do not initialize a repository"]
]

const TIMINGS = [
    [value description];
    [html "An HTML report under target/cargo-timings (default)"]
    [json "JSON messages on stdout (unstable)"]
]

const CRATE_TYPES = [bin lib rlib dylib cdylib staticlib proc-macro]

# Run an external command quietly; its stdout, or nothing when it fails.
def quietly [command: closure]: nothing -> string {
    let run = try { with-env { RUSTUP_AUTO_INSTALL: '0' } { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# `cargo metadata` of the workspace around DIR (or the manifest given): no dependency resolved,
# nothing fetched or written, `{}` on failure. Every member manifest and the lockfile are read
# with `ls`, so the providers built on it refresh when any of them changes (not only ./Cargo.toml).
def cargo-metadata [manifest_path?: string, dir?: string]: nothing -> record {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let dir = $dir | default $env.PWD
    let meta = try {
        cd $dir
        quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
    } catch { {} }
    if ($meta | is-empty) { return {} }
    for file in ($meta.packages.manifest_path ++ [($meta.workspace_root | path join Cargo.lock)]) {
        try { ls $file | ignore }
    }
    $meta
}

# A target's kind: bin, example, test, bench, build-script or lib (every library crate type).
def target-kind [kinds: list<string>]: nothing -> string {
    match ($kinds | first) {
        'bin' | 'example' | 'test' | 'bench' => ($kinds | first)
        'custom-build' => 'build-script'
        _ => 'lib'
    }
}

# Everything the workspace declares, one row each, from ONE `cargo metadata` call:
# packages (kind `package`), targets (`lib`, `bin`, `example`, `test`, `bench`, `build-script`),
# features (`feature`) and dependencies (`dependency`). `package` is the member a row belongs to,
# so a `--package` on the line narrows targets, features and dependencies to that member.
@refresh --watch [Cargo.toml Cargo.lock]
export def cargo-workspace [
    --manifest-path: string  # The Cargo.toml to read (`--manifest-path`)
    -C: string  # The directory cargo runs in (`cargo -C DIR`)
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let meta = cargo-metadata $manifest_path $C
    $meta.packages? | default [] | each {|p|
        let home = $p.manifest_path | path dirname
        let package = [{
            name: $p.name
            kind: package
            package: $p.name
            description: ([$"v($p.version)" $p.description?] | compact --empty | str join ' · ')
        }]
        let targets = $p.targets | each {|t|
            let kind = target-kind $t.kind
            {name: $t.name, kind: $kind, package: $p.name, description: $"($kind) · ($p.name) · ($t.src_path | path relative-to $home)"}
        }
        let features = $p.features | transpose name enables | each {|f|
            let enables = if ($f.enables | is-empty) { 'enables nothing else' } else { $"enables ($f.enables | str join ', ')" }
            {name: $f.name, kind: feature, package: $p.name, description: $"($p.name) · ($enables)"}
        }
        let dependencies = $p.dependencies | each {|d|
            let section = match $d.kind? { 'dev' => 'dev-dependency', 'build' => 'build-dependency', _ => 'dependency' }
            let target = if ($d.target? | is-empty) { '' } else { $" for ($d.target)" }
            {name: ($d.rename? | default $d.name), kind: dependency, package: $p.name, description: $"($p.name) ($section)($target) · ($d.req)"}
        }
        $package ++ $targets ++ $features ++ $dependencies
    } | flatten
}

# The features of the workspace, narrowed to the `--package`s given (all members otherwise).
@refresh --watch [Cargo.toml Cargo.lock]
export def cargo-features [
    --manifest-path: string  # The Cargo.toml to read (`--manifest-path`)
    -C: string  # The directory cargo runs in (`cargo -C DIR`)
    --package: list<string>  # Only these members' features (`--package`/`-p`)
]: nothing -> table<name: string, package: string, description: string> {
    cargo-workspace --manifest-path ($manifest_path | default '') -C ($C | default $env.PWD)
    | where kind == feature
    | where {|f| ($package | is-empty) or $f.package in $package }
    | select name package description
    | uniq-by name
}

# The packages of the workspace, one row each: `name`, `version` and the `manifest` path.
@refresh --watch [Cargo.toml Cargo.lock]
export def cargo-packages []: nothing -> table<name: string, version: string, manifest: string> {
    cargo-metadata | get -o packages | default [] | each {|p| {name: $p.name, version: $p.version, manifest: $p.manifest_path} }
}

# The targets of the workspace, one row each: `name`, `kind`, `package` and source `path`.
@refresh --watch [Cargo.toml Cargo.lock]
export def cargo-targets []: nothing -> table<name: string, kind: string, package: string, path: string> {
    cargo-metadata | get -o packages | default [] | each {|p|
        $p.targets | each {|t| {name: $t.name, kind: (target-kind $t.kind), package: $p.name, path: $t.src_path} }
    } | flatten
}

# The profiles a build can use: the built-in ones and the `[profile.*]` tables of the workspace
# root manifest (the outermost Cargo.toml with a `[workspace]` above the directory, else the nearest).
@refresh --watch [Cargo.toml]
export def cargo-profiles [
    --manifest-path: string  # The Cargo.toml to read (`--manifest-path`)
    -C: string  # The directory cargo runs in (`cargo -C DIR`)
]: nothing -> table<value: string, description: string> {
    let dir = $C | default $env.PWD
    mut at = if ($manifest_path | is-empty) { $dir } else { $dir | path join $manifest_path | path dirname }
    mut manifests = []
    loop {
        let manifest = $at | path join Cargo.toml
        if ($manifest | path exists) { $manifests = $manifests ++ [$manifest] }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    let read = $manifests | each {|m| try { {path: $m, toml: (open $m)} } catch { null } } | compact
    let roots = $read | where {|m| $m.toml.workspace? != null }
    let root = if ($roots | is-empty) { $read | first 1 } else { $roots | last 1 }
    let custom = $root | each {|m|
        $m.toml.profile? | default {} | transpose value table | each {|p|
            let inherits = if ($p.table.inherits? | is-empty) { '' } else { $", inherits ($p.table.inherits)" }
            {value: $p.value, description: $"[profile.($p.value)] in ($m.path | path relative-to $dir | default $m.path)($inherits)"}
        }
    } | flatten
    $custom ++ ($BUILTIN_PROFILES | where value not-in $custom.value)
}

# Packages pinned in the workspace's Cargo.lock (for `cargo update`, `cargo tree -i`, `cargo pkgid`).
@refresh --watch [Cargo.lock]
export def cargo-locked-packages [
    --manifest-path: string  # The Cargo.toml whose lockfile to read (`--manifest-path`)
    -C: string  # The directory cargo runs in (`cargo -C DIR`)
]: nothing -> table<name: string, description: string> {
    let dir = $C | default $env.PWD
    mut at = if ($manifest_path | is-empty) { $dir } else { $dir | path join $manifest_path | path dirname }
    mut lock = ''
    loop {
        let candidate = $at | path join Cargo.lock
        if ($candidate | path exists) { $lock = $candidate; break }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    if ($lock | is-empty) { return [] }
    try {
        open --raw $lock | from toml | get -o package | default []
        | each {|p| {name: $p.name, version: $p.version, source: ($p.source? | default 'workspace' | str replace --regex '\+.*$' '')} }
        | group-by name --to-table
        | each {|g| {name: $g.name, description: ($g.items | each {|p| $"v($p.version) ($p.source)" } | str join ', ')} }
    } catch { [] }
}

# Crates installed with `cargo install`, with their version and binaries.
@refresh 1min
export def cargo-installed []: nothing -> table<name: string, description: string> {
    quietly { ^cargo install --list --color never } | lines
    | reduce --fold [] {|line, rows|
        if ($line | str starts-with ' ') {
            $rows | update ($rows | length | $in - 1) {|r| $r | update bins { append ($line | str trim) } }
        } else {
            let row = $line | parse --regex '^(?<name>\S+) v(?<version>[^\s:]+)'
            if ($row | is-empty) { $rows } else { $rows ++ [($row | first | insert bins [])] }
        }
    }
    | each {|c| {name: $c.name, description: $"v($c.version) · ($c.bins | str join ', ')"} }
}

# Every cargo subcommand: built-in, aliases, and the `cargo-*` binaries on PATH (`cargo --list`).
@refresh once
export def cargo-subcommands []: nothing -> table<value: string, description: string> {
    quietly { ^cargo --list --color never } | lines | skip 1
    | parse --regex '^\s+(?<value>\S+)\s*(?<description>.*)$'
    | update description {|c| $c.description | str trim }
}

# The subcommands this module does not declare: `cargo-*` binaries on PATH and aliases of them.
@refresh once
def cargo-external-subcommands []: nothing -> table<value: string, description: string> {
    let declared = scope commands | get name | where {|c| $c starts-with 'cargo ' } | each {|c| $c | split row ' ' | get 1 } | uniq
    cargo-subcommands | where {|c| $c.value not-in $declared and ($c.description | str replace 'alias: ' '') not-in $declared }
}

# The rustup toolchains for `cargo +TOOLCHAIN`, by their short name (the host triple left out).
@refresh 1min
export def cargo-toolchains []: nothing -> table<value: string, description: string> {
    let host = quietly { ^rustc -vV } | parse --regex '(?m)^host: (?<host>\S+)' | get -o 0.host | default ''
    quietly { ^rustup toolchain list }
    | lines
    | parse --regex '^(?<full>\S+)(?:\s+\((?<status>[^)]*)\))?'
    | each {|t|
        let name = if ($host | is-empty) { $t.full } else { $t.full | str replace $"-($host)" '' }
        {value: $name, description: ([$t.full $t.status] | compact --empty | str join ' · ')}
    }
}

# Every target triple rustc knows (`rustc --print target-list`); installed ones say so.
@refresh once
export def cargo-target-triples []: nothing -> table<value: string, description: string> {
    let installed = quietly { ^rustup target list --installed } | lines
    let host = quietly { ^rustc -vV } | parse --regex '(?m)^host: (?<host>\S+)' | get -o 0.host | default ''
    quietly { ^rustc --print target-list } | lines | each {|t|
        let notes = [(if $t == $host { 'host' }) (if $t in $installed { 'installed' })] | compact
        {value: $t, description: ($notes | str join ', ')}
    }
}

# The unstable `-Z` flags of cargo (`cargo -Z help`, from the nightly toolchain if needed).
@refresh once
export def cargo-unstable-flags []: nothing -> table<value: string, description: string> {
    let help = quietly { ^cargo -Z help }
    let help = if ($help | is-empty) { quietly { ^cargo +nightly -Z help } } else { $help }
    $help | lines | parse --regex '^\s+-Z (?<value>\S+)\s+(?<description>.*)$'
}

# Registries configured in ~/.cargo/config.toml and ./.cargo/config.toml, plus crates-io.
@refresh --watch [.cargo/config.toml]
export def cargo-registries []: nothing -> table<value: string, description: string> {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let configured = [($home | path join config.toml) ('.cargo' | path join config.toml)]
    | where { path exists }
    | each {|f| try { open $f | get -o registries | default {} | transpose value table | each {|r| {value: $r.value, description: ($r.table.index? | default $f)} } } catch { [] } }
    | flatten
    [{value: crates-io, description: 'The default registry (crates.io)'}] ++ $configured | uniq-by value
}

# rustc's lints and lint groups, plus clippy's groups (for `cargo clippy -- -W LINT`).
@refresh once
export def cargo-lints []: nothing -> table<value: string, description: string> {
    let help = quietly { ^rustc -W help } | lines
    let lints = $help
    | parse --regex '^\s+(?<value>[a-z0-9-]+)\s+(?<level>allow|warn|deny|forbid)\s+(?<description>.*)$'
    | each {|l| {value: ($l.value | str replace --all '-' '_'), description: $"($l.level) · ($l.description)"} }
    let groups = $help
    | skip until {|l| $l starts-with 'Lint groups' } | skip 4
    | parse --regex '^\s+(?<value>[a-z0-9-]+)\s+(?<description>.*)$'
    | each {|g| {value: ($g.value | str replace --all '-' '_'), description: $"group · ($g.description | str substring 0..80)"} }
    let clippy = [all pedantic nursery cargo restriction style complexity perf correctness suspicious]
    | each {|g| {value: $"clippy::($g)", description: 'clippy lint group'} }
    $clippy ++ $groups ++ $lints
}

# --- Value syntaxes -------------------------------------------------------------------------------

# `--features a,b` or `--features "a b"`: features of the selected packages.
type cargo-feature-list = [
    feature: string@cargo-features.name ((',' | ' ') feature: string@cargo-features.name)*
]

# The arguments libtest takes after `cargo test --`.
type libtest-arg = [--nocapture]
    | [--no-capture]
    | [--show-output]
    | [--test-threads: int@none]
    | [--ignored]
    | [--include-ignored]
    | [--exact]
    | [--skip: string@none]
    | [--list]
    | [--quiet]
    | [--color: string@$COLORS]
    | [--format: string@[pretty terse json junit]]
    | [--test]
    | [--bench]
    | [filter: string@none]

# The lint options clippy takes after `cargo clippy --`.
type clippy-arg = [-W: string@cargo-lints]
    | [-A: string@cargo-lints]
    | [-D: string@cargo-lints]
    | [-F: string@cargo-lints]
    | [--warn: string@cargo-lints]
    | [--allow: string@cargo-lints]
    | [--deny: string@cargo-lints]
    | [--forbid: string@cargo-lints]
    | [--cap-lints: string@[allow warn deny forbid]]

# --- cargo ----------------------------------------------------------------------------------------

# `cargo --version`, `--list`, `--explain` stand alone.
export extern cargo [
    +<toolchain>: string@cargo-toolchains  # Run with this rustup toolchain
    (
        --version(-V)  # Print version info and exit
        | --list  # List installed commands
        | --explain: string@none  # Provide a detailed explanation of a rustc error code (E0382)
    )
    --verbose(-v)*  # With --version: also print the build information
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
export extern cargo [
    command?: string@cargo-external-subcommands  # A cargo-* subcommand found on PATH, or a configured alias
    ...subcommand_arguments: string@none  # Arguments of that subcommand
    +<toolchain>: string@cargo-toolchains  # Run with this rustup toolchain (+stable, +nightly, +1.85), first argument only
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    -C: directory  # Change to DIRECTORY before doing anything (nightly-only)
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
@alias [b]
export extern "cargo build" [
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Build only this package
    --workspace  # Build all members of the workspace
    --all  # Deprecated alias of --workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --lib  # Build only the library
    --bins  # Build all binaries
    --bin*: string@cargo-workspace.name(kind: bin)  # Build only this binary
    --examples  # Build all examples
    --example*: string@cargo-workspace.name(kind: example)  # Build only this example
    --tests  # Build all targets with `test = true`
    --test*: string@cargo-workspace.name(kind: test)  # Build only this integration test
    --benches  # Build all targets with `bench = true`
    --bench*: string@cargo-workspace.name(kind: bench)  # Build only this benchmark
    --all-targets  # Build all targets
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build optimized artifacts with the release profile
    --profile: string@cargo-profiles  # Build with this profile
    --target*: string@cargo-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --artifact-dir: directory  # Copy final artifacts to this directory (unstable)
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --unit-graph  # Print the unit graph as JSON (unstable)
    --build-plan  # Print the commands to run as JSON (unstable)
    --future-incompat-report  # Report future-incompatible warnings in dependencies
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
@alias [c]
export extern "cargo check" [
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Check only this package
    --workspace  # Check all members of the workspace
    --all  # Deprecated alias of --workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --lib  # Check only the library
    --bins  # Check all binaries
    --bin*: string@cargo-workspace.name(kind: bin)  # Check only this binary
    --examples  # Check all examples
    --example*: string@cargo-workspace.name(kind: example)  # Check only this example
    --tests  # Check all targets with `test = true`
    --test*: string@cargo-workspace.name(kind: test)  # Check only this integration test
    --benches  # Check all targets with `bench = true`
    --bench*: string@cargo-workspace.name(kind: bench)  # Check only this benchmark
    --all-targets  # Check all targets
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Check with the release profile
    --profile: string@cargo-profiles  # Check with this profile
    --target*: string@cargo-target-triples  # Check for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Check as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --unit-graph  # Print the unit graph as JSON (unstable)
    --future-incompat-report  # Report future-incompatible warnings in dependencies
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--all-features --no-default-features]
@at-most-one [--bin --example]
@alias [r]
export extern "cargo run" [
    --package(-p): string@cargo-workspace.name(kind: package)  # The package with the target to run
    --bin: string@cargo-workspace.name(kind: bin)  # Run this binary
    --example: string@cargo-workspace.name(kind: example)  # Run this example
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build optimized artifacts with the release profile
    --profile: string@cargo-profiles  # Build with this profile
    --target: string@cargo-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --unit-graph  # Print the unit graph as JSON (unstable)
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
    --
    ...program_arguments: string@none  # Arguments passed to the program
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets --doc]
@at-most-one [--all-features --no-default-features]
@alias [t]
export extern "cargo test" [
    testname?: string@none  # Run only the tests whose name contains this
    --no-run  # Compile, but don't run the tests
    --no-fail-fast  # Run all tests regardless of failure
    --doc  # Test only the library's documentation
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Test only this package
    --workspace  # Test all members of the workspace
    --all  # Deprecated alias of --workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --lib  # Test only the library
    --bins  # Test all binaries
    --bin*: string@cargo-workspace.name(kind: bin)  # Test only this binary
    --examples  # Test all examples
    --example*: string@cargo-workspace.name(kind: example)  # Test only this example
    --tests  # Test all targets with `test = true`
    --test*: string@cargo-workspace.name(kind: test)  # Test only this integration test
    --benches  # Test all targets with `bench = true`
    --bench*: string@cargo-workspace.name(kind: bench)  # Test only this benchmark
    --all-targets  # Test all targets
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Test optimized artifacts with the release profile
    --profile: string@cargo-profiles  # Test with this profile
    --target*: string@cargo-target-triples  # Test for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --unit-graph  # Print the unit graph as JSON (unstable)
    --future-incompat-report  # Report future-incompatible warnings in dependencies
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Display one character per test instead of one line
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
    --
    ...harness_options: libtest-arg  # Options of the test harness (libtest)
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
export extern "cargo bench" [
    benchname?: string@none  # Run only the benchmarks whose name contains this
    --no-run  # Compile, but don't run the benchmarks
    --no-fail-fast  # Run all benchmarks regardless of failure
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Benchmark only this package
    --workspace  # Benchmark all members of the workspace
    --all  # Deprecated alias of --workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --lib  # Benchmark only the library
    --bins  # Benchmark all binaries
    --bin*: string@cargo-workspace.name(kind: bin)  # Benchmark only this binary
    --examples  # Benchmark all examples
    --example*: string@cargo-workspace.name(kind: example)  # Benchmark only this example
    --tests  # Benchmark all targets with `test = true`
    --test*: string@cargo-workspace.name(kind: test)  # Benchmark only this integration test
    --benches  # Benchmark all targets with `bench = true`
    --bench*: string@cargo-workspace.name(kind: bench)  # Benchmark only this benchmark
    --all-targets  # Benchmark all targets
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --profile: string@cargo-profiles  # Build with this profile (default: bench)
    --target*: string@cargo-target-triples  # Benchmark for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --unit-graph  # Print the unit graph as JSON (unstable)
    --future-incompat-report  # Report future-incompatible warnings in dependencies
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
    --
    ...harness_options: string@none  # Options of the benchmark harness
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--all-features --no-default-features]
@alias [d]
export extern "cargo doc" [
    --open  # Open the docs in a browser after building them
    --no-deps  # Don't build documentation for dependencies
    --document-private-items  # Document private items too
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Document only this package
    --workspace  # Document all members of the workspace
    --all  # Deprecated alias of --workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --lib  # Document only the library
    --bins  # Document all binaries
    --bin*: string@cargo-workspace.name(kind: bin)  # Document only this binary
    --examples  # Document all examples
    --example*: string@cargo-workspace.name(kind: example)  # Document only this example
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build with the release profile
    --profile: string@cargo-profiles  # Build with this profile
    --target*: string@cargo-target-triples  # Document for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --unit-graph  # Print the unit graph as JSON (unstable)
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--all-features --no-default-features]
@at-most-one [--lib --bin --example --test --bench]
export extern "cargo rustc" [
    --package(-p): string@cargo-workspace.name(kind: package)  # The package to build
    --lib  # Build only the library
    --bins  # Build all binaries
    --bin: string@cargo-workspace.name(kind: bin)  # Build only this binary
    --examples  # Build all examples
    --example: string@cargo-workspace.name(kind: example)  # Build only this example
    --tests  # Build all targets with `test = true`
    --test: string@cargo-workspace.name(kind: test)  # Build only this integration test
    --benches  # Build all targets with `bench = true`
    --bench: string@cargo-workspace.name(kind: bench)  # Build only this benchmark
    --all-targets  # Build all targets
    --print: string@[crate-name file-names sysroot target-libdir cfg target-cpus target-features relocation-models code-models tls-models native-static-libs link-args]  # Print compiler information instead of building
    --crate-type*: list<string@$CRATE_TYPES>  # Build the library as these crate types
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build optimized artifacts with the release profile
    --profile: string@cargo-profiles  # Build with this profile
    --target: string@cargo-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --future-incompat-report  # Report future-incompatible warnings in dependencies
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
    --
    ...rustc_flags: string@none  # Extra flags passed to rustc for the final crate
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--all-features --no-default-features]
export extern "cargo rustdoc" [
    --open  # Open the docs in a browser after building them
    --package(-p): string@cargo-workspace.name(kind: package)  # The package to document
    --lib  # Document only the library
    --bins  # Document all binaries
    --bin: string@cargo-workspace.name(kind: bin)  # Document only this binary
    --examples  # Document all examples
    --example: string@cargo-workspace.name(kind: example)  # Document only this example
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build with the release profile
    --profile: string@cargo-profiles  # Build with this profile
    --target: string@cargo-target-triples  # Document for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --manifest-path: path  # Path to Cargo.toml
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output (-vv: very verbose, with build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
    --
    ...rustdoc_flags: string@none  # Extra flags passed to rustdoc
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
export extern "cargo clean" [
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Clean only this package's artifacts
    --doc  # Remove only the doc directory
    --release(-r)  # Remove only the release artifacts
    --profile: string@cargo-profiles  # Remove only this profile's artifacts
    --target*: string@cargo-target-triples  # Clean for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --dry-run(-n)  # Show what would be deleted without deleting it
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--bin --lib]
export extern "cargo new" [
    path: directory  # The directory to create the package in
    --bin  # Create a package with a binary target, src/main.rs (default)
    --lib  # Create a package with a library target, src/lib.rs
    --edition: string@$EDITIONS  # The Rust edition of the package
    --name: string@none  # The package name (default: the directory name)
    --vcs: string@$VCS  # The version control system to initialize
    --registry: string@cargo-registries  # The registry to publish to (sets `publish`)
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--bin --lib]
export extern "cargo init" [
    path?: directory  # The directory to create the package in (default: the current one)
    --bin  # Create a package with a binary target, src/main.rs (default)
    --lib  # Create a package with a library target, src/lib.rs
    --edition: string@$EDITIONS  # The Rust edition of the package
    --name: string@none  # The package name (default: the directory name)
    --vcs: string@$VCS  # The version control system to initialize
    --registry: string@cargo-registries  # The registry to publish to (sets `publish`)
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--dev --build]
@at-most-one [--path --git --registry]
@at-most-one [--branch --tag --rev]
export extern "cargo add" [
    ...dep: string@none  # The dependency to add: NAME[@VERSION]
    --[no-]default-features  # Enable (or disable) the dependency's default features
    --features(-F)*: list<string@none>  # Features of the dependency to activate
    --[no-]optional  # Mark the dependency as optional
    --[no-]public  # Mark the dependency as public (unstable)
    --rename: string@none  # Rename the dependency
    --dry-run(-n)  # Don't actually write the manifest
    --package(-p): string@cargo-workspace.name(kind: package)  # The package to add the dependency to
    --path: directory  # Add a local crate from this directory
    --base: string@none  # The path base to use when adding a local crate (unstable)
    --git: string@none  # Add the crate from this git repository
    --branch: string@none  # The git branch to use
    --tag: string@none  # The git tag to use
    --rev: string@none  # The git revision to use
    --registry: string@cargo-registries  # Add the crate from this registry
    --dev  # Add as a dev-dependency
    --build  # Add as a build-dependency
    --target: string@cargo-target-triples  # Add as a dependency of this target platform
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--dev --build]
@alias [rm]
export extern "cargo remove" [
    ...dependency: string@cargo-workspace.name(kind: dependency)  # The dependency to remove
    --dev  # Remove from dev-dependencies
    --build  # Remove from build-dependencies
    --target: string@cargo-target-triples  # Remove from the dependencies of this target platform
    --package(-p): string@cargo-workspace.name(kind: package)  # The package to remove the dependency from
    --dry-run(-n)  # Don't actually write the manifest
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
export extern "cargo update" [
    ...spec: string@cargo-locked-packages.name  # Update only these packages of the lockfile
    --package(-p)*: string@cargo-locked-packages.name  # Update only this package (deprecated, use SPEC)
    --recursive  # Also update the dependencies of the packages given
    --aggressive  # Deprecated alias of --recursive
    --precise: string@none  # Update the package to exactly this version or revision
    --breaking  # Update to the latest SemVer-breaking version (unstable)
    --workspace(-w)  # Update only the workspace members' entries
    --dry-run(-n)  # Show what would be updated without writing the lockfile
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--all-features --no-default-features]
@at-most-one [--workspace --package]
export extern "cargo tree" [
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Show the tree of this package
    --workspace  # Show the trees of all members of the workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --invert(-i)*: string@cargo-locked-packages.name  # Show the packages that depend on this one
    --prune*: string@cargo-locked-packages.name  # Leave this package out of the tree
    --edges(-e)*: list<string@[all normal build dev no-normal no-build no-dev no-proc-macro features]>  # The dependency kinds to display
    --depth: int@none  # The maximum depth of the tree
    --prefix: string@[depth indent none]  # How each line is prefixed
    --no-dedupe  # Do not de-duplicate repeated dependencies
    --duplicates(-d)  # Show only the packages that appear in several versions
    --charset: string@[utf8 ascii]  # The characters to draw the tree with
    --format(-f): string@none  # Format string of a package ({p} {l} {r} {f} {lib})
    --target*: string@cargo-target-triples  # Filter dependencies by this target platform (or `all`)
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
export extern "cargo fix" [
    --broken-code  # Fix code even if it already has compiler errors
    --edition  # Fix in preparation for the next edition
    --edition-idioms  # Fix warnings to migrate to the idioms of an edition
    --allow-dirty  # Fix even if the working directory has changes
    --allow-staged  # Fix even if the working directory has staged changes
    --allow-no-vcs  # Fix even if no VCS was detected
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Fix only this package
    --workspace  # Fix all members of the workspace
    --all  # Deprecated alias of --workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --lib  # Fix only the library
    --bins  # Fix all binaries
    --bin*: string@cargo-workspace.name(kind: bin)  # Fix only this binary
    --examples  # Fix all examples
    --example*: string@cargo-workspace.name(kind: example)  # Fix only this example
    --tests  # Fix all targets with `test = true`
    --test*: string@cargo-workspace.name(kind: test)  # Fix only this integration test
    --benches  # Fix all targets with `bench = true`
    --bench*: string@cargo-workspace.name(kind: bench)  # Fix only this benchmark
    --all-targets  # Fix all targets
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Fix with the release profile
    --profile: string@cargo-profiles  # Fix with this profile
    --target*: string@cargo-target-triples  # Fix for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
export extern "cargo clippy" [
    --fix  # Automatically apply lint suggestions (implies --no-deps and --all-targets)
    --no-deps  # Lint only the given crates, not their dependencies
    --allow-dirty  # With --fix: fix even if the working directory has changes
    --allow-staged  # With --fix: fix even if the working directory has staged changes
    --allow-no-vcs  # With --fix: fix even if no VCS was detected
    --explain: string@none  # Explain a clippy lint
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Lint only this package
    --workspace  # Lint all members of the workspace
    --all  # Deprecated alias of --workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --lib  # Lint only the library
    --bins  # Lint all binaries
    --bin*: string@cargo-workspace.name(kind: bin)  # Lint only this binary
    --examples  # Lint all examples
    --example*: string@cargo-workspace.name(kind: example)  # Lint only this example
    --tests  # Lint all targets with `test = true`
    --test*: string@cargo-workspace.name(kind: test)  # Lint only this integration test
    --benches  # Lint all targets with `bench = true`
    --bench*: string@cargo-workspace.name(kind: bench)  # Lint only this benchmark
    --all-targets  # Lint all targets
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Lint with the release profile
    --profile: string@cargo-profiles  # Lint with this profile
    --target*: string@cargo-target-triples  # Lint for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Lint as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --future-incompat-report  # Report future-incompatible warnings in dependencies
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --version(-V)  # Print clippy's version
    --help(-h)  # Print help
    --
    ...lint_levels: clippy-arg  # Lint levels: -W/-A/-D/-F LINT
]

@at-most-one [--verbose --quiet]
export extern "cargo fmt" [
    --all  # Format all packages of the workspace, and their local path dependencies
    --check  # Exit with 1 if any file is not formatted, printing a diff
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Format only this package
    --manifest-path: path  # Path to Cargo.toml
    --message-format: string@[short human]  # The output format of rustfmt
    --verbose(-v)  # Use verbose output
    --quiet(-q)  # Print nothing
    --version  # Print rustfmt's version
    --help(-h)  # Print help
    --
    ...rustfmt_options: string@none  # Options passed to rustfmt
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
export extern "cargo fetch" [
    --target*: string@cargo-target-triples  # Fetch the dependencies of this target triple only
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
export extern "cargo generate-lockfile" [
    --ignore-rust-version  # Ignore the `rust-version` of the packages
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
export extern "cargo locate-project" [
    --workspace  # Locate the workspace root instead of the member
    --message-format: string@[json plain]  # The output format
    --manifest-path: path  # Path to Cargo.toml
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
export extern "cargo pkgid" [
    spec?: string@cargo-locked-packages.name  # The package to print the ID of
    --package(-p): string@cargo-locked-packages.name  # The package to print the ID of
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--all-features --no-default-features]
export extern "cargo metadata" [
    --no-deps  # Only the workspace members: don't resolve or fetch dependencies
    --format-version: string@[1]  # The format version of the output (1)
    --filter-platform*: string@cargo-target-triples  # Only the dependencies of this target triple
    --features(-F)*: list<string@cargo-workspace.name(kind: feature)>  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
export extern "cargo vendor" [
    path?: directory  # Where to vendor the sources (default: vendor)
    --no-delete  # Don't delete the vendor directory first
    --sync(-s)*: path  # Also vendor the dependencies of this Cargo.toml
    --respect-source-config  # Respect [source] configuration in .cargo/config
    --versioned-dirs  # Always include the version in the directory name
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--all-features --no-default-features]
@at-most-one [--workspace --package]
export extern "cargo package" [
    --list(-l)  # Print the files the package would include, and exit
    --no-verify  # Don't verify the contents by building them
    --no-metadata  # Ignore warnings about a lack of human-usable metadata
    --allow-dirty  # Package even if the working directory has changes
    --exclude-lockfile  # Don't include the lockfile (unstable)
    --index: string@none  # The registry index URL to package for
    --registry: string@cargo-registries  # The registry to package for
    --message-format: string@[human json]  # The output format of --list
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Package only this package
    --workspace  # Package all members of the workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --target*: string@cargo-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--all-features --no-default-features]
@at-most-one [--workspace --package]
export extern "cargo publish" [
    --dry-run(-n)  # Perform all checks without uploading
    --token: string@none  # The API token to authenticate with
    --no-verify  # Don't verify the contents by building them
    --allow-dirty  # Publish even if the working directory has changes
    --index: string@none  # The registry index URL to publish to
    --registry: string@cargo-registries  # The registry to publish to
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Publish only this package
    --workspace  # Publish all members of the workspace (unstable)
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --target*: string@cargo-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --manifest-path: path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
@at-most-one [--all-features --no-default-features]
@at-most-one [--path --git --registry --index]
@at-most-one [--branch --tag --rev]
@at-most-one [--debug --profile]
export extern "cargo install" [
    ...crate: string@none  # The crate to install: NAME[@VERSION]
    --version: string@none  # The version (requirement) to install
    --vers: string@none  # Deprecated alias of --version
    --git: string@none  # Install from this git repository
    --branch: string@none  # The git branch to install from
    --tag: string@none  # The git tag to install from
    --rev: string@none  # The git revision to install from
    --path: directory  # Install the crate in this local directory
    --root: directory  # The directory to install into
    --registry: string@cargo-registries  # Install from this registry
    --index: string@none  # Install from this registry index URL
    --list  # List the installed packages and their versions
    --force(-f)  # Overwrite existing crates or binaries
    --no-track  # Don't record the installation (cannot be uninstalled by cargo)
    --bin*: string@none  # Install only this binary
    --bins  # Install all binaries
    --example*: string@none  # Install only this example
    --examples  # Install all examples
    --features(-F)*: list<string@none>  # Features of the crate to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --target: string@cargo-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --debug  # Build with the dev profile instead of release
    --profile: string@$BUILTIN_PROFILES  # Build with this profile
    --jobs(-j): int@none  # Number of parallel jobs (default: the number of CPUs)
    --keep-going  # Build as many crates in the dependency graph as possible
    --timings[=]: list<string@$TIMINGS>  # Report how long each compilation unit takes
    --message-format*: list<string@$MESSAGE_FORMATS>  # The output format of diagnostics
    --ignore-rust-version  # Ignore the `rust-version` of the package
    --dry-run  # Perform all checks without installing (unstable)
    --frozen  # Equivalent to --locked and --offline
    --locked  # Use the crate's own Cargo.lock
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
export extern "cargo uninstall" [
    ...spec: string@cargo-installed.name  # The installed package to uninstall
    --package(-p)*: string@cargo-installed.name  # The installed package to uninstall
    --bin*: string@none  # Uninstall only this binary
    --root: directory  # The directory the packages were installed into
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
export extern "cargo search" [
    ...query: string@none  # The terms to search crates.io for
    --limit: int@none  # The number of results (default: 10, at most 100)
    --index: string@none  # The registry index URL to search
    --registry: string@cargo-registries  # The registry to search
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

@at-most-one [--verbose --quiet]
@at-most-one [--locked --frozen]
export extern "cargo info" [
    spec: string@none  # The crate to describe: NAME[@VERSION]
    --registry: string@cargo-registries  # The registry to query
    --index: string@none  # The registry index URL to query
    --frozen  # Equivalent to --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --config*: string@none  # Override a configuration value (KEY=VALUE, or a TOML file)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) flag of cargo
    --help(-h)  # Print help
]

export extern "cargo yank" [
    crate?: string@none  # The crate to yank: NAME[@VERSION]
    --version: string@none  # The version to yank (or un-yank)
    --undo  # Undo a yank, putting the version back into the index
    --index: string@none  # The registry index URL to use
    --registry: string@cargo-registries  # The registry to use
    --token: string@none  # The API token to authenticate with
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --help(-h)  # Print help
]

export extern "cargo owner" [
    crate?: string@none  # The crate whose owners to manage
    --add(-a)*: string@none  # Invite this user or team as an owner
    --remove(-r)*: string@none  # Remove this user or team from the owners
    --list(-l)  # List the owners of the crate
    --index: string@none  # The registry index URL to use
    --registry: string@cargo-registries  # The registry to use
    --token: string@none  # The API token to authenticate with
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when coloured output is used
    --help(-h)  # Print help
]

export extern "cargo login" [
    token?: string@none  # The API token (read from stdin when left out)
    --registry: string@cargo-registries  # The registry to log in to
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --help(-h)  # Print help
    --
    ...provider_arguments: string@none  # Arguments passed to the credential provider
]

export extern "cargo logout" [
    --registry: string@cargo-registries  # The registry to log out of
    --verbose(-v)*  # Use verbose output
    --quiet(-q)  # Do not print cargo log messages
    --help(-h)  # Print help
]

export extern "cargo version" [
    --verbose(-v)*  # Also print the build information
    --help(-h)  # Print help
]

export extern "cargo help" [
    command?: string@cargo-subcommands  # The subcommand to show the manual of
    --color: string@$COLORS  # Control when coloured output is used
    --help(-h)  # Print help
]

# cargo-update (`cargo install cargo-update`): check for and install newer versions of installed crates.
export extern "cargo install-update" [
    ...package: string@cargo-installed.name  # The installed packages to update
    --all(-a)  # Update all installed packages
    --allow-no-update(-i)  # Allow fresh installs of packages that aren't installed yet
    --downdate(-d)  # Downdate packages to match the latest unyanked registry version
    --force(-f)  # Update all packages regardless of whether they need it
    --git(-g)  # Also update git packages
    --list(-l)  # Only list the packages and whether they need an update
    --cargo-dir(-c): directory  # The cargo home directory (default: $CARGO_HOME or ~/.cargo)
    --filter(-s)*: string@none  # A filter a package must match to be considered (KEY=VALUE)
    --install-cargo(-r): path  # An alternative cargo to run for the installations
    --temp-dir(-t): directory  # The temporary directory (default: $TEMP/cargo-update)
    --quiet(-q)  # Print nothing to stdout
    --version(-V)  # Print version information
    --help(-h)  # Print help
]

# --- cargo-nextest (`cargo install cargo-nextest`): a next-generation test runner -----------------

# cargo-nextest: options before the subcommand.
export extern "cargo nextest" [
    --manifest-path: path  # Path to Cargo.toml
    --color: string@$COLORS  # Produce coloured output
    --verbose(-v)  # Verbose output
]

# `cargo nextest --help` / `--version` stand alone. Declared after the main reading: on a
# multi-word route the reading declared first must be the one whose flags precede subcommands.
export extern "cargo nextest" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

@at-most-one [--workspace --package]
@at-most-one [--release --cargo-profile]
@at-most-one [--locked --frozen]
@at-most-one [--all-features --no-default-features]
export extern "cargo nextest run" [
    ...filters: string@none  # Test name filters
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Test only this package
    --workspace  # Test all members of the workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --all  # Alias of --workspace
    --lib  # Test only the library
    --bins  # Test all binaries
    --bin*: string@cargo-workspace.name(kind: bin)  # Test only this binary
    --examples  # Test all examples
    --example*: string@cargo-workspace.name(kind: example)  # Test only this example
    --tests  # Test all integration tests
    --test*: string@cargo-workspace.name(kind: test)  # Test only this integration test
    --benches  # Test all benchmarks
    --bench*: string@cargo-workspace.name(kind: bench)  # Test only this benchmark
    --all-targets  # Test all targets
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --release(-r)  # Build artifacts in release mode
    --cargo-profile: string@cargo-profiles  # Build with this Cargo profile
    --profile(-P): string@none  # The nextest profile to use
    --target: string@cargo-target-triples  # Build for this target triple
    --target-dir: directory  # Directory for all generated artifacts
    --manifest-path: path  # Path to Cargo.toml
    --jobs: int@none  # Number of build jobs to run
    --test-threads(-j): int@none  # Number of tests to run at once
    --retries: int@none  # Number of retries for failing tests
    --[no-]fail-fast  # Cancel the test run on the first failure
    --no-capture  # Run tests serially and do not capture their output
    --run-ignored: string@[default only all]  # Whether to run ignored tests
    --filterset(-E)*: string@none  # Test filterset (see https://nexte.st/docs/filtersets)
    --message-format: string@[human json json-render-diagnostics]  # The build message format
    --no-tests: string@[fail warn pass]  # What to do when there are no tests to run
    --locked  # Assert that Cargo.lock will remain unchanged
    --frozen  # Equivalent to --locked and --offline
    --offline  # Run without accessing the network
    --verbose(-v)  # Verbose output
    --color: string@$COLORS  # Produce coloured output
    --help(-h)  # Print help
    --
    ...harness_options: libtest-arg  # Arguments passed to the test binaries
]

@at-most-one [--workspace --package]
@at-most-one [--release --cargo-profile]
export extern "cargo nextest list" [
    ...filters: string@none  # Test name filters
    --package(-p)*: string@cargo-workspace.name(kind: package)  # List the tests of this package
    --workspace  # List the tests of all members of the workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --release(-r)  # Build artifacts in release mode
    --cargo-profile: string@cargo-profiles  # Build with this Cargo profile
    --message-format: string@[human json json-pretty oneline]  # The output format
    --list-type: string@[full binaries-only]  # What to list
    --run-ignored: string@[default only all]  # Whether to include ignored tests
    --filterset(-E)*: string@none  # Test filterset
    --manifest-path: path  # Path to Cargo.toml
    --help(-h)  # Print help
]

@at-most-one [--workspace --package]
@at-most-one [--release --cargo-profile]
export extern "cargo nextest archive" [
    --archive-file: path  # The file to write the archive to
    --archive-format: string@[auto tar-zst]  # The archive format
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Archive only this package
    --workspace  # Archive all members of the workspace
    --release(-r)  # Build artifacts in release mode
    --cargo-profile: string@cargo-profiles  # Build with this Cargo profile
    --manifest-path: path  # Path to Cargo.toml
    --help(-h)  # Print help
]

export extern "cargo nextest show-config" [
    --help(-h)  # Print help
]

export extern "cargo nextest self" [
    --help(-h)  # Print help
]

export extern "cargo nextest self update" [
    --version: string@none  # The version to update to
    --check  # Only check whether an update is available
    --yes(-y)  # Don't ask for confirmation
    --force(-f)  # Update even if the version is the current one
    --help(-h)  # Print help
]
