# Completions for cargo-fuzz, fuzzing Rust code with libFuzzer, written in the completion language.
# Load with `use cargo-fuzz-completions.nu *`, or let `cargo fuzz` load it.

# --- Sources --------------------------------------------------------------------------------------

const CARGO_FUZZ_SANITIZERS = {
    address: "AddressSanitizer memory error detector (default)"
    leak: "LeakSanitizer memory leak detector"
    memory: "MemorySanitizer uninitialized read detector"
    thread: "ThreadSanitizer data race detector"
    none: "Disable sanitizer instrumentation"
}

# Run an external command quietly and return stdout on exit 0.
def cargo-fuzz-quiet [cmd: closure]: nothing -> string {
    let res = try { with-env { RUSTUP_AUTO_INSTALL: "0" } { do $cmd | complete } } catch { return "" }
    if $res.exit_code == 0 { $res.stdout } else { "" }
}

# The fuzz crate's manifest: `--fuzz-dir`, this directory's when it is a fuzz crate, else the
# nearest `fuzz/Cargo.toml` up from here.
def cargo-fuzz-manifest [fuzz_dir?: string]: nothing -> string {
    if ($fuzz_dir | is-not-empty) {
        let m = $env.PWD | path join $fuzz_dir Cargo.toml
        return (if ($m | path exists) { $m } else { "" })
    }
    let here = $env.PWD | path join Cargo.toml
    if ($here | path exists) {
        let parsed = try { open $here } catch { {} }
        if (($parsed | get -o package.metadata."cargo-fuzz" | default false) == true) {
            return $here
        }
    }
    mut at = $env.PWD
    loop {
        let candidate = $at | path join fuzz Cargo.toml
        if ($candidate | path exists) { return $candidate }
        let up = $at | path dirname
        if $up == $at { break }
        $at = $up
    }
    ""
}

# Fuzz targets declared under `[[bin]]` in `fuzz/Cargo.toml` (or `fuzz/fuzz_targets/*.rs` fallback).
@refresh --watch [fuzz/Cargo.toml Cargo.toml]
def cargo-fuzz-targets [--fuzz-dir: string]: nothing -> table<value: string, description: string> {
    let manifest = cargo-fuzz-manifest $fuzz_dir
    if ($manifest | is-empty) { return [] }
    let parsed = try { open $manifest } catch { {} }
    let bins = $parsed.bin? | default [] | each {|b|
        let name = $b.name? | default ""
        if ($name | is-empty) {
            null
        } else {
            let rel = $b.path? | default $"fuzz_targets/($name).rs"
            {value: $name, description: $"fuzz target · ($rel)"}
        }
    } | compact
    if ($bins | is-not-empty) { return $bins }
    let fdir = $manifest | path dirname
    ["fuzz_targets" "fuzzers"] | each {|sub|
        let d = $fdir | path join $sub
        if ($d | path exists) {
            try {
                %ls $d | where type == file and ($it.name | str ends-with ".rs") | each {|f|
                    let stem = $f.name | path parse | get stem
                    {value: $stem, description: $"fuzz target · ($sub)/($stem).rs"}
                }
            } catch { [] }
        } else { [] }
    } | flatten
}

# Cargo features declared in `fuzz/Cargo.toml`.
@refresh --watch [fuzz/Cargo.toml Cargo.toml]
def cargo-fuzz-features [--fuzz-dir: string]: nothing -> table<value: string, description: string> {
    let manifest = cargo-fuzz-manifest $fuzz_dir
    if ($manifest | is-empty) { return [] }
    let parsed = try { open $manifest } catch { {} }
    $parsed.features? | default {} | transpose value deps | each {|f|
        let desc = if ($f.deps | is-empty) { "fuzz crate feature" } else { $"enables ($f.deps | str join ', ')" }
        {value: $f.value, description: $desc}
    }
}

# Installed and supported rustc target triples.
@refresh 5min
def cargo-fuzz-triples []: nothing -> table<value: string, description: string> {
    let rustup = cargo-fuzz-quiet { ^rustup target list }
    if ($rustup | is-not-empty) {
        return ($rustup | lines | each {|l|
            if ($l | str ends-with " (installed)") {
                {value: ($l | str replace " (installed)" ""), description: "installed target"}
            } else {
                {value: $l, description: "available target"}
            }
        })
    }
    cargo-fuzz-quiet { ^rustc --print target-list } | lines | each {|t| {value: $t, description: "rustc target"} }
}

# LibFuzzer single-dash `-key=value` options passed after `--`
type cargo-fuzz-libfuzzer-arg = (
    -runs=: int  # Stop after this many individual fuzzing executions
    | -max_len=: int  # Maximum length of generated fuzz input in bytes
    | -max_total_time=: int  # Total seconds to fuzz before exiting cleanly
    | -timeout=: int  # Per-input execution timeout in seconds
    | -dict=: path  # Path to libFuzzer keyword dictionary file
    | -only_ascii=: int@[0 1]  # Restrict generated inputs to ASCII characters (1 or 0)
    | -jobs=: int  # Number of sequential fuzzing jobs to run
    | -workers=: int  # Number of concurrent worker processes
    | -fork=: int  # Continuous fork mode worker count
    | -rss_limit_mb=: int  # Memory RSS cap in MiB (0 to disable)
    | -malloc_limit_mb=: int  # Single-allocation size cap in MiB
    | -seed=: int  # Explicit PRNG seed
    | -artifact_prefix=: path  # Directory or filename prefix for crash artifacts
    | -print_final_stats=: int@[0 1]  # Print fuzzing statistics upon exit
    | -print_pcs=: int@[0 1]  # Print newly covered program counters
    | -ignore_crashes=: int@[0 1]  # Continue fuzzing past crashes in fork mode
    | -ignore_timeouts=: int@[0 1]  # Continue fuzzing past timeouts in fork mode
    | -ignore_ooms=: int@[0 1]  # Continue fuzzing past OOMs in fork mode
    | -help=: int@[1]  # Print full libFuzzer option list (-help=1)
    | arg: string
)

# Shared build, sanitizer, and instrumentation flags across cargo-fuzz commands
type cargo-fuzz-build-flags = (
    --fuzz-dir: directory  # Custom path to the fuzz project directory (default: ./fuzz)
    --dev(-D)  # Build fuzz targets in unoptimized dev mode
    --release(-O)  # Build fuzz targets in release mode with optimizations
    --debug-assertions(-a)  # Enable debug assertions and overflow checks
    --verbose(-v)  # Build target with verbose `cargo build` output
    --no-default-features  # Disable default Cargo features of fuzz crate
    --all-features  # Enable all Cargo features of fuzz crate
    --features: list<string@cargo-fuzz-features>  # Comma-separated Cargo features of fuzz crate to enable
    --sanitizer(-s): string@$CARGO_FUZZ_SANITIZERS  # Sanitizer to instrument with (default: address)
    --build-std  # Pass `-Zbuild-std` to compile std with sanitizer and assertions
    --careful(-c)  # Enable careful mode (implies --build-std with extra UB/init checks)
    --target: string@cargo-fuzz-triples  # Target triple to compile fuzz targets for
    --target-dir: directory  # Directory for Cargo build artifacts
    --codegen-units: int  # Override `-Ccodegen-units` (default: 1 in non-dev builds)
    --strip-dead-code?: bool  # Strip dead code (`-Clink-dead-code` off)
    --no-cfg-fuzzing  # Do not set `--cfg fuzzing` during compilation
    --no-trace-compares  # Omit LLVM `sanitizer-coverage-trace-compares` instrumentation
    --disable-branch-folding?: bool  # Control `-simplifycfg-branch-fold-threshold=0`
    --no-include-main-msvc  # Omit `/include:main` MSVC linker flag (for DLL fuzzing)
    -Z*: string  # Unstable nightly-only flags passed to Cargo
    --help(-h)  # Print help
)

# --- cargo fuzz -----------------------------------------------------------------------------------

# Fuzz Rust code with libFuzzer (needs a nightly toolchain).
export extern "cargo fuzz" []

# Print cargo-fuzz help or version information.
export extern "cargo fuzz" [
    (
        --help(-h)  # Print help
        | --version(-V)  # Print version
    )
]

# Initialize a new `fuzz/` crate and create the first fuzz target.
export extern "cargo fuzz init" [
    --target(-t): string  # Name of the initial fuzz target to create (default: fuzz_target_1)
    --fuzzing-workspace: bool  # Put `[workspace]` in fuzz/Cargo.toml (true or false)
    --fuzz-dir: directory  # Custom directory in which to initialize fuzzing project
    --help(-h)  # Print help
]

# Add a new fuzz target `[[bin]]` and template under `fuzz/fuzz_targets/`.
export extern "cargo fuzz add" [
    target: string  # Name of the new fuzz target to create
    --fuzz-dir: directory  # Custom path to the fuzz project directory
    --help(-h)  # Print help
]

# Build one or all fuzz targets.
@at-most-one [--dev --release]
@at-most-one [--all-features --no-default-features]
@at-most-one [--all-features --features]
export extern "cargo fuzz build" [
    target?: string@cargo-fuzz-targets  # Fuzz target to build (omit to build all targets)
    ...cargo-fuzz-build-flags
]

# Type-check one or all fuzz targets without linking.
@at-most-one [--dev --release]
@at-most-one [--all-features --no-default-features]
@at-most-one [--all-features --features]
export extern "cargo fuzz check" [
    target?: string@cargo-fuzz-targets  # Fuzz target to check (omit to check all targets)
    ...cargo-fuzz-build-flags
]

# Build and run a fuzz target until a crash or stop limit is hit.
@at-most-one [--dev --release]
@at-most-one [--all-features --no-default-features]
@at-most-one [--all-features --features]
export extern "cargo fuzz run" [
    target: string@cargo-fuzz-targets  # Fuzz target to execute
    ...corpus: path  # Custom corpus directories or single crash/artifact file to replay
    --jobs(-j): int  # Number of concurrent forked fuzzing jobs (default: 1)
    ...cargo-fuzz-build-flags
    --
    ...libfuzzer_args: cargo-fuzz-libfuzzer-arg  # LibFuzzer runtime options (e.g. -max_total_time=60)
]

# Minify a corpus directory while preserving edge coverage.
@at-most-one [--dev --release]
@at-most-one [--all-features --no-default-features]
@at-most-one [--all-features --features]
export extern "cargo fuzz cmin" [
    target: string@cargo-fuzz-targets  # Fuzz target whose corpus to minimize
    corpus?: directory  # Corpus directory to minify (default: fuzz/corpus/<target>)
    ...cargo-fuzz-build-flags
    --
    ...libfuzzer_args: cargo-fuzz-libfuzzer-arg  # Additional libFuzzer merge options
]

# Minimize a crashing input file while preserving the crash.
@at-most-one [--dev --release]
@at-most-one [--all-features --no-default-features]
@at-most-one [--all-features --features]
export extern "cargo fuzz tmin" [
    target: string@cargo-fuzz-targets  # Fuzz target that reproduces the crash
    test_case: path  # Failing artifact/testcase file to minimize
    --runs(-r): int  # Maximum minimization attempts (default: 255)
    ...cargo-fuzz-build-flags
    --
    ...libfuzzer_args: cargo-fuzz-libfuzzer-arg  # Additional libFuzzer minimization options
]

# List all fuzz targets declared in `fuzz/Cargo.toml`.
export extern "cargo fuzz list" [
    --fuzz-dir: directory  # Custom path to the fuzz project directory
    --help(-h)  # Print help
]

# Pretty-print a structured fuzz input testcase via its `Debug` representation.
@at-most-one [--dev --release]
@at-most-one [--all-features --no-default-features]
@at-most-one [--all-features --features]
export extern "cargo fuzz fmt" [
    target: string@cargo-fuzz-targets  # Fuzz target decoding the structured input
    input: path  # Artifact or corpus testcase file to format
    ...cargo-fuzz-build-flags
]

# Replay corpus inputs with `-Zinstrument-coverage` and emit `coverage.profdata`.
@at-most-one [--dev --release]
@at-most-one [--all-features --no-default-features]
@at-most-one [--all-features --features]
export extern "cargo fuzz coverage" [
    target: string@cargo-fuzz-targets  # Fuzz target to collect coverage for
    ...corpus: path  # Custom corpus directories or artifact files
    --jobs(-j): int  # Concurrent coverage replay workers
    ...cargo-fuzz-build-flags
    --
    ...libfuzzer_args: cargo-fuzz-libfuzzer-arg  # Additional arguments passed to instrumented target
]
