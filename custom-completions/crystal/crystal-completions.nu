# Completions for the Crystal compiler (`crystal`), modeled from `src/compiler/crystal/command.cr`.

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

# Project skeleton types for `crystal init`.
const CRYSTAL_INIT_TYPES = {
    lib: "Reusable Crystal library shard template"
    app: "Executable Crystal application template"
}

# Output serialization formats for `crystal tool` inspection commands.
const CRYSTAL_FORMATS = {
    text: "Human-readable text output (default)"
    json: "Machine-readable JSON output"
}

# Dependency graph serialization formats for `crystal tool dependencies`.
const CRYSTAL_DEP_FORMATS = {
    text: "Indented dependency tree (default)"
    json: "Structured JSON dependency graph"
    dot: "Graphviz DOT directed graph"
    mermaid: "Mermaid flowchart diagram"
    flat: "Flat newline-separated file list"
}

# Documentation formats for `crystal docs --format`.
const CRYSTAL_DOC_FORMATS = {
    html: "Static HTML API documentation website (default)"
    json: "Machine-readable JSON API documentation"
}

# Environment variables reported and queried by `crystal env`.
const CRYSTAL_ENV_VARS = {
    CRYSTAL_CACHE_DIR: "Directory storing cached incremental build artifacts"
    CRYSTAL_CACHE_KEEPALIVE: "Retention window for cached build directories"
    CRYSTAL_CACHE_ROTATE: "Cache rotation policy"
    CRYSTAL_EXEC_PATH: "Search path for crystal-* external subcommands"
    CRYSTAL_PATH: "Colon-separated search paths for required Crystal sources"
    CRYSTAL_VERSION: "Active Crystal compiler version"
    CRYSTAL_LIBRARY_PATH: "Colon-separated search paths for native C libraries"
    CRYSTAL_OPTS: "Default compiler options parsed before CLI arguments"
}

# Spec execution ordering modes for `crystal spec --order`.
const CRYSTAL_SPEC_ORDERS = {
    default: "Execute specs in declaration order"
    random: "Randomize spec execution order"
}

# Cursor location `path/to/file.cr:line:column` used by `crystal tool` commands.
type crystal-cursor = [file: path ":" line: int ":" col: int]

# Spec file path with optional `:line` filter (`spec/foo_spec.cr` or `spec/foo_spec.cr:42`).
type crystal-spec-target = [file: path (":" line: int)?]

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

# Full codegen and linker flags exported for reuse by `shards build` and `shards run`.
export type crystal-build-flags = (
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

# Crystal compiler, runner, spec driver, and developer tool suite (`crystal`).
@example "Run a Crystal file" "crystal <path_to_file_cr>"
export extern crystal [
    ...crystal-build-flags
    --version(-v)  # Print Crystal version and target triple
    file?: path  # Crystal source file (.cr) to compile and run directly
    --
    ...args: string  # Runtime arguments forwarded to the executed Crystal program
]

# Scaffold a new Crystal library shard (`lib`) or application (`app`).
@example "Create a project directory for a Crystal application" "crystal init app <application_name>"
export extern "crystal init" [
    --force(-f)  # Overwrite existing files in target directory
    --skip-existing(-s)  # Leave existing files untouched when initializing
    --help(-h)  # Display init usage help
    skeleton_type: string@$CRYSTAL_INIT_TYPES  # Project skeleton type (lib or app)
    name_or_dir: string | directory  # Project directory or package name
    dir?: directory  # Target directory when both NAME and DIR are given
]

# Compile Crystal source files into a native executable or cross-compiled object.
@example "Compile a file and all dependencies to a single executable" "crystal build <path_to_file_cr>"
export extern "crystal build" [
    ...crystal-build-flags
    --cross-compile  # Emit an object file and print the target link command for cross-compilation
    --target: string  # Target LLVM triple (e.g. x86_64-unknown-linux-musl, aarch64-apple-darwin)
    ...files: path  # Entry Crystal source files (.cr)
]

# Compile and immediately run a Crystal program in a temporary executable.
export extern "crystal run" [
    ...crystal-build-flags
    ...files: path  # Crystal source files (.cr)
    --
    ...args: string  # Runtime arguments passed to the executed program
]

# Generate static HTML or JSON API documentation from `./src` docstrings.
export extern "crystal docs" [
    ...crystal-no-codegen-flags
    --project-name: string  # Override project name shown in docs header
    --project-version: string  # Override project version shown in docs header
    --source-refname: string  # Git commit hash, branch, or tag for source code links
    --source-url-pattern: string  # URL template for 'View source' links
    --output(-o): directory  # Output directory for generated documentation (default: ./docs)
    --format(-f): string@$CRYSTAL_DOC_FORMATS  # Documentation output format (html or json)
    --json-config-url: string  # URL to versions.json configuration file
    --canonical-base-url: string  # Preferred base URL for rel="canonical" links
    --base-path: string  # Base URL path prefix for 404 asset resolution
    --sitemap-base-url(-b): string  # Base URL used to generate sitemap.xml
    --sitemap-priority: string  # Sitemap page priority (default: 1.0)
    --sitemap-changefreq: string  # Sitemap change frequency (default: never)
    ...files: path  # Specific Crystal files to document (defaults to ./src/**)
]

# Print Crystal compiler environment variables as shell assignments or raw values.
export extern "crystal env" [
    --help(-h)  # Display env usage help
    ...vars: string@$CRYSTAL_ENV_VARS  # Specific environment variable names to print
]

# Compile and evaluate Crystal code from an inline argument or standard input.
@example "Read Crystal source code from the command-line or `stdin`, and execute it" "crystal eval '<code>'"
export extern "crystal eval" [
    ...crystal-simple-flags
    source?: string  # Inline Crystal source expression to evaluate
    --
    ...args: string  # Runtime arguments available via ARGV
]

# Start the experimental interactive Crystal REPL interpreter (`crystal i`).
export extern "crystal interactive(i)" [
    --define(-D)*: string  # Define a compile-time flag
    --error-trace  # Display full error trace
    --no-color  # Disable ANSI colored output
    --prelude: string  # Custom prelude file
    --help(-h)  # Display REPL usage help
    file?: path  # Optional Crystal file to interpret instead of interactive prompt
    ...args: string  # Arguments passed to the interpreted script
]

# Launch the interactive browser-based Crystal playground server.
export extern "crystal play" [
    --port(-p): int  # TCP port for the playground HTTP server (default: 8080)
    --binding(-b): string  # IP address or hostname to bind the playground server
    --verbose(-v)  # Log detailed information for evaluated playground code
    --help(-h)  # Display playground usage help
    file?: path  # Initial Crystal file opened in the playground
]

# Compile and run Crystal specs from `spec/**/*_spec.cr`.
export extern "crystal spec" [
    ...crystal-simple-flags
    --link-flags*: string  # Additional flags passed to the system linker
    --example(-e): string  # Run only spec examples matching substring
    --line(-l): int  # Run only spec examples at the specified line number
    --profile  # Print the 10 slowest spec examples
    --fail-fast  # Abort spec suite immediately on first failure
    --location*: crystal-spec-target  # Run spec example at file:line
    --tag*: string  # Include `tag` or exclude `~tag` specs
    --list-tags  # List all tags declared across the spec suite
    --order: string@$CRYSTAL_SPEC_ORDERS | string  # Execution order ('random' or numeric seed)
    --junit_output: path  # Write JUnit XML test report to path
    --verbose(-v)  # Print each spec name as it runs
    --tap  # Emit Test Anything Protocol (TAP) output
    --color  # Force ANSI colored spec output
    --dry-run  # Discover specs without executing example bodies
    ...files: crystal-spec-target  # Spec files or directories (supports file_spec.cr:line)
    --
    ...runner_args: string  # Additional options forwarded directly to the spec binary
]

# Clear the Crystal incremental compiler cache directory.
export extern "crystal clear_cache" [
    --verbose(-v)  # Print cache path being cleared
    --help(-h)  # Display clear_cache usage help
]

# Print the Crystal compiler version and LLVM backend details.
export extern "crystal version" []

# Print Crystal usage summary.
export extern "crystal help" []

# Run Crystal source analysis, formatting, and macro inspection tools.
export extern "crystal tool" [
    --help(-h)  # List available Crystal tools
]

# Show inferred local variable types at a given `file.cr:line:col` cursor location.
export extern "crystal tool context" [
    ...crystal-no-codegen-flags
    --cursor(-c): crystal-cursor  # Target cursor location as file.cr:line:column
    --format(-f): string@$CRYSTAL_FORMATS  # Output format (text or json)
    ...files: path  # Root entry Crystal file(s) providing compilation context
]

# Show macro expansion output at a given `file.cr:line:col` cursor location.
export extern "crystal tool expand" [
    ...crystal-no-codegen-flags
    --cursor(-c): crystal-cursor  # Target macro call location as file.cr:line:column
    --format(-f): string@$CRYSTAL_FORMATS  # Output format (text or json)
    ...files: path  # Root entry Crystal file(s) providing compilation context
]

# Find concrete method implementations dispatched at a `file.cr:line:col` call site.
export extern "crystal tool implementations" [
    ...crystal-no-codegen-flags
    --cursor(-c): crystal-cursor  # Call-site cursor location as file.cr:line:column
    --format(-f): string@$CRYSTAL_FORMATS  # Output format (text or json)
    ...files: path  # Root entry Crystal file(s) providing compilation context
]

# Format Crystal source files or directories in canonical style.
export extern "crystal tool format" [
    --check  # Exit non-zero if any file is not formatted instead of writing changes
    --include(-i)*: path  # Explicitly include file or directory path
    --exclude(-e)*: path  # Exclude file or directory path (default: lib)
    --no-color  # Disable ANSI colored formatter output
    --show-backtrace  # Print full compiler backtrace if formatting fails
    --help(-h)  # Display formatter usage help
    ...paths: path  # Files or directories to format (or '-' for stdin)
]

# Print the class, struct, and module inheritance hierarchy of a Crystal program.
export extern "crystal tool hierarchy" [
    ...crystal-no-codegen-flags
    -e: string  # Filter displayed types by regular expression
    --format(-f): string@$CRYSTAL_FORMATS  # Output format (text or json)
    ...files: path  # Root Crystal source files
]

# Print inferred types of top-level variables in Crystal source files.
export extern "crystal tool types" [
    ...crystal-no-codegen-flags
    --format(-f): string@$CRYSTAL_FORMATS  # Output format (text or json)
    ...files: path  # Root Crystal source files
]

# Detect methods that are never called in the compiled program.
export extern "crystal tool unreachable" [
    ...crystal-no-codegen-flags
    --tallies  # Also report reachable methods along with call-site counts
    --check  # Exit with error status if any unreachable methods exist
    --include(-i)*: path  # Include only methods matching path filter
    --exclude(-e)*: path  # Exclude paths from unreachable report (default: lib)
    --format(-f): string@$CRYSTAL_FORMATS  # Output format (text or json)
    ...files: path  # Root Crystal source files
]

# Display the `require` file dependency tree of a Crystal program.
export extern "crystal tool dependencies" [
    ...crystal-no-codegen-flags
    --include(-i)*: path  # Include only required files matching path
    --exclude(-e)*: path  # Exclude required files matching path (default: lib)
    --verbose  # Display skipped and filtered require paths
    --format(-f): string@$CRYSTAL_DEP_FORMATS  # Output format
    ...files: path  # Root Crystal source files
]

# List all compile-time `flag?` names referenced across Crystal source paths.
export extern "crystal tool flags" [
    --no-color  # Disable ANSI colored output
    --help(-h)  # Display tool flags help
    ...paths: path  # Files or directories to scan for flag? calls
]

# Generate an LCOV macro code coverage report for a Crystal program.
export extern "crystal tool macro_code_coverage" [
    ...crystal-no-codegen-flags
    ...files: path  # Root Crystal source files
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
