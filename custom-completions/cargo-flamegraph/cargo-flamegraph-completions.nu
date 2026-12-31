# Completions for cargo-flamegraph and the standalone `flamegraph` (crate `flamegraph`), in the
# completion language.
# Load with `use cargo-flamegraph-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_FLAMEGRAPH_UNIT_KINDS = {
    bin: "The unit test or bench target is a binary"
    lib: "The unit test or bench target is the library"
}

const CARGO_FLAMEGRAPH_PALETTES = {
    hot: "Red, orange and yellow (default)"
    mem: "Greens and blues, for memory"
    io: "Blues, for I/O"
    wakeup: "Aqua on blue, for wakeups"
    rust: "Rust std, crate and kernel frames in their own colours"
    java: "JVM frames in their own colours"
    js: "JavaScript frames in their own colours"
    perl: "Perl frames in their own colours"
    python: "Python frames in their own colours"
    red: "Shades of red"
    green: "Shades of green"
    blue: "Shades of blue"
    aqua: "Shades of aqua"
    yellow: "Shades of yellow"
    purple: "Shades of purple"
    orange: "Shades of orange"
}

const CARGO_FLAMEGRAPH_SHELLS = {
    bash: "Bash"
    elvish: "Elvish"
    fish: "fish"
    powershell: "PowerShell"
    zsh: "Zsh"
}

const CARGO_FLAMEGRAPH_CARGO_PROFILES = {
    release: "Optimized (default)"
    bench: "Benchmark profile"
    dev: "Unoptimized debug profile"
    test: "Test profile"
}

# Run an external command quietly and return its stdout when it succeeds.
def cargo-flamegraph-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The workspace root above `--manifest-path` or the working directory.
def cargo-flamegraph-root [manifest_path?: string]: nothing -> string {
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

# Workspace packages, targets and features, from `cargo metadata --no-deps --offline`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-flamegraph-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-flamegraph-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
    } catch { {} }
    $meta.packages? | default [] | each {|p|
        let pkg_row = [{name: $p.name, kind: "package", package: $p.name, description: $"v($p.version)"}]
        let target_rows = $p.targets? | default [] | each {|t|
            let raw = $t.kind? | default ["lib"] | first
            let kind = if $raw in ["bin" "example" "test" "bench"] { $raw } else { "lib" }
            let unit_rows = if $kind in ["bin" "lib"] {
                [{name: $t.name, kind: "unit", package: $p.name, description: $"($kind) target in ($p.name)"}]
            } else { [] }
            [{name: $t.name, kind: $kind, package: $p.name, description: $"($kind) in ($p.name)"}] ++ $unit_rows
        } | flatten
        let feat_rows = $p.features? | default {} | transpose name deps | each {|f|
            {name: $f.name, kind: "feature", package: $p.name, description: $"feature of ($p.name)"}
        }
        $pkg_row ++ $target_rows ++ $feat_rows
    } | flatten
}

# The profiles of Cargo.toml, and cargo's own.
@refresh --watch [Cargo.toml]
def cargo-flamegraph-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifest = (cargo-flamegraph-root $manifest_path) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_FLAMEGRAPH_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Target triples: installed and available from rustup, or rustc's list.
@refresh 5min
def cargo-flamegraph-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-flamegraph-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-flamegraph-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# Profiling and rendering options of `cargo flamegraph` and `flamegraph`
type cargo-flamegraph-render-flags = (
    --output(-o): path  # Write the SVG here (default: flamegraph.svg)
    --open  # Open the SVG when done
    --root?: string  # Run as root through sudo, with these sudo flags
    --freq(-F): int  # Sampling frequency in Hz (default: 997)
    --cmd(-c): string  # Your own perf, dtrace or xctrace command
    --ignore-status  # Ignore the profiler's exit code
    --no-inline  # Don't resolve inlined frames (faster `perf script`)
    --post-process: string@(script sh)  # Filter the folded stacks through this command
    --title: string  # Title of the SVG
    --subtitle: string  # Subtitle of the SVG
    --notes: string  # Notes embedded in the SVG
    --palette: string@$CARGO_FLAMEGRAPH_PALETTES  # Colour palette
    --deterministic  # Give each function the same colour on every run
    --inverted(-i)  # Draw the graph upside down (icicle graph)
    --reverse  # Reverse the stacks
    --flamechart  # Order by time and don't merge stacks (flame chart)
    --min-width: number  # Leave out frames narrower than this many pixels (default: 0.01)
    --image-width: int  # Width of the SVG in pixels
    --skip-after*: string  # Cut the stacks below this function
    --verbose(-v)  # Print what is run
    --help(-h)  # Print help
)

# --- cargo flamegraph -----------------------------------------------------------------------------

# Print help or the version.
export extern "cargo flamegraph" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Profile a target of the package and draw a flamegraph of it.
@at-most-one [--bin --example --test --unit-test --unit-bench --bench]
@at-most-one [--dev --profile]
@at-most-one [--freq --cmd]
@at-most-one [--flamechart --reverse]
export extern "cargo flamegraph" [
    --package(-p): string@cargo-flamegraph-workspace.name(kind: package)  # Package of the target
    --bin(-b): string@cargo-flamegraph-workspace.name(kind: bin)  # Binary to profile
    --example: string@cargo-flamegraph-workspace.name(kind: example)  # Example to profile
    --test: string@cargo-flamegraph-workspace.name(kind: test)  # Integration test to profile
    --bench: string@cargo-flamegraph-workspace.name(kind: bench)  # Benchmark to profile
    --unit-test?: string@cargo-flamegraph-workspace.name(kind: unit)  # Unit tests of this target (or the only one)
    --unit-bench?: string@cargo-flamegraph-workspace.name(kind: unit)  # Unit benchmarks of this target (or the only one)
    --unit-test-kind: string@$CARGO_FLAMEGRAPH_UNIT_KINDS  # Whether the unit target is the binary or the library
    --target: string@cargo-flamegraph-targets  # Build for this target triple
    --dev  # Build with the dev profile instead of release
    --release(-r)  # Does nothing; release is the default
    --profile: string@cargo-flamegraph-profiles  # Build with this profile
    --manifest-path: path  # Path to Cargo.toml
    --features(-f): list<string@cargo-flamegraph-workspace.name(kind: feature)>  # Features to enable
    --no-default-features  # Don't enable the default feature
    ...cargo-flamegraph-render-flags
    --
    ...args: string  # Arguments of the profiled program
]

# --- flamegraph -----------------------------------------------------------------------------------

# Print help, the version, or completions.
export extern flamegraph [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
        | --completions: string@$CARGO_FLAMEGRAPH_SHELLS  # Print the completion script of a shell
    )
]

# Profile a command, a running process or a perf.data file, and draw a flamegraph.
@at-most-one [--pid --perfdata]
@at-most-one [--freq --cmd]
@at-most-one [--flamechart --reverse]
export extern flamegraph [
    --pid(-p): int@processes  # Profile this running process
    --perfdata: path  # Draw an existing perf.data file
    ...cargo-flamegraph-render-flags
    --
    ...command: string@command  # Command to profile, with its arguments
]
