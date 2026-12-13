# Completions for `inko`, the Inko compiler and package manager, written in the completion language.
# Checked against inko-lang/inko main (`inko/src/command/**/*.rs`, `compiler/src/{config,target}.rs`,
# and `compiler/src/pkg/manifest.rs`).
# Load with `use inko-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const INKO_FORMATS = {
    text: "Human-readable diagnostics with ANSI colors (default)"
    plain: "Human-readable diagnostics without ANSI colors"
    json: "Machine-readable JSON diagnostics"
}

const INKO_TARGETS = {
    amd64-freebsd-native: "64-bit x86 FreeBSD"
    amd64-linux-gnu: "64-bit x86 Linux (glibc)"
    amd64-linux-musl: "64-bit x86 Linux (musl libc)"
    arm64-linux-gnu: "64-bit ARM Linux (glibc)"
    arm64-linux-musl: "64-bit ARM Linux (musl libc)"
    amd64-mac-native: "64-bit x86 macOS"
    arm64-mac-native: "Apple Silicon (64-bit ARM) macOS"
}

const INKO_LINKERS = {
    system: "Always use the platform's default system linker"
    lld: "Always use LLVM's LLD linker"
    mold: "Always use the Mold linker"
    zig: "Always use `zig cc` as cross-linker"
}

const INKO_TIMINGS = {
    basic: "Display summary compilation pass timings"
    full: "Display detailed per-module compilation timings"
}

const INKO_PRINT_VALUES = {
    target: "Print the host's native target triple"
    std: "Print the path to the Inko standard library"
    runtimes: "Print directories searched for target runtime libraries"
}

# Parse declared dependencies from `inko.pkg` (`require <url> <version> <checksum>`).
@refresh --watch [inko.pkg]
def inko-deps []: nothing -> table<value: string, description: string> {
    if not ("inko.pkg" | path exists) { return [] }
    try {
        open --raw "inko.pkg"
        | lines
        | each {|line|
            let trimmed = ($line | str trim)
            if ($trimmed | is-empty) or ($trimmed | str starts-with "#") {
                []
            } else {
                let m = ($trimmed | parse --regex '^require\s+(?<url>\S+)\s+(?<ver>\S+)\s+(?<sum>[0-9a-fA-F]{40})$')
                if ($m | is-empty) {
                    []
                } else {
                    let row = ($m | first)
                    let short = ($row.url | str replace --regex '^https://(?=(?:github\.com|gitlab\.com|codeberg\.org)/)' '')
                    if $short != $row.url {
                        [
                            {value: $short, description: $"Dependency v($row.ver)"}
                            {value: $row.url, description: $"Dependency v($row.ver)"}
                        ]
                    } else {
                        [{value: $row.url, description: $"Dependency v($row.ver)"}]
                    }
                }
            }
        }
        | flatten
        | uniq-by value
    } catch { [] }
}

type inko-define = [module: text "." constant: string "=" (value: text)?]
type inko-dep-uri = string@inko-deps.value | string

# --- inko -----------------------------------------------------------------------------------------

# Compiler, test runner, formatter, and package manager for the Inko programming language.
export extern inko [
    --help(-h)  # Show general usage message
    --version(-v)  # Print the Inko compiler version
]

# Compile an Inko source file or all project executables in `src/`.
export extern "inko build" [
    --help(-h)  # Show command help
    --format(-f): string@$INKO_FORMATS  # Output format for compiler diagnostics
    --target(-t): string@$INKO_TARGETS  # Target platform triple to compile for
    --include(-i)*: directory  # Additional source directory to search for modules
    --release  # Perform an optimized release build
    --static  # Statically link imported C libraries
    --timings[=]: string@$INKO_TIMINGS  # Display time spent in compiler stages (`basic` or `full`)
    --threads: int  # Number of threads for parallel compilation
    --linker: string@$INKO_LINKERS | string@command  # Linker backend (`system`, `lld`, `mold`, `zig`, or custom executable)
    --linker-arg*: string  # Extra argument forwarded to the linker
    --no-incremental  # Disable incremental compilation caches
    --no-escape  # Disable escape analysis optimization
    --define(-d)*: inko-define  # Override a public compile-time constant (`mod.CONST=VALUE`)
    --dot  # Write MIR of every module as Graphviz DOT files
    --mir  # Write MIR of every module as plain-text files
    --verify  # Verify compiler IR invariants across build stages
    --write-llvm  # Write generated LLVM IR files to disk
    --escape-stats  # Print escape analysis statistics
    --escapes: string  # Print escape analysis allocations for the specified module
    --no-codegen  # Skip machine-code generation
    file?: path  # Optional `.inko` entry file (defaults to all files in `src/`)
]

# Type-check a project or a single Inko source file without generating code.
export extern "inko check" [
    --help(-h)  # Show command help
    --format(-f): string@$INKO_FORMATS  # Output format for compiler diagnostics
    --target(-t): string@$INKO_TARGETS  # Target platform triple to check against
    --include(-i)*: directory  # Additional source directory to search for modules
    file?: path  # Optional `.inko` source file to check
]

# Compile and immediately run an Inko source file, forwarding trailing arguments to the program.
@options-first
export extern "inko run" [
    --help(-h)  # Show command help
    --release  # Perform an optimized release build before running
    --format(-f): string@$INKO_FORMATS  # Output format for compiler diagnostics
    --include(-i)*: directory  # Additional source directory to search for modules
    --static  # Statically link imported C libraries
    --directory: string  # Custom temporary build directory name
    file: path  # `.inko` source file to compile and run
    ...args: string  # Arguments passed to the compiled executable
]

# Compile and run unit tests located in `./test`.
export extern "inko test" [
    --help(-h)  # Show command help
    --target(-t): string@$INKO_TARGETS  # Target platform triple to compile tests for
    --release  # Compile tests in release mode
    --threads: int  # Number of threads for compilation and test execution
    --verify  # Verify compiler IR invariants across build stages
    filter?: string  # Substring filter passed to `std.test.Tests`
    --
    ...args: string  # Extra arguments forwarded to the test executable
]

# Format Inko source files in place, format stdin (`-`), or check formatting.
export extern "inko fmt" [
    --help(-h)  # Show command help
    --check(-c)  # Check for formatting differences without modifying files
    --threads: int  # Number of threads when checking multiple files
    ...files: path | string@["-"]  # `.inko` files to format, or `-` to read from stdin
]

# Generate JSON documentation metadata for the current project.
export extern "inko doc" [
    --help(-h)  # Show command help
    --format(-f): string@$INKO_FORMATS  # Output format for compiler diagnostics
    --private(-p)  # Include private symbols in generated documentation
    --dependencies(-d)  # Include third-party dependencies in generated documentation
]

# Print compiler configuration paths or target triple to stdout.
export extern "inko print" [
    --help(-h)  # Show command help
    value: string@$INKO_PRINT_VALUES  # Value to print (`target`, `std`, or `runtimes`)
]

# Create a new Inko executable or library project.
export extern "inko init" [
    --help(-h)  # Show command help
    --lib  # Initialize a library project instead of an executable
    --github  # Generate a GitHub Actions CI workflow
    --codeberg  # Generate a Codeberg/Forgejo CI workflow
    name: directory | string  # Project directory name, or `.` for current directory
]

# List all supported compilation target triples.
export extern "inko targets" [
    --help(-h)  # Show command help
]

# Manage cross-compilation target runtimes.
export extern "inko runtime" [
    --help(-h)  # Show command help
]

# Download and install the prebuilt runtime for a target triple.
export extern "inko runtime add" [
    --help(-h)  # Show command help
    target: string@$INKO_TARGETS  # Target triple to install runtime for
]

# Remove an installed cross-compilation target runtime.
export extern "inko runtime remove" [
    --help(-h)  # Show command help
    target: string@$INKO_TARGETS  # Installed target triple to remove
]

# List supported target triples and highlight installed runtimes.
export extern "inko runtime list" [
    --help(-h)  # Show command help
]

# Manage project dependencies declared in `inko.pkg`.
export extern "inko pkg" [
    --help(-h)  # Show command help
]

# Add or update a dependency (or minimum `inko` version) in `inko.pkg`.
export extern "inko pkg add" [
    --help(-h)  # Show command help
    uri: string@[inko] | inko-dep-uri  # Package repository URI (e.g. `github.com/org/pkg`) or `inko`
    version?: string  # Version number (e.g. `1.2.3`; defaults to latest tag)
]

# Remove a dependency entry from `inko.pkg`.
export extern "inko pkg remove" [
    --help(-h)  # Show command help
    uri?: inko-dep-uri  # Package repository URI to remove
]

# Download required dependencies into `dep/` and prune unused ones.
export extern "inko pkg sync" [
    --help(-h)  # Show command help
]

# Update one or all dependencies in `inko.pkg` to their latest compatible tags.
export extern "inko pkg update" [
    --help(-h)  # Show command help
    --major(-m)  # Allow updating across major version boundaries
    package?: inko-dep-uri  # Specific dependency URI to update (defaults to all)
]
