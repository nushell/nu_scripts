# Completions for `grain`, the Grain WebAssembly compiler, WASI runner, formatter, doc generator,
# and LSP server, plus standalone compiler binaries (`grainc`, `graindoc`, `grainformat`, `grainlsp`).
# Checked against grain-lang/grain main (`cli/bin/grain.js`, `cli/bin/exec.js`,
# `compiler/src/utils/config.re`, `compiler/grainc/grainc.re`, `compiler/graindoc/graindoc.re`,
# `compiler/grainformat/grainformat.re`, and `compiler/grainlsp/grainlsp.re`).
# Load with `use grain-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const GRAIN_PROFILES = {
    debug: "Compile with development profile (default)"
    release: "Compile with production optimization profile"
}

const GRAIN_CMDLINER_HELP_FMT = {
    auto: "Pager when stdout is a TTY, plain text otherwise (default)"
    pager: "Display manual page through system pager"
    groff: "Emit raw groff manpage markup"
    plain: "Emit plain unformatted text"
}

def complete-grain-env-names [] {
    $env | columns | sort
}

type grain-library-spec = [name: string "=" dir: directory]
type grain-preopen-dir = [guest: directory ("=" host: directory)?]
type grain-env-binding = [name: string@complete-grain-env-names "=" value: text]
type grain-memory-addr = ["0x" hex: string] | int

# Shared options added to every `GrainCommand` in `cli/bin/grain.js`.
type grain-cli-shared-flags = (
    --help(-h)  # Display command help and exit
    --include-dirs(-I)*: list<directory>  # Additional dependency include directories (comma-separated)
    --library(-L)*: list<grain-library-spec>  # Named library mappings (`-L name1=dir1,name2=dir2`)
    --stdlib(-S): directory  # Override path to the Grain standard library directory
    --target-dir: directory  # Directory where build artifacts are written (default: target)
    --project-root: directory@cwd  # Project root directory
    --initial-memory-pages: int  # Initial number of 64KiB WebAssembly linear memory pages
    --maximum-memory-pages: int  # Maximum number of 64KiB WebAssembly linear memory pages
    --import-memory  # Import WebAssembly linear memory from `env.memory`
    --elide-type-info  # Omit runtime type metadata used by `toString`/`print`
    --release  # Compile using the release profile (`--profile=release`)
    --no-wasm-tail-call  # Disable WebAssembly tail-call optimization
    --debug  # Compile with debugging information and DWARF/name sections
    --wat  # Also emit a WebAssembly Text (`.wat`) file alongside `.wasm`
    --hide-locs  # Hide source locations from intermediate IR dumps under `--verbose`
    --no-color  # Disable ANSI colored diagnostic output
    --no-bulk-memory  # Polyfill WebAssembly bulk-memory instructions
    --wasi-polyfill: path  # Path to custom WASI runtime polyfill `.gr` file
    --no-pervasives  # Do not automatically open the Grain `Pervasives` module
    --memory-base: grain-memory-addr  # Base byte address for the Grain runtime heap (default: 0x400)
    --source-map  # Generate WebAssembly source maps
    --strict-sequence  # Require non-`Void` sequenced expressions to be explicitly ignored
    --verbose  # Print compiler pass diagnostics and backtraces
)

# Shared Cmdliner `Grain_utils.Config.with_cli_options` flags on standalone OCaml binaries.
type grain-native-config-flags = (
    --help[=]: string@$GRAIN_CMDLINER_HELP_FMT  # Show manual page in FMT
    --version  # Print tool version information and exit
    --profile: string@$GRAIN_PROFILES  # Compilation profile (`debug` or `release`)
    --include-dirs(-I)*: list<directory>  # Directories of precompiled Grain object files
    --library(-L)*: list<grain-library-spec>  # Named library mappings (`-L name=dir`)
    --stdlib: directory  # Path to the Grain standard library directory (`GRAIN_STDLIB`)
    --project-root: directory@cwd  # Root directory of the Grain project
    --target-dir: directory  # Directory where compiled artifacts are written
    --initial-memory-pages: int  # Initial number of WebAssembly memory pages
    --maximum-memory-pages: int  # Maximum number of WebAssembly memory pages
    --import-memory  # Import linear memory from `env.memory`
    --no-link  # Disable static linking of `.gr.wasm` object files
    --no-wasm-tail-call  # Disable WebAssembly tail-call optimization
    --strict-sequence  # Enable strict expression sequencing checks
    --debug  # Compile with debugging information and backtraces
    --wat  # Emit WebAssembly Text (`.wat`) output alongside binary `.wasm`
    --verbose  # Print critical diagnostics across compilation stages
    --hide-locs  # Hide source locations from intermediate trees under `--verbose`
    --no-color  # Disable colored diagnostic output
    --no-pervasives  # Do not automatically import `Pervasives`
    --no-bulk-memory  # Disable WebAssembly bulk-memory operations
    --wasi-polyfill: path  # Custom WASI implementation file
    --use-start-section  # Replace `_start` export with a WebAssembly `start` section when linking
    --elide-type-info  # Omit runtime type metadata used by `toString`/`print`
    --memory-base: grain-memory-addr  # Start byte address for the Grain runtime heap (default: 0x400)
    --source-map  # Generate WebAssembly source maps
)

# --- `grain` CLI (`cli/bin/grain.js`) -------------------------------------------------------------

# Print Grain CLI version or top-level help
export extern grain [
    --version(-v)  # Output the current Grain CLI version
    --help(-h)  # Display top-level usage and options
]

# Compile and immediately run a Grain `.gr` source file via the built-in WASI runner
export extern grain [
    --version(-v)  # Output the current Grain CLI version
    ...grain-cli-shared-flags
    -o: path  # Output `.wasm` filename before running
    --dir*: grain-preopen-dir  # Preopen directory for WASI (`<dir>` or `<guest>=<host>`)
    --env*: grain-env-binding  # WASI environment variable (`NAME=VALUE`)
    file: path  # Grain source file (`.gr`) to compile and run
    --
    ...args: string  # Arguments forwarded after `--` to the WASI guest program
]

# Compile a Grain `.gr` program into a WebAssembly `.wasm` module
export extern "grain compile" [
    ...grain-cli-shared-flags
    -o: path  # Output `.wasm` filename
    --single-file  # Compile a single file without compiling dependencies
    --use-start-section  # Replace `_start` export with a WebAssembly `start` section during linking
    --no-link  # Disable static linking into a standalone `.wasm` binary
    file: path  # Grain source file (`.gr`) to compile
]

# Execute a compiled `.wasm` module via Grain's WASI preview1 runner
export extern "grain run" [
    ...grain-cli-shared-flags
    --dir*: grain-preopen-dir  # Preopen directory for WASI (`<dir>` or `<guest>=<host>`)
    --env*: grain-env-binding  # WASI environment variable (`NAME=VALUE`)
    file: path  # Compiled WebAssembly module (`.wasm`) to run
    --
    ...args: string  # Arguments forwarded after `--` to the WASI guest program
]

# Start the Grain Language Server Protocol (LSP) server over stdio
export extern "grain lsp" [
    ...grain-cli-shared-flags
]

# Generate Markdown documentation from Grain docblocks in a file or directory
export extern "grain doc" [
    ...grain-cli-shared-flags
    --current-version: string  # Current version string for `@since` and `@history` doc tags
    -o: path  # Output Markdown file or output directory (required for directory input)
    target: path  # Grain `.gr` file or directory of `.gr` files
]

# Format a Grain `.gr` source file or directory of source files
export extern "grain format" [
    ...grain-cli-shared-flags
    -o: path  # Output `.gr` file or output directory (stdout when omitted on a single file)
    target: path  # Grain `.gr` file or directory of `.gr` files
]

# --- Standalone Grain Compiler Binaries (`grainc`, `graindoc`, `grainformat`, `grainlsp`) --------

# Standalone Grain-to-WebAssembly compiler (`compiler/grainc/grainc.re`)
export extern grainc [
    ...grain-native-config-flags
    --single-file  # Compile a single file without compiling dependencies
    -o: path  # Output `.wasm` filename
    file?: path  # Grain source file (`.gr`) to compile
]

# Standalone Grain Markdown documentation generator (`compiler/graindoc/graindoc.re`)
export extern graindoc [
    ...grain-native-config-flags
    --current-version: string  # Current version string for `@since` and `@history` doc tags
    -o: path  # Output Markdown file or directory
    target?: path  # Grain `.gr` file or directory to document
]

# Standalone Grain source code formatter (`compiler/grainformat/grainformat.re`)
export extern grainformat [
    ...grain-native-config-flags
    -o: path  # Output `.gr` file or directory
    target?: path  # Grain `.gr` file or directory to format
]

# Standalone Grain Language Server Protocol binary (`compiler/grainlsp/grainlsp.re`)
export extern grainlsp [
    ...grain-native-config-flags
]
