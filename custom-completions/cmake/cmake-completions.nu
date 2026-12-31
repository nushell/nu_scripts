# Completions for CMake 3.31 (`cmake`, `ctest`, and `cpack`, modeled from `Source/cmakemain.cxx`,
# `Source/cmcmd.cxx`, `Source/ctest.cxx`, and `Source/CPack/cpack.cxx`).

const CMAKE_TYPES = {
    BOOL: "Boolean ON/OFF cache entry"
    FILEPATH: "Filesystem path to a file"
    PATH: "Filesystem path to a directory"
    STRING: "Arbitrary text string value"
    INTERNAL: "Internal cache variable hidden from GUI editors"
    UNINITIALIZED: "Untyped cache variable"
}

const CMAKE_GENERATORS = {
    Ninja: "Generate build.ninja single-configuration manifest"
    "Ninja Multi-Config": "Generate multi-configuration build-<Config>.ninja manifests"
    "Unix Makefiles": "Generate standard POSIX Makefiles"
    "MSYS Makefiles": "Generate Makefiles for MSYS /bin/sh"
    "MinGW Makefiles": "Generate Makefiles for mingw32-make"
    "NMake Makefiles": "Generate Makefiles for MSVC nmake"
    "NMake Makefiles JOM": "Generate Makefiles for Qt jom parallel runner"
    "Watcom WMake": "Generate OpenWatcom wmake Makefiles"
    "Green Hills MULTI": "Generate Green Hills MULTI project files"
    Xcode: "Generate Apple Xcode .xcodeproj bundle"
    FASTBuild: "Generate FASTBuild fbuild.bff manifest"
    "Visual Studio 17 2022": "Generate Visual Studio 2022 .sln solution"
    "Visual Studio 16 2019": "Generate Visual Studio 2019 .sln solution"
    "Visual Studio 15 2017": "Generate Visual Studio 2017 .sln solution"
}

const CMAKE_ARCHS = {
    Win32: "32-bit x86 Windows architecture"
    x64: "64-bit x86_64 Windows architecture"
    ARM: "32-bit ARM Windows architecture"
    ARM64: "64-bit ARM64 Windows architecture"
    ARM64EC: "ARM64 Emulation Compatible Windows architecture"
}

const CMAKE_BUILD_CONFIGS = {
    Debug: "Debug symbols enabled without optimization"
    Release: "Full optimization with assertions disabled"
    RelWithDebInfo: "Optimized build retaining debug symbols"
    MinSizeRel: "Size-optimized release build"
}

const CMAKE_LOG_LEVELS = {
    ERROR: "Show only fatal and non-fatal errors"
    WARNING: "Show warnings and errors"
    NOTICE: "Show important notices, warnings, and errors"
    STATUS: "Show general project status messages"
    VERBOSE: "Show detailed status output"
    DEBUG: "Show maintainer debug messages"
    TRACE: "Show fine-grained trace messages"
}

const CMAKE_TRACE_FORMATS = {
    human: "Human-readable plain-text trace lines"
    "json-v1": "Structured JSON v1 trace objects"
}

const CMAKE_PROFILING_FORMATS = {
    "google-trace": "Chrome/Perfetto trace_event JSON format"
}

const CMAKE_PKG_REFS = {
    on: "Restore external package references before building"
    only: "Restore external package references without building"
    off: "Skip restoring external package references"
}

const CMAKE_PRESET_TYPES = {
    configure: "List configurePresets"
    build: "List buildPresets"
    test: "List testPresets"
    package: "List packagePresets"
    workflow: "List workflowPresets"
    all: "List presets for all workflow stages"
}

const CMAKE_FIND_PKG_MODES = {
    EXIST: "Verify only that the package can be located"
    COMPILE: "Print compiler flags required by the package"
    LINK: "Print linker flags required by the package"
}

const CMAKE_E_COMMANDS = {
    capabilities: "Report CMake capabilities and supported generators as JSON"
    cat: "Concatenate files and print to standard output"
    chdir: "Change working directory and execute a command"
    compare_files: "Check whether two files have identical content"
    copy: "Copy files to destination (always overwriting)"
    copy_directory: "Copy entire directories recursively to destination"
    copy_directory_if_different: "Copy directory contents only when files differ"
    copy_if_different: "Copy file only if destination content differs"
    create_hardlink: "Create a filesystem hard link"
    create_symlink: "Create a symbolic link"
    echo: "Print arguments followed by a newline"
    echo_append: "Print arguments without a trailing newline"
    env: "Run a command in a modified environment"
    environment: "Display all current environment variables"
    false: "Do nothing and exit with non-zero status"
    make_directory: "Create one or more directories recursively"
    md5sum: "Compute MD5 checksums of files"
    remove: "Remove files (deprecated; prefer rm)"
    remove_directory: "Remove directories recursively (deprecated; prefer rm -r)"
    rename: "Rename or move a file or directory"
    rm: "Remove files or directories"
    server: "Unavailable legacy CMake server stub"
    sha1sum: "Compute SHA-1 checksums of files"
    sha224sum: "Compute SHA-224 checksums of files"
    sha256sum: "Compute SHA-256 checksums of files"
    sha384sum: "Compute SHA-384 checksums of files"
    sha512sum: "Compute SHA-512 checksums of files"
    sleep: "Pause execution for the given durations in seconds"
    tar: "Create, extract, or list tar/zip/7z archives"
    time: "Run a command and print elapsed wall/CPU times"
    touch: "Create files or update modification timestamps"
    touch_nocreate: "Update modification timestamps of existing files only"
    true: "Do nothing and exit with zero status"
}

const CTEST_REPEAT_MODES = {
    "until-fail": "Require each test to pass N times (stop on first failure)"
    "until-pass": "Allow each test up to N attempts to pass"
    "after-timeout": "Allow timed-out tests up to N attempts"
}

const CTEST_OUTPUT_JUNIT_VERBOSITY = {
    default: "Standard console output"
    verbose: "Verbose test output (-V)"
    extra: "Extra-verbose test output (-VV)"
}

const CPACK_GENERATORS = {
    TGZ: "Gzip-compressed tar archive (.tar.gz)"
    TXZ: "XZ-compressed tar archive (.tar.xz)"
    TBZ2: "Bzip2-compressed tar archive (.tar.bz2)"
    TZ: "Compress tar archive (.tar.Z)"
    TZST: "Zstandard-compressed tar archive (.tar.zst)"
    ZIP: "PKZIP archive (.zip)"
    7Z: "7-Zip archive (.7z)"
    DEB: "Debian binary package (.deb)"
    RPM: "RPM binary package (.rpm)"
    NSIS: "Nullsoft Scriptable Install System installer (.exe)"
    NSIS64: "64-bit NSIS Windows installer (.exe)"
    WIX: "WiX Toolset Windows Installer (.msi)"
    IFW: "Qt Installer Framework installer"
    DragNDrop: "macOS DMG Drag-and-Drop disk image"
    Bundle: "macOS Application Bundle"
    productbuild: "macOS .pkg installer built via productbuild"
    NuGet: "NuGet package (.nupkg)"
    STGZ: "Self-extracting gzipped tar archive (.sh)"
    External: "External CPack JSON generator"
}

# Built-in well-known `CMAKE_*` cache variables merged with workspace `CMakeCache.txt` entries.
def cmake-standard-vars []: nothing -> table<name: string, description: string> {
    [
        [name description];
        [CMAKE_BUILD_TYPE "Single-config build type (Debug, Release, RelWithDebInfo, MinSizeRel)"]
        [CMAKE_INSTALL_PREFIX "Installation root prefix directory"]
        [CMAKE_TOOLCHAIN_FILE "Path to cross-compilation or package-manager toolchain file"]
        [CMAKE_PREFIX_PATH "Semicolon-separated search prefixes for find_package()"]
        [CMAKE_EXPORT_COMPILE_COMMANDS "Emit compile_commands.json for Ninja and Makefile generators"]
        [CMAKE_C_COMPILER "C compiler executable path or name"]
        [CMAKE_CXX_COMPILER "C++ compiler executable path or name"]
        [CMAKE_C_STANDARD "Default C language standard (99, 11, 17, 23)"]
        [CMAKE_CXX_STANDARD "Default C++ language standard (14, 17, 20, 23, 26)"]
        [CMAKE_C_FLAGS "Extra flags passed to the C compiler"]
        [CMAKE_CXX_FLAGS "Extra flags passed to the C++ compiler"]
        [CMAKE_EXE_LINKER_FLAGS "Extra flags passed when linking executables"]
        [CMAKE_SHARED_LINKER_FLAGS "Extra flags passed when linking shared libraries"]
        [CMAKE_POSITION_INDEPENDENT_CODE "Default POSITION_INDEPENDENT_CODE (-fPIC) for targets"]
        [CMAKE_INTERPROCEDURAL_OPTIMIZATION "Default LTO / IPO setting for targets"]
        [CMAKE_COLOR_DIAGNOSTICS "Force colored compiler diagnostics ON or OFF"]
        [CMAKE_OSX_ARCHITECTURES "Target macOS/iOS architectures (arm64, x86_64)"]
        [CMAKE_OSX_DEPLOYMENT_TARGET "Minimum macOS deployment version"]
        [CMAKE_MSVC_RUNTIME_LIBRARY "MSVC runtime library selection (MultiThreadedDLL, etc.)"]
        [CMAKE_FIND_ROOT_PATH "Root path list searched during cross-compilation"]
        [CMAKE_SYSROOT "Compiler --sysroot directory"]
        [BUILD_SHARED_LIBS "Build unannotated add_library() targets as shared libraries"]
        [BUILD_TESTING "Enable CTest testing tree via include(CTest)"]
    ]
}

# Parse cache variable names from `CMakeCache.txt` (in `-B`, `.`, or immediate build subdirectories).
def cmake-vars [-B: string]: nothing -> table<name: string, description: string> {
    mut rows = (cmake-standard-vars)
    let explicit = if ($B | is-not-empty) {
        let p = ($B | path join "CMakeCache.txt")
        if ($p | path exists) { [$p] } else { [] }
    } else {
        []
    }
    let local = if ("CMakeCache.txt" | path exists) { ["CMakeCache.txt"] } else { [] }
    let child = (try { glob "*/CMakeCache.txt" } catch { [] })
    for cf in ($explicit | append $local | append $child) {
        let lines = (try { open --raw $cf | lines } catch { [] })
        mut help_line = ""
        for line in $lines {
            if ($line | str starts-with "//") {
                $help_line = ($line | str substring 2.. | str trim)
            } else if ($line | str starts-with "#") or ($line | str trim | is-empty) {
                $help_line = ""
            } else {
                let m = ($line | parse --regex '^([A-Za-z0-9_+-]+):([A-Z]+)=(.*)$')
                if not ($m | is-empty) {
                    let entry = ($m | first)
                    if $entry.capture1 != "INTERNAL" and not ($entry.capture0 | str ends-with "-ADVANCED") {
                        let desc = if ($help_line | is-empty) { $"Cached ($entry.capture1) = ($entry.capture2)" } else { $help_line }
                        $rows = ($rows | append [[name description]; [$entry.capture0 $desc]])
                    }
                    $help_line = ""
                }
            }
        }
    }
    $rows | uniq-by name
}

# Parse configure/build/test/package/workflow presets from `CMakePresets.json` and `CMakeUserPresets.json`.
def cmake-presets [-S: string]: nothing -> table<kind: string, name: string, description: string> {
    let root = ($S | default ".")
    let mapping = [
        [field kind];
        [configurePresets configure]
        [buildPresets build]
        [testPresets test]
        [packagePresets package]
        [workflowPresets workflow]
    ]
    mut files = []
    for fn in ["CMakePresets.json" "CMakeUserPresets.json"] {
        let p = ($root | path join $fn)
        if ($p | path exists) {
            $files = ($files | append $p)
            let inc = (try { open $p | get -o include | default [] } catch { [] })
            for rel in $inc {
                let ip = ($root | path join ($rel | into string))
                if ($ip | path exists) {
                    $files = ($files | append $ip)
                }
            }
        }
    }
    mut rows = []
    for f in ($files | uniq) {
        let doc = (try { open $f } catch { {} })
        for mp in $mapping {
            let items = ($doc | get -o $mp.field | default [])
            for it in $items {
                let hidden = ($it.hidden? | default false)
                let pname = ($it.name? | default "")
                if (not $hidden) and (not ($pname | is-empty)) {
                    let desc = ($it.displayName? | default ($it.description? | default $"CMake ($mp.kind) preset"))
                    $rows = ($rows | append [[kind name description]; [$mp.kind $pname $desc]])
                }
            }
        }
    }
    $rows | uniq-by kind name
}

# Parse targets from `<dir>/build.ninja` or `<dir>/Makefile` for `cmake --build <dir> --target`.
def cmake-build-targets [--build: string]: nothing -> table<name: string, description: string> {
    let dir = ($build | default ".")
    mut rows = [
        [name description];
        [all "Build all default targets"]
        [clean "Remove built target artifacts"]
        [install "Run installation rules"]
        [test "Run CTest test suite"]
        [package "Build CPack distribution packages"]
        [rebuild_cache "Re-run CMake configure step"]
    ]
    let ninja_path = ($dir | path join "build.ninja")
    if ($ninja_path | path exists) {
        let lines = (try { open --raw $ninja_path | lines } catch { [] })
        for line in $lines {
            if ($line | str starts-with "build ") {
                let outs = ($line | str substring 6.. | split row ":" | first | split row "|" | first | str trim | split row --regex '\s+')
                for t in $outs {
                    if not ($t | str contains "/") and not ($t | str starts-with "CMakeFiles") {
                        $rows = ($rows | append [[name description]; [$t "Ninja target"]])
                    }
                }
            }
        }
    }
    let make_path = ($dir | path join "Makefile")
    if ($make_path | path exists) {
        let lines = (try { open --raw $make_path | lines } catch { [] })
        for line in $lines {
            let m = ($line | parse --regex '^([A-Za-z0-9_.-]+):(?:\s|$)')
            if not ($m | is-empty) {
                let t = ($m | first | get capture0)
                if not ($t | str starts-with ".") {
                    $rows = ($rows | append [[name description]; [$t "Makefile target"]])
                }
            }
        }
    }
    $rows | uniq-by name
}

# Cache definition sequence `VAR[:TYPE]=VALUE` completing cached & standard `CMAKE_*` names and cache types.
type cmake-cache-entry = [
    var: string@cmake-vars.name (":" kind: string@$CMAKE_TYPES)? "=" val: text
] | [
    var: string (":" kind: string@$CMAKE_TYPES)? "=" val: text
]

# Open cache variable glob pattern for `-U`.
type cmake-undef-pattern = string@cmake-vars.name | [pattern: string]

# Open CMake generator name suggesting all official generators.
type cmake-generator-spec = string@$CMAKE_GENERATORS | [custom: string]

# Open build configuration suggesting standard multi-config names.
type cmake-config-spec = string@$CMAKE_BUILD_CONFIGS | [custom: string]

# Open configure preset from CMakePresets.json.
type cmake-configure-preset = string@cmake-presets.name(kind: configure) | [custom: string]

# Open build preset from CMakePresets.json.
type cmake-build-preset = string@cmake-presets.name(kind: build) | [custom: string]

# Open test preset from CMakePresets.json.
type cmake-test-preset = string@cmake-presets.name(kind: test) | [custom: string]

# Open package preset from CMakePresets.json.
type cmake-package-preset = string@cmake-presets.name(kind: package) | [custom: string]

# Open workflow preset from CMakePresets.json.
type cmake-workflow-preset = string@cmake-presets.name(kind: workflow) | [custom: string]

# Open build target name discovered from `build.ninja` or `Makefile`.
type cmake-target-spec = string@cmake-build-targets.name | [custom: string]

# CTest `--repeat <mode>:<count>` specification.
type ctest-repeat-spec = [mode: string@$CTEST_REPEAT_MODES ":" count: int]

# Configure and generate native build systems with CMake.
@example "Generate a build recipe in the current directory with `CMakeLists.txt` from a project directory" "cmake <path_to_project_directory>"
@example "Generate a build recipe, with build type set to `Release` with CMake variable" "cmake <path_to_project_directory> -D CMAKE_BUILD_TYPE=Release"
@example "Generate a build recipe using `generator_name` as the underlying build system" "cmake -G <generator_name> <path_to_project_directory>"
@example "Display help" "cmake -h"
export extern cmake [
    -S: directory                                    # Explicit path to root CMakeLists.txt source directory
    -B: directory                                    # Explicit path to build tree directory
    -C: path                                         # Pre-load a CMake script to populate the initial cache
    "-D<def>"*: cmake-cache-entry                    # Create or update a CMake cache entry (-DVAR[:TYPE]=VAL)
    -D*: cmake-cache-entry                           # Create or update a CMake cache entry (-D VAR[:TYPE]=VAL)
    "-U<glob>"*: cmake-undef-pattern                 # Remove matching entries from CMakeCache.txt (-UGLOB)
    -U*: cmake-undef-pattern                         # Remove matching entries from CMakeCache.txt (-U GLOB)
    -G: cmake-generator-spec                         # Specify a build system generator
    -T: string                                       # Toolset specification for the generator, if supported
    -A: string@$CMAKE_ARCHS | string               # Platform architecture name, if supported by generator
    --toolchain: path                                # Cross-compiling toolchain file (CMAKE_TOOLCHAIN_FILE)
    --install-prefix: directory                      # Installation directory (CMAKE_INSTALL_PREFIX)
    -Wdev                                            # Enable developer warnings
    -Wno-dev                                         # Suppress developer warnings
    -Werror=dev                                      # Make developer warnings fatal errors
    -Wno-error=dev                                   # Do not make developer warnings fatal errors
    -Wdeprecated                                     # Enable deprecation warnings in CMakeLists.txt
    -Wno-deprecated                                  # Suppress deprecation warnings
    -Werror=deprecated                               # Make deprecation warnings fatal errors
    -Wno-error=deprecated                            # Do not make deprecation warnings fatal errors
    --fresh                                          # Configure a fresh build tree, removing existing CMakeCache.txt
    (
        -L                                           # List non-advanced cached variables
        | -LA                                        # List all cached variables including advanced ones
        | -LH                                        # List non-advanced cached variables with help strings
        | -LAH                                       # List all cached variables with help strings
        | -LHA                                       # List all cached variables with help strings
    )?
    -N                                               # View mode only (load cache without running configure/generate)
    --graphviz: path                                 # Generate Graphviz dot dependency graph of targets
    --system-information?: path                      # Dump comprehensive host/compiler system information
    --log-level: string@$CMAKE_LOG_LEVELS            # Set message() diagnostic verbosity threshold
    --log-context                                    # Prefix message() lines with current listfile context
    --debug-trycompile                               # Do not delete try_compile() scratch directories
    --debug-output                                   # Put CMake in debug diagnostic output mode
    --debug-find                                     # Put CMake find_*() commands in debug trace mode
    --debug-find-pkg: list<string>                   # Limit find debug output to comma-separated packages
    --debug-find-var: list<string>                   # Limit find debug output to comma-separated variables
    --trace                                          # Print trace of every CMake command executed
    --trace-expand                                   # Print trace with variable references expanded
    --trace-format: string@$CMAKE_TRACE_FORMATS      # Set output format of --trace lines
    --trace-source*: path                            # Trace only executions of the named CMake file
    --trace-redirect: path                           # Redirect trace output to a file instead of stderr
    --warn-uninitialized                             # Warn when uninitialized variables are referenced
    --no-warn-unused-cli                             # Do not warn about unused -D variables on the command line
    --check-system-vars                              # Also check problems with variables in system modules
    --compile-no-warning-as-error                    # Ignore COMPILE_WARNING_AS_ERROR target properties
    --debugger                                       # Enable interactive DAP debugger during configuration
    --debugger-pipe: string                          # Named pipe or Unix domain socket for DAP debugger
    --debugger-dap-log: path                         # Write DAP protocol traffic log to path
    --profiling-format: string@$CMAKE_PROFILING_FORMATS  # Output format for CMake script profiling data
    --profiling-output: path                         # Output file path for CMake script profiling data
    --preset: cmake-configure-preset                 # Specify a configure preset from CMakePresets.json
    --list-presets?: string@$CMAKE_PRESET_TYPES      # List available presets from CMakePresets.json
    --version                                        # Print CMake version banner and exit
    source_or_build?: directory                      # Source directory or existing build directory
]

# Build a CMake-generated project binary tree (`cmake --build <dir>`).
export extern cmake [
    (--build?: directory)                            # Project binary directory to build (optional with --preset)
]

# Options specific to `cmake --build`.
@example "Use a generated recipe in a given directory to build artifacts" "cmake --build <path_to_build_directory>"
@example "Run a custom build target" "cmake --build <path_to_build_directory> -t <target_name>"
export extern "cmake --build" [
    --preset: cmake-build-preset                     # Use a build preset from CMakePresets.json
    --list-presets                                   # List available build presets
    --parallel(-j)?: int                             # Maximum concurrent build processes
    --target(-t)*: cmake-target-spec                 # Build specific target(s) instead of default targets
    --config: cmake-config-spec                      # Build configuration for multi-config generators
    --clean-first                                    # Build target `clean` first, then build
    --resolve-package-references: string@$CMAKE_PKG_REFS  # Restore external NuGet/package references
    --verbose(-v)                                    # Enable verbose build command output
    --use-stderr                                     # Ignored legacy compatibility flag
    --
    ...native_options: string                        # Options forwarded directly to the underlying build tool
]

# Install an already-built CMake project binary tree (`cmake --install <dir>`).
export extern cmake [
    (--install: directory)                           # Project binary directory to install
]

# Options specific to `cmake --install`.
@example "Install the build artifacts into `/usr/local/` and strip debugging symbols" "cmake --install <path_to_build_directory> --strip"
@example "Install the build artifacts using a custom prefix for paths" "cmake --install <path_to_build_directory> --strip --prefix <path_to_directory>"
export extern "cmake --install" [
    --config: cmake-config-spec                      # Build configuration to install for multi-config trees
    --component: string                              # Component-based install filter name
    --default-directory-permissions: string          # Default permissions (`u=rwx,g=rx,o=rx`) for created dirs
    --prefix: directory                              # Override installation prefix CMAKE_INSTALL_PREFIX
    --strip                                          # Strip binaries and shared libraries during install
    --parallel(-j): int                              # Parallel installation jobs
    --verbose(-v)                                    # Enable verbose per-file installation output
]

# Open the generated IDE project in its associated application (`cmake --open <dir>`).
export extern cmake [
    (--open: directory)                              # Generated project build directory to open
]

# Execute a CMake script file without configuring a project (`cmake [-D...] -P <script> [-- <args>...]`).
@options-first
export extern cmake [
    "-D<def>"*: cmake-cache-entry                    # Define script variable before -P (-DVAR=VAL)
    -D*: cmake-cache-entry                           # Define script variable before -P (-D VAR=VAL)
    (-P: path)                                       # Process the given CMake script file
    ...script_args: string                           # Positional arguments exposed as CMAKE_ARGV<N>
    --
    ...unparsed_script_args: string                  # Raw arguments (including flags) passed to the script
]

# Run a multi-stage workflow preset (`cmake --workflow --preset <name>`).
export extern cmake [
    (--workflow)                                     # Run a multi-step CMake workflow preset
    --preset: cmake-workflow-preset                  # Workflow preset name from CMakePresets.json
    --list-presets                                   # List available workflow presets
    --fresh                                          # Remove existing cache before running workflow configure step
]

# Execute platform-independent CMake command-line utilities (`cmake -E <command>`).
export extern cmake [
    (-E: string@$CMAKE_E_COMMANDS)                   # Run a built-in platform-independent utility command
]

# Report CMake capabilities in JSON format (`cmake -E capabilities`).
export extern "cmake -E capabilities" []

# Concatenate files to stdout (`cmake -E cat`).
export extern "cmake -E cat" [
    ...files: path                                   # Files to print sequentially to stdout
]

# Change directory and run a command (`cmake -E chdir <dir> <cmd>...`).
export extern "cmake -E chdir" [
    dir: directory@cwd                               # Directory to enter before running command
    ...cmd: string@command                           # Command and arguments to execute
]

# Compare two files byte-for-byte (`cmake -E compare_files`).
export extern "cmake -E compare_files" [
    --ignore-eol                                     # Ignore line-ending differences (LF vs CRLF)
    file1: path                                      # First file to compare
    file2: path                                      # Second file to compare
]

# Copy files to destination (`cmake -E copy`).
export extern "cmake -E copy" [
    -t: directory                                    # Copy all source arguments into this destination directory
    ...paths: path                                   # Source file(s) and destination path
]

# Copy files only when changed (`cmake -E copy_if_different`).
export extern "cmake -E copy_if_different" [
    ...paths: path                                   # Source file(s) and destination path
]

# Recursively copy directories (`cmake -E copy_directory`).
export extern "cmake -E copy_directory" [
    ...dirs: directory                               # Source directory(ies) and destination directory
]

# Recursively copy directories updating only changed files (`cmake -E copy_directory_if_different`).
export extern "cmake -E copy_directory_if_different" [
    ...dirs: directory                               # Source directory(ies) and destination directory
]

# Create a filesystem hard link (`cmake -E create_hardlink`).
export extern "cmake -E create_hardlink" [
    old: path                                        # Existing target file
    new: path                                        # Hard link path to create
]

# Create a symbolic link (`cmake -E create_symlink`).
export extern "cmake -E create_symlink" [
    old: path                                        # Target path stored in symlink
    new: path                                        # Symbolic link path to create
]

# Echo strings with a trailing newline (`cmake -E echo`).
export extern "cmake -E echo" [
    ...strings: string                               # Text arguments to print
]

# Echo strings without a trailing newline (`cmake -E echo_append`).
export extern "cmake -E echo_append" [
    ...strings: string                               # Text arguments to print
]

# Run a command in a modified environment (`cmake -E env`).
export extern "cmake -E env" [
    --unset*: string@env                             # Unset named environment variable
    --modify*: string                                # Apply `VAR=op:value` environment list modification
    ...assignments: [name: string@env "=" val: text] # `NAME=VALUE` environment variable assignments
    --
    ...cmd: string@command                           # Command line to execute
]

# Print current environment variables (`cmake -E environment`).
export extern "cmake -E environment" []

# Exit with status 1 (`cmake -E false`).
export extern "cmake -E false" []

# Exit with status 0 (`cmake -E true`).
export extern "cmake -E true" []

# Create directories recursively (`cmake -E make_directory`).
export extern "cmake -E make_directory" [
    ...dirs: directory                               # Directories to create
]

# Compute MD5 digests (`cmake -E md5sum`).
export extern "cmake -E md5sum" [
    ...files: path                                   # Files to checksum
]

# Compute SHA-1 digests (`cmake -E sha1sum`).
export extern "cmake -E sha1sum" [
    ...files: path                                   # Files to checksum
]

# Compute SHA-224 digests (`cmake -E sha224sum`).
export extern "cmake -E sha224sum" [
    ...files: path                                   # Files to checksum
]

# Compute SHA-256 digests (`cmake -E sha256sum`).
export extern "cmake -E sha256sum" [
    ...files: path                                   # Files to checksum
]

# Compute SHA-384 digests (`cmake -E sha384sum`).
export extern "cmake -E sha384sum" [
    ...files: path                                   # Files to checksum
]

# Compute SHA-512 digests (`cmake -E sha512sum`).
export extern "cmake -E sha512sum" [
    ...files: path                                   # Files to checksum
]

# Remove files or directories (`cmake -E rm`).
export extern "cmake -E rm" [
    -r                                               # Remove directories and their contents recursively
    -R                                               # Alias for -r recursive removal
    -f                                               # Ignore nonexistent files and never fail
    ...paths: path                                   # Files or directories to remove
]

# Legacy file removal (`cmake -E remove`).
export extern "cmake -E remove" [
    -f                                               # Ignore nonexistent files
    ...files: path                                   # Files to remove
]

# Legacy directory removal (`cmake -E remove_directory`).
export extern "cmake -E remove_directory" [
    ...dirs: directory                               # Directories to remove recursively
]

# Rename a file or directory (`cmake -E rename`).
export extern "cmake -E rename" [
    oldname: path                                    # Source path
    newname: path                                    # Destination path
]

# Legacy server stub (`cmake -E server`).
export extern "cmake -E server" []

# Sleep for one or more durations in seconds (`cmake -E sleep`).
export extern "cmake -E sleep" [
    ...seconds: number                               # Durations in seconds
]

# Create, extract, or list archives (`cmake -E tar`).
export extern "cmake -E tar" [
    flags: string                                    # Tar mode flags such as `cf`, `xf`, `tf`, `czf`, `xJf`
    archive: path                                    # Archive file path
    --mtime: string                                  # Override file modification timestamp inside archive
    --files-from: path                               # Read member paths one per line from file
    --format: string@[7zip gnutar pax paxr raw zip]  # Archive container format
    --touch                                          # Use current local timestamp when extracting files
    --
    ...files: path                                   # Member files or directories
]

# Measure command execution time (`cmake -E time`).
export extern "cmake -E time" [
    ...cmd: string@command                           # Command line to run and time
]

# Touch files creating missing ones (`cmake -E touch`).
export extern "cmake -E touch" [
    ...files: path                                   # Files to create or update
]

# Touch existing files without creating missing ones (`cmake -E touch_nocreate`).
export extern "cmake -E touch_nocreate" [
    ...files: path                                   # Existing files to touch
]

# Legacy `find_package` command-line query and CMake reference manual lookups.
export extern cmake [
    (
        --find-package                               # Run CMake in Makefile/pkg-config package lookup mode
        | --help-full?: path                         # Print all CMake manuals (optionally writing to a file)
        | --help-manual: string                      # Print a named CMake manual
        | --help-manual-list?: path                  # List all available CMake reference manuals
        | --help-command: string                     # Print documentation for a CMake command
        | --help-command-list?: path                 # List all CMake scripting/project commands
        | --help-commands?: path                     # Print cmake-commands manual
        | --help-module: string                      # Print documentation for a CMake module
        | --help-module-list?: path                  # List all bundled CMake modules
        | --help-modules?: path                      # Print cmake-modules manual
        | --help-policy: string                      # Print documentation for a CMP<NNNN> policy
        | --help-policy-list?: path                  # List all CMake policies
        | --help-policies?: path                     # Print cmake-policies manual
        | --help-property: string                    # Print documentation for a CMake property
        | --help-property-list?: path                # List all CMake properties
        | --help-properties?: path                   # Print cmake-properties manual
        | --help-variable: string                    # Print documentation for a CMake variable
        | --help-variable-list?: path                # List all documented CMake variables
        | --help-variables?: path                    # Print cmake-variables manual
    )
    "-D<def>"*: cmake-cache-entry                    # Package lookup variables (NAME, COMPILER_ID, LANGUAGE, MODE)
    -D*: cmake-cache-entry                           # Package lookup variables (-D NAME=Pkg -D MODE=EXIST)
    out?: path                                       # File to write the help to
]

# CMake test driver program for running and reporting project test suites.
@example "Run all tests defined in the CMake build directory, executing 4 jobs at a time in parallel" "ctest -j 4"
@example "Run all tests on all processor cores" "ctest -j"
@example "Run all tests defined in the CMake build directory and print detailed logs on failed tests" "ctest --output-on-failure"
@example "List available tests" "ctest -N"
@example "Run a single test based on its name, or filter on a `regex`" "ctest --output-on-failure -R '^<test_name>$'"
export extern ctest [
    --preset: cmake-test-preset                      # Use a test preset from CMakePresets.json
    --list-presets                                   # List available test presets
    --test-dir: directory                            # Specify directory in which to look for CTestTestfile.cmake
    --build-config(-C): cmake-config-spec            # Choose configuration to test (Debug, Release, etc.)
    (
        --verbose(-V)                                # Enable verbose output from tests
        | --extra-verbose                            # Enable more verbose output from tests
        | -VV                                        # Enable more verbose output from tests (-VV)
        | --quiet(-Q)                                # Make ctest quiet, suppressing summary banners
    )?
    --debug                                          # Displaying more verbose internals of CTest
    --progress                                       # Enable short live progress output on terminal
    --output-on-failure                              # Print anything output by a test program if it fails
    --stop-on-failure                                # Stop running the tests once one has failed
    -F                                               # Enable failover
    --parallel(-j)?: int                             # Run tests in parallel using N jobs
    --test-load: int                                 # Wait until CPU load drops below threshold before launching tests
    --tests-regex(-R): string                        # Run tests matching regular expression
    --exclude-regex(-E): string                      # Exclude tests matching regular expression
    --label-regex(-L): string                        # Run tests with labels matching regular expression
    --label-exclude: string                          # Exclude tests with labels matching regular expression
    -LE: string                                      # Exclude tests with labels matching regular expression (-LE)
    --show-only(-N)?: string@[human json-v1]         # Disable actual execution of tests and list them instead
    --rerun-failed                                   # Run only the tests that failed previously
    --repeat: ctest-repeat-spec                      # Run tests repeatedly (`until-fail:N`, `until-pass:N`, `after-timeout:N`)
    --timeout: number                                # Set the default test timeout in seconds
    --schedule-random                                # Use a random order for running tests
    --output-junit: path                             # Write test results to a JUnit XML file
    --output-log(-O): path                           # Output all CTest log messages to a file
    --no-tests: string@[error ignore]                # Behavior when no tests were found
    --no-label-summary                               # Disable timing summary information for labels
    --no-subproject-summary                          # Disable timing summary information for subprojects
    --print-labels                                   # Print all available test labels
    --force-new-ctest-process                        # Run child CTest instances as separate processes
    --version                                        # Print CTest version banner and exit
]

# CMake packaging driver for generating binary and source installers and archives.
export extern cpack [
    -G: list<string@$CPACK_GENERATORS> | string    # Semicolon/comma list of CPack package generators
    -C: cmake-config-spec                            # Specify the project build configuration(s) to package
    "-D<def>"*: cmake-cache-entry                    # Set CPack variable override (-DCPACK_PACKAGE_NAME=foo)
    -D*: cmake-cache-entry                           # Set CPack variable override (-D CPACK_PACKAGE_NAME=foo)
    -B: directory                                    # Override/define CPACK_PACKAGE_DIRECTORY output root
    -P: string                                       # Override/define CPACK_PACKAGE_NAME
    -R: string                                       # Override/define CPACK_PACKAGE_VERSION
    --config: path                                   # Specify CPack configuration file (default: CPackConfig.cmake)
    --preset: cmake-package-preset                   # Use a package preset from CMakePresets.json
    --list-presets                                   # List available package presets
    --vendor: string                                 # Override/define CPACK_PACKAGE_VENDOR
    --verbose(-V)                                    # Enable verbose CPack output
    --debug                                          # Enable CPack internal debugging messages
    --trace                                          # Put underlying CMake scripts in trace mode
    --trace-expand                                   # Put underlying CMake scripts in expanded trace mode
    --version                                        # Print CPack version banner and exit
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
