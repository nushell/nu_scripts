# Completions for the C3 compiler (`c3c`), written in the completion language.

# Supported cross-compilation `arch-os` targets from `src/build/build_options.c`.
const C3_TARGETS = {
    "android-aarch64": "Android 64-bit ARM64"
    "android-x86_64": "Android 64-bit x86-64"
    "elf-aarch64": "Freestanding ELF 64-bit ARM64"
    "elf-avr": "Freestanding ELF 8-bit AVR"
    "elf-riscv32": "Freestanding ELF 32-bit RISC-V"
    "elf-riscv64": "Freestanding ELF 64-bit RISC-V"
    "elf-x64": "Freestanding ELF 64-bit x86-64"
    "elf-x86": "Freestanding ELF 32-bit x86"
    "elf-xtensa": "Freestanding ELF Xtensa"
    "freebsd-x64": "FreeBSD 64-bit x86-64"
    "freebsd-x86": "FreeBSD 32-bit x86"
    "ios-aarch64": "Apple iOS 64-bit ARM64"
    "ios-aarch64-sim": "Apple iOS Simulator ARM64"
    "ios-x64-sim": "Apple iOS Simulator x86-64"
    "linux-aarch64": "Linux 64-bit ARM64"
    "linux-riscv32": "Linux 32-bit RISC-V"
    "linux-riscv64": "Linux 64-bit RISC-V"
    "linux-x64": "Linux 64-bit x86-64"
    "linux-x86": "Linux 32-bit x86"
    "macos-aarch64": "macOS Apple Silicon (ARM64)"
    "macos-x64": "macOS Intel 64-bit x86-64"
    "mcu-x86": "Intel MCU 32-bit x86"
    "mingw-x64": "Windows 64-bit MinGW-w64"
    "netbsd-aarch64": "NetBSD 64-bit ARM64"
    "netbsd-x64": "NetBSD 64-bit x86-64"
    "netbsd-x86": "NetBSD 32-bit x86"
    "openbsd-x64": "OpenBSD 64-bit x86-64"
    "openbsd-x86": "OpenBSD 32-bit x86"
    wasm32: "32-bit WebAssembly"
    wasm64: "64-bit WebAssembly"
    "windows-aarch64": "Windows 64-bit ARM64 (MSVC)"
    "windows-x64": "Windows 64-bit x86-64 (MSVC)"
}

# Boolean toggle values used by C3 `--flag=<yes|no>` options.
const C3_YES_NO = {
    yes: "Enable option"
    no: "Disable option"
}

# Debug info levels for `--debug-info`.
const C3_DEBUG_INFO = {
    none: "Emit no debug symbols"
    "line-tables": "Emit line-number tables only for stack traces"
    full: "Emit full DWARF/CodeView debug information"
}

# Optimization levels for `--optlevel`.
const C3_OPTLEVELS = {
    none: "No optimization"
    less: "Basic low-overhead optimizations"
    more: "Standard release optimizations"
    max: "Aggressive maximum optimizations"
}

# Code size optimization presets for `--optsize`.
const C3_OPTSIZES = {
    none: "Do not optimize specifically for code size"
    small: "Optimize for small binary size (-Os)"
    tiny: "Aggressively minimize code size at all costs (-Oz)"
}

# Relocation models for `--reloc`.
const C3_RELOC = {
    none: "Non-relocatable static code"
    pic: "Small-model position-independent code (pic)"
    PIC: "Large-model position-independent code (PIC)"
    pie: "Small-model position-independent executable (pie)"
    PIE: "Large-model position-independent executable (PIE)"
}

# x86 microarchitecture baselines for `--x86cpu`.
const C3_X86CPU = {
    baseline: "Baseline SSE2 x86-64 ISA"
    ssse3: "Supplemental SSE3 capable x86-64"
    sse4: "SSE4.1 / SSE4.2 capable x86-64"
    avx1: "AVX1 (Sandy Bridge / Bulldozer)"
    "avx2-v1": "x86-64-v3 AVX2 + BMI1/2 + FMA (Haswell+)"
    "avx2-v2": "AVX2 + VAES / VPCLMULQDQ (Alder Lake / Zen 3+)"
    avx512: "x86-64-v4 AVX-512 (Skylake-X / Zen 4+)"
    native: "Detect and tune for host CPU"
}

# Maximum x86 vector register width for `--x86vec`.
const C3_X86VEC = {
    none: "Disable SIMD vectorization"
    mmx: "64-bit MMX vectors"
    sse: "128-bit XMM SSE vectors"
    avx: "256-bit YMM AVX vectors"
    avx512: "512-bit ZMM AVX-512 vectors"
    default: "Target CPU default vector width"
}

# RISC-V floating-point capability levels for `--riscvfloat` / `--riscv-abi`.
const C3_RISCV_FLOAT = {
    none: "Soft-float integer ABI only"
    float: "32-bit single-precision hardware float (F)"
    double: "64-bit double-precision hardware float (D)"
}

# Memory environment profiles for `--memory-env`.
const C3_MEM_ENV = {
    normal: "Standard desktop/server address space"
    small: "Constrained memory footprint (< 1 MiB)"
    tiny: "Microcontroller memory footprint (< 64 KiB)"
    none: "Freestanding without heap allocator"
}

# Floating-point math strictness modes for `--fp-math`.
const C3_FP_MATH = {
    strict: "Strict IEEE-754 floating-point semantics"
    relaxed: "Allow FMA contraction and minor algebraic reassociation"
    fast: "Aggressive fast-math (no NaN/Inf guarantees)"
}

# Runtime sanitizers for `--sanitize`.
const C3_SANITIZE = {
    address: "AddressSanitizer memory error checks"
    memory: "MemorySanitizer uninitialized read checks"
    thread: "ThreadSanitizer data race checks"
}

# External script/exec trust policies for `--trust`.
const C3_TRUST = {
    none: "Disallow compile-time `$exec` and `$include` outside project"
    include: "Allow external `$include` but disallow `$exec`"
    full: "Allow compile-time `$exec` commands and external `$include`"
}

# Source validation strictness levels for `--validation`.
const C3_VALIDATION = {
    lenient: "Standard validation rules"
    strict: "Enforce stricter naming, unused, and contract checks"
    obnoxious: "Pedantic maximum validation warnings"
}

# Warning level settings for `--warn-*` flags.
const C3_WARN_LEVELS = {
    no: "Suppress this warning"
    yes: "Emit as a compiler warning"
    error: "Promote this warning to a hard error"
}

# Compiler statistics reporting modes for `--stats`.
const C3_STATS = {
    none: "Do not print compilation statistics"
    summary: "Print concise summary of compilation phases"
    full: "Print full breakdown of frontend and backend timings"
    json: "Emit machine-readable compilation stats as JSON"
}

# Linker modes for `--linker`.
const C3_LINKERS = {
    builtin: "Use C3's bundled LLD linker"
    cc: "Link via system C compiler driver"
    custom: "Invoke custom linker executable"
}

# Win64 SIMD vector passing modes for `--win64-simd`.
const C3_WIN64_SIMD = {
    array: "Pass vectors as arrays per default Win64 ABI"
    full: "Pass SIMD vectors in registers"
}

# Windows CRT linkage modes for `--wincrt`.
const C3_WINCRT = {
    none: "Do not link Windows CRT"
    static: "Statically link libcmt"
    "static-debug": "Statically link debug libcmtd"
    dynamic: "Dynamically link msvcrt / ucrt"
    "dynamic-debug": "Dynamically link debug ucrtbased"
}

# Target types accepted by `c3c project add-target`.
const C3_TARGET_TYPES = {
    executable: "Executable binary target"
    "static-lib": "Static archive library target"
    "dynamic-lib": "Dynamic shared library target"
    "source-lib": "Packaged `.c3l` source library target"
    benchmark: "Benchmark runner target"
    test: "Unit test runner target"
    "object-files": "Unlinked object files target"
}

# Cross-compilation SDKs accepted by `c3c fetch-sdk`.
const C3_SDKS = {
    windows: "Windows MSVC & SDK headers and import libraries"
    macos: "macOS SDK sysroot archive"
    android: "Android NDK sysroot"
}

# Test runner log verbosity levels for `--test-log-level`.
const C3_LOG_LEVELS = {
    verbose: "All log messages including trace"
    debug: "Debug and higher log messages"
    info: "Informational, warning, and error messages"
    warn: "Warnings and errors only"
    error: "Errors only"
    critical: "Critical errors only"
}

# Locate an ancestor `project.json` walking upward from PWD.
def c3-find-project []: nothing -> string {
    mut dir = $env.PWD
    loop {
        let candidate = ($dir | path join "project.json")
        if ($candidate | path exists) {
            return $candidate
        }
        let parent = ($dir | path dirname)
        if $parent == $dir {
            return ""
        }
        $dir = $parent
    }
    ""
}

# Targets defined under `targets` in `project.json`.
@refresh 5sec
export def c3-project-targets []: nothing -> table<value: string, description: string> {
    let pfile = (c3-find-project)
    if ($pfile | is-empty) { return [] }
    let data = (try { open $pfile } catch { return [] })
    let targets = ($data.targets? | default {})
    $targets | transpose key val | each {|row|
        let ttype = ($row.val.type? | default "target")
        {value: $row.key, description: $"project.json ($ttype)"}
    }
}

# Dependencies and linked libraries declared in `project.json`.
@refresh 5sec
export def c3-project-libs []: nothing -> table<value: string, description: string> {
    let pfile = (c3-find-project)
    if ($pfile | is-empty) { return [] }
    let data = (try { open $pfile } catch { return [] })
    mut rows = []
    for d in ($data.dependencies? | default []) {
        $rows = ($rows | append {value: ($d | into string), description: "project.json dependency"})
    }
    for l in ($data."linked-libraries"? | default []) {
        $rows = ($rows | append {value: ($l | into string), description: "project.json linked-library"})
    }
    for t in (($data.targets? | default {}) | values) {
        for d in ($t.dependencies? | default []) {
            $rows = ($rows | append {value: ($d | into string), description: "target dependency"})
        }
        for l in ($t."linked-libraries"? | default []) {
            $rows = ($rows | append {value: ($l | into string), description: "target linked-library"})
        }
    }
    $rows | uniq-by value
}

# Library name from `project.json` or custom library name.
type c3-lib-arg = string@c3-project-libs | [lib: string]

# Linker preset (`builtin`, `cc`) or custom linker executable path.
type c3-linker-val = string@$C3_LINKERS | [linker: path]

# Project target key from `project.json` or custom target name.
type c3-target-name = string@c3-project-targets | [target: string]

# Shared C3 compiler and project flags (`c3c.1` and `src/build/build_options.c`).
type c3-compile-flags = (
    (
        -O0                            # Optimization level 0 (debug, safety checks enabled)
        | -O1                          # Optimization level 1 (light optimization, safety enabled)
        | -O2                          # Optimization level 2 (good optimization, safety disabled)
        | -O3                          # Optimization level 3 (aggressive optimization, safety disabled)
        | -O4                          # Optimization level 4 (aggressive + fast-math, single-module)
        | -O5                          # Optimization level 5 (maximum LTO/fast-math optimization)
        | -Os                          # Optimize for small binary size
        | -Oz                          # Optimize aggressively for minimal code size
    )?
    --target: string@$C3_TARGETS       # Cross-compilation arch-os target
    --threads: int                     # Number of parallel worker threads for compilation
    (-D*: string | -D<sym>*: string)*  # Define compile-time feature symbol
    (-U*: string | -U<sym>*: string)*  # Undefine compile-time feature symbol
    (-l*: c3-lib-arg | -l<lib>*: c3-lib-arg)*  # Link against system or project library
    (-L*: directory | -L<dir>*: directory)*  # Add directory to native linker search path
    (-z*: string | -z<arg>*: string)*  # Forward raw argument directly to the linker
    --libdir*: directory               # Add directory to `.c3l` library search paths
    --lib*: c3-lib-arg                 # Include `.c3l` library in compilation
    --sources*: ...path                # Additional `.c3` or `.c` source files to compile
    --path: directory@cwd              # Change working directory before reading `project.json`
    -o: path                           # Output binary or library filename
    --output-dir: directory            # Output directory for final binaries and libraries
    --build-dir: directory             # Directory for intermediate build cache artifacts
    --obj-out: directory               # Output directory for generated `.o` object files
    --script-dir: directory            # Base directory for compile-time `$exec` scripts
    --exec-dir: directory              # Working directory when executing `$exec` scripts
    --run-dir: directory               # Working directory when running target via `run`
    --llvm-out: directory              # Output directory for emitted LLVM IR (`.ll`)
    --asm-out: directory               # Output directory for emitted assembly (`.s`)
    --header-output: directory         # Output directory for generated C headers (`.h`)
    --stdlib: directory                # Override path to C3 standard library sources
    --no-entry                         # Do not generate or require a `main` entry point
    --single-module?: string@$C3_YES_NO  # Compile all modules as a single LLVM translation unit
    --use-stdlib?: string@$C3_YES_NO   # Include the C3 standard library (`yes` or `no`)
    --link-libc?: string@$C3_YES_NO    # Link against the C standard library (`yes` or `no`)
    --custom-libc?: string@$C3_YES_NO  # Use custom user-supplied libc implementation
    --emit-stdlib?: string@$C3_YES_NO  # Emit code for unused standard library modules too
    --strip-unused?: string@$C3_YES_NO  # Strip unreferenced functions and globals (`yes` or `no`)
    --safe?: string@$C3_YES_NO         # Enable runtime bounds, null, and contract safety checks
    --fast                             # Shorthand for fast unguarded release compilation
    --panic-msg?: string@$C3_YES_NO    # Include detailed panic error messages and locations
    --panicfn: string                  # Override default panic handler function symbol
    --testfn: string                   # Override default test runner entry symbol
    --benchfn: string                  # Override default benchmark runner entry symbol
    --debug-info: string@$C3_DEBUG_INFO  # Debug symbol emission level (`none`, `line-tables`, `full`)
    (-g | -g0)?                        # Shorthand to enable (`-g`) or disable (`-g0`) debug info
    --optlevel: string@$C3_OPTLEVELS   # Fine-grained LLVM optimization level
    --optsize: string@$C3_OPTSIZES     # Fine-grained code size optimization mode
    --reloc: string@$C3_RELOC          # Relocation model
    --cc: string                       # C compiler used for inline/auxiliary `.c` sources
    --linker: c3-linker-val            # Linker selection (`builtin`, `cc`, or executable path)
    --cpu-flags: string                # Target CPU feature flags (`+feature,-feature`)
    --x86cpu: string@$C3_X86CPU        # x86-64 microarchitecture baseline
    --x86vec: string@$C3_X86VEC        # Maximum x86 SIMD vector register width
    --x86stack-struct?: string@$C3_YES_NO  # Return structs on stack on x86
    --x86-stack-struct-return?: string@$C3_YES_NO  # Long alias for `--x86stack-struct`
    --riscvfloat: string@$C3_RISCV_FLOAT  # RISC-V floating-point ABI level
    --riscv-abi: string@$C3_RISCV_FLOAT  # Alias for RISC-V floating-point ABI
    --riscv-cpu: string                # Target RISC-V CPU core model
    --memory-env: string@$C3_MEM_ENV   # Target address-space and memory profile
    --fp-math: string@$C3_FP_MATH      # Floating-point math optimization strictness
    --sanitize: list<string@$C3_SANITIZE>  # Runtime sanitizers (`address`, `memory`, `thread`)
    --win64-simd: string@$C3_WIN64_SIMD  # Win64 SIMD vector ABI passing mode
    --win-sdk: directory               # Path to Windows SDK installation
    --wincrt: string@$C3_WINCRT        # Windows CRT linkage mode
    --windef: path                     # Windows `.def` module definition file
    --macos-sdk: directory             # Path to macOS SDK sysroot
    --macos-min-version: string        # Minimum targeted macOS deployment version
    --macos-sdk-version: string        # macOS SDK version string
    --linux-crt: directory             # Directory containing Linux `crt1.o` / `crti.o`
    --linux-crtbegin: directory        # Directory containing GCC `crtbegin.o`
    --android-ndk: directory           # Path to Android NDK root
    --android-api: int                 # Android target API level
    --bsd-sysroot: directory           # Path to FreeBSD/OpenBSD/NetBSD sysroot
    --max-vector-size: int             # Maximum SIMD vector bit width
    --symtab: int                      # Symbol table preallocation size
    --max-mem: int                     # Maximum compiler memory usage in MiB
    --unroll-loops?: string@$C3_YES_NO  # Enable LLVM loop unrolling
    --loop-vectorize?: string@$C3_YES_NO  # Enable LLVM loop vectorization
    --slp-vectorize?: string@$C3_YES_NO  # Enable LLVM superword-level parallelism vectorization
    --merge-functions?: string@$C3_YES_NO  # Merge identical machine-code functions
    --function-sections?: string@$C3_YES_NO  # Place each function in its own linker section
    --data-sections?: string@$C3_YES_NO  # Place each global variable in its own linker section
    --show-backtrace?: string@$C3_YES_NO  # Print stack backtrace on runtime crash
    --static-analysis?: string@$C3_YES_NO  # Run compile-time static analyzer passes
    --emit-llvm                        # Output `.ll` LLVM IR files
    --emit-asm                         # Output `.s` target assembly files
    --emit-only                        # Stop after emitting IR or assembly without object codegen
    (--obj | --no-obj)?                # Enable or suppress object file generation
    --no-headers                       # Suppress generating C header files for libraries
    --no-compress                      # Do not compress created `.c3l` library archives
    -E                                 # Lex and parse only
    -P                                 # Parse and type-check without generating IR
    -C                                 # Compile to object files without linking
    --lsp                              # Run check in Language Server diagnostic output mode
    --ansi?: string@$C3_YES_NO         # Force or disable ANSI colored terminal diagnostics
    --warn-deadcode: string@$C3_WARN_LEVELS  # Warning policy for unreachable code
    --warn-deprecation: string@$C3_WARN_LEVELS  # Warning policy for `@deprecated` symbols
    --stats[=]: string@$C3_STATS       # Print compiler phase timing and memory statistics
    --stats-file: path                 # Write compiler statistics output to file
    --benchmarking                     # Enable `@benchmark` functions in build
    --testing                          # Enable `@test` functions in build
    --test-filter: string              # Run only tests matching substring or filter
    --test-breakpoint                  # Trigger debugger breakpoint on test failure
    --test-nosort                      # Do not sort test execution order alphabetically
    --test-noleak                      # Disable automatic temp-allocator leak checks in tests
    --test-show-output                 # Show test stdout even when tests pass
    --test-nocapture                   # Do not capture stdout during test runs
    --test-quiet                       # Minimal test runner summary output
    --test-log-level: string@$C3_LOG_LEVELS  # Set default log threshold during test runs
    --benchmark-csv-report             # Emit benchmark results in CSV format
    --run-once                         # Delete compiled output executable immediately after running
    --suppress-run                     # Build target without launching it in `*-run` commands
    --print-linking                    # Print exact linker invocation arguments
    --print-output                     # Print paths of all generated output artifacts
    --print-input                      # Print paths of all compiled input source files
    --echo-prefix                      # Print installation prefix path
    --quiet(-q)                        # Suppress informational compiler messages
    (-v | -vv | -vvv)?                 # Increase compiler diagnostic verbosity
    --trust: string@$C3_TRUST          # Security policy for compile-time `$exec` and `$include`
    --validation: string@$C3_VALIDATION  # Strictness level of code validation checks
    (-h | -hh | --help)?               # Display concise or extended help
)

# C3 programming language compiler and project build tool (`c3c`).
export extern c3c [
    --version(-V)                      # Print C3 compiler version
    --about                            # Print information about this C3 compiler build
    --build-env                        # Print host and LLVM build environment details
    --list-targets                     # List all supported cross-compilation target triples
    --list-attributes                  # List all built-in `@` attributes
    --list-builtins                    # List all built-in `$$` compiler intrinsics
    --list-keywords                    # List all reserved C3 keywords
    --list-operators                   # List all C3 operators
    --list-precedence                  # Print C3 operator precedence table
    --list-project-properties          # List all supported `project.json` keys
    --list-manifest-properties         # List all supported `.c3l` `manifest.json` keys
    --list-type-properties             # List all built-in `.typeid` compile-time properties
    --list-asm                         # List inline assembly architectures and constraints
    --list-x86cpu-options              # List valid `--x86cpu` microarchitecture names
    (-h | -hh | --help)?               # Display help and options
]

# Compile individual `.c3` source files into an executable.
export extern "c3c compile" [
    ...files: path                     # `.c3` and `.c` source files (`-` reads stdin)
    ...c3-compile-flags
]

# Initialize a new C3 application project (`project.json` and `src/`).
export extern "c3c init" [
    project_name: string               # Name of the new C3 project
    --template: string                 # Project template name or directory path
    ...c3-compile-flags
]

# Initialize a new `.c3l` C3 library skeleton (`manifest.json`).
export extern "c3c init-lib" [
    library_name: string               # Name of the new `.c3l` library
    ...c3-compile-flags
]

# Build a target defined in `project.json` (or default target).
export extern "c3c build" [
    target?: c3-target-name            # Target name from `project.json`
    ...c3-compile-flags
]

# Build and run benchmarks for the current `project.json`.
export extern "c3c benchmark" [
    target?: c3-target-name            # Target name from `project.json`
    ...c3-compile-flags
]

# Build and run unit tests for the current `project.json`.
export extern "c3c test" [
    target?: c3-target-name            # Target or test path
    ...c3-compile-flags
]

# Run compiler internal unit test suite.
export extern "c3c utest" [
    ...c3-compile-flags
]

# Remove build cache and output artifacts for the project.
export extern "c3c clean" [
    ...c3-compile-flags
]

# Build (if needed) and run a `project.json` executable target.
export extern "c3c run" [
    target?: c3-target-name            # Executable target name from `project.json`
    ...c3-compile-flags
    --
    ...program_args: string            # Arguments passed to the compiled C3 executable
]

# Build distribution release artifacts for `project.json`.
export extern "c3c dist" [
    target?: c3-target-name            # Target name from `project.json`
    ...c3-compile-flags
]

# Generate project documentation from doc contracts.
export extern "c3c docs" [
    target?: c3-target-name            # Target name from `project.json`
    ...c3-compile-flags
]

# Generate documentation from explicit source files or directories.
export extern "c3c docgen" [
    ...paths: path                     # Source files or directories to document
    ...c3-compile-flags
]

# Clean project build artifacts, rebuild, and immediately run target.
export extern "c3c clean-run" [
    target?: c3-target-name            # Executable target name from `project.json`
    ...c3-compile-flags
    --
    ...program_args: string            # Arguments passed to the compiled C3 executable
]

# Compile standalone `.c3` source files and immediately run the binary.
export extern "c3c compile-run" [
    ...files: path                     # `.c3` source files to compile and run
    ...c3-compile-flags
    --
    ...program_args: string            # Arguments passed to the compiled C3 executable
]

# Compile standalone `.c3` source files to object files without linking.
export extern "c3c compile-only" [
    ...files: path                     # `.c3` source files to compile to `.o`
    ...c3-compile-flags
]

# Compile standalone `.c3` files and run their `@benchmark` functions.
export extern "c3c compile-benchmark" [
    ...files: path                     # `.c3` source files containing benchmarks
    ...c3-compile-flags
]

# Compile standalone `.c3` files and run their `@test` functions.
export extern "c3c compile-test" [
    ...files: path                     # `.c3` source files containing unit tests
    ...c3-compile-flags
]

# Generate C header files (`.h`) for exported C3 functions and types.
export extern "c3c headers" [
    ...files: path                     # `.c3` files or project directory
    ...c3-compile-flags
]

# Compile standalone `.c3` files into a static archive library (`.a` / `.lib`).
export extern "c3c static-lib" [
    ...files: path                     # `.c3` source files to archive
    ...c3-compile-flags
]

# Compile standalone `.c3` files into a dynamic shared library (`.so` / `.dylib` / `.dll`).
export extern "c3c dynamic-lib" [
    ...files: path                     # `.c3` source files to link dynamically
    ...c3-compile-flags
]

# Package C3 sources, C sources, and headers into a `.c3l` source library.
export extern "c3c source-lib" [
    ...files: path                     # Source files or project directory
    ...c3-compile-flags
]

# Download one or more `.c3l` libraries from the official C3 vendor repository.
export extern "c3c vendor-fetch" [
    ...libraries: string               # Vendor library names (e.g. `raylib55`, `sdl2`, `curl`)
    ...c3-compile-flags
]

# Download `.c3l` package dependencies from a C3 package registry.
export extern "c3c fetch" [
    ...packages: string                # Registry package specs (`namespace/name[@version]`)
    ...c3-compile-flags
]

# Download cross-compilation platform SDK sysroots (`windows`, `macos`, `android`).
export extern "c3c fetch-sdk" [
    ...sdks: string@$C3_SDKS           # Platform SDKs to fetch
    ...c3-compile-flags
]

# Inspect or modify `project.json` configuration and targets.
export extern "c3c project" [
    --help(-h)                         # Print help for project subcommands
]

# View resolved properties of `project.json`.
export extern "c3c project view" [
    (-v | -vv)?                        # Verbosity modifier for displayed properties
    --targets                          # Display configured project targets
    --authors                          # Display project authors
    --version                          # Display project version
    --langrev                          # Display C3 language revision
    --warnings                         # Display active warning settings
    --c-sources                        # Display configured C source paths
    --c-include-dirs                   # Display C header include directories
    --dependencies                     # Display `.c3l` library dependencies
    --sources                          # Display C3 source directories
    --output                           # Display output directory
    --help(-h)                         # Show usage help for project view
]

# Add a new build target entry to `project.json`.
export extern "c3c project add-target" [
    target_name: string                # Name of the new target to add
    target_type: string@$C3_TARGET_TYPES  # Target artifact kind (`executable`, `static-lib`, etc.)
    ...sources: path                   # Optional initial source directories or files
    --help(-h)                         # Show usage help
]

# Fetch missing `.c3l` library dependencies listed in `project.json`.
export extern "c3c project fetch" [
    ...libraries: c3-lib-arg           # Specific project dependencies to download (lists missing when omitted)
    --help(-h)                         # Show usage help
]
