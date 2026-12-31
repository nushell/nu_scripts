# Completions for Modular's Mojo compiler CLI (`mojo`), written in the completion language.

# Output artifact kinds accepted by `mojo build --emit`.
const MOJO_EMIT_KINDS = {
    exe: "Compiled native executable binary (default)"
    executable: "Compiled native executable binary (alias)"
    asm: "Target assembly (.s) and GPU kernel PTX/AMDGCN assembly"
    llvm: "Human-readable LLVM IR (.ll)"
    "llvm-bitcode": "Binary LLVM bitcode (.bc)"
    object: "Relocatable native object file (.o)"
    "shared-lib": "Dynamically loadable shared library (.so / .dylib)"
}

# Debug info levels accepted by `--debug-level`.
const MOJO_DEBUG_LEVELS = {
    none: "Do not emit debug info (-g0)"
    "line-tables": "Emit minimal line tables for stack traces (-g1)"
    full: "Emit full DWARF debug info for LLDB / cuda-gdb (-g / -g2)"
}

# Runtime sanitizer checks accepted by `--sanitize`.
const MOJO_SANITIZE = {
    address: "AddressSanitizer memory error detection"
    thread: "ThreadSanitizer data race detection"
}

# Debug info DWARF language tags accepted by `--debug-info-language`.
const MOJO_DEBUG_LANGS = {
    Mojo: "Emit Mojo DWARF language tag (default)"
    C: "Emit C DWARF language tag for generic C debuggers"
}

# Diagnostic output formats accepted by `--diagnostic-format`.
const MOJO_DIAG_FORMATS = {
    text: "Human-readable terminal diagnostics (default)"
    json: "Structured JSON diagnostic objects"
}

# Floating-point contraction settings accepted by `--fp-mode`.
const MOJO_FP_MODES = {
    "contract=fast": "Fuse multiply-add across statements (Clang -ffp-contract=fast)"
    "contract=off": "Disable floating-point FMA contraction for strict IEEE behavior"
}

# Documentation output formats accepted by `mojo doc --format`.
const MOJO_DOC_FORMATS = {
    json: "Structured JSON API documentation"
    markdown: "Markdown API documentation"
    html: "Static HTML API documentation"
}

# Debug launch terminal modes accepted by `mojo debug --terminal`.
const MOJO_TERMINALS = {
    console: "Launch debuggee in editor Debug Console (default)"
    dedicated: "Launch debuggee in a dedicated integrated terminal"
}

# Common target triples for `--target-triple`.
const MOJO_TRIPLES = {
    "x86_64-unknown-linux-gnu": "Linux x86-64 (glibc)"
    "aarch64-unknown-linux-gnu": "Linux ARM64 (glibc)"
    "arm64-apple-darwin": "macOS Apple Silicon (ARM64)"
    "x86_64-apple-darwin": "macOS Intel (x86-64)"
    "nvptx64-nvidia-cuda": "NVIDIA CUDA 64-bit PTX"
    "amdgcn-amd-amdhsa": "AMD ROCm AMDGPU HSA"
}

# Common GPU accelerator targets for `--target-accelerator`.
const MOJO_ACCELERATORS = {
    "nvidia:sm_80": "NVIDIA Ampere A100 (SM 8.0)"
    "nvidia:sm_86": "NVIDIA Ampere RTX 30xx / A10 (SM 8.6)"
    "nvidia:sm_89": "NVIDIA Ada Lovelace L4 / RTX 40xx (SM 8.9)"
    "nvidia:sm_90": "NVIDIA Hopper H100 (SM 9.0)"
    "nvidia:sm_90a": "NVIDIA Hopper H100/H200 accelerated (SM 9.0a)"
    "nvidia:sm_100": "NVIDIA Blackwell B100/B200 (SM 10.0)"
    "amd:gfx90a": "AMD Instinct MI200 series (CDNA2)"
    "amd:gfx942": "AMD Instinct MI300X / MI300A (CDNA3)"
    "apple:metal": "Apple Silicon Metal GPU"
}

# Workspace `.mojo` and `.🔥` source files.
@refresh 5sec
export def mojo-files []: nothing -> table<value: string, description: string> {
    try {
        (glob "*.mojo" --depth 3) ++ (glob "*.🔥" --depth 3)
        | each {|f|
            let rel = ($f | path relative-to $env.PWD)
            {value: $rel, description: "Mojo source file"}
        }
        | uniq-by value
    } catch { [] }
}

# Workspace `.mojo` file stems for strict direct-execution completion.
@refresh 5sec
export def mojo-file-stems []: nothing -> table<value: string, description: string> {
    mojo-files | update value {|r| $r.value | str replace --regex '\.(mojo|🔥)$' '' }
}

# Direct `.mojo` / `.🔥` file argument (enforces `.mojo` or `.🔥` suffix under `extern --strict`).
type mojo-direct-file = [stem: string@mojo-file-stems "." ext: string@[mojo "🔥"]]

# `.mojo` file or directory path for subcommands.
type mojo-path-arg = string@mojo-files | [target: path]

# Compile-time `-D` definition (`KEY` or `KEY=VALUE`).
type mojo-define = [key: string ("=" val: text)?]

# Target triple preset or custom LLVM target triple.
type mojo-triple = string@$MOJO_TRIPLES | [triple: string]

# GPU accelerator preset or custom accelerator architecture string.
type mojo-accelerator = string@$MOJO_ACCELERATORS | [accel: string]

# Shared Mojo diagnostic and include-path flags (`build`, `run`, `package`, `precompile`, `debug`).
type mojo-diag-flags = (
    (-I*: directory | -I<dir>*: directory)*  # Append directory to Mojo package/module import search path
    --diagnose-missing-doc-strings     # Emit warnings on public declarations missing docstrings
    --max-notes-per-diagnostic: int    # Limit supplementary notes attached to each diagnostic
    --disable-builtins                 # Compile without implicitly importing the Mojo prelude
    --disable-warnings                 # Suppress all compiler warnings
    --no-optimization-warnings         # Suppress optimization remark and performance warnings
    --experimental-fixit               # Apply experimental automatic compiler fix-its
    --experimental-export-fixit: path  # Export compiler fix-its to a YAML patch file
    (-Werror | --Werror | -Wno-error | --Wno-error)*  # Promote warnings to errors or revert to warnings
    --warn-on-unstable-apis            # Warn when using experimental or unstable standard library APIs
    --ignore-incompatible-precompiled-file-errors  # Ignore version mismatches in `.mojopkg` files
    --ignore-deprecated*: string       # Suppress deprecation warnings for named symbols
    --diagnostic-format: string@$MOJO_DIAG_FORMATS  # Diagnostic format (`text` or `json`)
    --help(-h)                         # Display command help information
    --help-hidden                      # Display help including internal and experimental flags
)

# Shared Mojo compilation, target, linker, and sanitizer flags (`build`, `run`, `test`, `debug`).
type mojo-compile-flags = (
    (-D*: mojo-define | -D<def>*: mojo-define)*  # Define compile-time `std.defines` parameter (`KEY` or `KEY=VALUE`)
    (
        -O0                            # Disable optimizations (compile fastest)
        | -O1                          # Basic quick optimizations
        | -O2                          # Standard balanced optimizations
        | -O3                          # Full aggressive release optimizations (default)
        | --no-optimization            # Disable optimizations (equivalent to `-O0`)
        | --optimization-level: int@[0 1 2 3]  # Set optimization level (`0`..`3`)
        | -O: int@[0 1 2 3]            # Short optimization level flag (`0`..`3`)
    )?
    (
        -g                             # Emit full debug info (`--debug-level=full`)
        | -g0                          # Disable debug info (`--debug-level=none`)
        | -g1                          # Emit line tables only (`--debug-level=line-tables`)
        | -g2                          # Emit full debug info (`--debug-level=full`)
        | --debug-level: string@$MOJO_DEBUG_LEVELS  # Set DWARF debug info level
    )?
    --num-threads(-j): int | string@[auto max]  # Parallel compilation worker count
    --elaboration-error-include-prelude  # Include prelude locations in elaboration error traces
    --fp-mode*: list<string@$MOJO_FP_MODES>  # Floating-point contraction behavior (`contract=fast`, `contract=off`)
    --target-triple: mojo-triple       # Cross-compilation LLVM target triple
    --target-cpu: string               # Target CPU model name (e.g. `skylake-avx512`, `apple-m3`)
    --target-features: string          # Target CPU feature attributes (`+avx2,+fma`)
    --target-abi: string               # Target platform ABI override
    --target-accelerator: mojo-accelerator  # Target GPU accelerator architecture (e.g. `nvidia:sm_90`)
    --march: string                    # Target instruction set architecture
    --mcpu: string                     # Tune and generate instructions for target CPU
    --mtune: string                    # Tune instruction scheduling for CPU without changing baseline ISA
    --print-effective-target           # Print resolved target triple, CPU, and features
    --print-supported-targets          # List all registered LLVM target triples
    --print-supported-cpus             # List all valid CPU models for the active target triple
    --print-supported-accelerators     # List all supported GPU accelerator targets
    -Xlinker*: string                  # Pass raw argument directly to the system linker
    --lld-path: path                   # Custom path to `lld` linker executable
    --sanitize: string@$MOJO_SANITIZE  # Enable runtime sanitizer (`address` or `thread`)
    --shared-libasan                   # Dynamically link AddressSanitizer runtime (requires `--sanitize`)
    --debug-info-language: string@$MOJO_DEBUG_LANGS  # DWARF language tag (`Mojo` or `C`)
    ...mojo-diag-flags
)

# Print Mojo CLI help, version, or manage compilation cache.
export extern mojo [
    (
        --version(-v)                  # Print Mojo compiler version
        | --print-cache-location       # Print path to Mojo compilation cache directory
        | --clear-cache                # Wipe Mojo compilation cache directory
        | --help(-h)                   # Display general Mojo CLI help
        | --help-hidden                # Display general help including hidden options
    )
]

# Launch interactive Mojo session when invoked with no subcommand or file.
export extern mojo []

# Compile and execute a `.mojo` file directly (`mojo [options] <file.mojo> [args...]`).
@options-first
@requires [--shared-libasan] [--sanitize]
export extern mojo [
    path: mojo-direct-file             # `.mojo` or `.🔥` source file to compile and run
    ...args: string                    # Command-line arguments forwarded to `main()`
    ...mojo-compile-flags
]

# Build and immediately execute a Mojo source file (`mojo run`).
@options-first
@requires [--shared-libasan] [--sanitize]
export extern "mojo run" [
    path: mojo-path-arg                # `.mojo` file to build and execute
    ...args: string                    # Runtime arguments forwarded to the Mojo program
    ...mojo-compile-flags
]

# Compile a Mojo source file into an executable, library, object, IR, or assembly (`mojo build`).
@requires [--shared-libasan] [--sanitize]
export extern "mojo build" [
    path: mojo-path-arg                # `.mojo` file to compile
    -o: path                           # Output file path for compiled artifact
    --emit: string@$MOJO_EMIT_KINDS    # Kind of output artifact to produce
    ...mojo-compile-flags
]

# Discover and run Mojo unit tests and doctests (`mojo test`).
@requires [--shared-libasan] [--sanitize]
export extern "mojo test" [
    ...paths: mojo-path-arg            # Test `.mojo` files or directories to run
    --co*: string                      # Extra compiler option string forwarded to test compilation
    --collect-only                     # Discover and list tests without running them
    --filter: string                   # Run only tests matching filter expression
    --only*: path                      # Restrict execution to explicit test paths
    -o: path                           # Write test report output to file
    --json                             # Emit test run results as JSON
    ...mojo-compile-flags
]

# Compile a directory of Mojo modules into a distributable `.mojopkg` package (`mojo package`).
export extern "mojo package" [
    source_dir: directory              # Directory containing `__init__.mojo` package sources
    -o: path                           # Output `.mojopkg` file path
    ...mojo-diag-flags
]

# Precompile a Mojo package directory into a binary package (`mojo precompile`).
export extern "mojo precompile" [
    source_dir: directory              # Directory containing Mojo package sources
    -o: path                           # Output precompiled package path
    ...mojo-diag-flags
]

# Compile and validate docstrings from a Mojo file or package (`mojo doc`).
export extern "mojo doc" [
    path: mojo-path-arg                # `.mojo` file or package directory to document
    -o: path                           # Output file path (`-` writes to stdout)
    --format: string@$MOJO_DOC_FORMATS  # Documentation output format (`json`, `markdown`, `html`)
    --docs-base-path: string           # URL base path prefix for generated documentation links
    ...mojo-diag-flags
]

# Format Mojo source files and directories (`mojo format`).
export extern "mojo format" [
    ...sources: mojo-path-arg          # `.mojo` files or directories to format
    --line-length(-l): int             # Maximum line length before wrapping (default 80)
    --check                            # Check formatting without modifying files and exit non-zero on diff
    --quiet(-q)                        # Suppress non-error output
    --help(-h)                         # Display command help information
    --help-hidden                      # Display help including hidden options
]

# Launch the interactive Mojo Read-Eval-Print Loop (`mojo repl`).
export extern "mojo repl" [
    --one-line(-o)*: string            # LLDB/REPL startup command to execute
    --source(-s): path                 # File of REPL/LLDB commands to read on startup
    --help(-h)                         # Display command help information
    --help-hidden                      # Display help including hidden options
]

# Launch the Mojo LLDB / `cuda-gdb` debugger or DAP server (`mojo debug`).
@options-first
@requires [--shared-libasan] [--sanitize]
export extern "mojo debug" [
    target?: mojo-path-arg             # `.mojo` file or compiled executable to debug
    ...runtime_args: string            # Runtime arguments passed to the debugged program
    (
        --pid: int@processes           # Attach debugger to running process ID
        | --process-name: string       # Attach debugger to running process by name
    )?
    --cuda-gdb                         # Debug GPU kernels using NVIDIA `cuda-gdb`
    --cuda-gdb-path: path              # Custom path to `cuda-gdb` binary
    --break-on-launch                  # Automatically break at GPU kernel launch (with `--cuda-gdb`)
    --vscode                           # Run DAP debug server for Visual Studio Code
    --rpc                              # Run JSON-RPC debug adapter server
    --terminal: string@$MOJO_TERMINALS  # Terminal launch mode (`console` or `dedicated`)
    --port: int                        # TCP port for RPC debug adapter server
    --stop-on-entry                    # Pause debugged program at entry point
    --init-command*: string            # Debugger command executed on session startup
    --X*: string                       # Raw flag forwarded directly to underlying LLDB / cuda-gdb
    ...mojo-compile-flags
]

# Demangle a mangled Mojo symbol identifier (`mojo demangle`).
export extern "mojo demangle" [
    name: string                       # Mangled Mojo symbol name to demangle
    --help(-h)                         # Display command help information
    --help-hidden                      # Display help including hidden options
]
