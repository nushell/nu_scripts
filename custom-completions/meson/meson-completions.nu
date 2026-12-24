# Completions for the Meson build system (1.7), in the completion language.

const MESON_BUILDTYPES = {
    plain: "No extra compiler flags from Meson"
    debug: "Debug symbols enabled without optimization"
    debugoptimized: "Debug symbols enabled with optimization (-O2)"
    release: "Full optimization without debug symbols"
    minsize: "Release build optimized for binary size (-Os)"
    custom: "Custom compiler flags controlled exclusively by user"
}

const MESON_OPTIMIZATIONS = {
    plain: "Do not pass optimization flags"
    "0": "Disable optimization (-O0)"
    g: "Optimize for debugging experience (-Og)"
    "1": "Basic optimization (-O1)"
    "2": "Moderate optimization (-O2)"
    "3": "Aggressive optimization (-O3)"
    s: "Optimize for small code size (-Os)"
}

const MESON_UNITY = {
    on: "Enable unity builds across all targets"
    off: "Disable unity source file amalgamation"
    subprojects: "Enable unity builds only inside subprojects"
}

const MESON_WARNLEVELS = {
    "0": "Disable compiler warning flags"
    "1": "Standard compiler warnings (-Wall)"
    "2": "Extended compiler warnings (-Wextra)"
    "3": "Pedantic compiler warnings (-Wpedantic)"
    everything: "Enable all compiler diagnostics (-Weverything)"
}

const MESON_LAYOUTS = {
    mirror: "Mirror source tree directory layout in builddir"
    flat: "Place target build artifacts in a flat directory layout"
}

const MESON_DEFAULT_LIBS = {
    shared: "Build shared libraries by default"
    static: "Build static archives by default"
    both: "Build both shared and static libraries"
}

const MESON_BACKENDS = {
    ninja: "Ninja build file generator"
    vs: "Auto-detected Visual Studio solution generator"
    vs2010: "Visual Studio 2010 project generator"
    vs2012: "Visual Studio 2012 project generator"
    vs2013: "Visual Studio 2013 project generator"
    vs2015: "Visual Studio 2015 project generator"
    vs2017: "Visual Studio 2017 project generator"
    vs2019: "Visual Studio 2019 project generator"
    vs2022: "Visual Studio 2022 project generator"
    xcode: "Apple Xcode project generator"
    none: "No build rules (install-only project)"
}

const MESON_AUTO_FEATURES = {
    enabled: "Force all auto features to enabled"
    disabled: "Force all auto features to disabled"
    auto: "Leave automatic dependency detection enabled"
}

const MESON_WRAP_MODES = {
    default: "Download and fall back to wraps as needed"
    nofallback: "Do not fall back to subproject wraps"
    nodownload: "Use existing subprojects without network fetches"
    forcefallback: "Always prefer subproject wraps over system packages"
    nopromote: "Disable automatic wrap promotion from subprojects"
}

const MESON_VS_ARGS_MODES = {
    ninja: "Pass flags directly to Ninja backend"
    vs: "Pass flags directly to MSBuild backend"
    xcode: "Pass flags directly to xcodebuild backend"
}

const MESON_DIST_FORMATS = {
    xztar: "XZ-compressed tar archive (.tar.xz)"
    gztar: "Gzip-compressed tar archive (.tar.gz)"
    zip: "ZIP archive (.zip)"
}

const MESON_INIT_LANGS = {
    c: "C project"
    cpp: "C++ project"
    cs: "C# project"
    cuda: "CUDA project"
    d: "D project"
    fortran: "Fortran project"
    java: "Java project"
    objc: "Objective-C project"
    objcpp: "Objective-C++ project"
    rust: "Rust project"
    vala: "Vala project"
}

const MESON_INIT_TYPES = {
    executable: "Executable program template"
    library: "Shared or static library template"
}

const MESON_SUBPROJECT_TYPES = {
    file: "Archive file wrap"
    git: "Git repository wrap"
    hg: "Mercurial repository wrap"
    svn: "Subversion repository wrap"
}

const MESON_DUMP_FORMATS = {
    sh: "Shell variable assignments"
    export: "POSIX export statements"
    vscode: "VS Code environment file format"
}

const MESON_ENDIAN = {
    little: "Little-endian byte order"
    big: "Big-endian byte order"
}

const MESON_REWRITE_TARGET_OPS = {
    add: "Add source files to an existing target"
    rm: "Remove source files from an existing target"
    add_target: "Add a new build target definition"
    rm_target: "Remove an existing build target definition"
    add_extra_files: "Add IDE extra_files to a target"
    rm_extra_files: "Remove IDE extra_files from a target"
    info: "Dump JSON metadata about a target"
}

const MESON_REWRITE_TARGET_TYPES = {
    executable: "Executable binary target"
    library: "Default-type library target"
    shared_library: "Shared library target"
    static_library: "Static library target"
    shared_module: "Runtime-loaded shared module"
    both_libraries: "Combined shared and static library target"
    jar: "Java archive target"
}

const MESON_REWRITE_KWARGS_OPS = {
    set: "Set or overwrite keyword arguments"
    delete: "Remove keyword arguments"
    add: "Append values to list keyword arguments"
    remove: "Remove values from list keyword arguments"
    remove_regex: "Remove list items matching a regex"
    info: "Inspect current keyword arguments"
}

const MESON_REWRITE_FUNCTIONS = {
    project: "Top-level project() declaration"
    target: "Build target declaration"
    dependency: "External dependency() lookup"
}

const MESON_REWRITE_DEFOPT_OPS = {
    set: "Set project default_options entries"
    delete: "Remove project default_options entries"
}

# Built-in base and compiler option rows merged into `meson-options`.
def meson-builtin-option-rows []: nothing -> table<name: string, choice: string, description: string> {
    [
        [name choice description];
        [b_asneeded "true" "Use -Wl,--as-needed when linking"]
        [b_asneeded "false" "Disable -Wl,--as-needed when linking"]
        [b_colorout "auto" "Colorize compiler diagnostics on terminals"]
        [b_colorout "always" "Always colorize compiler diagnostics"]
        [b_colorout "never" "Never colorize compiler diagnostics"]
        [b_coverage "true" "Enable code coverage instrumentation"]
        [b_coverage "false" "Disable code coverage instrumentation"]
        [b_lto "true" "Enable Link Time Optimization"]
        [b_lto "false" "Disable Link Time Optimization"]
        [b_lto_mode "default" "Use compiler default LTO mode"]
        [b_lto_mode "thin" "Use ThinLTO mode"]
        [b_lundef "true" "Error on undefined symbols when linking shared libs"]
        [b_lundef "false" "Allow undefined symbols in shared libraries"]
        [b_ndebug "true" "Define NDEBUG to disable assertions"]
        [b_ndebug "false" "Keep standard assertions enabled"]
        [b_ndebug "if-release" "Define NDEBUG only in release builds"]
        [b_pch "true" "Use precompiled headers"]
        [b_pch "false" "Disable precompiled headers"]
        [b_pgo "off" "Disable Profile-Guided Optimization"]
        [b_pgo "generate" "Generate PGO instrumentation profile data"]
        [b_pgo "use" "Apply collected PGO profile data"]
        [b_pie "true" "Build position-independent executables"]
        [b_pie "false" "Disable position-independent executables"]
        [b_sanitize "none" "Disable runtime sanitizers"]
        [b_sanitize "address" "Enable AddressSanitizer (ASan)"]
        [b_sanitize "thread" "Enable ThreadSanitizer (TSan)"]
        [b_sanitize "undefined" "Enable UndefinedBehaviorSanitizer (UBSan)"]
        [b_sanitize "memory" "Enable MemorySanitizer (MSan)"]
        [b_sanitize "leak" "Enable LeakSanitizer (LSan)"]
        [b_sanitize "address,undefined" "Enable both ASan and UBSan"]
        [b_staticpic "true" "Build static libraries with PIC (-fPIC)"]
        [b_staticpic "false" "Build static libraries without PIC"]
        [c_std "none" "Use compiler default C standard"]
        [c_std "c99" "ISO C99 standard"]
        [c_std "c11" "ISO C11 standard"]
        [c_std "c17" "ISO C17 standard"]
        [c_std "c23" "ISO C23 standard"]
        [c_std "gnu11" "GNU C11 dialect"]
        [c_std "gnu17" "GNU C17 dialect"]
        [cpp_std "none" "Use compiler default C++ standard"]
        [cpp_std "c++14" "ISO C++14 standard"]
        [cpp_std "c++17" "ISO C++17 standard"]
        [cpp_std "c++20" "ISO C++20 standard"]
        [cpp_std "c++23" "ISO C++23 standard"]
        [cpp_std "c++26" "ISO C++26 standard"]
    ]
}

# Parse project and introspection options for `-D<name>=<choice>`.
def meson-options []: nothing -> table<name: string, choice: string, description: string> {
    mut rows = (meson-builtin-option-rows)

    for opt_file in ["meson.options" "meson_options.txt"] {
        if ($opt_file | path exists) {
            let raw = (try { open --raw $opt_file } catch { "" })
            let blocks = ($raw | str replace --all "\n" " " | split row "option(" | skip 1)
            for blk in $blocks {
                let name_m = ($blk | parse --regex r#'^\s*'([^']+)''#)
                if ($name_m | is-empty) { continue }
                let opt_name = ($name_m | first | get capture0)
                let type_m = ($blk | parse --regex r#'type\s*:\s*'([^']+)''#)
                let opt_type = if ($type_m | is-empty) { "string" } else { $type_m | first | get capture0 }
                let desc_m = ($blk | parse --regex r#'description\s*:\s*'([^']*)''#)
                let desc = if ($desc_m | is-empty) { $"Project ($opt_type) option" } else { $desc_m | first | get capture0 }

                if $opt_type == "boolean" {
                    $rows = ($rows | append [[name choice description]; [$opt_name "true" $desc] [$opt_name "false" $desc]])
                } else if $opt_type == "feature" {
                    $rows = ($rows | append [[name choice description]; [$opt_name "enabled" $desc] [$opt_name "disabled" $desc] [$opt_name "auto" $desc]])
                } else if $opt_type == "combo" {
                    let ch_m = ($blk | parse --regex 'choices\s*:\s*\[([^\]]*)\]')
                    if not ($ch_m | is-empty) {
                        let choices = ($ch_m | first | get capture0 | parse --regex r#'([^',\s\[\]]+)'# | get capture0)
                        for ch in $choices {
                            $rows = ($rows | append [[name choice description]; [$opt_name $ch $desc]])
                        }
                    } else {
                        $rows = ($rows | append [[name choice description]; [$opt_name "" $desc]])
                    }
                } else {
                    let val_m = ($blk | parse --regex r#'value\s*:\s*'([^']+)''#)
                    let def_val = if ($val_m | is-empty) { "" } else { $val_m | first | get capture0 }
                    $rows = ($rows | append [[name choice description]; [$opt_name $def_val $desc]])
                }
            }
        }
    }

    let intro_files = (try { glob "*/meson-info/intro-buildoptions.json" } catch { [] })
    let local_intro = if ("meson-info/intro-buildoptions.json" | path exists) { ["meson-info/intro-buildoptions.json"] } else { [] }
    for jf in ($local_intro | append $intro_files) {
        let items = (try { open $jf } catch { [] })
        for it in $items {
            let opt_name = ($it.name? | default "")
            if ($opt_name | is-empty) { continue }
            let opt_type = ($it.type? | default "string")
            let desc = ($it.description? | default $"Introspected ($opt_type) option")
            if $opt_type == "boolean" {
                $rows = ($rows | append [[name choice description]; [$opt_name "true" $desc] [$opt_name "false" $desc]])
            } else if $opt_type == "combo" {
                let choices = ($it.choices? | default [])
                for ch in $choices {
                    $rows = ($rows | append [[name choice description]; [$opt_name ($ch | into string) $desc]])
                }
            } else {
                let v = ($it.value? | default "" | into string)
                $rows = ($rows | append [[name choice description]; [$opt_name $v $desc]])
            }
        }
    }

    $rows | uniq-by name choice
}

# Parse build targets from `intro-targets.json` in the active or child build directories.
def meson-targets [-C: string]: nothing -> table<name: string, description: string> {
    let base = ($C | default ".")
    let direct = ($base | path join "meson-info" "intro-targets.json")
    let files = if ($direct | path exists) {
        [$direct]
    } else {
        try { glob "*/meson-info/intro-targets.json" } catch { [] }
    }
    mut rows = []
    for jf in $files {
        let items = (try { open $jf } catch { [] })
        for it in $items {
            let tname = ($it.name? | default "")
            let ttype = ($it.type? | default "target")
            if not ($tname | is-empty) {
                $rows = ($rows | append [[name description]; [$tname $ttype]])
            }
        }
    }
    $rows | uniq-by name
}

# Parse unit tests and suites from `intro-tests.json` in the active or child build directories.
def meson-tests [-C: string]: nothing -> table<name: string, suite: string, description: string> {
    let base = ($C | default ".")
    let direct = ($base | path join "meson-info" "intro-tests.json")
    let files = if ($direct | path exists) {
        [$direct]
    } else {
        try { glob "*/meson-info/intro-tests.json" } catch { [] }
    }
    mut rows = []
    for jf in $files {
        let items = (try { open $jf } catch { [] })
        for it in $items {
            let tname = ($it.name? | default "")
            let suites = ($it.suite? | default ["default"])
            if not ($tname | is-empty) {
                for s in $suites {
                    let s_str = ($s | into string)
                    $rows = ($rows | append [[name suite description]; [$tname $s_str $"Test in suite ($s_str)"]])
                }
            }
        }
    }
    $rows | uniq-by name suite
}

# Discover subproject names from `subprojects/*.wrap` files and subdirectories.
def meson-subprojects []: nothing -> table<name: string, description: string> {
    if not ("subprojects" | path exists) { return [] }
    let entries = (try { %ls subprojects } catch { [] })
    mut rows = []
    for e in $entries {
        let base = ($e.name | path basename)
        if ($base | str ends-with ".wrap") {
            let sname = ($base | str replace --regex '\.wrap$' '')
            $rows = ($rows | append [[name description]; [$sname "Wrap definition"]])
        } else if $e.type == "dir" and $base != "packagecache" and $base != "packagefiles" {
            $rows = ($rows | append [[name description]; [$base "Subproject directory"]])
        }
    }
    $rows | uniq-by name
}

# Option key=value assignment joining option names to declared choices while permitting custom values.
type meson-option-assignment = [
    name: string@meson-options.name "=" choice: string@meson-options.choice
] | [
    name: string@meson-options.name "=" value: text
] | [
    custom: string "=" value: text
]

# Open target name with introspected suggestions.
type meson-target-spec = string@meson-targets.name | [custom: string]

# Open test name with introspected suggestions.
type meson-test-spec = string@meson-tests.name | [custom: string]

# Open test suite name with introspected suggestions.
type meson-suite-spec = string@meson-tests.suite | [custom: string]

# Open subproject name with discovered suggestions.
type meson-subproject-spec = string@meson-subprojects.name | [custom: string]

# Built-in Meson core configuration options shared by `meson setup` and `meson configure`.
type meson-core-options = (
    --prefix: path                                 # Installation prefix directory
    --bindir: path                                 # Executable installation directory
    --datadir: path                                # Data file installation directory
    --includedir: path                             # Header file installation directory
    --infodir: path                                # Info documentation installation directory
    --libdir: path                                 # Library installation directory
    --licensedir: path                             # License file installation directory
    --libexecdir: path                             # Library executable installation directory
    --localedir: path                              # Locale data installation directory
    --localstatedir: path                          # Local state directory
    --mandir: path                                 # Manual page installation directory
    --sbindir: path                                # System executable installation directory
    --sharedstatedir: path                         # Architecture-independent data directory
    --sysconfdir: path                             # System configuration file directory
    --auto-features: string@$MESON_AUTO_FEATURES   # Override value of all auto features
    --backend: string@$MESON_BACKENDS              # Code generation backend to use
    --buildtype: string@$MESON_BUILDTYPES          # Build configuration type
    --debug                                        # Enable debug symbols and debug information
    --default-library: string@$MESON_DEFAULT_LIBS  # Default library linkage type
    --default-both-libraries: string@$MESON_DEFAULT_LIBS  # Default linkage for both_libraries targets
    --errorlogs                                    # Print logs from failing tests by default
    --install-umask: string                        # Default umask applied to installed files
    --layout: string@$MESON_LAYOUTS                # Build directory layout style
    --optimization: string@$MESON_OPTIMIZATIONS    # Compiler optimization level
    --prefer-static                                # Try static linking before shared linking
    --stdsplit                                     # Split stdout and stderr in test logs
    --strip                                        # Strip targets during installation
    --unity: string@$MESON_UNITY                   # Unity build source amalgamation mode
    --unity-size: int                              # Number of sources per unity block
    --warnlevel: string@$MESON_WARNLEVELS          # Compiler warning verbosity level
    --werror                                       # Treat all compiler warnings as errors
    --wrap-mode: string@$MESON_WRAP_MODES          # Subproject wrap resolution policy
    --force-fallback-for: list<meson-subproject-spec>  # Force wrap fallback for listed subprojects
    --vsenv                                        # Activate Visual Studio build environment
    --pkg-config-path: list<directory>             # Extra directories for pkg-config searches
    --cmake-prefix-path: list<directory>           # Extra prefixes for CMake dependency searches
    "-D<opt>"*: meson-option-assignment            # Set a project or built-in build option (-Dopt=val)
    -D*: meson-option-assignment                   # Set a project or built-in build option (-D opt=val)
)

# High-productivity build system for C, C++, Rust, Fortran, and polyglot projects.
@example "Configure a directory named `build` with default values for compilation" "meson build"
@example "Display help" "meson -h"
@example "Display version" "meson -v"
export extern meson [
    (
        --help(-h)       # Show help message and exit
        | --version(-v)  # Print Meson version and exit
    )?
]

# Configure a build directory from a Meson source tree.
export extern "meson setup" [
    ...meson-core-options
    --native-file*: path          # File containing overrides for the native build machine
    --cross-file*: path           # File describing a cross-compilation host environment
    --fatal-meson-warnings        # Treat all Meson configuration warnings as fatal errors
    (
        --reconfigure             # Reconfigure an existing build directory with updated options
        | --wipe                  # Wipe build directory and reconfigure using prior options
    )?
    --clearcache                  # Clear cached dependency and compiler checks
    --version(-v)                 # Print Meson version and exit
    builddir?: directory          # Build output directory
    sourcedir?: directory         # Project source directory
]

# Inspect or modify options of an already configured Meson build directory.
export extern "meson configure" [
    ...meson-core-options
    --clearcache                  # Clear cached dependency discovery results
    --no-pager                    # Print option listing directly without a pager
    builddir?: directory          # Configured build directory to inspect or update
]

# Build targets in a configured Meson build directory.
@example "Compile the project" "meson compile -C <path_to_build_directory>"
export extern "meson compile" [
    -C: directory                 # Build directory to switch into before compiling
    --clean                       # Clean build artifacts instead of building
    --jobs(-j): int               # Number of parallel worker jobs to run
    --load-average(-l): number    # Maximum system load average before throttling jobs
    --verbose(-v)                 # Print executed compiler and linker commands
    --ninja-args: string          # Extra arguments forwarded to the Ninja backend
    --vs-args: string             # Extra arguments forwarded to the MSBuild backend
    --xcode-args: string          # Extra arguments forwarded to the xcodebuild backend
    ...targets: meson-target-spec # Specific targets to compile
]

# Run unit tests or benchmarks configured in a Meson build directory.
@example "Run all tests in the project" "meson test -C <path_to_build_directory>"
export extern "meson test" [
    -C: directory                      # Build directory containing configured tests
    --maxfail: int                     # Abort test run after this many failures
    --repeat: int                      # Number of times to repeat each selected test
    --no-rebuild                       # Do not rebuild out-of-date targets before testing
    --gdb                              # Run tests interactively under GDB
    --gdb-path: path                   # Custom GDB executable path
    --interactive(-i)                  # Attach terminal stdin/stdout directly to tests
    --list                             # List available tests without executing them
    --wrapper: string                  # Wrapper command (such as valgrind) to run tests under
    --suite*: meson-suite-spec         # Run only tests belonging to this suite
    --no-suite*: meson-suite-spec      # Exclude tests belonging to this suite
    --no-stdsplit                      # Keep stdout and stderr combined in test logs
    --print-errorlogs                  # Print full logs of failing tests to terminal
    --benchmark                        # Execute benchmarks instead of unit tests
    --logbase: string                  # Base filename for generated test logs
    --num-processes(-j): int           # Number of concurrent test processes
    (
        --verbose(-v)                  # Stream test output without buffering
        | --quiet(-q)                  # Suppress non-error status lines
    )?
    --timeout-multiplier(-t): number   # Scale configured test timeouts by this factor
    --setup: string                    # Named `add_test_setup` configuration to apply
    --test-args: string                # Arguments passed through to test executables
    --max-lines: int                   # Maximum log lines displayed for failed tests
    ...tests: meson-test-spec          # Specific test names to execute
]

# Install built targets and data files from a configured build directory.
@example "Install the project to `/usr/local`" "meson install -C <path_to_build_directory>"
export extern "meson install" [
    -C: directory                      # Build directory to install from
    --no-rebuild                       # Skip rebuilding targets prior to installation
    --only-changed                     # Overwrite destination files only when timestamps changed
    --quiet(-q)                        # Suppress per-file installation messages
    --destdir: directory               # Staging root overriding DESTDIR
    --dry-run(-n)                      # Log planned install actions without modifying disk
    --skip-subprojects?: string        # Comma-separated subproject patterns to omit
    --tags: list<string>               # Install only files tagged with these installation tags
    --strip                            # Strip installed binaries even if not configured with --strip
]

# Generate a release distribution archive from version control.
export extern "meson dist" [
    -C: directory                             # Configured build directory
    --allow-dirty                             # Permit creating archives with uncommitted changes
    --formats: list<string@$MESON_DIST_FORMATS>  # Archive formats to generate
    --include-subprojects                     # Bundle subproject sources inside the archive
    --no-tests                                # Skip building and testing the generated tarball
]

# Initialize a new Meson project skeleton in a directory.
@example "Generate a C project with a given name and version" "meson init -l c -n <myproject> --version <0_1>"
export extern "meson init" [
    -C: directory                             # Directory in which to initialize the project
    --name(-n): string                        # Project name
    --executable(-e): string                  # Name of generated executable target
    --deps(-d): list<string>                  # Comma-separated external dependency names
    --language(-l): string@$MESON_INIT_LANGS  # Primary programming language
    --build(-b)                               # Immediately configure and build after generating files
    --builddir: directory                     # Build directory path used with --build
    --force(-f)                               # Overwrite existing meson.build and source files
    --type: string@$MESON_INIT_TYPES          # Project target template kind
    --version: string                         # Initial project version string
    ...srcfiles: path                         # Existing source files to include in meson.build
]

# Query machine-readable JSON metadata about a Meson project or build directory.
export extern "meson introspect" [
    --ast                                     # Dump the Meson build file AST as JSON
    --benchmarks                              # List configured benchmark suites
    --buildoptions                            # List all project and built-in build options
    --buildsystem-files                       # List files comprising the build definition
    --compilers                               # List active compilers for host and build machines
    --dependencies                            # List resolved external dependencies
    --scan-dependencies                       # Statically scan meson.build for dependency() calls
    --installed                               # Map built targets to their final installed paths
    --install-plan                            # Detailed installation plan grouped by data type
    --machines                                # Host, build, and target machine descriptions
    --projectinfo                             # Project name, version, and subproject metadata
    --targets                                 # List top-level build targets and their sources
    --tests                                   # List configured unit tests and commands
    --backend: string@$MESON_BACKENDS         # Backend assumed during unconfigured introspection
    --all(-a)                                 # Output every introspection section in one JSON object
    --indent(-i)                              # Pretty-print JSON output with indentation
    --force-object-output(-f)                 # Always wrap output in a keyed top-level JSON object
    builddir?: path                           # Configured build directory or meson.build path
]

# Manage WrapDB subproject dependency definitions.
export extern "meson wrap" [
    --help(-h)                                # Show wrap subcommand help
]

# List all packages available in WrapDB.
export extern "meson wrap list" [
    --allow-insecure                          # Permit unencrypted HTTP connections
]

# Search WrapDB packages by name pattern.
export extern "meson wrap search" [
    --allow-insecure                          # Permit unencrypted HTTP connections
    name: string                              # Search query string
]

# Install a dependency wrap from WrapDB into `subprojects/`.
export extern "meson wrap install" [
    --allow-insecure                          # Permit unencrypted HTTP connections
    name: string                              # WrapDB package name to install
]

# Update subproject wraps to their latest WrapDB releases.
export extern "meson wrap update" [
    --allow-insecure                          # Permit unencrypted HTTP connections
    --force                                   # Update wraps that do not appear to originate from WrapDB
    --num-processes(-j): int                  # Number of parallel wrap update workers
    --sourcedir: directory                    # Project root directory containing subprojects/
    ...names: meson-subproject-spec           # Specific wrap names to update
]

# Show available versions and revisions of a WrapDB package.
export extern "meson wrap info" [
    --allow-insecure                          # Permit unencrypted HTTP connections
    name: string                              # WrapDB package name to query
]

# Show installed vs latest available versions of local wraps.
export extern "meson wrap status" [
    --allow-insecure                          # Permit unencrypted HTTP connections
]

# Promote a nested subproject wrap into the top-level `subprojects/` directory.
export extern "meson wrap promote" [
    project_path: path                        # Path to nested subproject directory or .wrap file
]

# Refresh the local WrapDB package database cache.
export extern "meson wrap update-db" [
    --allow-insecure                          # Permit unencrypted HTTP connections
]

# Manage checked-out subproject trees in `subprojects/`.
export extern "meson subprojects" [
    --help(-h)                                # Show subprojects management help
]

# Update all or selected subproject trees from their upstream wrap sources.
export extern "meson subprojects update" [
    --sourcedir: directory                             # Root project source directory
    --types: list<string@$MESON_SUBPROJECT_TYPES>      # Filter subprojects by wrap VCS/file type
    --num-processes(-j): int                           # Number of concurrent update tasks
    --allow-insecure                                   # Permit insecure transport connections
    (
        --rebase                                       # Rebase local commits onto wrap revision
        | --reset                                      # Hard-reset working tree to wrap revision
    )?
    ...subprojects: meson-subproject-spec              # Subprojects to update (defaults to all)
]

# Checkout or create a Git branch across subprojects.
export extern "meson subprojects checkout" [
    --sourcedir: directory                             # Root project source directory
    --types: list<string@$MESON_SUBPROJECT_TYPES>      # Filter subprojects by wrap type
    --num-processes(-j): int                           # Number of concurrent checkout tasks
    --allow-insecure                                   # Permit insecure transport connections
    -b                                                 # Create a new branch before checking it out
    branch_name?: string                               # Branch name (defaults to wrap revision)
    ...subprojects: meson-subproject-spec              # Subprojects to switch
]

# Pre-download subproject archives and repositories without configuring.
export extern "meson subprojects download" [
    --sourcedir: directory                             # Root project source directory
    --types: list<string@$MESON_SUBPROJECT_TYPES>      # Filter subprojects by wrap type
    --num-processes(-j): int                           # Number of concurrent download workers
    --allow-insecure                                   # Permit insecure transport connections
    ...subprojects: meson-subproject-spec              # Subprojects to download
]

# Execute an arbitrary command inside each subproject directory.
export extern "meson subprojects foreach" [
    --sourcedir: directory                             # Root project source directory
    --types: list<string@$MESON_SUBPROJECT_TYPES>      # Filter subprojects by wrap type
    --num-processes(-j): int                           # Number of concurrent processes
    --allow-insecure                                   # Permit insecure transport connections
    ...command: string@command                         # Command line to execute in each subproject
]

# Remove downloaded and extracted subproject artifacts.
export extern "meson subprojects purge" [
    --sourcedir: directory                             # Root project source directory
    --types: list<string@$MESON_SUBPROJECT_TYPES>      # Filter subprojects by wrap type
    --num-processes(-j): int                           # Number of concurrent workers
    --allow-insecure                                   # Permit insecure transport connections
    --include-cache                                    # Delete `subprojects/packagecache` archives too
    --confirm                                          # Actually delete files instead of dry-running
    ...subprojects: meson-subproject-spec              # Subprojects to purge
]

# Apply or save overlay `packagefiles` patches for subprojects.
export extern "meson subprojects packagefiles" [
    --sourcedir: directory                             # Root project source directory
    --types: list<string@$MESON_SUBPROJECT_TYPES>      # Filter subprojects by wrap type
    --num-processes(-j): int                           # Number of concurrent workers
    --allow-insecure                                   # Permit insecure transport connections
    (
        --apply                                        # Re-apply packagefiles overlay into subproject
        | --save                                       # Save modified overlay files back to packagefiles
    )?
    ...subprojects: meson-subproject-spec              # Subprojects to process
]

# Programmatically modify `meson.build` target, kwarg, or default_options definitions.
export extern "meson rewrite" [
    --sourcedir(-s): directory                         # Project source directory
    --verbose(-V)                                      # Enable verbose rewriter diagnostics
    --skip-errors(-S)                                  # Continue rewriting past recoverable errors
]

# Modify build target sources or definitions via `meson rewrite target`.
export extern "meson rewrite target" [
    --sourcedir: directory                             # Project source directory
    --verbose(-V)                                      # Enable verbose rewriter diagnostics
    --skip-errors(-S)                                  # Skip errors instead of aborting
    --subdir(-s): directory                            # Subdirectory for newly added target
    --type: string@$MESON_REWRITE_TARGET_TYPES         # Target type when running add_target
    target: meson-target-spec                          # Target name or ID
    operation: string@$MESON_REWRITE_TARGET_OPS        # Target rewrite operation
    ...sources: path                                   # Source files to add or remove
]

# Modify function keyword arguments in `meson.build`.
export extern "meson rewrite kwargs" [
    --sourcedir(-s): directory                         # Project source directory
    --verbose(-V)                                      # Enable verbose rewriter diagnostics
    --skip-errors(-S)                                  # Skip errors instead of aborting
    operation: string@$MESON_REWRITE_KWARGS_OPS        # Keyword argument edit operation
    function: string@$MESON_REWRITE_FUNCTIONS          # Meson function kind to edit
    id: string                                         # Function target/dependency ID (or `/` for project)
    ...kwargs: string                                  # Alternating keyword and value pairs
]

# Modify `default_options` on the top-level `project()` call.
export extern "meson rewrite default-options" [
    --sourcedir(-s): directory                         # Project source directory
    --verbose(-V)                                      # Enable verbose rewriter diagnostics
    --skip-errors(-S)                                  # Skip errors instead of aborting
    operation: string@$MESON_REWRITE_DEFOPT_OPS        # Default-option operation (`set` or `delete`)
    ...options: string                                 # Option keys or key/value pairs
]

# Apply a batch of rewriter operations from a JSON file or literal string.
export extern "meson rewrite command" [
    --sourcedir(-s): directory                         # Project source directory
    --verbose(-V)                                      # Enable verbose rewriter diagnostics
    --skip-errors(-S)                                  # Skip errors instead of aborting
    json: path                                         # JSON command batch file or payload
]

# Run a command or interactive shell inside the build directory's developer environment.
export extern "meson devenv" [
    -C: directory                                      # Configured Meson build directory
    --workdir(-w): directory                           # Working directory to enter before running command
    --dump?: path                                      # Dump environment variables (optionally to a file)
    --dump-format: string@$MESON_DUMP_FORMATS          # Output syntax used with --dump
    --
    ...command: string@command                         # Command to run in the developer environment
]

# Generate a Meson native or cross machine file from current environment variables.
export extern "meson env2mfile" [
    -o: path                                           # Output machine file path
    (
        --cross                                        # Generate a cross-compilation machine file
        | --native                                     # Generate a native build machine file
    )
    --debarch: string                                  # Debian dpkg architecture name
    --gccsuffix: string                                # Compiler binary version suffix (e.g. `-13`)
    --use-for-build                                    # Read `*_FOR_BUILD` environment variables
    --system: string                                   # Target operating system name
    --subsystem: string                                # Target OS subsystem (e.g. `macos`, `ios`)
    --kernel: string                                   # Target kernel name (e.g. `linux`, `nt`)
    --cpu: string                                      # Specific target CPU model
    --cpu-family: string                               # Target CPU family (`x86_64`, `aarch64`, `riscv64`)
    --endian: string@$MESON_ENDIAN                     # Target machine byte endianness
]

# Test build reproducibility across varied paths and environments.
export extern "meson reprotest" [
    --intermediaries                                   # Compare intermediate object files as well
    --
    ...mesonargs: string                               # Extra arguments forwarded to `meson setup`
]

# Format `meson.build` and `meson.options` files into canonical style.
export extern "meson format(fmt)" [
    (
        --check-only(-q)                               # Exit non-zero if any file requires formatting
        | --inplace(-i)                                # Modify files in place
        | --output(-o): path                           # Write formatted result of a single input to path
    )?
    --recursive(-r)                                    # Recursively format subdirectories
    --configuration(-c): path                          # Path to `meson.format` configuration file
    --editor-config(-e)                                # Honour `.editorconfig` indentation settings
    ...sources: path                                   # Meson build files or directories to format
]

# Display help for a Meson subcommand.
export extern "meson help" [
    subcommand?: string@[setup configure dist install introspect init test wrap subprojects rewrite compile devenv env2mfile reprotest format]  # Subcommand to describe
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
