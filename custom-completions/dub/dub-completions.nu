# Completions for DUB (`dub`), the D package manager and build system (`source/dub/commandline.d`).

# Registry skip modes for `--skip-registry`.
const DUB_SKIP_REGISTRY = {
    none: "Query all configured package registries (default)"
    standard: "Skip the standard code.dlang.org registry"
    configured: "Skip all default and user-configured registries"
    all: "Skip every package registry including --registry URLs"
}

# Console color modes for `--color`.
const DUB_COLOR = {
    automatic: "Color output when connected to an interactive terminal (default)"
    on: "Always emit ANSI color codes"
    off: "Disable all ANSI color codes"
}

# Package cache storage locations for `--cache`.
const DUB_CACHE = {
    local: "Store fetched packages in current directory"
    user: "Store fetched packages in user ~/.dub/packages cache (default)"
    system: "Store fetched packages in system-wide shared cache"
}

# Supported D compilers for `--compiler`.
const DUB_COMPILERS = {
    dmd: "Digital Mars D reference compiler"
    ldc2: "LLVM-based D compiler"
    gdc: "GNU D Compiler (GCC backend)"
    gdmd: "DMD-compatible CLI wrapper around GDC"
    ldmd2: "DMD-compatible CLI wrapper around LDC2"
}

# Compilation granularity modes for `--build-mode`.
const DUB_BUILD_MODES = {
    separate: "Compile each DUB package separately and link together (default)"
    allAtOnce: "Compile all source files of a target in one compiler invocation"
    singleFile: "Compile each D source file individually into its own object file"
}

# Project IDE/build generators for `dub generate`.
const DUB_GENERATORS = {
    visuald: "Visual Studio / VisualD solution and project files"
    sublimetext: "Sublime Text project file"
    cmake: "CMakeLists.txt build project"
    build: "Compile and build target directly"
}

# Package recipe formats for `dub init -f` and `dub convert -f`.
const DUB_FORMATS = {
    json: "JSON package recipe (dub.json)"
    sdl: "SDLang package recipe (dub.sdl)"
}

# Project scaffolding templates for `dub init -t`.
const DUB_INIT_TYPES = {
    minimal: "Minimal executable or library D project (default)"
    "vibe.d": "vibe.d asynchronous web/network service template"
    deimos: "C header bindings package template"
}

# DustMite reduction strategies for `dub dustmite --strategy`.
const DUB_DUSTMITE_STRATEGIES = {
    careful: "Careful conservative reduction"
    lookback: "Lookback dependency reduction"
    pingpong: "Alternating direction reduction"
    indepth: "Depth-first subtree reduction"
    inbreadth: "Breadth-first level reduction"
}

# Built-in DUB build types merged with custom `buildTypes` from `dub.json` / `dub.sdl`.
const DUB_BUILTIN_BUILDS = {
    debug: "Debug symbols and full runtime checks enabled (default)"
    plain: "No special compiler switches"
    release: "Release mode with optimizations and inlining"
    "release-debug": "Optimized release build retaining symbolic debug info"
    "release-nobounds": "Optimized release build with all array bounds checks disabled"
    unittest: "Debug build with unittest blocks enabled"
    profile: "Runtime execution call-graph profiling enabled"
    "profile-gc": "GC heap allocation profiling enabled"
    docs: "Generate Ddoc HTML documentation"
    ddox: "Generate DDOX JSON and HTML documentation"
    cov: "Code coverage instrumentation enabled"
    "cov-ctfe": "Code coverage including CTFE execution"
    "unittest-cov": "Unittests with code coverage enabled"
    "unittest-cov-ctfe": "Unittests with code and CTFE coverage enabled"
    syntax: "Syntax/semantic check without emitting object files (-o-)"
}

# Built-in plus workspace-defined `buildTypes` from `dub.json` or `dub.sdl`.
@refresh --watch [dub.json dub.sdl package.json]
export def dub-build-types []: nothing -> table<name: string, description: string> {
    let json_builds = (try {
        let jf = (if ("dub.json" | path exists) { "dub.json" } else if ("package.json" | path exists) { "package.json" } else { "" })
        if $jf != "" {
            open $jf
            | get -o buildTypes
            | default {}
            | columns
            | each {|b| {name: $b, description: $"Custom buildType in ($jf)"} }
        } else { [] }
    } catch { [] })
    let sdl_builds = (try {
        if ("dub.sdl" | path exists) {
            open --raw dub.sdl
            | lines
            | each {|l| $l | parse --regex '^\s*buildType\s+"([^"]+)"' }
            | flatten
            | get capture0
            | each {|b| {name: $b, description: "Custom buildType in dub.sdl"} }
        } else { [] }
    } catch { [] })
    $json_builds | append $sdl_builds | append ($DUB_BUILTIN_BUILDS | transpose name description) | uniq-by name
}

# Workspace `configurations` parsed from `dub.json` or `dub.sdl`.
@refresh --watch [dub.json dub.sdl package.json]
export def dub-configs []: nothing -> table<name: string, description: string> {
    let json_cfgs = (try {
        let jf = (if ("dub.json" | path exists) { "dub.json" } else if ("package.json" | path exists) { "package.json" } else { "" })
        if $jf != "" {
            open $jf
            | get -o configurations
            | default []
            | each {|c|
                let nm = ($c | get -o name | default "")
                let tt = ($c | get -o targetType | default "target")
                if $nm != "" { {name: $nm, description: $"Configuration in ($jf) (($tt))"} }
            }
            | compact
        } else { [] }
    } catch { [] })
    let sdl_cfgs = (try {
        if ("dub.sdl" | path exists) {
            open --raw dub.sdl
            | lines
            | each {|l| $l | parse --regex '^\s*configuration\s+"([^"]+)"' }
            | flatten
            | get capture0
            | each {|c| {name: $c, description: "Configuration in dub.sdl"} }
        } else { [] }
    } catch { [] })
    $json_cfgs | append $sdl_cfgs | uniq-by name
}

# Packages, `:subpackages`, and dependencies from `dub.json`, `dub.sdl`, and `dub.selections.json`.
@refresh --watch [dub.json dub.sdl package.json dub.selections.json]
export def dub-packages []: nothing -> table<name: string, description: string> {
    let from_json = (try {
        let jf = (if ("dub.json" | path exists) { "dub.json" } else if ("package.json" | path exists) { "package.json" } else { "" })
        if $jf != "" {
            let doc = (open $jf)
            let root_name = ($doc | get -o name | default "")
            let root_row = (if $root_name != "" { [{name: $root_name, description: $"Root package in ($jf)"}] } else { [] })
            let subs = (
                $doc
                | get -o subPackages
                | default []
                | each {|sp|
                    if ($sp | describe) == "string" {
                        let sn = ($sp | path basename)
                        [{name: $":($sn)", description: $"Subpackage path ($sp)"}]
                    } else {
                        let sn = ($sp | get -o name | default "")
                        if $sn != "" {
                            let full = (if $root_name != "" { [{name: $"($root_name):($sn)", description: $"Subpackage in ($jf)"}] } else { [] })
                            [{name: $":($sn)", description: $"Subpackage in ($jf)"}] | append $full
                        } else { [] }
                    }
                }
                | flatten
            )
            let deps = (
                $doc
                | get -o dependencies
                | default {}
                | columns
                | each {|d| {name: $d, description: $"Dependency in ($jf)"} }
            )
            $root_row | append $subs | append $deps
        } else { [] }
    } catch { [] })
    let from_sdl = (try {
        if ("dub.sdl" | path exists) {
            let lines = (open --raw dub.sdl | lines)
            let root_name = ($lines | each {|l| $l | parse --regex '^\s*name\s+"([^"]+)"' } | flatten | get -o 0.capture0 | default "")
            let root_row = (if $root_name != "" { [{name: $root_name, description: "Root package in dub.sdl"}] } else { [] })
            let subs = (
                $lines
                | each {|l| $l | parse --regex '^\s*subPackage\s+"([^"]+)"' }
                | flatten
                | get capture0
                | each {|s|
                    let sn = ($s | path basename)
                    {name: $":($sn)", description: $"Subpackage in dub.sdl (($s))"}
                }
            )
            let deps = (
                $lines
                | each {|l| $l | parse --regex '^\s*dependency\s+"([^"]+)"' }
                | flatten
                | get capture0
                | each {|d| {name: $d, description: "Dependency in dub.sdl"} }
            )
            $root_row | append $subs | append $deps
        } else { [] }
    } catch { [] })
    let from_sel = (try {
        if ("dub.selections.json" | path exists) {
            open dub.selections.json
            | get -o versions
            | default {}
            | transpose name ver
            | each {|r| {name: $r.name, description: $"Selected in dub.selections.json (($r.ver))"} }
        } else { [] }
    } catch { [] })
    $from_json | append $from_sdl | append $from_sel | uniq-by name
}

# Open build type allowing built-in/custom `buildTypes` or an arbitrary name inside spreads.
type dub-open-build = string@dub-build-types.name | [custom: string]

# Open configuration allowing discovered `configurations` or an arbitrary name inside spreads.
type dub-open-config = string@dub-configs.name | [custom: string]

# Open compiler allowing known D compilers or a custom binary path inside spreads.
type dub-open-compiler = string@$DUB_COMPILERS | [custom: path]

# Open package reference allowing workspace packages/`:subpkg` or external registry packages.
type dub-open-pkg = string@dub-packages.name | [custom: string]

# Shared build options inherited by `PackageBuildCommand` (`build`, `run`, `test`, `generate`, `describe`, `lint`, `dustmite`).
type dub-package-build-flags = (
    --build(-b): dub-open-build  # Build type (debug, release, unittest, or custom buildTypes)
    --config(-c): dub-open-config  # Build configuration from dub.json / dub.sdl
    --override-config*: [pkg_cfg: text "/" target_cfg: text]  # Use specific configuration for dependency (dep/cfg)
    --compiler: dub-open-compiler  # D compiler binary to use (dmd, ldc2, gdc, gdmd, ldmd2)
    --arch(-a): string  # Force target architecture (e.g. x86_64, x86, aarch64, x86_mscoff)
    --debug(-d)*: string  # Enable specified D debug version identifier during build
    --d-version*: string  # Enable specified D version identifier during build
    --nodeps  # Do not check or resolve missing dependencies before building
    --build-mode: string@$DUB_BUILD_MODES  # How compiler and linker are invoked (separate, allAtOnce, singleFile)
    --single  # Treat first positional argument as a single-file D package script
    --force-remove  # Force deletion of deprecated build artifacts without prompting
    --filter-versions(-f)  # Filter version/debug identifiers strictly to those used by package
    --dest: directory  # Base directory where built output artifacts are placed
    --build-timings  # Print time spent building each target
    --build-timings-file[=]: path  # Write build timing report to file
)

# Shared generation flags on `generate`, `build`, and `run`.
type dub-generate-flags = (
    ...dub-package-build-flags
    --combined  # Attempt to compile all dependencies in a single compiler run
    --parallel  # Run multiple compiler instances concurrently
    --print-builds  # Print list of available build types
    --print-configs  # Print list of available configurations
    --print-platform  # Print current platform/compiler/architecture attributes
)

# Shared build execution flags on `build` and `run`.
type dub-exec-build-flags = (
    ...dub-generate-flags
    --temp-build  # Build executable inside system temporary directory
    --rdmd  # Use rdmd instead of direct compiler invocation
    --force  # Force full recompilation even when targets appear up to date
    --yes(-y)  # Automatically accept prompts to fetch missing packages
    --non-interactive(-n)  # Do not enter interactive prompts
    --deep  # Apply build target recursively to all dependencies
)

# D package manager and build tool (`dub`).
@global
@example "Display help" "dub -h"
export extern dub [
    --root: directory@cwd  # Directory to operate in instead of current working directory
    --recipe: path  # Custom package recipe path instead of dub.json / dub.sdl
    --registry*: string  # Additional DUB package registry URLs to search first
    --skip-registry: string@$DUB_SKIP_REGISTRY  # Skip querying specified registries
    --annotate  # Print planned actions without executing them
    --bare  # Read only packages contained directly in the current directory
    --verbose(-v)  # Print diagnostic build output
    --vverbose  # Print detailed debug output
    --quiet(-q)  # Only print warnings and errors
    --verror  # Only print fatal errors
    --vquiet  # Suppress all console messages
    --color: string@$DUB_COLOR  # Control ANSI colored output (automatic, on, off)
    --cache: string@$DUB_CACHE  # Placement cache for fetched packages (local, system, user)
    --version  # Print DUB version and exit
    --help(-h)  # Display general or command-specific help
]

# Initialize a new empty DUB package directory and recipe.
@example "Interactively create a new D project" "dub init <project_name>"
@example "Non-interactively create a new D project" "dub init <project_name> -n"
export extern "dub init" [
    --type(-t): string@$DUB_INIT_TYPES | string  # Project template type
    --format(-f): string@$DUB_FORMATS  # Package recipe format (json or sdl)
    --non-interactive(-n)  # Skip interactive prompts and use defaults
    directory?: directory  # Target project directory (current directory if omitted)
    ...dependencies: dub-open-pkg  # Initial dependencies to add to recipe
]

# Build and immediately run a package target.
export extern "dub run" [
    ...dub-exec-build-flags
    package?: dub-open-pkg  # Package, :subpackage, or single .d file (with --single)
    --
    ...app_args: string  # Runtime arguments forwarded to the built executable
]

# Build a package target without executing it.
export extern "dub build" [
    ...dub-exec-build-flags
    package?: dub-open-pkg  # Package, :subpackage, or single .d file (with --single)
]

# Build and execute the package's unit test runner.
export extern "dub test" [
    ...dub-package-build-flags
    --temp-build  # Place test binary in temporary directory
    --main-file: path  # Custom D source file providing test main()
    --combined  # Build dependencies together in one compiler invocation
    --parallel  # Run multiple compiler instances in parallel
    --force  # Force recompilation before running tests
    --coverage  # Enable code coverage analysis during test execution
    --coverage-ctfe  # Enable code and CTFE coverage analysis during test execution
    package?: dub-open-pkg  # Package or :subpackage to test
    --
    ...test_args: string  # Arguments passed to the test runner binary
]

# Run D-Scanner static analysis lint checks on the package.
export extern "dub lint" [
    ...dub-package-build-flags
    --syntax-check  # Run syntax verification only
    --style-check  # Run D-Scanner style and static lint checks
    --error-format: string  # Custom diagnostic message format string
    --report  # Generate structured static analysis report
    --report-format: string  # Static analysis report format
    --report-file: path  # File path for static analysis report output
    --import-paths  # Pass resolved DUB import paths to D-Scanner
    --dscanner-config: path  # Path to custom dscanner.ini configuration file
    package?: dub-open-pkg  # Package or :subpackage to lint
    --
    ...dscanner_args: string  # Extra arguments forwarded to dscanner
]

# Generate IDE project files (`visuald`, `sublimetext`, `cmake`, or `build`).
export extern "dub generate" [
    ...dub-generate-flags
    generator: string@$DUB_GENERATORS  # Project generator backend
    package?: dub-open-pkg  # Package or :subpackage to generate for
]

# Print a JSON description of the package and all resolved transitive dependencies.
export extern "dub describe" [
    ...dub-package-build-flags
    --import-paths  # Print resolved D import directories one per line
    --string-import-paths  # Print resolved string import (-J) directories
    --data*: list<string>  # Print specific build metadata fields
    --data-list  # Format --data items one per line instead of shell-escaped flags
    --data-0  # Separate --data output items with NUL bytes
    package?: dub-open-pkg  # Package or :subpackage to describe
]

# Remove cached intermediate build artifacts for the package.
export extern "dub clean" [
    --all-packages  # Clean cached build artifacts for all local packages
    package?: dub-open-pkg  # Specific package to clean
]

# Clear cached registry metadata lists.
export extern "dub clean-caches" []

# Add one or more dependencies to the project's `dub.json` or `dub.sdl` recipe.
export extern "dub add" [
    ...packages: dub-open-pkg  # Package names or pkg@version specs to add
]

# Remove a cached package from the local DUB package store.
export extern "dub remove" [
    --version: string  # Version string or '*' wildcard to remove
    --force-remove  # Deprecated compatibility flag
    --non-interactive(-n)  # Fail rather than prompt when multiple versions match
    package: dub-open-pkg  # Cached package name to remove
]

# Upgrade dependencies to the newest compatible versions and update `dub.selections.json`.
export extern "dub upgrade" [
    --prerelease  # Consider pre-release package versions (~master, alpha, beta, rc)
    --verify  # Upgrade and perform a verification build
    --dry-run  # Display upgrades without modifying dub.selections.json or fetching
    --missing-only  # Only fetch missing dependencies without changing selected versions
    --sub-packages(-s)  # Also upgrade sub-packages
    --force-remove  # Force removal of obsolete cached packages
    ...packages: dub-open-pkg  # Optional subset of dependency names to upgrade
]

# Download a package into the local DUB cache without adding it to a project recipe.
export extern "dub fetch" [
    --version: string  # Specific package version or range to fetch
    --force-remove  # Force overwrite of deprecated cache layout
    --recursive(-r)  # Also fetch all transitive dependencies of the package
    package: dub-open-pkg  # Package name (or pkg@version) to download
]

# List all packages known in local DUB caches and registered search paths.
export extern "dub list" [
    package?: dub-open-pkg  # Optional package name filter
]

# Query configured DUB registries for matching packages.
export extern "dub search" [
    query: string  # Search keyword or package name fragment
]

# Register a local package directory so DUB resolves it without copying.
export extern "dub add-local" [
    --system  # Register globally in system-wide package list (deprecated, use --cache=system)
    path: directory  # Directory containing dub.json / dub.sdl
    version?: string  # Optional explicit version override for the local package
]

# Unregister a previously `add-local`-registered package directory.
export extern "dub remove-local" [
    --system  # Unregister from system-wide package list
    path: directory  # Registered local package directory
]

# Register a parent search directory scanned for local DUB package subfolders.
export extern "dub add-path" [
    --system  # Register search path system-wide
    path: directory  # Directory containing DUB package subdirectories
]

# Unregister a previously registered package search directory.
export extern "dub remove-path" [
    --system  # Unregister from system-wide search paths
    path: directory  # Registered search directory
]

# Override a package version range with another version or local directory.
export extern "dub add-override" [
    --system  # Store override system-wide
    package: dub-open-pkg  # Package name to override
    version_spec: string  # SemVer range or '*' to match
    target: string | directory  # Replacement version or local package directory
]

# Remove an active package version override.
export extern "dub remove-override" [
    --system  # Remove from system-wide overrides
    package: dub-open-pkg  # Overridden package name
    version_spec: string  # SemVer range or '*' of the override
]

# List all active user and system package overrides.
export extern "dub list-overrides" []

# Reduce a failing D package reproduction test case automatically with DustMite.
export extern "dub dustmite" [
    ...dub-package-build-flags
    --compiler-status: int  # Expected exit code from D compiler
    --compiler-text: string  # Substring required in compiler output
    --compiler-regex: string  # Regex required to match compiler output
    --linker-status: int  # Expected exit code from linker
    --linker-text: string  # Substring required in linker output
    --linker-regex: string  # Regex required to match linker output
    --program-status: int  # Expected exit code from built test executable
    --program-text: string  # Substring required in program output
    --program-regex: string  # Regex required to match program output
    --test-package: string  # Internal oracle test mode for a specific package
    --combined  # Build multiple packages in one compiler run
    --no-redirect  # Do not redirect stdout/stderr of oracle command
    --strategy: string@$DUB_DUSTMITE_STRATEGIES  # DustMite reduction search strategy
    -j: int  # Number of parallel look-ahead DustMite worker processes
    --trace  # Save attempted reductions into <destination>.trace
    --timeout: int  # Timeout in seconds per oracle run
    destination: directory  # Output directory where reduced package copy is written
]

# Convert the project recipe between `dub.json` and `dub.sdl`.
export extern "dub convert" [
    --format(-f): string@$DUB_FORMATS  # Target recipe format (json or sdl)
    --stdout(-s)  # Print converted recipe to stdout without modifying files on disk
]

# Display general or subcommand-specific DUB documentation.
export extern "dub help" [
    command?: string@[init run build test lint generate describe clean clean-caches add remove upgrade fetch list search add-local remove-local add-path remove-path add-override remove-override list-overrides dustmite convert]  # Command to describe
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
