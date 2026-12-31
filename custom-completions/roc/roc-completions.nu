# Completions for the Roc programming language CLI (`roc`), written in the completion language.

# Compilation target platforms accepted by `roc --target`.
const ROC_TARGETS = {
    system: "Native target matching the current host OS and CPU"
    "linux-x64": "Linux 64-bit x86-64"
    "linux-x32": "Linux 32-bit x86"
    "linux-arm64": "Linux 64-bit ARM (AArch64)"
    "macos-x64": "macOS 64-bit Intel x86-64"
    "macos-arm64": "macOS 64-bit Apple Silicon (ARM64)"
    "windows-x64": "Windows 64-bit x86-64"
    "windows-x32": "Windows 32-bit x86"
    "windows-arm64": "Windows 64-bit ARM64"
    wasm32: "32-bit WebAssembly"
    x86_64musl: "Linux x86-64 statically linked with musl"
    x86_64glibc: "Linux x86-64 dynamically linked with glibc"
    arm64musl: "Linux ARM64 statically linked with musl"
    arm64glibc: "Linux ARM64 dynamically linked with glibc"
    x86_64mac: "macOS x86-64 target alias"
    arm64mac: "macOS ARM64 target alias"
    x86_64win: "Windows x86-64 target alias"
    arm64win: "Windows ARM64 target alias"
}

# Linker strategies accepted by `roc --linker`.
const ROC_LINKERS = {
    surgical: "Roc surgical binary-patching linker (fast incremental link)"
    legacy: "Standard platform system linker (ld / lld)"
}

# Package archive compression formats accepted by `roc build --bundle`.
const ROC_BUNDLES = {
    ".tar.br": "Brotli-compressed tarball package bundle (recommended)"
    ".tar.gz": "Gzip-compressed tarball package bundle"
    ".tar": "Uncompressed tarball package bundle"
}

# Roc subcommands for `roc help`.
const ROC_SUBCOMMANDS = {
    build: "Build a binary or library from a .roc file"
    test: "Run top-level expect tests in a .roc module and imports"
    repl: "Launch the interactive Roc Read-Eval-Print Loop"
    run: "Run a .roc application even if non-fatal type errors remain"
    dev: "Type-check a .roc file and run it if there are no errors"
    format: "Format .roc files or directories to standard Roc style"
    version: "Print the Roc compiler version"
    check: "Type-check code for problems without building or running"
    docs: "Generate HTML documentation for a Roc package"
    glue: "Generate host-language glue bindings from a platform spec"
    "preprocess-host": "Preprocess a surgical-linker host binary (.rh / .rm)"
    "gen-stub-lib": "Generate a dynamic stub library for platform host linking"
    licenses: "Print third-party open-source license notices"
}

# Workspace `.roc` files in the current directory tree.
@refresh 5sec
export def roc-files []: nothing -> table<value: string, description: string> {
    try {
        glob "*.roc" --depth 3
        | each {|f|
            let rel = ($f | path relative-to $env.PWD)
            {value: $rel, description: "Roc module or application"}
        }
        | uniq-by value
    } catch { [] }
}

# Workspace `.roc` file stems (without `.roc` suffix) for strict direct-execution completion.
@refresh 5sec
export def roc-file-stems []: nothing -> table<value: string, description: string> {
    roc-files | update value {|r| $r.value | str replace --regex '\.roc$' '' }
}

# Direct `.roc` file argument (enforces `.roc` suffix under `extern --strict`).
type roc-direct-file = [stem: string@roc-file-stems ".roc"]

# `.roc` file or directory path for subcommands.
type roc-file-arg = string@roc-files | [file: path]

# Roc's compilation and optimization options
type roc-compile-flags = (
    (
        --optimize                     # Optimize compiled program for maximum execution speed
        | --opt-size                   # Optimize compiled program for small binary size
        | --dev                        # Fast development backend compilation
    )?
    --max-threads: int                 # Limit number of worker threads used during compilation
    --emit-llvm-ir                     # Emit `.ll` file containing LLVM IR of the program
    --profiling                        # Retain debug symbols even in optimized builds
    --profile: path                    # Write compilation performance profile data to path
    --stats                            # Print compiler phase memory and throughput statistics
    --time                             # Print detailed compilation phase timings
    --linker: string@$ROC_LINKERS      # Linker backend (`surgical` or `legacy`)
    --prebuilt-platform[=]: bool       # Use prebuilt platform host binary without rebuilding host
    --build-host                       # Force rebuilding the platform host from source
    --suppress-build-host-warning      # Silence warning when rebuilding platform host
    --fuzz                             # Instrument compiled binary for `roc-fuzz` coverage
    --help(-h)                         # Print help information
)

# Print Roc CLI help or version.
export extern roc [
    (
        --help(-h)                     # Print Roc CLI usage help
        | --version(-V)                # Print Roc compiler version
    )
]

# Run default `main.roc` in current directory (`roc [OPTIONS]`).
export extern roc [
    ...roc-compile-flags
]

# Compile and run a `.roc` application directly (`roc [OPTIONS] <ROC_FILE> [ARGS_FOR_APP]...`).
@options-first
export extern roc [
    roc_file: roc-direct-file          # `.roc` application file to run
    ...args_for_app: string            # Arguments forwarded to the Roc application
    ...roc-compile-flags
]

# Build a binary, library, or package bundle from a `.roc` file without running it.
@at-most-one [--bundle --target]
export extern "roc build" [
    roc_file?: roc-file-arg            # `.roc` file to compile (defaults to main.roc)
    --output: path                     # Full output path for compiled binary or directory (trailing `/`)
    --target: string@$ROC_TARGETS      # Cross-compilation target architecture and OS
    --bundle: string@$ROC_BUNDLES      # Package `.roc` library as a `.tar.br`, `.tar.gz`, or `.tar` archive
    --lib                              # Build a C-compatible shared/static library instead of an executable
    --no-link                          # Emit unlinked `.o` object file without running the linker
    --wasm-stack-size-kb: int          # Stack size in KiB for `wasm32` target (with `--dev`)
    --verbose                          # Print detailed build and linking steps
    ...roc-compile-flags
]

# Run all top-level `expect` tests in a module and its imported modules.
export extern "roc test" [
    ...roc_files: roc-file-arg         # `.roc` files or directories to test (defaults to main.roc)
    --main: path                       # Main `.roc` app/package file used to resolve dependencies
    --verbose                          # Print per-module test counts and durations
    ...roc-compile-flags
    --
    ...args_for_app: string            # Arguments passed into the test platform runner
]

# Launch the interactive Roc Read-Eval-Print Loop (REPL).
export extern "roc repl" [
    --no-color                         # Disable ANSI color escape sequences in REPL output
    --no-header                        # Omit welcome banner on REPL startup
    --help(-h)                         # Print help information
]

# Compile and run a `.roc` file even if recoverable type errors exist.
@options-first
export extern "roc run" [
    roc_file?: roc-file-arg            # `.roc` application file to run (defaults to main.roc)
    ...args_for_app: string            # Arguments passed into the running Roc application
    ...roc-compile-flags
]

# Type-check a `.roc` file and run it if there are no errors.
@options-first
export extern "roc dev" [
    roc_file?: roc-file-arg            # `.roc` application file to check and run (defaults to main.roc)
    ...args_for_app: string            # Arguments passed into the running Roc application
    ...roc-compile-flags
]

# Format `.roc` files or directories using canonical Roc formatting.
export extern "roc format" [
    ...paths: roc-file-arg             # `.roc` files or directories to format (defaults to current directory)
    --check                            # Verify files are formatted and exit non-zero if changes are needed
    --migrate                          # Upgrade syntax to latest preferred Roc style
    --stdin                            # Read Roc source code to format from standard input
    --stdout                           # Write formatted Roc source code to standard output
    --help(-h)                         # Print help information
]

# Annotate all unannotated top-level definitions in a `.roc` file.
export extern "roc format annotate" [
    roc_file?: roc-file-arg            # `.roc` file to annotate (defaults to main.roc)
    --help(-h)                         # Print help information
]

# Print the Roc compiler version string.
export extern "roc version" [
    --help(-h)                         # Print help information
]

# Type-check a `.roc` file for errors without building or running it.
export extern "roc check" [
    roc_file?: roc-file-arg            # `.roc` file to check (defaults to main.roc)
    --main: path                       # Main `.roc` app/package module to resolve dependencies from
    --time                             # Print detailed frontend phase timings
    --stats                            # Print type-checking statistics
    --max-threads: int                 # Maximum number of threads used during checking
    --help(-h)                         # Print help information
]

# Generate HTML documentation for a Roc package.
export extern "roc docs" [
    roc_file?: roc-file-arg            # Package main `.roc` file (defaults to main.roc)
    --output: directory                # Output directory for generated documentation (defaults to `generated-docs`)
    --root-dir: string                 # URL path prefix for links inside generated documentation
    --help(-h)                         # Print help information
]

# Generate glue bindings between a platform's Roc API and its host language.
export extern "roc glue" [
    glue_spec: path                    # Glue `.roc` specification describing output bindings
    glue_dir: directory                # Target directory where generated glue files are written
    roc_file?: roc-file-arg            # Platform `.roc` file whose exposed types are translated
    --dev                              # Compile glue generator using fast dev backend
    --linker: string@$ROC_LINKERS      # Linker backend (`surgical` or `legacy`)
    --help(-h)                         # Print help information
]

# Run the surgical linker preprocessor to generate `.rh` and `.rm` host metadata files.
export extern "roc preprocess-host" [
    host: path                         # Host executable linked dynamically against stub library
    platform: path                     # Path to `platform/main.roc`
    lib: path                          # Stubbed application shared library (`roc build --lib`)
    --target: string@$ROC_TARGETS      # Target architecture and OS triple
    --verbose                          # Print detailed host preprocessing diagnostics
    --help(-h)                         # Print help information
]

# Generate a stub dynamic library from a platform for host linking.
export extern "roc gen-stub-lib" [
    roc_file?: roc-file-arg            # Platform or application `.roc` entry file
    --output: path                     # Output path for generated stub dynamic library
    --target: string@$ROC_TARGETS      # Target architecture and OS triple
    --verbose                          # Print detailed stub generation diagnostics
    --help(-h)                         # Print help information
]

# Print third-party open-source license notices bundled with Roc.
export extern "roc licenses" [
    --help(-h)                         # Print help information
]

# Print help for Roc or a specific Roc subcommand.
export extern "roc help" [
    subcommand?: string@$ROC_SUBCOMMANDS  # Subcommand to display help for
]
