# Completions for shards, the Crystal dependency manager, in the completion language.

# Code generation output targets for `--emit`.
const CRYSTAL_EMITS = {
    asm: "Target native assembly (.s)"
    "llvm-bc": "LLVM binary bitcode (.bc)"
    "llvm-ir": "LLVM textual intermediate representation (.ll)"
    obj: "Compiled native object file (.o)"
}

# LLVM target code models for `--mcmodel`.
const CRYSTAL_MCMODELS = {
    default: "Target-default LLVM code model"
    tiny: "Tiny code model"
    small: "Small code model (2GB address space)"
    kernel: "Kernel code model (negative 2GB address space)"
    medium: "Medium code model"
    large: "Large 64-bit code model"
}

# Warning detection modes for `--warnings`.
const CRYSTAL_WARNINGS = {
    all: "Detect and report all compiler warnings (default)"
    none: "Disable compiler warning detection"
}

# Frame pointer preservation modes for `--frame-pointers`.
const CRYSTAL_FRAME_POINTERS = {
    auto: "Target-default frame pointer retention"
    always: "Preserve frame pointers in every function"
    "non-leaf": "Preserve frame pointers in functions that make calls"
}

# x86 assembly dialect choices for `--x86-asm-syntax`.
const CRYSTAL_ASM_SYNTAX = {
    att: "AT&T x86 assembly syntax (default)"
    intel: "Intel x86 assembly syntax"
}

# LLVM optimization levels for `-O`.
const CRYSTAL_O_LEVELS = {
    "0": "No optimizations (default)"
    "1": "Fast basic optimizations"
    "2": "Standard optimizations"
    "3": "Aggressive optimizations (enabled by --release)"
    s: "Optimize for binary size"
    z: "Optimize aggressively for minimum binary size"
}

# Shared semantic/warning flags present on `compile_no_codegen` tools and `docs`.
type crystal-no-codegen-flags = (
    --define(-D)*: string  # Define a compile-time macro flag (`flag?(:name)`)
    --error-trace  # Display full type-inference error trace
    --no-color  # Disable ANSI colored terminal output
    --prelude: string  # Specify custom prelude module (e.g. empty)
    --stats(-s)  # Print compilation stage timing and memory statistics
    --progress(-p)  # Print live compilation stage progress
    --time(-t)  # Print total execution elapsed time
    --warnings: string@$CRYSTAL_WARNINGS  # Warning reporting level (all or none)
    --error-on-warnings  # Treat compiler warnings as fatal errors
    --exclude-warnings*: path  # Exclude warnings originating under path (default: lib)
    --stdin-filename: path  # Virtual filename for source read from standard input
    --help(-h)  # Display command usage help
)

# Simple compiler flags shared by `eval` and `spec`.
type crystal-simple-flags = (
    ...crystal-no-codegen-flags
    (
        --debug(-d)  # Emit full symbolic DWARF debug info
        | --no-debug  # Omit all symbolic debug info
    )?
    --release  # Compile in release mode (-O3 --single-module)
    -O: string@$CRYSTAL_O_LEVELS  # Explicit LLVM optimization level
    "-O<level>": string@$CRYSTAL_O_LEVELS  # Glued LLVM optimization level (-O0..-O3, -Os, -Oz)
    --single-module  # Emit a single merged LLVM module
    --threads: int  # Maximum number of parallel LLVM codegen threads
    --mcpu: string  # Target specific CPU microarchitecture (e.g. native, help)
    --mattr: string  # Target specific CPU feature flags (e.g. +avx2,-sse4)
    --mcmodel: string@$CRYSTAL_MCMODELS  # Target LLVM code model
)

# The options of `crystal build`, which `shards build` and `shards run` pass on.
type crystal-build-flags = (
    ...crystal-simple-flags
    --output(-o): path  # Output executable path or directory
    --ll  # Dump generated LLVM IR (.ll) files into Crystal's cache directory
    --bc-flags: string  # Additional flags passed during LLVM bitcode compilation
    --link-flags*: string  # Additional flags passed directly to the system linker
    --emit: list<string@$CRYSTAL_EMITS>  # Comma-separated intermediate outputs
    --x86-asm-syntax: string@$CRYSTAL_ASM_SYNTAX  # Assembly dialect for --emit=asm (att or intel)
    --frame-pointers: string@$CRYSTAL_FRAME_POINTERS  # Control frame pointer preservation (auto, always, non-leaf)
    --no-codegen  # Perform parsing and type-checking without generating machine code
    --static  # Link a statically linked executable
    --verbose  # Print external linker and compiler commands as they execute
)


# Build `targets` parsed from `shard.yml` in the current working directory.
@refresh --watch [shard.yml]
export def shards-targets []: nothing -> table<name: string, description: string> {
    try {
        if not ("shard.yml" | path exists) { return [] }
        open shard.yml
        | get -o targets
        | default {}
        | transpose name cfg
        | each {|r|
            let main_src = (try { $r.cfg | get -o main | default "target" } catch { "target" })
            {name: $r.name, description: $"Target in shard.yml (($main_src))"}
        }
    } catch { [] }
}

# Dependencies parsed from `shard.yml` (`dependencies`, `development_dependencies`) and `shard.lock`.
@refresh --watch [shard.yml shard.lock]
export def shards-dependencies []: nothing -> table<name: string, description: string> {
    let yml_deps = (try {
        if ("shard.yml" | path exists) {
            let doc = (open shard.yml)
            let prod = (
                $doc
                | get -o dependencies
                | default {}
                | columns
                | each {|d| {name: $d, description: "Dependency in shard.yml"} }
            )
            let dev = (
                $doc
                | get -o development_dependencies
                | default {}
                | columns
                | each {|d| {name: $d, description: "Development dependency in shard.yml"} }
            )
            $prod | append $dev
        } else { [] }
    } catch { [] })
    let lock_deps = (try {
        if ("shard.lock" | path exists) {
            (open --raw shard.lock | from yaml)
            | get -o shards
            | default {}
            | transpose name meta
            | each {|r|
                let ver = (try { $r.meta | get -o version | default "locked" } catch { "locked" })
                {name: $r.name, description: $"Locked in shard.lock (($ver))"}
            }
        } else { [] }
    } catch { [] })
    $yml_deps | append $lock_deps | uniq-by name
}

# Preset `shard.yml` target name or arbitrary target name inside spreads.
type shards-open-target = string@shards-targets.name | [custom: string]

# Preset `shard.yml` dependency name or arbitrary shard name.
type shards-open-dep = string@shards-dependencies.name | [custom: string]

# Crystal dependency manager and target builder (`shards`).
@global
export extern shards [
    --production  # Strictly install from shard.lock without development dependencies
    --without-development  # Do not install development_dependencies
    --frozen  # Strictly install locked versions from shard.lock without resolving
    --local  # Use local repository cache only without fetching from remote Git servers
    --jobs: int  # Number of parallel Git repository downloads (default: 8)
    --ignore-crystal-version  # Ignore crystal version constraints in shard.yml
    --skip-postinstall  # Do not execute postinstall hooks of installed shards
    --skip-executables  # Do not build or copy shard executables into bin/
    --verbose(-v)  # Increase log verbosity to debug level
    --quiet(-q)  # Decrease log verbosity to warnings and errors only
    --no-color  # Disable ANSI colored log output
    --time  # Report elapsed command execution time
    --version  # Print shards version and exit
    --help(-h)  # Print shards usage synopsis
]

# Build specified `shard.yml` targets into `bin/`, delegating compiler options to `crystal build`.
export extern "shards build" [
    ...crystal-build-flags
    ...targets: shards-open-target  # Target names defined under targets: in shard.yml
]

# Build and run a `shard.yml` executable target.
export extern "shards run" [
    ...crystal-build-flags
    target?: shards-open-target  # Target name defined under targets: in shard.yml
    --
    ...args: string  # Runtime arguments forwarded to the executed target binary
]

# Verify that all required dependencies in `shard.yml` are installed under `lib/`.
export extern "shards check" []

# Initialize a new `shard.yml` manifest in the current directory.
export extern "shards init" []

# Resolve and install dependencies into `lib/`, creating or respecting `shard.lock`.
export extern "shards install" []

# List installed dependencies in `lib/`.
export extern "shards list" [
    --tree  # Display transitive dependencies as a hierarchical tree
]

# Resolve dependencies and write `shard.lock` without installing into `lib/`.
export extern "shards lock" [
    --print  # Print resolved shard.lock YAML to stdout instead of writing shard.lock
    --update  # Update locked versions to latest compatible releases
    ...shards: shards-open-dep  # Optional subset of shards to re-lock
]

# Check installed dependencies for newer available releases.
export extern "shards outdated" [
    --pre  # Include pre-release versions when checking for updates
    --print  # Print outdated dependencies report to stdout
]

# Remove unused dependency folders from `lib/` not listed in `shard.lock`.
export extern "shards prune" []

# Update all or specified dependencies and rewrite `shard.lock`.
export extern "shards update" [
    ...shards: shards-open-dep  # Specific shards to update (updates all if omitted)
]

# Print the current version string declared in `shard.yml`.
@example "Display version of dependency" "shards version <path_to_dependency_directory>"
export extern "shards version" [
    path?: directory  # Directory containing shard.yml (defaults to current directory)
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
