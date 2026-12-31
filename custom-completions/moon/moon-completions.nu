# Completions for `moon`, the MoonBit build system and package manager, written in the completion language.
# Checked against moonbitlang/moon main (crates/moon/src/cli.rs, build_flags.rs, run.rs, shell_completion.rs).
# Load with `use moon-completions.nu *`.

# --- Sources --------------------------------------------------------------------------------------

const MOON_TARGETS = {
    wasm: "WebAssembly linear-memory backend"
    wasm-gc: "WebAssembly GC backend"
    js: "JavaScript backend"
    native: "Native C/machine-code backend"
    llvm: "Experimental LLVM backend"
    all: "All standard backends (wasm, wasm-gc, js, native)"
}

const MOON_SINGLE_TARGETS = {
    wasm: "WebAssembly linear-memory backend"
    wasm-gc: "WebAssembly GC backend"
    js: "JavaScript backend"
    native: "Native C/machine-code backend"
    llvm: "Experimental LLVM backend"
}

const MOON_DIAG_LEVELS = {
    info: "Render info, warning, and error no-location diagnostics"
    warn: "Render warning and error no-location diagnostics"
    error: "Render only error no-location diagnostics (default)"
}

const MOON_UNSTABLE_FEATURES = {
    rr_export_module_graph: "Export the module dependency graph DOT file"
    rr_export_package_graph: "Export the package dependency graph DOT file"
    rr_export_build_plan: "Export the Rupes Recta build plan graph"
    rr_n2_explain: "Ask n2 to explain rebuild reasons"
    wasi_link: "Pass -wasi for WASI-oriented run/test/main Wasm builds"
}

const MOON_SHELLS = {
    options: {case_sensitive: false}
    completions: {
        bash: "Bourne Again SHell"
        elvish: "Elvish shell"
        fish: "Friendly Interactive SHell"
        powershell: "PowerShell"
        zsh: "Z shell"
    }
}

# Parse the current module name from `moon.mod` or `moon.mod.json`.
def moon-read-module-name [dir: string]: nothing -> string {
    let mod_json = ($dir | path join "moon.mod.json")
    if ($mod_json | path exists) {
        return (try { open --raw $mod_json | from json | get -o name | default "" } catch { "" })
    }
    let mod_dsl = ($dir | path join "moon.mod")
    if ($mod_dsl | path exists) {
        let m = (
            try {
                open --raw $mod_dsl
                | lines
                | parse --regex '^\s*name\s*=\s*"(?<name>[^"]+)"'
                | get -o name
                | default []
            } catch { [] }
        )
        return ($m | first | default "")
    }
    ""
}

# Check whether a relative directory sits inside a nested child MoonBit module.
def moon-in-nested-module [cwd: string, rel_dir: string]: nothing -> bool {
    if ($rel_dir | is-empty) or $rel_dir == "." { return false }
    let parts = ($rel_dir | path split)
    mut cur = $cwd
    for seg in $parts {
        $cur = ($cur | path join $seg)
        if (($cur | path join "moon.mod") | path exists) or (($cur | path join "moon.mod.json") | path exists) {
            return true
        }
    }
    false
}

# Installed dependencies declared in `moon.mod` or `moon.mod.json`.
@refresh --watch [moon.mod moon.mod.json]
def moon-deps []: nothing -> table<value: string, description: string> {
    let json_rows = if ("moon.mod.json" | path exists) {
        let cfg = (try { open --raw "moon.mod.json" | from json } catch { {} })
        let deps = (
            $cfg | get -o deps | default {} | transpose value ver
            | each {|r| {value: $r.value, description: $"Dependency (($r.ver | into string))"} }
        )
        let tdeps = (
            $cfg | get -o "test-deps" | default {} | transpose value ver
            | each {|r| {value: $r.value, description: $"Test dependency (($r.ver | into string))"} }
        )
        $deps | append $tdeps
    } else { [] }

    let dsl_rows = if ("moon.mod" | path exists) {
        try {
            open --raw "moon.mod"
            | lines
            | each {|line|
                let trimmed = ($line | str trim)
                if ($trimmed =~ '^name\s*=') or ($trimmed =~ '^version\s*=') or ($trimmed =~ '^source\s*=') {
                    []
                } else {
                    let at_form = ($trimmed | parse --regex '"(?<mod>[A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+)@(?<ver>[^"]+)"')
                    if not ($at_form | is-empty) {
                        $at_form | each {|m| {value: $m.mod, description: $"Dependency (($m.ver))"} }
                    } else {
                        let kv_form = ($trimmed | parse --regex '"(?<mod>[A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+)"\s*:\s*"(?<ver>[^"]+)"')
                        $kv_form | each {|m| {value: $m.mod, description: $"Dependency (($m.ver))"} }
                    }
                }
            }
            | flatten
        } catch { [] }
    } else { [] }

    $json_rows | append $dsl_rows | uniq-by value
}

# Local packages discovered from `moon.pkg` and `moon.pkg.json` manifests in the active module.
@refresh --watch [moon.mod moon.mod.json moon.work moon.pkg moon.pkg.json]
def moon-packages []: nothing -> table<value: string, path: string, description: string> {
    try {
        let cwd = $env.PWD
        let mod_name = (moon-read-module-name $cwd)
        let manifests = (
            glob "moon.{pkg,pkg.json}"
            | append (glob "*/moon.{pkg,pkg.json}")
            | append (glob "*/*/moon.{pkg,pkg.json}")
            | append (glob "*/*/*/moon.{pkg,pkg.json}")
        )
        $manifests
        | each {|p|
            let rel_dir = ($p | path dirname | path relative-to $cwd)
            if (moon-in-nested-module $cwd $rel_dir) {
                []
            } else {
                let norm_dir = if ($rel_dir | is-empty) { "." } else { $rel_dir }
                let fqn = if ($mod_name | is-empty) {
                    $norm_dir
                } else if $norm_dir == "." {
                    $mod_name
                } else {
                    $"($mod_name)/($norm_dir)"
                }
                let is_main = (
                    try {
                        let raw = (open --raw $p)
                        ($raw =~ '"is-main"\s*:\s*true') or ($raw =~ '"is_main"\s*:\s*true') or ($raw =~ 'kind\s*:\s*"executable"') or ($raw =~ 'is_main\s*=\s*true')
                    } catch { false }
                )
                let kind_desc = if $is_main { $"Main package (($norm_dir))" } else { $"Package (($norm_dir))" }
                [{value: $fqn, path: $norm_dir, description: $kind_desc}]
            }
        }
        | flatten
        | uniq-by value
    } catch { [] }
}

type moon-dep-or-any = string@moon-deps.value | string
type moon-pkg-name = string@moon-packages.value | string
type moon-pkg-path = path | string@moon-packages.path
type moon-run-target = path | string@moon-packages.path | string@["-"]

# Common Moon options inherited by non-delegated subcommands (excluded from `new`, `testcli`, `ide`).
type moon-common-flags = (
    --target-dir: directory  # Override build output directory (default: _build)
    --quiet(-q)  # Suppress progress and warning output
    --verbose(-v)  # Increase logging verbosity
    --trace  # Trace program execution
    --dry-run  # Preview planned actions without executing them
)

# Shared compiler and diagnostic flags (`BuildFlags`).
type moon-build-flags = (
    --debug(-g)  # Emit debug information
    --release  # Compile in release mode
    --strip  # Enable stripping debug information
    --no-strip  # Disable stripping debug information
    --target: list<string@$MOON_TARGETS>  # Select output target backend(s)
    --enable-coverage  # Enable coverage instrumentation
    --sort-input  # Sort input files deterministically
    --output-wat  # Output WebAssembly text alongside binary
    --deny-warn(-d)  # Treat all warnings as errors
    --no-render  # Emit raw diagnostics instead of human-readable rendering
    --output-json  # Output diagnostics in JSON format
    --warn-list: string  # Configure warning list (e.g. -27,+unused_value)
    --enable-value-tracing  # Enable runtime value tracing
    --jobs(-j): int  # Maximum number of parallel build jobs
    --render-no-loc: string@$MOON_DIAG_LEVELS  # Minimum diagnostic level for no-location messages
    --diagnostic-limit: int  # Maximum number of rendered diagnostics
)

# --- moon -----------------------------------------------------------------------------------------

# The build system and package manager for MoonBit.
export extern moon [
    -C: directory@cwd  # Change working directory before running command
    ...moon-common-flags
    --unstable-feature(-Z): list<string@$MOON_UNSTABLE_FEATURES>  # Comma-separated unstable MoonBuild feature gates
    --version(-V)  # Print all version information and exit
    --help(-h)  # Print help
]

# Create a new MoonBit module (forwards all arguments to the SDK project generator `moon_new.wasm`).
export extern "moon new" []

# Build the current package or selected paths.
@at-most-one [--debug --release]
@at-most-one [--strip --no-strip]
@at-most-one [--no-render --output-json]
export extern "moon build" [
    ...moon-common-flags
    ...moon-build-flags
    --frozen  # Skip dependency syncing, assuming local dependencies are up to date
    --watch(-w)  # Watch filesystem and rebuild on changes
    --help(-h)  # Print help
    ...paths: moon-pkg-path  # Package directories or standalone .mbtx script
]

# Type-check the current package without building object files.
@at-most-one [--debug --release]
@at-most-one [--strip --no-strip]
@at-most-one [--no-render --output-json]
export extern "moon check" [
    ...moon-common-flags
    ...moon-build-flags
    --frozen  # Skip dependency syncing
    --watch(-w)  # Watch filesystem and re-check on changes
    --patch-file: path  # Patch file to apply when checking a single package
    --explain  # Explain diagnostic error codes in detail
    --fmt  # Check whether source code is properly formatted
    --json  # Emit one complete JSON check report to stdout
    --no-mbti  # Do not update pkg.generated.mbti interface files
    --help(-h)  # Print help
    ...paths: moon-pkg-path  # Package directories, .mbt/.mbt.md selectors, or .mbtx file
]

# Apply compiler and package-manifest fixes (experimental).
export extern "moon fix" [
    ...moon-common-flags
    --target: list<string@$MOON_TARGETS>  # Target backends to check when computing fixes
    --warn-list: string  # Configure warning list (e.g. -27)
    --jobs(-j): int  # Maximum number of parallel jobs
    --frozen  # Skip dependency syncing
    --diff  # Preview first round of fixes as a unified diff without writing
    --help(-h)  # Print help
    ...paths: moon-pkg-path  # Package directories or source files to fix
]

# Run formal verification proofs on the current package with Why3.
@at-most-one [--no-render --output-json]
export extern "moon prove" [
    ...moon-common-flags
    --why3-config: path  # Custom Why3 configuration file
    --frozen  # Skip dependency syncing
    --deny-warn(-d)  # Treat all warnings as errors
    --no-render  # Emit raw diagnostics
    --output-json  # Output diagnostics in JSON format
    --warn-list: string  # Configure warning list
    --jobs(-j): int  # Maximum number of parallel jobs
    --render-no-loc: string@$MOON_DIAG_LEVELS  # Minimum diagnostic level for no-location messages
    --diagnostic-limit: int  # Maximum number of rendered diagnostics
    --help(-h)  # Print help
    path?: moon-pkg-path  # Package directory or file in package to prove
]

# Run a main package, `.mbt`/`.mbtx`/`.wasm` file, or `-` stdin stream, forwarding trailing arguments.
@options-first
@at-most-one [--debug --release]
@at-most-one [--strip --no-strip]
@at-most-one [--no-render --output-json]
@at-most-one [--build-only --profile]
export extern "moon run" [
    ...moon-common-flags
    ...moon-build-flags
    --wasm-policy: path  # Pass a moonrun JSON security policy file to Wasm backends
    --frozen  # Skip dependency syncing
    --build-only  # Build the executable without running it
    --profile  # Profile native executable via xctrace (macOS) or perf (Linux)
    --help(-h)  # Print help
    package_or_mbt_file: moon-run-target  # Main package directory, .mbt/.mbtx/.wasm file, or `-`
    ...args: string  # Arguments passed to the executed program
]

# Run inline `.mbtx` script source passed via `-e` / `-c`.
@options-first
@at-most-one [--debug --release]
@at-most-one [--strip --no-strip]
@at-most-one [--no-render --output-json]
@at-most-one [--build-only --profile]
export extern "moon run" [
    ...moon-common-flags
    ...moon-build-flags
    (-e(-c): string)  # Inline .mbtx script source to execute
    --wasm-policy: path  # Pass a moonrun JSON security policy file to Wasm backends
    --frozen  # Skip dependency syncing
    --build-only  # Build the executable without running it
    --profile  # Profile native executable via xctrace (macOS) or perf (Linux)
    --help(-h)  # Print help
    ...args: string  # Arguments passed to the executed script
]

# Run package or standalone script tests.
@at-most-one [--debug --release]
@at-most-one [--strip --no-strip]
@at-most-one [--no-render --output-json]
@at-most-one [--build-only --profile]
export extern "moon test" [
    ...moon-common-flags
    ...moon-build-flags
    --wasm-policy: path  # Pass a moonrun JSON security policy file to Wasm backends
    --package(-p): moon-pkg-name  # Run tests in the specified package
    --index(-i): string  # Run single test index or range (e.g. 0-2) in selected file
    --doc-index: string  # Run single doc-test index or range in selected file
    --update(-u)  # Update expect-test snapshots
    --limit(-l): int  # Maximum expect-test update passes (default: 256)
    --frozen  # Skip dependency syncing
    --build-only  # Build test artifacts without running them
    --profile  # Profile native test executables via xctrace or perf
    --no-parallelize  # Run test executables sequentially
    --outline  # Print outline of selected tests and exit
    --test-failure-json  # Emit test failure details in JSON format
    --patch-file: path  # Patch file to apply during test build
    --include-skipped  # Include tests marked `#skip`
    --filter(-f): string  # Glob filter on test names (`*` and `?`)
    --help(-h)  # Print help
    ...paths: moon-pkg-path  # Package directories, source files, or standalone .mbtx script
]

# Run CLI cram tests using the toolchain's mooncram runner (forwards all arguments unchanged).
export extern "moon testcli" []

# Remove local `_build` artifacts or global MoonBit caches.
export extern "moon clean" [
    ...moon-common-flags
    --dep-cache  # Remove global dependency-source cache instead of _build
    --build-cache  # Remove global build-artifact cache instead of _build
    --registry-cache  # Remove cached HTTP registry metadata instead of _build
    --help(-h)  # Print help
]

# Format MoonBit source code and standalone `.mbtx` scripts.
export extern "moon fmt" [
    ...moon-common-flags
    --check  # Check formatting without modifying files
    --sort-input  # Sort input files
    --warn  # Emit warnings instead of failing when code is unformatted
    --help(-h)  # Print help
    ...paths: moon-pkg-path  # Package directories, files, or .mbtx scripts
    --
    ...extra_args: string  # Extra arguments forwarded to the formatter
]

# Generate project documentation or serve it locally.
export extern "moon doc" [
    ...moon-common-flags
    --serve  # Start a local HTTP server for generated documentation
    --bind(-b): string  # Bind address for the documentation server (default: 127.0.0.1)
    --port(-p): int  # Port for the documentation server (default: 3000)
    --frozen  # Skip dependency syncing
    --help(-h)  # Print help
    symbol?: string  # Symbol query (prefer `moon ide doc <SYMBOL>`)
]

# Explain compiler diagnostic error codes or language attributes.
export extern "moon explain" [
    ...moon-common-flags
    (
        --diagnostic(--diagnostics)?: string  # Diagnostic code/name to explain (omit value to list all)
        | --attribute?: string  # Language attribute name to explain (omit value to list all)
        | --help(-h)  # Print help
    )
]

# Generate public interface (`.mbti`) files by package filter (`--package` conflicts with positional paths).
export extern "moon info" [
    ...moon-common-flags
    --frozen  # Skip dependency syncing
    --target: list<string@$MOON_TARGETS>  # Inspect backend-specific interfaces
    (--package(-p): moon-pkg-name)  # Full or partial package name to emit .mbti files for
    --help(-h)  # Print help
]

# Generate public interface (`.mbti`) files for all or selected package paths.
export extern "moon info" [
    ...moon-common-flags
    --frozen  # Skip dependency syncing
    --target: list<string@$MOON_TARGETS>  # Inspect backend-specific interfaces
    --help(-h)  # Print help
    ...paths: moon-pkg-path  # Package directory or file paths to emit .mbti files for
]

# Run benchmarks in the current package or selected paths.
@at-most-one [--debug --release]
@at-most-one [--strip --no-strip]
@at-most-one [--no-render --output-json]
@requires [--file] [--package]
export extern "moon bench" [
    ...moon-common-flags
    ...moon-build-flags
    --package(-p): moon-pkg-name  # Run benchmarks in the specified package
    --file(-f): path  # Benchmark file within `--package` (requires `--package`)
    --index(-i): string  # Single benchmark index or range (e.g. 0-2)
    --frozen  # Skip dependency syncing
    --build-only  # Only build benchmark executables without running them
    --no-parallelize  # Run benchmarks sequentially
    --help(-h)  # Print help
    ...paths: moon-pkg-path  # Package directory or file paths to benchmark
]

# Bundle the module into distribution artifacts.
@at-most-one [--debug --release]
@at-most-one [--strip --no-strip]
@at-most-one [--no-render --output-json]
export extern "moon bundle" [
    ...moon-common-flags
    ...moon-build-flags
    --all  # Bundle all standard targets
    --frozen  # Skip dependency syncing
    --help(-h)  # Print help
]

# Add a registry module dependency to `moon.mod`.
export extern "moon add" [
    ...moon-common-flags
    --upgrade(-u)  # Allow upgrading an already-declared dependency
    --no-update  # Do not refresh registry index before adding
    --help(-h)  # Print help
    module: moon-dep-or-any  # Registry module name (e.g. user/module or user/module@version)
]

# Remove a dependency from `moon.mod`.
export extern "moon remove" [
    ...moon-common-flags
    --help(-h)  # Print help
    module: moon-dep-or-any  # Dependency module name to remove
]

# Install a MoonBit binary package globally.
export extern "moon install" [
    ...moon-common-flags
    --bin: directory  # Installation directory for binaries (default: ~/.moon/bin)
    --path: directory  # Install from a local directory path instead of registry
    (
        --rev: string  # Git commit SHA to check out (requires Git URL source)
        | --branch: string  # Git branch to check out (requires Git URL source)
        | --tag: string  # Git tag to check out (requires Git URL source)
    )?
    --help(-h)  # Print help
    source?: moon-pkg-path  # Local path, Git URL, or registry package path (`user/mod/pkg[@ver]`)
    path_in_repo?: string  # Package path inside Git repository when `source` is a Git URL
]

# Display the module or package dependency tree.
export extern "moon tree" [
    ...moon-common-flags
    --json  # Emit dependency graph as JSON
    --no-dedupe  # Repeat shared dependency subgraphs instead of marking `(*)`
    --package  # Display package-level import graph instead of module tree
    --target: string@$MOON_SINGLE_TARGETS  # Target backend for package-level dependency graph
    --help(-h)  # Print help
]

# Download a registry package into `.repos` (unstable).
export extern "moon fetch" [
    ...moon-common-flags
    --no-update  # Do not refresh registry metadata before fetching
    --help(-h)  # Print help
    module: string  # Registry module selector (`author/module[@version]`)
]

# Run a legacy `postadd` hook explicitly for an installed or current module.
export extern "moon run-postadd" [
    ...moon-common-flags
    --help(-h)  # Print help
    module?: moon-dep-or-any  # Installed dependency module name (defaults to current module)
]

# Search modules and package summaries on mooncakes.io.
export extern "moon search" [
    ...moon-common-flags
    --limit(-l): int  # Maximum number of search results (default: 20)
    --json  # Emit search results as JSON
    --help(-h)  # Print help
    keyword: string  # Search keyword
]

# Inspect a registry module or list a user's published modules.
export extern "moon view" [
    ...moon-common-flags
    --my  # List all modules published under the logged-in account
    --versions  # List all published versions of the specified module
    --json  # Emit registry metadata as JSON
    --help(-h)  # Print help
    user_or_module?: moon-dep-or-any  # Username or `username/module[@version]`
]

# Workspace manifest (`moon.work`) maintenance commands.
export extern "moon work" [
    ...moon-common-flags
    --help(-h)  # Print help
]

# Create a `moon.work` workspace manifest.
export extern "moon work init" [
    ...moon-common-flags
    --help(-h)  # Print help
    ...paths: directory  # Module directories to include in the workspace
]

# Add module directories to the `moon.work` workspace manifest.
export extern "moon work use" [
    ...moon-common-flags
    --help(-h)  # Print help
    (...paths: directory)+  # Module directories to add
]

# Synchronize workspace dependency versions into member manifests.
export extern "moon work sync" [
    ...moon-common-flags
    --help(-h)  # Print help
]

# Log in to a mooncakes.io registry account.
export extern "moon login" [
    ...moon-common-flags
    --help(-h)  # Print help
]

# Show current registry login status and username.
export extern "moon whoami" [
    ...moon-common-flags
    --help(-h)  # Print help
]

# Register a new account on mooncakes.io.
export extern "moon register" [
    ...moon-common-flags
    --help(-h)  # Print help
]

# Publish the current module to mooncakes.io.
export extern "moon publish" [
    ...moon-common-flags
    --frozen  # Skip dependency syncing
    --help(-h)  # Print help
]

# Package the current module archive without publishing.
export extern "moon package" [
    ...moon-common-flags
    --frozen  # Skip dependency syncing
    --list  # List files included in the package archive
    --help(-h)  # Print help
]

# Deprecate or restore all published versions of a module on mooncakes.io.
export extern "moon deprecate" [
    ...moon-common-flags
    (
        --reason: string  # Deprecation message replacing any previous reason
        | --undo  # Restore module and clear deprecation notices
    )?
    --help(-h)  # Print help
    module: moon-dep-or-any  # Full module name without version selector
]

# Refresh registry metadata and report available dependency updates.
export extern "moon update" [
    ...moon-common-flags
    --help(-h)  # Print help
]

# Code coverage instrumentation, analysis, and reporting utilities.
export extern "moon coverage" [
    ...moon-common-flags
    --help(-h)  # Print help
]

# Run tests with coverage instrumentation and print an analysis summary.
export extern "moon coverage analyze" [
    ...moon-common-flags
    --package(-p): moon-pkg-name  # Analyze coverage for a specific package
    --test-flag(-t)*: string  # Extra flag forwarded to `moon test`
    --help(-h)  # Print help
    --
    ...extra_flags: string  # Extra flags forwarded directly to `moon_cove`
]

# Generate code coverage reports via `moon_cove`.
export extern "moon coverage report" [
    ...moon-common-flags
    --help(-h)  # Show help for the coverage report utility
    ...args: string  # Arguments forwarded to `moon_cove report`
]

# Remove coverage instrumentation artifacts.
export extern "moon coverage clean" [
    ...moon-common-flags
    --help(-h)  # Print help
]

# Generate a synthetic multi-module project matrix for build benchmarking.
export extern "moon generate-build-matrix" [
    ...moon-common-flags
    -n: int  # Set drow, dcol, mrow, and mcol to the same value
    --drow: int  # Number of directory rows
    --dcol: int  # Number of directory columns
    --mrow: int  # Number of module rows
    --mcol: int  # Number of module columns
    (--output-dir(-o): directory)  # Output directory for generated workspace
    --help(-h)  # Print help
]

# Upgrade installed MoonBit toolchains.
export extern "moon upgrade" [
    ...moon-common-flags
    --force(-f)  # Force toolchain reinstallation
    --dev  # Install the latest development toolchain
    --help(-h)  # Print help
]

# Generate a shell completion script to stdout.
export extern "moon shell-completion" [
    ...moon-common-flags
    --shell: string@$MOON_SHELLS  # Target shell
    --help(-h)  # Print help
]

# Print `moon`, `moonc`, and `moonrun` version details.
export extern "moon version" [
    ...moon-common-flags
    --all  # Print version details for moon, moonc, and moonrun
    --json  # Emit version metadata as JSON
    --no-path  # Omit executable paths from version output
    --help(-h)  # Print help
]

# MoonBit IDE command-line utilities (`moon-ide`).
export extern "moon ide" [
    --help(-h)  # Print help
]

# Peek the definition of a symbol at a source location.
export extern "moon ide peek-def" [
    --loc: string  # Source location (`file:line:col`)
    --help(-h)  # Print help
    ...args: string  # Symbol or extra query arguments
]

# Find all references to a symbol.
export extern "moon ide find-references" [
    --loc: string  # Source location (`file:line:col`)
    --help(-h)  # Print help
    ...args: string  # Symbol or extra query arguments
]

# Rename a symbol across the module.
export extern "moon ide rename" [
    --loc: string  # Source location (`file:line:col`)
    --help(-h)  # Print help
    ...args: string  # New name and query arguments
]

# Show hover type and docstring information at a location.
export extern "moon ide hover" [
    --loc: string  # Source location (`file:line:col`)
    --help(-h)  # Print help
    ...args: string  # Symbol or extra query arguments
]

# Show the symbol outline of a package or source file.
export extern "moon ide outline" [
    --help(-h)  # Print help
    path?: moon-pkg-path  # Package directory or .mbt source file
    ...args: string  # Extra outline options
]

# Analyze public API usage of a package or module.
export extern "moon ide analyze" [
    --help(-h)  # Print help
    path?: moon-pkg-path  # Package or module directory
    ...args: string  # Extra analysis options
]

# Query documentation for a MoonBit symbol.
export extern "moon ide doc" [
    --help(-h)  # Print help
    symbol?: string  # Symbol query (e.g. `@list.List::map` or `Array`)
    ...args: string  # Extra query options
]
