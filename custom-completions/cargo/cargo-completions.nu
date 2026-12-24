# Completions for cargo, the Rust package manager (plus clippy and rustfmt), in the completion
# language. cargo-nextest, cargo-update and the other cargo plugins have modules of their own.
# Originally written by lukexor, improved by @Dan-Gamin.
# Load with `use cargo-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const COLORS = {
    auto: "Color when output goes to a terminal (default)"
    always: "Always produce colored output"
    never: "Never produce colored output"
}

const MESSAGE_FORMATS = {
    human: "Human-readable text (default)"
    short: "Short, one-line human-readable diagnostics"
    json: "JSON messages on stdout, one per line"
    json-diagnostic-short: "JSON messages with short rendered diagnostics"
    json-diagnostic-rendered-ansi: "JSON messages with ANSI-colored rendered diagnostics"
    json-render-diagnostics: "JSON build messages while cargo renders diagnostics to stderr"
}

const BUILTIN_PROFILES = [
    [value description];
    [dev "Unoptimized with debug info (default)"]
    [release "Optimized release profile (also: --release)"]
    [test "Profile used by cargo test (inherits dev)"]
    [bench "Profile used by cargo bench (inherits release)"]
]

const EDITIONS = {
    "2015": "Rust 2015 edition"
    "2018": "Rust 2018 edition"
    "2021": "Rust 2021 edition"
    "2024": "Rust 2024 edition (default for new packages)"
}

const VCS = {
    git: "Initialize a Git repository (default)"
    hg: "Initialize a Mercurial repository"
    pijul: "Initialize a Pijul repository"
    fossil: "Initialize a Fossil repository"
    none: "Do not initialize any VCS repository"
}

const TIMINGS = {
    html: "Write an HTML timing report under target/cargo-timings (default)"
    json: "Emit JSON timing messages on stdout (unstable)"
}

const CRATE_TYPES = [bin lib rlib dylib cdylib staticlib proc-macro]

const DOC_OUTPUT_FORMATS = {
    html: "Render HTML documentation (default)"
    json: "Emit rustdoc JSON output (unstable)"
}

const CARGO_CONFIG_KEYS = {
    "build.jobs": "Number of parallel rustc jobs"
    "build.rustc": "rustc executable path"
    "build.rustc-wrapper": "Wrapper executable around rustc (such as sccache)"
    "build.rustc-workspace-wrapper": "Wrapper around rustc for workspace members only"
    "build.rustdoc": "rustdoc executable path"
    "build.target": "Default target triple(s)"
    "build.target-dir": "Directory for generated build artifacts"
    "build.rustflags": "Extra flags passed to every rustc invocation"
    "build.rustdocflags": "Extra flags passed to every rustdoc invocation"
    "build.incremental": "Whether incremental compilation is enabled"
    "build.pipelining": "Whether pipelined rustc compilation is enabled"
    "cargo-new.vcs": "Default VCS initialized by cargo new/init"
    "doc.browser": "Browser executable opened by cargo doc --open"
    "future-incompat-report.frequency": "How often to notify about future-incompat reports"
    "http.proxy": "HTTP/HTTPS proxy URL"
    "http.timeout": "HTTP timeout in seconds"
    "http.check-revoke": "Whether SSL certificate revocation checks are enabled"
    "install.root": "Default installation root for cargo install"
    "net.retry": "Number of network retries"
    "net.git-fetch-with-cli": "Use external git executable for fetches"
    "net.offline": "Run without accessing the network"
    "registries.crates-io.protocol": "Registry index protocol (sparse or git)"
    "resolver.incompatible-rust-versions": "MSRV-aware dependency resolution policy"
    "term.quiet": "Suppress cargo status output"
    "term.verbose": "Enable verbose cargo output"
    "term.color": "Terminal coloring mode (auto, always, never)"
    "term.progress.when": "When to show progress bar (auto, always, never)"
    "term.progress.width": "Width of the progress bar"
}

const RUSTC_CODEGEN_OPTS = {
    opt-level: "Optimization level (0, 1, 2, 3, s, z)"
    debuginfo: "Debug info level (0, 1, 2, none, line-directives-only, line-tables-only, limited, full)"
    lto: "Link-time optimization (no, yes, thin, fat, off)"
    codegen-units: "Number of parallel codegen units"
    target-cpu: "Target CPU architecture (e.g. native, x86-64-v3)"
    target-feature: "Target CPU feature flags (e.g. +avx2,+fma)"
    panic: "Panic strategy (unwind, abort, immediate-abort)"
    strip: "Symbols to strip from binaries (none, debuginfo, symbols)"
    linker: "System linker executable"
    link-arg: "Single extra argument passed to the linker"
    link-args: "Space-separated extra arguments passed to the linker"
    incremental: "Incremental compilation cache directory"
    prefer-dynamic: "Prefer dynamic linking over static linking"
    rpath: "Embed rpath into compiled binaries"
    force-frame-pointers: "Always preserve frame pointers (yes, no)"
    overflow-checks: "Enable integer overflow checks (yes, no)"
    relocation-model: "Relocation model (pic, pie, static, dynamic-no-pic)"
    symbol-mangling-version: "Symbol mangling scheme (legacy, v0)"
}

const RUSTC_PRINT_KINDS = [
    all-target-specs-json
    calling-conventions
    cfg
    check-cfg
    code-models
    crate-name
    crate-root-lint-levels
    deployment-target
    file-names
    host-tuple
    link-args
    native-static-libs
    relocation-models
    split-debuginfo
    stack-protector-strategies
    supported-crate-types
    sysroot
    target-cpus
    target-features
    target-libdir
    target-list
    target-spec-json
    target-spec-json-schema
    tls-models
]

const NEXTEST_SHOW_PROGRESS = {
    auto: "Choose best display for interactive vs non-interactive output (default)"
    none: "Do not display a progress bar or counter"
    bar: "Display a progress bar with running tests (alias: running)"
    running: "Alias of bar: display a progress bar with running tests"
    counter: "Display a completion counter next to each test"
    only: "Show progress bar and hide passing test lines in interactive terminals"
}

const NEXTEST_OUTPUT_DISPLAY = {
    immediate: "Display test output as soon as the test finishes"
    immediate-final: "Display test output immediately and again at the end"
    final: "Display test output at the end of the test run"
    never: "Never display captured test output"
}

const NEXTEST_STATUS_LEVELS = [none fail retry slow leak pass skip all]
const NEXTEST_FINAL_STATUS_LEVELS = [none fail flaky retry slow skip pass all]

# Run an external command quietly; return its stdout, or empty string when it fails.
def quietly [command: closure]: nothing -> string {
    let run = try { with-env {RUSTUP_AUTO_INSTALL: '0'} { do $command | complete } } catch { return '' }
    if $run.exit_code == 0 { $run.stdout } else { '' }
}

# `cargo metadata` of the workspace around `$env.PWD` (which `cargo -C: directory@cwd` shifts
# automatically) or `--manifest-path`: no dependencies resolved, nothing fetched or written,
# `{}` on failure. Member manifests and Cargo.lock are touched with `ls` so providers built on it
# invalidate whenever any member manifest changes.
def cargo-metadata [manifest_path?: string]: nothing -> record {
    let manifest = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        quietly { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$manifest } | from json
    } catch { {} }
    if ($meta | is-empty) { return {} }
    for file in ($meta.packages.manifest_path ++ [($meta.workspace_root | path join Cargo.lock)]) {
        try { %ls $file | ignore }
    }
    $meta
}

# Normalize a target's kind: `bin`, `example`, `test`, `bench`, `build-script`, or `lib`.
def target-kind [kinds: list<string>]: nothing -> string {
    match ($kinds | first) {
        'bin' | 'example' | 'test' | 'bench' => ($kinds | first)
        'custom-build' => 'build-script'
        _ => 'lib'
    }
}

# Everything the workspace declares, one row each, from one `cargo metadata` call:
# packages (`package`), targets (`lib`, `bin`, `example`, `test`, `bench`, `build-script`),
# features (`feature`), and dependencies (`dependency`). `package` is the owning member so
# `--package(-p)` narrows targets, features, and dependencies to that member.
@refresh --watch [Cargo.toml Cargo.lock]
export def cargo-workspace [
    --manifest-path: string  # Path to Cargo.toml (`--manifest-path`/`-m`)
]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let meta = cargo-metadata $manifest_path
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
            {
                name: $t.name
                kind: $kind
                package: $p.name
                description: $"($kind) · ($p.name) · ($t.src_path | path relative-to $home)"
            }
        }
        let features = $p.features | transpose name enables | each {|f|
            let enables = if ($f.enables | is-empty) { 'enables nothing else' } else { $"enables ($f.enables | str join ', ')" }
            {name: $f.name, kind: feature, package: $p.name, description: $"($p.name) · ($enables)"}
        }
        let dependencies = $p.dependencies | each {|d|
            let section = match $d.kind? { 'dev' => 'dev-dependency', 'build' => 'build-dependency', _ => 'dependency' }
            let target = if ($d.target? | is-empty) { '' } else { $" for ($d.target)" }
            {
                name: ($d.rename? | default $d.name)
                kind: dependency
                package: $p.name
                description: $"($p.name) ($section)($target) · ($d.req)"
            }
        }
        $package ++ $targets ++ $features ++ $dependencies
    } | flatten
}

# Features of the workspace, narrowed to the selected `--package`s (all members otherwise).
@refresh --watch [Cargo.toml Cargo.lock]
export def cargo-features [
    --manifest-path: string  # Path to Cargo.toml (`--manifest-path`/`-m`)
    --package: list<string>  # Filter to these workspace members (`--package`/`-p`)
]: nothing -> table<name: string, package: string, description: string> {
    cargo-workspace --manifest-path ($manifest_path | default '')
    | where kind == feature
    | where {|f| ($package | is-empty) or $f.package in $package }
    | select name package description
    | uniq-by name
}

# Packages of the workspace: `name`, `version`, and `manifest` path.
@refresh --watch [Cargo.toml Cargo.lock]
export def cargo-packages []: nothing -> table<name: string, version: string, manifest: string> {
    cargo-metadata | get -o packages | default [] | each {|p| {name: $p.name, version: $p.version, manifest: $p.manifest_path} }
}

# Targets of the workspace: `name`, `kind`, `package`, and source `path`.
@refresh --watch [Cargo.toml Cargo.lock]
export def cargo-targets []: nothing -> table<name: string, kind: string, package: string, path: string> {
    cargo-metadata | get -o packages | default [] | each {|p|
        $p.targets | each {|t| {name: $t.name, kind: (target-kind $t.kind), package: $p.name, path: $t.src_path} }
    } | flatten
}

# Profiles a build can use: built-in profiles and custom `[profile.*]` tables in the root manifest.
@refresh --watch [Cargo.toml]
export def cargo-profiles [
    --manifest-path: string  # Path to Cargo.toml (`--manifest-path`/`-m`)
]: nothing -> table<value: string, description: string> {
    let dir = $env.PWD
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

# Locate the nearest `Cargo.lock` above `--manifest-path` or `$env.PWD`.
def find-cargo-lock [manifest_path?: string]: nothing -> string {
    let base = $env.PWD
    mut at = if ($manifest_path | is-empty) { $base } else { $base | path join $manifest_path | path dirname }
    loop {
        let candidate = $at | path join Cargo.lock
        if ($candidate | path exists) { return $candidate }
        let up = $at | path dirname
        if $up == $at { return '' }
        $at = $up
    }
    ''
}

# Individual `(name, version)` entries pinned in `Cargo.lock`, enabling `name@version` joins.
@refresh --watch [Cargo.lock]
def cargo-locked-entries [
    --manifest-path: string  # Path to Cargo.toml (`--manifest-path`/`-m`)
]: nothing -> table<name: string, version: string, description: string> {
    let lock = find-cargo-lock $manifest_path
    if ($lock | is-empty) { return [] }
    try {
        open --raw $lock
        | from toml
        | get -o package
        | default []
        | each {|p|
            let src = $p.source? | default 'workspace' | str replace --regex '\+.*$' ''
            {name: $p.name, version: $p.version, description: $"v($p.version) · ($src)"}
        }
    } catch { [] }
}

# Packages pinned in the workspace's `Cargo.lock` (grouped by crate name).
@refresh --watch [Cargo.lock]
export def cargo-locked-packages [
    --manifest-path: string  # Path to Cargo.toml (`--manifest-path`/`-m`)
]: nothing -> table<name: string, description: string> {
    cargo-locked-entries --manifest-path ($manifest_path | default '')
    | group-by name --to-table
    | each {|g| {name: $g.name, description: ($g.items.description | str join ', ')} }
}

# Crates installed via `cargo install`, with their version and binaries.
@refresh 1min
export def cargo-installed []: nothing -> table<name: string, description: string> {
    quietly { ^cargo install --list --color never }
    | lines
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

# Every cargo subcommand: built-in commands, aliases, and `cargo-*` binaries on `PATH`.
@refresh once
export def cargo-subcommands []: nothing -> table<value: string, description: string> {
    quietly { ^cargo --list --color never }
    | lines
    | skip 1
    | parse --regex '^\s+(?<value>\S+)\s*(?<description>.*)$'
    | where {|c| not ($c.description | str starts-with 'REMOVED:') }
    | update description {|c| $c.description | str trim }
}

# External `cargo-*` subcommands and aliases not explicitly declared in scope.
@refresh once
def cargo-external-subcommands []: nothing -> table<value: string, description: string> {
    let declared = scope commands
    | get name
    | where {|c| $c starts-with 'cargo ' }
    | each {|c| $c | split row ' ' | get 1 }
    | uniq
    cargo-subcommands
    | where {|c| $c.value not-in $declared and ($c.description | str replace 'alias: ' '') not-in $declared }
}

# Installed rustup toolchains for `cargo +<toolchain>`, named without the default host suffix.
@refresh 1min --watch [rust-toolchain.toml rust-toolchain ~/.rustup/toolchains ~/.rustup/settings.toml]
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

# Target triples known to `rustc --print target-list`, annotated with `host` and `installed`.
@refresh once
export def cargo-target-triples []: nothing -> table<value: string, description: string> {
    let installed = quietly { ^rustup target list --installed } | lines
    let host = quietly { ^rustc -vV } | parse --regex '(?m)^host: (?<host>\S+)' | get -o 0.host | default ''
    quietly { ^rustc --print target-list }
    | lines
    | each {|t|
        let notes = [(if $t == $host { 'host' }) (if $t in $installed { 'installed' })] | compact
        {value: $t, description: ($notes | str join ', ')}
    }
}

# Unstable `-Z` flags supported by cargo (`cargo -Z help`, falling back to `+nightly`).
@refresh once
export def cargo-unstable-flags []: nothing -> table<value: string, description: string> {
    let help = quietly { ^cargo -Z help }
    let help = if ($help | is-empty) { quietly { ^cargo +nightly -Z help } } else { $help }
    $help | lines | parse --regex '^\s+-Z (?<value>\S+)\s+(?<description>.*)$'
}

# Registries configured in `~/.cargo/config.toml` and `./.cargo/config.toml`, plus `crates-io`.
@refresh --watch [.cargo/config.toml]
export def cargo-registries []: nothing -> table<value: string, description: string> {
    let home = $env.CARGO_HOME? | default ($nu.home-dir | path join .cargo)
    let configured = [($home | path join config.toml) ('.cargo' | path join config.toml)]
    | where { path exists }
    | each {|f|
        try {
            open $f
            | get -o registries
            | default {}
            | transpose value table
            | each {|r| {value: $r.value, description: ($r.table.index? | default $f)} }
        } catch { [] }
    }
    | flatten
    [{value: crates-io, description: 'Default registry (crates.io)'}] ++ $configured | uniq-by value
}

# rustc lints, lint groups, and clippy lint groups (for `cargo clippy -- -W <lint>`).
@refresh once
export def cargo-lints []: nothing -> table<value: string, description: string> {
    let help = quietly { ^rustc -W help } | lines
    let lints = $help
    | parse --regex '^\s+(?<value>[a-z0-9-]+)\s+(?<level>allow|warn|deny|forbid)\s+(?<description>.*)$'
    | each {|l| {value: ($l.value | str replace --all '-' '_'), description: $"($l.level) · ($l.description)"} }
    let groups = $help
    | skip until {|l| $l starts-with 'Lint groups' }
    | skip 4
    | parse --regex '^\s+(?<value>[a-z0-9-]+)\s+(?<description>.*)$'
    | each {|g| {value: ($g.value | str replace --all '-' '_'), description: $"group · ($g.description | str substring 0..80)"} }
    let clippy = [all pedantic nursery cargo restriction style complexity perf correctness suspicious]
    | each {|g| {value: $"clippy::($g)", description: 'clippy lint group'} }
    $clippy ++ $groups ++ $lints
}

# --- Value syntaxes -------------------------------------------------------------------------------

# `--features a,b` or `--features "a b"`: features of the selected workspace packages.
type cargo-feature-list = [
    feature: string@cargo-features.name ((',' | ' ') feature: string@cargo-features.name)*
]

# `--config KEY=VALUE|PATH`: a configuration key override or a path to a TOML config file.
type cargo-config-arg = [key: string@$CARGO_CONFIG_KEYS "=" value: string] | path

# `NAME[@VERSION]` crate specifier for `cargo add`, `cargo install`, `cargo info`, and `cargo yank`.
type cargo-crate-spec = [name: string ("@" version: string)?]

# Installed `NAME[@VERSION]` specifier for `cargo uninstall`.
type cargo-installed-spec = [name: string@cargo-installed.name ("@" version: string)?]

# Lockfile package ID specifier `NAME[@VERSION]` (`version` narrows to `name`'s locked versions).
type cargo-locked-pkgid = [name: string@cargo-locked-entries.name ("@" version: string@cargo-locked-entries.version)?]

# Duration value (`30d`, `12h`, `2w`, `1y`) for `cargo clean gc`.
type cargo-duration = [amount: int (unit: string@[s m h d w M y])?]

# Byte size value (`500MB`, `2GB`, `10GiB`) for `cargo clean gc`.
type cargo-byte-size = [amount: int (unit: string@[B KB MB GB KiB MiB GiB])?]

# Target filter for `cargo tree --target`: a target triple or `all`.
type cargo-tree-target = string@cargo-target-triples | string@[all]


# Arguments accepted by libtest / benchmark harnesses after `cargo test --` or `cargo bench --`.
type libtest-arg = (--nocapture
    | --no-capture
    | --show-output
    | --test-threads: int
    | --ignored
    | --include-ignored
    | --exact
    | --skip: string
    | --list
    | --quiet(-q)
    | --color: string@$COLORS
    | --format: string@[pretty terse json junit]
    | --logfile: path
    | --report-time
    | --ensure-time
    | --shuffle
    | --shuffle-seed: int
    | --test
    | --bench
    | --save-baseline: string
    | --baseline: string
    | filter: string)

# Lint and compiler options accepted after `cargo clippy --`.
type clippy-arg = (-W: string@cargo-lints
    | -A: string@cargo-lints
    | -D: string@cargo-lints
    | -F: string@cargo-lints
    | --warn: string@cargo-lints
    | --allow: string@cargo-lints
    | --deny: string@cargo-lints
    | --forbid: string@cargo-lints
    | --force-warn: string@cargo-lints
    | --cap-lints: string@[allow warn deny forbid]
    | --no-deps)

# Compiler flags accepted after `cargo rustc --`.
type rustc-codegen-spec = [opt: string@$RUSTC_CODEGEN_OPTS ("=" value: string)?]

type rustc-arg = (-C: rustc-codegen-spec
    | --codegen: rustc-codegen-spec
    | -W: string@cargo-lints
    | -A: string@cargo-lints
    | -D: string@cargo-lints
    | -F: string@cargo-lints
    | --warn: string@cargo-lints
    | --allow: string@cargo-lints
    | --deny: string@cargo-lints
    | --forbid: string@cargo-lints
    | --force-warn: string@cargo-lints
    | --cap-lints: string@[allow warn deny forbid]
    | --cfg: string
    | --check-cfg: string
    | --emit: list<string@[asm llvm-bc llvm-ir obj metadata link dep-info mir]>
    | --print: string@$RUSTC_PRINT_KINDS
    | --crate-type: list<string@$CRATE_TYPES>
    | --crate-name: string
    | --edition: string@$EDITIONS
    | --target: string@cargo-target-triples
    | -L: directory
    | -l: string
    | -g
    | -O
    | -o: path
    | --out-dir: directory
    | -Z: string
    | -v)

# Documentation generator flags accepted after `cargo rustdoc --`.
type rustdoc-arg = (--document-private-items
    | --document-hidden-items
    | --html-in-header: path
    | --html-before-content: path
    | --html-after-content: path
    | --markdown-before-content: path
    | --markdown-after-content: path
    | --markdown-css: path
    | --markdown-no-toc
    | --markdown-playground-url: string
    | --playground-url: string
    | --extend-css(-e): path
    | --default-theme: string@[light dark ayu]
    | --theme: path
    | --check-theme: path
    | --crate-version: string
    | --sort-modules-by-appearance
    | --show-type-layout
    | --show-coverage
    | --generate-link-to-definition
    | --html-no-source
    | --enable-index-page
    | --index-page: path
    | --cfg: string
    | --check-cfg: string
    | -C: rustc-codegen-spec
    | -W: string@cargo-lints
    | -A: string@cargo-lints
    | -D: string@cargo-lints
    | -F: string@cargo-lints
    | --cap-lints: string@[allow warn deny forbid]
    | -Z: string)

# Formatter flags accepted after `cargo fmt --`.
type rustfmt-arg = (--check
    | --emit: string@[files stdout coverage checkstyle json]
    | --backup
    | --config-path: path
    | --edition: string@$EDITIONS
    | --style-edition: string@$EDITIONS
    | --color: string@$COLORS
    | --print-config: (mode: string@[default minimal current], file: path)
    | --files-with-diff(-l)
    | --config: string
    | --unstable-features
    | --file-lines: string
    | --error-on-unformatted
    | --skip-children
    | --verbose(-v)
    | --quiet(-q)
    | --version(-V)
    | --help(-h)[=]: string@[config file-lines])

# --- Shared option groups -------------------------------------------------------------------------

# Global options
type cargo-global-flags = (
    --verbose(-v)*  # Use verbose output (-vv: very verbose / build.rs output)
    --quiet(-q)  # Do not print cargo log messages
    --color: string@$COLORS  # Control when colored output is used
    --config*: cargo-config-arg  # Override a configuration value (KEY=VALUE or TOML file path)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) cargo flag
    --help(-h)  # Print help
)

# Lockfile and network options
type cargo-lock-flags = (
    --frozen  # Equivalent to specifying both --locked and --offline
    --locked  # Assert that Cargo.lock will remain unchanged
    --offline  # Run without accessing the network
)

# Manifest options
type cargo-manifest-flags = (
    --manifest-path(-m): path  # Path to Cargo.toml
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    ...cargo-lock-flags
)

# Package selection
type cargo-package-flags = (
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Only this package
    --workspace(--all)                                      # All members of the workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude this package (with --workspace)
)

# Target selection
type cargo-target-flags = (
    --lib  # Only the library
    --bins  # All binaries
    --bin?*: string@cargo-workspace.name(kind: bin)  # Only this binary
    --examples  # All examples
    --example?*: string@cargo-workspace.name(kind: example)  # Only this example
    --tests  # All targets with `test = true`
    --test?*: string@cargo-workspace.name(kind: test)  # Only this integration test
    --benches  # All targets with `bench = true`
    --bench?*: string@cargo-workspace.name(kind: bench)  # Only this benchmark
    --all-targets  # All targets
)

# Feature selection
type cargo-feature-flags = (
    --features(-F)*: cargo-feature-list  # Space or comma separated list of features to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
)

# Compilation options
type cargo-compile-flags = (
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int  # Number of parallel jobs (default: number of CPUs)
    --timings  # Output a build timing report at the end of the build
    --message-format*: list<string@$MESSAGE_FORMATS>  # Diagnostic message output format
    --ignore-rust-version  # Ignore `rust-version` specification in packages
)

# --- cargo ----------------------------------------------------------------------------------------

# `cargo --version`, `--list`, and `--explain` stand alone.
@example "Install a package from <https://crates.io>" "cargo binstall <package>"
@example "Install a specific version of a package (latest by default)" "cargo binstall <package>@<version>"
@example "Install a package and disable confirmation prompts" "cargo binstall -y <package>"
@example "Create a Debian package from a project" "cargo deb"
@example "Write the `.deb` file to the specified file or directory" "cargo deb -o <path_to_file_or_directory>"
@example "Compile for the specified Rust target triple" "cargo deb --target <x86_64-unknown-linux-gnu>"
@example "Select which package to use in a Cargo workspace" "cargo deb -p <package_name>"
@example "Immediately install the created package" "cargo deb --install"
@example "Display the MSRVs of dependencies (as specified in their `Cargo.toml`)" "cargo msrv list"
@example "Find the MSRV of the project by trying to compile it with various toolchains" "cargo msrv find"
@example "Show the MSRV of the project as specified in `Cargo.toml`" "cargo msrv show"
@example "Set the MSRV in `Cargo.toml` to a given Rust version" "cargo msrv set <version>"
@example "Verify whether the MSRV is satisfiable by compiling the project using the specified version of Rust" "cargo msrv verify"
@example "Build the Rust project in the current directory using the nightly compiler (requires `rustup`)" "cargo +nightly b"
export extern cargo [
    +<toolchain>: string@cargo-toolchains  # Run with this rustup toolchain
    (
        --version(-V)  # Print version info and exit
        | --list  # List installed cargo commands
        | --explain: string  # Provide a detailed explanation of a rustc error code (e.g. E0382)
    )
    --verbose(-v)*  # With --version or --list: show extra build or path details
]

# Rust's package manager.
@at-most-one [--verbose --quiet]
export extern cargo [
    command?: string@cargo-external-subcommands  # External `cargo-*` subcommand on PATH or configured alias
    ...subcommand_arguments: string  # Arguments passed to the external subcommand
    +<toolchain>: string@cargo-toolchains  # Run with this rustup toolchain (+stable, +nightly, +1.85)
    -C: directory@cwd  # Change to DIRECTORY before doing anything (nightly-only)
    ...cargo-lock-flags
    ...cargo-global-flags
]

# --- cargo build, check, run, test, bench ---------------------------------------------------------

# Compile a local package and all of its dependencies.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
@example "Build artifacts in release mode, with optimizations" "cargo b -r"
@example "Require that `Cargo.lock` is up to date" "cargo b --locked"
@example "Build all packages in the workspace" "cargo b --workspace"
@example "Build a specific package" "cargo b -p <package>"
@example "Build only the specified binary" "cargo b --bin <name>"
@example "Build only the specified test target" "cargo b --test <test_name>"
@example "Build the project in release mode" "cargo build --release"
export extern "cargo build(b)" [
    ...cargo-package-flags
    ...cargo-target-flags
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Build optimized artifacts with the release profile
    --profile: string@cargo-profiles  # Build artifacts with the specified profile
    --target*: string@cargo-target-triples  # Build for the specified target tuple
    --artifact-dir: directory  # Copy final artifacts to this directory (unstable)
    --keep-going  # Do not abort the build as soon as there is an error
    --unit-graph  # Output build graph in JSON (unstable)
    --future-incompat-report  # Output a future-incompatibility report at the end of the build
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Check a local package and all of its dependencies for errors.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
@example "Check all tests" "cargo c --tests"
@example "Check the integration tests in `tests/integration_test1.rs`" "cargo c --test <integration_test1>"
@example "Check the current package with the features `feature1` and `feature2`" "cargo c -F <feature1_feature2>"
@example "Check the current package with default features disabled" "cargo c --no-default-features"
export extern "cargo check(c)" [
    ...cargo-package-flags
    ...cargo-target-flags
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Check artifacts with the release profile
    --profile: string@cargo-profiles  # Check artifacts with the specified profile
    --target*: string@cargo-target-triples  # Check for the specified target tuple
    --keep-going  # Do not abort the check as soon as there is an error
    --unit-graph  # Output build graph in JSON (unstable)
    --future-incompat-report  # Output a future-incompatibility report at the end of the check
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Run a binary or example of the local package.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--all-features --no-default-features]
@at-most-one [--bin --example]
@example "Run the specified binary" "cargo r --bin <name>"
@example "Run the specified example" "cargo r --example <name>"
@example "Activate a space or comma separated list of features" 'cargo r -F "<feature1> <feature2>"'
@example "Disable the default features" "cargo r --no-default-features"
@example "Activate all available features" "cargo r --all-features"
@example "Run with the given profile" "cargo r --profile <name>"
@example "Run the current project with arguments" "cargo run -- arg1 arg2"
@example "Run a specific binary from a project with multiple binaries" "cargo run --bin binary_name"
@example "Run a specific example" "cargo run --example example_name"
export extern "cargo run(r)" [
    --package(-p): string@cargo-workspace.name(kind: package)  # Package with the target to run
    --bin?: string@cargo-workspace.name(kind: bin)  # Name of the binary target to run
    --example?: string@cargo-workspace.name(kind: example)  # Name of the example target to run
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Build optimized artifacts with the release profile
    --profile: string@cargo-profiles  # Build artifacts with the specified profile
    --target*: string@cargo-target-triples  # Build for the specified target tuple
    --keep-going  # Do not abort the build as soon as there is an error
    --unit-graph  # Output build graph in JSON (unstable)
    ...cargo-manifest-flags
    ...cargo-global-flags
    --
    ...program_arguments: string  # Arguments passed to the binary or example
]

# Run the unit and integration tests of a local package, and build its examples.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets --doc]
@at-most-one [--all-features --no-default-features]
@example "Only run tests containing a specific string in their names" "cargo t <test_name>"
@example "Set the number of simultaneous running test cases" "cargo t -- --test-threads <count>"
@example "Test artifacts in release mode, with optimizations" "cargo t -r"
@example "Test all packages in the workspace" "cargo t --workspace"
@example "Run tests for a specific package" "cargo t -p <package>"
@example "Run tests without hiding output from test executions" "cargo t -- --nocapture"
@example "Run tests with verbose output" "cargo test -- --nocapture"
export extern "cargo test(t)" [
    testname?: string  # Only run tests containing this string in their names
    --no-run  # Compile, but do not run tests
    --no-fail-fast  # Run all tests regardless of failure
    --doc  # Test only this library's documentation
    ...cargo-package-flags
    ...cargo-target-flags
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Build artifacts with the release profile
    --profile: string@cargo-profiles  # Build artifacts with the specified profile
    --target*: string@cargo-target-triples  # Build for the specified target tuple
    --unit-graph  # Output build graph in JSON (unstable)
    --future-incompat-report  # Output a future-incompatibility report at the end of the build
    ...cargo-manifest-flags
    --verbose(-v)*  # Use verbose output (-vv: very verbose / build.rs output)
    --quiet(-q)  # Display one character per test instead of one line
    --color: string@$COLORS  # Control when colored output is used
    --config*: cargo-config-arg  # Override a configuration value (KEY=VALUE or TOML file path)
    -Z*: string@cargo-unstable-flags  # Unstable (nightly-only) cargo flag
    --help(-h)  # Print help
    --
    ...harness_options: libtest-arg  # Arguments passed to the test binary (libtest)
]

# Run the benchmarks of a local package.
@at-most-one [--verbose --quiet]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
@example "Don't stop when a benchmark fails" "cargo bench --no-fail-fast"
@example "Compile, but don't run benchmarks" "cargo bench --no-run"
@example "Benchmark the specified benchmark" "cargo bench --bench <benchmark>"
@example "Benchmark with the given profile (default: `bench`)" "cargo bench --profile <profile>"
@example "Benchmark all example targets" "cargo bench --examples"
@example "Benchmark all binary targets" "cargo bench --bins"
@example "Benchmark the package's library" "cargo bench --lib"
export extern "cargo bench" [
    benchname?: string  # Only run benchmarks containing this string in their names
    --no-run  # Compile, but do not run benchmarks
    --no-fail-fast  # Run all benchmarks regardless of failure
    ...cargo-package-flags
    ...cargo-target-flags
    ...cargo-feature-flags
    ...cargo-compile-flags
    --profile: string@cargo-profiles  # Build artifacts with the specified profile (default: bench)
    --target*: string@cargo-target-triples  # Build for the specified target tuple
    --unit-graph  # Output build graph in JSON (unstable)
    ...cargo-manifest-flags
    ...cargo-global-flags
    --
    ...harness_options: libtest-arg  # Arguments passed to the benchmark binary
]

# --- cargo doc, rustc, rustdoc, clean -------------------------------------------------------------

# Build a package's documentation.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--all-features --no-default-features]
@example "Do not build documentation for dependencies" "cargo d --no-deps"
@example "Build and open the documentation in a browser" "cargo d --open"
@example "Build and view the documentation of a particular package" "cargo d --open -p <package>"
export extern "cargo doc(d)" [
    --open  # Open the docs in a browser after building them
    --no-deps  # Do not build documentation for dependencies
    --document-private-items  # Document private items as well
    --output-format: string@$DOC_OUTPUT_FORMATS  # Documentation output format (unstable)
    ...cargo-package-flags
    --lib  # Document only this package's library
    --bins  # Document all binaries
    --bin?*: string@cargo-workspace.name(kind: bin)  # Document only the specified binary
    --examples  # Document all examples
    --example?*: string@cargo-workspace.name(kind: example)  # Document only the specified example
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Build artifacts with the release profile
    --profile: string@cargo-profiles  # Build artifacts with the specified profile
    --target*: string@cargo-target-triples  # Document for the specified target tuple
    --keep-going  # Do not abort the build as soon as there is an error
    --unit-graph  # Output build graph in JSON (unstable)
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Compile a package, passing extra options to the compiler.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--all-features --no-default-features]
@at-most-one [--lib --bin --example --test --bench]
@example "Build the package and pass options to `rustc`" "cargo rustc -- <rustc_options>"
@example "Build artifacts in release mode, with optimizations" "cargo rustc -r"
@example "Compile with architecture-specific optimizations for the current CPU" "cargo rustc -r -- -C target-cpu=native"
@example "Compile with speed optimizations" "cargo rustc -- -C opt-level=<1_2_3>"
@example "Compile with size optimizations (`z` also turns off loop vectorization)" "cargo rustc -- -C opt-level=<s_z>"
@example "Check if your package uses unsafe code" "cargo rustc --lib -- -D unsafe-code"
@example "Build a specific package" "cargo rustc -p <package>"
@example "Build only the specified binary" "cargo rustc --bin <name>"
export extern "cargo rustc" [
    --package(-p): string@cargo-workspace.name(kind: package)  # Package to compile
    ...cargo-target-flags
    --print: string@$RUSTC_PRINT_KINDS  # Output compiler information without compiling
    --crate-type*: list<string@$CRATE_TYPES>  # Comma-separated crate types for the compiler to emit
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Build optimized artifacts with the release profile
    --profile: string@cargo-profiles  # Build artifacts with the specified profile
    --target*: string@cargo-target-triples  # Target tuple to compile for
    --keep-going  # Do not abort the build as soon as there is an error
    --unit-graph  # Output build graph in JSON (unstable)
    --future-incompat-report  # Output a future-incompatibility report at the end of the build
    ...cargo-manifest-flags
    ...cargo-global-flags
    --
    ...rustc_flags: rustc-arg  # Extra flags passed to rustc for the target crate
]

# Build a package's documentation, passing extra options to rustdoc.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--all-features --no-default-features]
@example "Pass options to `rustdoc`" "cargo rustdoc -- <rustdoc_options>"
@example "Warn about a documentation lint" "cargo rustdoc -- -W rustdoc::<lint_name>"
@example "Ignore a documentation lint" "cargo rustdoc -- -A rustdoc::<lint_name>"
@example "Document the package's library" "cargo rustdoc --lib"
@example "Document the specified binary" "cargo rustdoc --bin <name>"
@example "Document the specified example" "cargo rustdoc --example <name>"
@example "Document the specified integration test" "cargo rustdoc --test <name>"
export extern "cargo rustdoc" [
    --open  # Open the docs in a browser after building them
    --output-format: string@$DOC_OUTPUT_FORMATS  # Documentation output format (unstable)
    --package(-p): string@cargo-workspace.name(kind: package)  # Package to document
    ...cargo-target-flags
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Build with the release profile
    --profile: string@cargo-profiles  # Build with the specified profile
    --target*: string@cargo-target-triples  # Document for the specified target tuple
    --keep-going  # Do not abort the build as soon as there is an error
    --unit-graph  # Output build graph in JSON (unstable)
    ...cargo-manifest-flags
    ...cargo-global-flags
    --
    ...rustdoc_flags: rustdoc-arg  # Extra flags passed directly to rustdoc
]

# Remove the artifacts cargo has generated.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@example "Remove documentation artifacts (the `target/doc` directory)" "cargo clean --doc"
@example "Remove release artifacts (the `target/release` directory)" "cargo clean -r"
@example "Remove artifacts in the directory of the given profile (in this case, `target/debug`)" "cargo clean --profile <dev>"
export extern "cargo clean" [
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Clean artifacts only for this package
    --workspace  # Clean artifacts of the workspace members
    --doc  # Clean only the documentation directory
    --release(-r)  # Clean only release artifacts
    --profile: string@cargo-profiles  # Clean only artifacts of the specified profile
    --target*: string@cargo-target-triples  # Clean output for the specified target tuple
    --target-dir: directory  # Directory for all generated artifacts
    --dry-run(-n)  # Display what would be deleted without deleting anything
    ...cargo-manifest-flags
    ...cargo-global-flags
]

@at-most-one [--verbose --quiet]
export extern "cargo clean gc" [
    --dry-run(-n)  # Display what would be deleted without deleting anything
    --max-src-age: cargo-duration  # Delete source cache files unused since DURATION (unstable)
    --max-crate-age: cargo-duration  # Delete crate `.crate` archives unused since DURATION (unstable)
    --max-index-age: cargo-duration  # Delete registry indexes unused since DURATION (unstable)
    --max-git-co-age: cargo-duration  # Delete git checkouts unused since DURATION (unstable)
    --max-git-db-age: cargo-duration  # Delete git bare clones unused since DURATION (unstable)
    --max-download-age: cargo-duration  # Delete downloaded cache data unused since DURATION (unstable)
    --max-src-size: cargo-byte-size  # Trim source cache below SIZE (unstable)
    --max-crate-size: cargo-byte-size  # Trim crate archive cache below SIZE (unstable)
    --max-git-size: cargo-byte-size  # Trim git dependency caches below SIZE (unstable)
    --max-download-size: cargo-byte-size  # Trim downloaded cache data below SIZE (unstable)
    ...cargo-lock-flags
    ...cargo-global-flags
]

# --- cargo new, init, add, remove, update, tree ---------------------------------------------------

# Create a new cargo package at a path.
@at-most-one [--verbose --quiet]
@at-most-one [--bin --lib]
@example "Create a new Rust project with a binary target" "cargo new <path_to_directory>"
@example "Create a new package/project" "cargo new hello_world --bin     # program"
@example "Create a new package/project" "cargo new hello_world --lib     # library"
export extern "cargo new" [
    path: directory  # Directory path where the new package will be created
    --bin  # Use a binary (`src/main.rs`) application template (default)
    --lib  # Use a library (`src/lib.rs`) template
    --edition: string@$EDITIONS  # Rust edition to set for the generated crate
    --name: string  # Package name (default: directory name)
    --vcs: string@$VCS  # Initialize a repository for this version control system
    --registry: string@cargo-registries  # Registry to configure `publish` for
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Create a new cargo package in an existing directory.
@at-most-one [--verbose --quiet]
@at-most-one [--bin --lib]
@example "Initialize a Rust project with a binary target in the specified directory" "cargo init <path_to_directory>"
@example "Initialize a Rust project with a library target in the current directory" "cargo init --lib"
@example "Initialize a version control system repository in the project directory (default: `git`)" "cargo init --vcs <git_hg_pijul_fossil_none>"
@example "Set the package name (default: directory name)" "cargo init --name <name>"
@example "Create a new binary or library Rust project in the specified directory (or the current working directory by default)" "cargo init --<bin_lib> <path_to_directory>"
export extern "cargo init" [
    path?: directory  # Directory to initialize the package in (default: .)
    --bin  # Use a binary (`src/main.rs`) application template (default)
    --lib  # Use a library (`src/lib.rs`) template
    --edition: string@$EDITIONS  # Rust edition to set for the generated crate
    --name: string  # Package name (default: directory name)
    --vcs: string@$VCS  # Initialize a repository for this version control system
    --registry: string@cargo-registries  # Registry to configure `publish` for
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Add dependencies to a Cargo.toml manifest.
@at-most-one [--verbose --quiet]
@at-most-one [--dev --build]
@at-most-one [--path --git --registry]
@at-most-one [--branch --tag --rev]
@example "Add the latest version of a dependency to the current project" "cargo add <dependency>"
@example "Add a specific version of a dependency" "cargo add <dependency>@<version>"
@example "Add a dependency and enable one or more specific features" "cargo add <dependency> -F <feature_1_feature_2>"
@example "Add an optional dependency, which then gets exposed as a feature of the crate" "cargo add <dependency> --optional"
@example "Add a local crate as a dependency" "cargo add --path <path_to_crate_directory>"
@example "Add a development or build dependency" "cargo add <dependency> --<dev_build>"
@example "Add a dependency with all default features disabled" "cargo add <dependency> --no-default-features"
@example "Add a new dependency to Cargo.toml" "cargo add package_name"
export extern "cargo add" [
    ...dep: cargo-crate-spec  # Dependencies to add (`NAME` or `NAME@VERSION`)
    --[no-]default-features  # Enable or disable the dependency's default features
    --features(-F)*: list<string>  # Space or comma separated features of the dependency to activate
    --[no-]optional  # Mark the dependency as optional (or required)
    --[no-]public  # Mark the dependency as public or private (unstable)
    --rename: string  # Rename the dependency in Cargo.toml
    --dry-run(-n)  # Do not actually write the manifest
    --package(-p): string@cargo-workspace.name(kind: package)  # Workspace package to modify
    --path: directory  # Filesystem path to local crate to add
    --base: string  # Path base to use when adding a local crate (unstable)
    --git: string  # Git repository URL to download the crate from
    --branch: string  # Git branch to download the crate from (requires --git)
    --tag: string  # Git tag to download the crate from (requires --git)
    --rev: string  # Git revision to download the crate from (requires --git)
    --registry: string@cargo-registries  # Package registry for this dependency
    --dev  # Add as a development dependency
    --build  # Add as a build-script dependency
    --target: string@cargo-target-triples  # Add as a dependency for the given target platform
    --ignore-rust-version  # Ignore `rust-version` specification in packages
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Remove dependencies from a Cargo.toml manifest.
@at-most-one [--verbose --quiet]
@at-most-one [--dev --build]
@example "Remove a dependency from the current project" "cargo remove <dependency>"
@example "Remove a development or build dependency" "cargo remove --<dev_build> <dependency>"
@example "Remove a dependency of the given target platform" "cargo remove --target <target> <dependency>"
@example "Remove a dependency from Cargo.toml" "cargo remove package_name"
export extern "cargo remove(rm)" [
    ...dependency: string@cargo-workspace.name(kind: dependency)  # Dependencies to remove
    --dev  # Remove from dev-dependencies
    --build  # Remove from build-dependencies
    --target: string@cargo-target-triples  # Remove from target-dependencies
    --package(-p): string@cargo-workspace.name(kind: package)  # Workspace package to remove from
    --dry-run(-n)  # Do not actually write the manifest
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Update dependencies as recorded in the lockfile.
@at-most-one [--verbose --quiet]
@at-most-one [--recursive --precise]
@example "Simulate an update, displaying what would be updated without writing the lockfile" "cargo update -n"
@example "Update only the specified dependencies" "cargo update --package <dependency1> --package <dependency2> --package <dependency3>"
@example "Set a specific dependency to a specific version" "cargo update --package <dependency> --precise <1_2_3>"
@example "Update dependencies listed in Cargo.lock" "cargo update -p rand    # updates just “rand” crate"
export extern "cargo update" [
    ...spec: cargo-locked-pkgid  # Packages in Cargo.lock to update (`NAME` or `NAME@VERSION`)
    --package(-p)*: cargo-locked-pkgid  # Package to update (deprecated: prefer positional SPEC)
    --recursive  # Force updating all dependencies of SPEC as well
    --precise: string  # Update SPEC to exactly this version or git revision
    --workspace(-w)  # Only update workspace member packages
    --dry-run(-n)  # Show updates without writing Cargo.lock
    --ignore-rust-version  # Ignore `rust-version` specification in packages
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Display a tree of the dependency graph.
@at-most-one [--verbose --quiet]
@at-most-one [--all-features --no-default-features]
@at-most-one [--workspace --package]
@example "Only show dependencies up to the specified depth (e.g. when `n` is 1, display only direct dependencies)" "cargo tree --depth <n>"
@example "Do not display the given package (and its dependencies) in the tree" "cargo tree --prune <package_spec>"
@example "Show all occurrences of repeated dependencies" "cargo tree --no-dedupe"
@example "Only show normal/build/development dependencies" "cargo tree -e <normal_build_dev>"
export extern "cargo tree" [
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Package to use as the root of the tree
    --workspace  # Display the dependency tree for all packages in the workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Exclude specific workspace members
    --invert(-i)*: cargo-locked-pkgid  # Invert the tree direction and focus on the given package
    --prune*: cargo-locked-pkgid  # Prune the given package from the display of the dependency tree
    --edges(-e)*: list<string@[all normal build dev features public no-normal no-build no-dev no-proc-macro]>  # Dependency kinds to display
    --depth: int  # Maximum display depth of the dependency tree
    --prefix: string@[depth indent none]  # Line prefix style (default: indent)
    --no-dedupe  # Do not de-duplicate repeated shared dependencies
    --duplicates(-d)  # Show only dependencies present in multiple versions
    --charset: string@[utf8 ascii]  # Character set used to draw tree branches
    --format(-f): string  # Format pattern for each package ({p} {l} {r} {f} {lib})
    --target*: cargo-tree-target  # Filter dependencies matching target tuple (or `all`)
    ...cargo-feature-flags
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# --- cargo fix, clippy, fmt -----------------------------------------------------------------------

# Automatically fix lint warnings reported by rustc.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
@example "Fix code even if it already has compiler errors" "cargo fix --broken-code"
@example "Fix code even if the working directory has changes" "cargo fix --allow-dirty"
@example "Migrate a package to the next Rust edition" "cargo fix --edition"
@example "Fix the package's library" "cargo fix --lib"
@example "Fix the specified integration test" "cargo fix --test <name>"
@example "Fix all members in the workspace" "cargo fix --workspace"
export extern "cargo fix" [
    --broken-code  # Fix code even if it already has compiler errors
    --edition  # Fix in preparation for the next Rust edition
    --edition-idioms  # Fix warnings to migrate to the idioms of an edition
    --allow-dirty  # Fix code even if the working directory is dirty
    --allow-staged  # Fix code even if the working directory has staged changes
    --allow-no-vcs  # Fix code even if no VCS was detected
    ...cargo-package-flags
    ...cargo-target-flags
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Fix artifacts in release mode
    --profile: string@cargo-profiles  # Build artifacts with the specified profile
    --target*: string@cargo-target-triples  # Fix for the specified target tuple
    --keep-going  # Do not abort as soon as there is an error
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Check a package for common mistakes with clippy.
@at-most-one [--verbose --quiet]
@at-most-one [--release --profile]
@at-most-one [--workspace --package]
@at-most-one [--lib --all-targets]
@at-most-one [--all-features --no-default-features]
@example "Require that `Cargo.lock` is up to date" "cargo clippy --locked"
@example "Run checks on all packages in the workspace" "cargo clippy --workspace"
@example "Run checks for a package" "cargo clippy --package <package>"
@example "Run checks for a lint group (see <https://rust-lang.github.io/rust-clippy/stable/index.html#?groups=cargo,complexity,correctness,deprecated,nursery,pedantic,perf,restriction,style,suspicious>)" "cargo clippy -- -W clippy::<lint_group>"
@example "Treat warnings as errors" "cargo clippy -- -D warnings"
@example "Run checks and ignore warnings" "cargo clippy -- -A warnings"
@example "Apply Clippy suggestions automatically" "cargo clippy --fix"
export extern "cargo clippy" [
    --fix  # Automatically apply lint suggestions (implies --no-deps and --all-targets)
    --no-deps  # Run Clippy only on the given crates without linting dependencies
    --allow-dirty  # With --fix: apply fixes even if the working directory is dirty
    --allow-staged  # With --fix: apply fixes even if the working directory has staged changes
    --allow-no-vcs  # With --fix: apply fixes even if no VCS was detected
    --explain: string@cargo-lints  # Print documentation for a Clippy lint
    ...cargo-package-flags
    ...cargo-target-flags
    ...cargo-feature-flags
    ...cargo-compile-flags
    --release(-r)  # Lint with the release profile
    --profile: string@cargo-profiles  # Lint with the specified profile
    --target*: string@cargo-target-triples  # Lint for the specified target tuple
    --keep-going  # Lint as many crates in the dependency graph as possible
    --future-incompat-report  # Output a future-incompatibility report at the end of the run
    ...cargo-manifest-flags
    --version(-V)  # Print Clippy's version and exit
    ...cargo-global-flags
    --
    ...lint_levels: clippy-arg  # Lint flags forwarded to clippy-driver (-W/-A/-D/-F LINT)
]

# Format the bin and lib files of the current crate with rustfmt.
@at-most-one [--verbose --quiet]
@example "Check for formatting errors without writing to the files" "cargo fmt --check"
@example "Pass arguments to each `rustfmt` call" "cargo fmt -- <rustfmt_args>"
export extern "cargo fmt" [
    --all  # Format all workspace packages and their local path dependencies
    --check  # Run rustfmt in check mode (exit 1 with a diff if formatting is needed)
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Specify package(s) to format
    --manifest-path: path  # Specify path to Cargo.toml
    --message-format: string@[short human]  # The output format of messages
    --verbose(-v)  # Use verbose output
    --quiet(-q)  # Print no output to stdout
    --version  # Print rustfmt version and exit
    --help(-h)  # Print help
    --
    ...rustfmt_options: rustfmt-arg  # Options passed directly to rustfmt
]

# --- cargo config & cargo report ------------------------------------------------------------------

# Inspect configuration values.
@at-most-one [--verbose --quiet]
export extern "cargo config" [
    ...cargo-lock-flags
    ...cargo-global-flags
]

@at-most-one [--verbose --quiet]
export extern "cargo config get" [
    key?: string@$CARGO_CONFIG_KEYS  # Config key to display (omit to print all merged config)
    --format: string@[toml json json-value]  # Display format (default: toml)
    --show-origin  # Display where each configuration value was defined
    --merged: string@[yes no]  # Whether to merge config values across hierarchy (default: yes)
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Generate and display reports.
@at-most-one [--verbose --quiet]
export extern "cargo report" [
    ...cargo-lock-flags
    ...cargo-global-flags
]

@at-most-one [--verbose --quiet]
@example "Display a report with the specified Cargo-generated ID" "cargo report future-incompatibilities --id <report_id>"
@example "Display a report for the specified package" "cargo report future-incompatibilities -p <package>"
export extern "cargo report future-incompatibilities(future-incompat)" [
    --id: string  # Identifier of the report generated by a previous Cargo run
    --package(-p): cargo-locked-pkgid  # Package to display a future-incompat report for
    ...cargo-lock-flags
    ...cargo-global-flags
]

@at-most-one [--verbose --quiet]
export extern "cargo report timings" [
    --open  # Open the timing report in a browser
    --id: string  # Session ID to report on
    ...cargo-manifest-flags
    ...cargo-global-flags
]

@at-most-one [--verbose --quiet]
export extern "cargo report sessions" [
    --limit: int  # Maximum number of recent sessions to display (default: 10)
    ...cargo-manifest-flags
    ...cargo-global-flags
]

@at-most-one [--verbose --quiet]
export extern "cargo report rebuilds" [
    --id: string  # Session ID to report rebuild reasons for
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# --- cargo fetch, lockfile, metadata, inspection, vendor ------------------------------------------

# Fetch the dependencies of a package from the network.
@at-most-one [--verbose --quiet]
@example "Fetch dependencies for the specified target" "cargo fetch --target <target_triple>"
export extern "cargo fetch" [
    --target*: string@cargo-target-triples  # Fetch dependencies for the specified target tuple
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Generate the lockfile of a package.
@at-most-one [--verbose --quiet]
export extern "cargo generate-lockfile" [
    --ignore-rust-version  # Ignore `rust-version` specification in packages
    --publish-time: string  # Latest publish timestamp allowed for registry packages (YYYY-MM-DDThh:mm:ssZ, unstable)
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Print the location of a Cargo.toml as JSON.
@at-most-one [--verbose --quiet]
@example "Display the project path in the specified format" "cargo locate-project --message-format <plain_json>"
@example "Display the `Cargo.toml` manifest located at the root of the workspace as opposed to the current workspace member" "cargo locate-project --workspace"
@example "Display the `Cargo.toml` manifest of a specific directory" "cargo locate-project --manifest-path <path_to_Cargo_toml>"
export extern "cargo locate-project" [
    --workspace  # Locate Cargo.toml of the workspace root instead of the current package
    --message-format: string@[json plain]  # Output representation format
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Print a fully qualified package specification.
@at-most-one [--verbose --quiet]
@example "Print the fully qualified package specification for the specified package" "cargo pkgid <partial_pkgspec>"
export extern "cargo pkgid" [
    spec?: cargo-locked-pkgid  # Package specification to print the fully qualified ID for
    --package(-p): string@cargo-workspace.name(kind: package)  # Workspace package context
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Print the resolved dependencies of a package as JSON.
@at-most-one [--verbose --quiet]
@at-most-one [--all-features --no-default-features]
@example "Print only the workspace members and do not fetch dependencies" "cargo metadata --no-deps"
@example "Print metadata in a specific format based on the specified version" "cargo metadata --format-version <version>"
@example "Print metadata with the `resolve` field including dependencies only for the given target triple (Note: The `packages` array will still include the dependencies for all targets)" "cargo metadata --filter-platform <target_triple>"
export extern "cargo metadata" [
    --no-deps  # Output information only about workspace members without resolving dependencies
    --format-version: string@[1]  # Output format schema version (1)
    --filter-platform*: string@cargo-target-triples  # Only include resolved dependencies matching target tuple
    ...cargo-feature-flags
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Print a Cargo.toml manifest as JSON (deprecated).
@at-most-one [--verbose --quiet]
export extern "cargo read-manifest" [
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Check that a crate manifest is correct (deprecated).
@at-most-one [--verbose --quiet]
@example "Check the correctness of the specified manifest file" "cargo verify-project --manifest-path <path_to_Cargo_toml>"
export extern "cargo verify-project" [
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Vendor all dependencies of a project locally.
@at-most-one [--verbose --quiet]
@example "Vendor dependencies and configure `cargo` to use the vendored sources in the current project" "cargo vendor <path_to_directory> >.cargo/config.toml"
export extern "cargo vendor" [
    path?: directory  # Directory to vendor crates into (default: vendor)
    --no-delete  # Do not delete older crates in the vendor directory
    --sync(-s)*: path  # Additional Cargo.toml manifests to sync and vendor
    --respect-source-config  # Respect `[source]` configuration in `.cargo/config.toml`
    --versioned-dirs  # Always include version numbers in vendored subdirectory names
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# --- cargo package, publish, install, uninstall, registry -----------------------------------------

# Assemble the local package into a distributable tarball.
@at-most-one [--verbose --quiet]
@at-most-one [--all-features --no-default-features]
@at-most-one [--workspace --package]
@at-most-one [--index --registry]
@example "Display what files would be included in the tarball without actually creating it" "cargo package -l"
export extern "cargo package" [
    --list(-l)  # Print files included in a package without making a tarball
    --no-verify  # Do not verify the contents by building them
    --no-metadata  # Ignore warnings about a lack of human-usable metadata
    --allow-dirty  # Allow dirty working directories to be packaged
    --exclude-lockfile  # Do not include Cargo.lock when packaging
    --index: string  # Registry index URL to prepare the package for
    --registry: string@cargo-registries  # Registry to prepare the package for
    --message-format: string@[human json]  # Output format for --list (requires --list, unstable)
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Package(s) to assemble
    --workspace  # Assemble all packages in the workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Do not assemble specified packages
    ...cargo-feature-flags
    --target*: string@cargo-target-triples  # Build for the specified target tuple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int  # Number of parallel jobs (default: number of CPUs)
    --keep-going  # Do not abort the build as soon as there is an error
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Upload a package to the registry.
@at-most-one [--verbose --quiet]
@at-most-one [--all-features --no-default-features]
@at-most-one [--workspace --package]
@at-most-one [--index --registry]
@example "Simulate publishing, performing checks, and creating a `.crate` file without uploading it (equivalent of `cargo package`)" "cargo publish -n"
@example "Use the specified registry (registry names can be defined in the configuration - the default is <https://crates.io>)" "cargo publish --registry <name>"
export extern "cargo publish" [
    --dry-run(-n)  # Perform all checks without uploading
    --no-verify  # Do not verify the contents by building them
    --allow-dirty  # Allow dirty working directories to be packaged and published
    --index: string  # Registry index URL to upload the package to
    --registry: string@cargo-registries  # Registry to upload the package to
    --package(-p)*: string@cargo-workspace.name(kind: package)  # Package(s) to publish
    --workspace  # Publish all packages in the workspace
    --exclude*: string@cargo-workspace.name(kind: package)  # Do not publish specified packages
    ...cargo-feature-flags
    --target*: string@cargo-target-triples  # Build for the specified target tuple
    --target-dir: directory  # Directory for all generated artifacts
    --jobs(-j): int  # Number of parallel jobs (default: number of CPUs)
    --keep-going  # Do not abort the build as soon as there is an error
    ...cargo-manifest-flags
    ...cargo-global-flags
]

# Install a Rust binary.
@at-most-one [--verbose --quiet]
@at-most-one [--all-features --no-default-features]
@at-most-one [--path --git --registry --index]
@at-most-one [--branch --tag --rev]
@at-most-one [--debug --profile]
@example "Install a package from <https://crates.io> (the version is optional - latest by default)" "cargo install <package>@<version>"
@example "Install a package from the specified Git repository" "cargo install --git <repo_url>"
@example "Build from the specified branch/tag/commit when installing from a Git repository" "cargo install --git <repo_url> --<branch_tag_rev> <branch_name_tag_commit_hash>"
@example "Install a package from a local directory" "cargo install --path <path_to_package>"
@example "Install a binary crate" "cargo install <crate_name>"
@example "Install a binary package" "cargo install package_name"
export extern "cargo install" [
    ...crate: cargo-crate-spec  # Crate(s) to install (`CRATE` or `CRATE@VERSION`)
    --version: string  # Specify a version requirement to install (requires CRATE)
    --git: string  # Git URL to install the specified crate from
    --branch: string  # Git branch to use when installing from git (requires --git)
    --tag: string  # Git tag to use when installing from git (requires --git)
    --rev: string  # Specific git commit to use when installing from git (requires --git)
    --path: directory  # Filesystem path to local crate to install from
    --root: directory  # Directory to install packages into
    --registry: string@cargo-registries  # Registry to install from (requires CRATE)
    --index: string  # Registry index URL to install from (requires CRATE)
    --list  # List all installed packages and their versions
    --force(-f)  # Force overwriting existing crates or binaries
    --dry-run(-n)  # Perform all checks without installing (unstable)
    --no-track  # Do not save installation tracking metadata
    --bin?*: string  # Install only the specified binary
    --bins  # Install all binaries
    --example?*: string  # Install only the specified example
    --examples  # Install all examples
    --features(-F)*: list<string>  # Space or comma separated features of the crate to activate
    --all-features  # Activate all available features
    --no-default-features  # Do not activate the `default` feature
    --target*: string@cargo-target-triples  # Build for the specified target tuple
    --target-dir: directory  # Directory for all generated artifacts
    --debug  # Build in debug mode (dev profile) instead of release mode
    --profile: string@$BUILTIN_PROFILES  # Install artifacts with the specified profile
    --jobs(-j): int  # Number of parallel jobs (default: number of CPUs)
    --keep-going  # Do not abort the build as soon as there is an error
    --timings  # Output a build timing report at the end of the build
    --message-format*: list<string@$MESSAGE_FORMATS>  # Diagnostic message output format
    --ignore-rust-version  # Ignore `rust-version` specification in packages
    --lockfile-path: path  # Path to Cargo.lock (unstable)
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Remove a Rust binary.
@at-most-one [--verbose --quiet]
@example "Remove an installed binary" "cargo uninstall <package_spec>"
@example "Uninstall a binary package" "cargo uninstall package_name"
export extern "cargo uninstall" [
    ...spec: cargo-installed-spec  # Installed package(s) to remove
    --package(-p)*: cargo-installed-spec  # Installed package to uninstall
    --bin*: string  # Only uninstall the binary NAME
    --root: directory  # Directory to uninstall packages from
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Search packages in the registry (crates.io by default).
@at-most-one [--verbose --quiet]
@at-most-one [--index --registry]
@example "Search for packages" "cargo search <query>"
@example "Show `n` results (default: 10, max: 100)" "cargo search --limit <n> <query>"
@example "Search for crates" "cargo search <search_string>"
@example "Search for a package in the registry" "cargo search keyword"
export extern "cargo search" [
    ...query: string  # Search terms to query the registry for
    --limit: int  # Limit the number of results (default: 10, max: 100)
    --index: string  # Registry index URL to search packages in
    --registry: string@cargo-registries  # Registry to search packages in
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Display information about a package.
@at-most-one [--verbose --quiet]
@at-most-one [--index --registry]
@example "Display information about a package on <https://crates.io>" "cargo info <package>"
@example "Display information about a specific version of a package" "cargo info <package>@<version>"
@example "Display additional information about a package" "cargo info -v <package>"
export extern "cargo info" [
    spec: cargo-crate-spec  # Package to inspect (`NAME` or `NAME@VERSION`)
    --registry: string@cargo-registries  # Registry to search packages in
    --index: string  # Registry index URL to search packages in
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Remove a pushed crate from the index.
@at-most-one [--verbose --quiet]
@at-most-one [--index --registry]
@example "Yank the specified version of a crate" "cargo yank <crate>@<version>"
@example "Undo a yank (i.e. allow downloading it again)" "cargo yank --undo <crate>@<version>"
@example "Use the specified registry (registry names can be defined in the configuration - the default is <https://crates.io>)" "cargo yank --registry <name> <crate>@<version>"
export extern "cargo yank" [
    crate?: cargo-crate-spec  # Crate to yank or un-yank (`NAME` or `NAME@VERSION`)
    --version: string  # Version to yank or un-yank
    --undo  # Undo a yank, putting a version back into the index
    --index: string  # Registry index URL to yank from
    --registry: string@cargo-registries  # Registry to yank from
    --token: string  # API token to use when authenticating
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Manage the owners of a crate on the registry.
@at-most-one [--verbose --quiet]
@at-most-one [--index --registry]
@example "Invite the given user or team as an owner" "cargo owner -a <username_github_org_name_team_name> <crate>"
@example "Remove the given user or team as an owner" "cargo owner -r <username_github_org_name_team_name> <crate>"
@example "List owners of a crate" "cargo owner -l <crate>"
@example "Use the specified registry (registry names can be defined in the configuration - the default is <https://crates.io>)" "cargo owner --registry <name>"
export extern "cargo owner" [
    crate?: string  # Crate whose owners to manage
    --add(-a)*: string  # Name of a user or team to invite as an owner
    --remove(-r)*: string  # Name of a user or team to remove as an owner
    --list(-l)  # List owners of a crate
    --index: string  # Registry index URL to modify owners for
    --registry: string@cargo-registries  # Registry to modify owners for
    --token: string  # API token to use when authenticating
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Log in to a registry.
@at-most-one [--verbose --quiet]
@example "Use the specified registry (registry names can be defined in the configuration - the default is <https://crates.io>)" "cargo login --registry <name>"
export extern "cargo login" [
    token?: string  # API token (prefer stdin rather than passing on command line)
    --registry: string@cargo-registries  # Registry to log in to
    ...cargo-lock-flags
    ...cargo-global-flags
    --
    ...provider_arguments: string  # Additional arguments for the credential provider
]

# Remove an API token of a registry locally.
@at-most-one [--verbose --quiet]
@example "Use the specified registry (registry names can be defined in the configuration - the default is <https://crates.io>)" "cargo logout --registry <name>"
export extern "cargo logout" [
    --registry: string@cargo-registries  # Registry to remove the local API token from
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Show version information.
@at-most-one [--verbose --quiet]
@example "Display additional build information" "cargo version -v"
export extern "cargo version" [
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Display help for a cargo command.
@at-most-one [--verbose --quiet]
@example "Display help for a subcommand" "cargo help <subcommand>"
export extern "cargo help" [
    command?: string@cargo-subcommands  # Subcommand to display help or man page for
    ...cargo-lock-flags
    ...cargo-global-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
