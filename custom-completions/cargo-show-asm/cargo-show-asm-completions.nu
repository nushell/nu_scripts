# Completions for cargo-show-asm (`cargo asm`), which shows the assembly, LLVM IR or MIR of a
# function, in the completion language.
# Load with `use cargo-show-asm-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_SHOW_ASM_CARGO_PROFILES = {
    release: "Optimized (default)"
    dev: "Unoptimized debug profile"
    bench: "Benchmark profile"
    test: "Test profile"
}

# Run an external command quietly and return its stdout when it succeeds.
def cargo-show-asm-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The workspace root above `--manifest-path` or the working directory.
def cargo-show-asm-root [manifest_path?: string]: nothing -> string {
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

# Workspace packages, their dependencies, targets and features, from `cargo metadata --no-deps --offline`.
@refresh --watch [Cargo.toml Cargo.lock]
def cargo-show-asm-workspace [--manifest-path: string]: nothing -> table<name: string, kind: string, package: string, description: string> {
    let mflag = if ($manifest_path | is-empty) { [] } else { [--manifest-path $manifest_path] }
    let meta = try {
        cargo-show-asm-quiet { ^cargo metadata --format-version 1 --no-deps --offline --color never ...$mflag } | from json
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
            {name: $d.name, kind: "package", package: $d.name, description: $"dependency of ($p.name) (($d.req? | default '*'))"}
        }
        $pkg_row ++ $target_rows ++ $feat_rows ++ $dep_rows
    } | flatten | uniq-by name kind package
}

# The profiles of Cargo.toml, and cargo's own.
@refresh --watch [Cargo.toml]
def cargo-show-asm-profiles [--manifest-path: string]: nothing -> table<value: string, description: string> {
    let manifest = (cargo-show-asm-root $manifest_path) | path join Cargo.toml
    let custom = if ($manifest | path exists) {
        try {
            open $manifest | get -o profile | default {} | transpose value cfg | each {|p|
                {value: $p.value, description: $"[profile.($p.value)] in Cargo.toml"}
            }
        } catch { [] }
    } else { [] }
    let builtins = $CARGO_SHOW_ASM_CARGO_PROFILES | transpose value description
    $custom ++ ($builtins | where value not-in ($custom | get -o value | default []))
}

# Target triples: installed and available from rustup, or rustc's list.
@refresh 5min
def cargo-show-asm-targets []: nothing -> table<value: string, description: string> {
    let rustup = cargo-show-asm-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-show-asm-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# The CPUs rustc can target (`rustc --print target-cpus`).
@refresh once
def cargo-show-asm-cpus []: nothing -> table<value: string, description: string> {
    cargo-show-asm-quiet { ^rustc --print target-cpus }
    | lines
    | parse --regex '^\s+(?<value>\S+)\s*(?:-\s*(?<description>.*))?$'
    | where {|r| $r.value != "Available" }
    | each {|r| {value: $r.value, description: ($r.description? | default "target CPU")} }
}

# Options of `cargo asm`
type cargo-show-asm-flags = (
    --package(-p): string@cargo-show-asm-workspace.name(kind: package)  # Package, or dependency, to inspect
    (
        --lib  # The library
        | --bin?: string@cargo-show-asm-workspace.name(kind: bin)  # This binary (alone: list them)
        | --example?: string@cargo-show-asm-workspace.name(kind: example)  # This example
        | --test?: string@cargo-show-asm-workspace.name(kind: test)  # This integration test
        | --bench?: string@cargo-show-asm-workspace.name(kind: bench)  # This benchmark
    )?
    (
        --asm  # Show assembly (default)
        | --disasm  # Disassemble the compiled binary, rlib or object file
        | --llvm  # Show optimized LLVM IR
        | --llvm-input  # Show LLVM IR before optimization
        | --mir  # Show MIR
        | --wasm  # Show WebAssembly
        | --mca  # Analyze with llvm-mca
        | --mca-intel  # Analyze with llvm-mca, Intel syntax
        | --mca-att  # Analyze with llvm-mca, AT&T syntax
    )?
    (
        --intel  # Intel syntax (default)
        | --att  # AT&T syntax
    )?
    (
        --native  # Optimize for this machine's CPU
        | --target-cpu: string@cargo-show-asm-cpus  # Optimize for this CPU
    )?
    --mca-arg(-M)*: string  # Pass this to llvm-mca
    --callers-of: string  # Show the functions that call symbols matching this regex
    --rust  # Interleave the Rust source
    --context(-c): int  # Also show the functions called, this many levels deep (default: 0)
    (
        --color  # Colour the output
        | --no-color  # Don't colour the output
    )?
    (
        --full-name  # Full names, with hashes
        | --short-name  # Names without the hash (default)
        | --keep-mangled  # Mangled names
    )?
    (
        --keep-labels(-K)  # Keep every label
        | --keep-blanks(-B)  # Turn redundant labels into blank lines
        | --reduce-labels(-R)  # Remove redundant labels (default)
    )?
    (
        --this-workspace  # Rust source from this workspace only
        | --all-crates  # Rust source from the workspace and the registry
        | --all-sources  # All Rust source, std included (default)
    )?
    --simplify  # Leave out assembler directives
    --include-constants  # Include strings and constants
    --keep-blank(-b)  # Keep blank lines
    --json  # Print the matching symbols as JSON
    --verbose(-v)*  # Say more (repeatable)
    --silent(-s)*  # Say less (repeatable)
    --file: path  # Disassemble this binary, rlib or object file instead of building
    --manifest-path: path  # Path to Cargo.toml
    --target-dir: directory  # Directory for build artifacts
    --dry  # Print what would be built instead of building
    --frozen  # Require Cargo.lock and the cache to be up to date
    --locked  # Require Cargo.lock to be up to date
    --offline  # Run without network access
    --quiet(-q)  # Don't print cargo's log
    --features(-F)*: list<string@cargo-show-asm-workspace.name(kind: feature)>  # Features to activate
    --all-features  # Activate all features
    --no-default-features  # Don't activate the default feature
    (
        --release  # Build with the release profile (default)
        | --dev  # Build with the dev profile
        | --profile: string@cargo-show-asm-profiles  # Build with this profile
    )?
    --target: string@cargo-show-asm-targets  # Build for this target triple
    --config*: string  # Override a Cargo configuration value (KEY=VALUE)
    -C*: string  # Pass `-C FLAG` to rustc
    -Z*: string  # Pass `-Z FLAG` to cargo
    --help(-h)  # Print help
)

# --- cargo asm ------------------------------------------------------------------------------------

# Print help or the version.
export extern "cargo asm" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print the version
    )
]

# Show everything the build generated, not one function.
@at-most-one [--file --manifest-path]
@at-most-one [--file --dry]
export extern "cargo asm" [
    (--everything)  # Show the whole file
    ...cargo-show-asm-flags
]

# Show the assembly, LLVM IR, MIR or WebAssembly rustc generates for a function.
@at-most-one [--file --manifest-path]
@at-most-one [--file --dry]
export extern "cargo asm" [
    function?: string  # Function to show, by a part of its path
    index?: int  # Which of the matching functions
    ...cargo-show-asm-flags
]
