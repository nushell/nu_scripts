# Completions for the Hare build driver (`hare`), written in the completion language.

# Cross-compilation target architectures from `hare-build(1)`.
const HARE_ARCHS = {
    aarch64: "64-bit ARM (AArch64)"
    riscv64: "64-bit RISC-V (RV64GC)"
    x86_64: "64-bit x86 (AMD64)"
}

# Output artifact kinds for `hare build -t`.
const HARE_BUILD_TYPES = {
    s: "Emit target assembly source (.s)"
    o: "Emit compiled object file (.o)"
    bin: "Emit linked executable binary (default)"
}

# Standard Hare platform, architecture, and build tags (`hare-module(5)`).
const HARE_STD_TAGS = {
    linux: "Linux kernel target"
    freebsd: "FreeBSD kernel target"
    openbsd: "OpenBSD kernel target"
    netbsd: "NetBSD kernel target"
    dragonfly: "DragonFly BSD target"
    x86_64: "64-bit x86 architecture tag"
    aarch64: "64-bit ARM architecture tag"
    riscv64: "64-bit RISC-V architecture tag"
    libc: "Link against system C library"
    test: "Test build configuration (+test)"
    debug: "Debug runtime allocator and backtrace checks"
}

# Build tags discovered from `+tag` filenames/directories in workspace, merged with standard tags.
@refresh 5sec
export def hare-tags []: nothing -> table<value: string, description: string> {
    mut rows = ($HARE_STD_TAGS | transpose value description)
    let files = (try { glob "*+*" --depth 3 } catch { [] })
    for f in $files {
        let base = ($f | path basename | str replace --regex '\.ha$' '')
        for m in ($base | parse --regex '\+([A-Za-z0-9_]+)') {
            $rows = ($rows | append {value: $m.capture0, description: $"Workspace tag (($f | path basename))"})
        }
    }
    $rows | uniq-by value
}

# Single build tag name from workspace or standard Hare tag list, or custom tag.
type hare-tag = string@hare-tags | [custom: string]

# Hare tagset word (`+tag1-tag2...`) accepted by `-T`.
type hare-tagset = [(("+" | "-") tag: hare-tag)+]

# Compile-time constant definition (`ident[:type]=value`) accepted by `hare build -D`.
type hare-define = [ident: string (":" htype: string)? "=" val: text]

# Shared build flags across `hare build`, `hare run`, and `hare test`.
type hare-compile-flags = (
    -h                                 # Print subcommand help text
    -q                                 # Suppress non-error stdout messages while building
    -v*                                # Enable verbose logging (repeat `-v -v` for extra detail)
    -a: string@$HARE_ARCHS             # Target CPU architecture for cross-compilation
    -D*: hare-define                   # Define a constant in the Hare type system (`ident[:type]=value`)
    -j: int                            # Maximum number of parallel build jobs
    -L*: directory                     # Add directory to linker library search path
    -l*: string                        # Link against named system library (implies `+libc` unless `-F`)
    (
        -R                             # Build in release mode (omit `debug::` runtime checks)
        | -r                           # Legacy release mode alias
    )?
    -T*: hare-tagset                   # Set (`+tag`) or unset (`-tag`) Hare build tags
)

# Compile, run, test, and inspect Hare programs and modules (`hare(1)`).
export extern hare [
    -h                                 # Print general Hare usage help
]

# Compile a Hare program or module (`hare-build(1)`).
export extern "hare build" [
    path?: path                        # `.ha` source file or module directory (defaults to current directory)
    -F                                 # Build for freestanding (non-hosted) environment
    -N: string                         # Override module namespace identifier
    -o: path                           # Output path for artifact (`-` writes to stdout)
    -t: string@$HARE_BUILD_TYPES       # Output artifact type (`s`, `o`, or `bin`)
    ...hare-compile-flags
]

# Inspect or clear the Hare build cache (`hare-cache(1)`).
export extern "hare cache" [
    -h                                 # Print help text
    -c                                 # Clear the Hare build cache (`$HARECACHE`)
]

# Display the dependency tree of a Hare program or module (`hare-deps(1)`).
export extern "hare deps" [
    target?: path                      # `.ha` file, module directory, or module path
    -h                                 # Print help text
    -D                                 # Print only direct dependencies of the module
    (
        -d                             # Emit dependency graph in Graphviz DOT format
        | -t                           # Emit dependency pairs as plain text suitable for `tsort(1)`
    )?
    -s                                 # Recursively collect submodules under target directory
    -T*: hare-tagset                   # Apply `+tag`/`-tag` build tagset during dependency resolution
]

# Compile and immediately run a Hare program or module (`hare-run(1)`).
@options-first
export extern "hare run" [
    path?: path                        # `.ha` source file or module directory to run
    ...args: string                    # Arguments forwarded to the compiled Hare program
    ...hare-compile-flags
]

# Compile and run `+test` suites for Hare code (`hare-test(1)`).
export extern "hare test" [
    path?: path                        # `.ha` file or module directory (recursively discovers all when omitted)
    ...tests: string                   # Optional `glob(7)` patterns selecting specific test names
    -o: path                           # Write compiled test binary to path instead of running immediately
    ...hare-compile-flags
]

# Run an installed third-party `hare-<tool>` plugin binary (`hare-tool(1)`).
@options-first
export extern "hare tool" [
    tool: string                       # Name of the `hare-<tool>` auxiliary program
    ...args: string                    # Arguments passed directly to the tool
]

# Print version information and build parameters (`hare(1)`).
export extern "hare version" [
    -h                                 # Print help text
    -v*                                # Include build parameters (`-v` human-readable, `-v -v` shell env vars)
]
