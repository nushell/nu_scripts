# Completions for Conan 2.x C/C++ Package Manager (`conan/cli/commands/*.py`, `conan/cli/args.py`).

const CONAN_CONTEXTS = {
    h: "Host context (target machine running built binaries)"
    b: "Build context (machine running compilers and build tools)"
    a: "Apply to both host and build contexts simultaneously"
}

const CONAN_LONG_CONTEXTS = {
    host: "Host context (target machine running built binaries)"
    build: "Build context (machine running compilers and build tools)"
    all: "Apply to both host and build contexts simultaneously"
}

const CONAN_VERBOSITY = {
    quiet: "Minimal output, errors only"
    error: "Log errors only"
    warning: "Log warnings and errors"
    notice: "Standard informational output"
    status: "Detailed status output"
    verbose: "Verbose command execution output"
    debug: "Debug diagnostic output"
    vquiet: "Completely silent except fatal errors"
}

const CONAN_FORMATS = {
    json: "Machine-readable JSON output"
    html: "Interactive HTML graph report"
    dot: "Graphviz DOT dependency diagram"
    compact: "Compact human-readable text output"
    text: "Plain human-readable text output"
}

const CONAN_BUILD_POLICIES = {
    missing: "Build from source when no prebuilt binary exists"
    never: "Never build from source; fail if binary is missing"
    cascade: "Rebuild packages that depend on any rebuilt dependency"
    "*": "Force building every package in the graph from source"
}

const CONAN_GENERATORS = {
    CMakeToolchain: "Generate conan_toolchain.cmake and CMakePresets.json"
    CMakeDeps: "Generate CMake find_package() config files"
    CMakeConfigDeps: "Generate modern CMake config dependency targets"
    MesonToolchain: "Generate conan_meson_native.ini / cross machine files"
    PkgConfigDeps: "Generate .pc files for pkg-config and Meson"
    AutotoolsToolchain: "Generate environment script for GNU Autotools"
    AutotoolsDeps: "Generate compiler/linker flags for GNU Autotools"
    BazelToolchain: "Generate Bazel toolchain configuration"
    BazelDeps: "Generate Bazel repository dependency rules"
    MSBuildToolchain: "Generate Visual Studio MSBuild .props toolchain"
    MSBuildDeps: "Generate Visual Studio MSBuild dependency .props"
    MakeDeps: "Generate Makefile variables for dependencies"
    XcodeToolchain: "Generate Apple Xcode .xcconfig toolchain"
    XcodeDeps: "Generate Apple Xcode .xcconfig dependency files"
    VirtualBuildEnv: "Generate build-tool PATH/env activation script"
    VirtualRunEnv: "Generate runtime shared-library env activation script"
}

const CONAN_TEMPLATES = {
    cmake_lib: "CMake C/C++ library recipe and test_package skeleton"
    cmake_exe: "CMake C/C++ executable recipe and project skeleton"
    meson_lib: "Meson C/C++ library recipe and test_package skeleton"
    meson_exe: "Meson C/C++ executable recipe and project skeleton"
    msbuild_lib: "MSBuild Visual Studio library skeleton"
    msbuild_exe: "MSBuild Visual Studio executable skeleton"
    bazel_lib: "Bazel C++ library recipe and workspace skeleton"
    bazel_exe: "Bazel C++ executable recipe and workspace skeleton"
    autotools_lib: "Autotools library recipe skeleton"
    autotools_exe: "Autotools executable recipe skeleton"
    header_lib: "Header-only C/C++ library recipe and test_package"
    basic: "Minimal conanfile.py recipe template"
    workspace: "Conan multi-package workspace skeleton"
}

const CONAN_REMOTE_TYPES = {
    default: "Standard Conan v2 REST server / Artifactory"
    "local-recipes-index": "Local filesystem clone of conan-center-index"
}

const CONAN_CONFIG_TYPES = {
    dir: "Local directory of Conan configuration files"
    file: "Single configuration archive or file"
    git: "Git repository containing Conan configuration"
    url: "HTTP(S) URL to a ZIP/TAR configuration bundle"
}

const CONAN_CONF_KEYS = {
    "tools.cmake.cmaketoolchain:generator": "Override CMake generator in CMakeToolchain"
    "tools.build:jobs": "Default parallel compilation job count"
    "tools.build:skip_test": "Skip building and running unit tests (True/False)"
    "tools.build:cflags": "Extra C compiler flags list"
    "tools.build:cxxflags": "Extra C++ compiler flags list"
    "tools.build:exelinkflags": "Extra executable linker flags list"
    "tools.build:sharedlinkflags": "Extra shared-library linker flags list"
    "tools.system.package_manager:mode": "System package manager policy (check, install)"
    "tools.system.package_manager:sudo": "Use sudo when invoking system package manager"
    "tools.microsoft.msbuild:vs_version": "Visual Studio version number (16, 17)"
    "tools.apple:sdk_path": "Explicit Apple Xcode SDK root path"
    "core:non_interactive": "Disable interactive prompts in Conan commands"
    "core.net.http:cacert_path": "Custom CA bundle path for HTTPS remotes"
    "core.sources:download_cache": "Shared local directory caching downloaded source tarballs"
}

# Built-in setting keys and standard values for `-s key=value` joins.
def conan-settings-table []: nothing -> table<key: string, val: string, description: string> {
    [
        [key val description];
        [os Linux "Linux target operating system"]
        [os Macos "Apple macOS target operating system"]
        [os Windows "Microsoft Windows target operating system"]
        [os Android "Google Android target operating system"]
        [os iOS "Apple iOS target operating system"]
        [os FreeBSD "FreeBSD target operating system"]
        [os Emscripten "WebAssembly Emscripten environment"]
        [os baremetal "Bare-metal freestanding target"]
        [arch x86_64 "64-bit x86_64 architecture"]
        [arch armv8 "64-bit ARMv8 / AArch64 architecture"]
        [arch x86 "32-bit x86 architecture"]
        [arch armv7 "32-bit ARMv7 architecture"]
        [arch wasm "32-bit WebAssembly architecture"]
        [arch riscv64 "64-bit RISC-V architecture"]
        [compiler gcc "GNU Compiler Collection"]
        [compiler clang "LLVM Clang compiler"]
        [compiler "apple-clang" "Apple Xcode Clang compiler"]
        [compiler msvc "Microsoft Visual C++ compiler"]
        [compiler "intel-cc" "Intel oneAPI DPC++/C++ compiler"]
        ["compiler.version" "11" "Compiler major version 11"]
        ["compiler.version" "12" "Compiler major version 12"]
        ["compiler.version" "13" "Compiler major version 13"]
        ["compiler.version" "14" "Compiler major version 14"]
        ["compiler.version" "15" "Compiler major version 15"]
        ["compiler.version" "16" "Compiler major version 16"]
        ["compiler.version" "17" "Compiler major version 17"]
        ["compiler.version" "18" "Compiler major version 18"]
        ["compiler.version" "19" "Compiler major version 19"]
        ["compiler.version" "193" "MSVC v143 (VS 2022 17.x) toolset"]
        ["compiler.version" "194" "MSVC v143 (VS 2022 17.10+) toolset"]
        ["compiler.cppstd" "11" "ISO C++11"]
        ["compiler.cppstd" "14" "ISO C++14"]
        ["compiler.cppstd" "17" "ISO C++17"]
        ["compiler.cppstd" "20" "ISO C++20"]
        ["compiler.cppstd" "23" "ISO C++23"]
        ["compiler.cppstd" "26" "ISO C++26"]
        ["compiler.cppstd" gnu17 "GNU C++17"]
        ["compiler.cppstd" gnu20 "GNU C++20"]
        ["compiler.cppstd" gnu23 "GNU C++23"]
        ["compiler.libcxx" "libstdc++11" "GNU libstdc++ with C++11 dual ABI"]
        ["compiler.libcxx" "libstdc++" "GNU libstdc++ legacy ABI"]
        ["compiler.libcxx" "libc++" "LLVM libc++ standard library"]
        ["compiler.runtime" dynamic "MSVC dynamic CRT (/MD, /MDd)"]
        ["compiler.runtime" static "MSVC static CRT (/MT, /MTd)"]
        [build_type Release "Optimized release build"]
        [build_type Debug "Debug build with symbols"]
        [build_type RelWithDebInfo "Optimized build with debug info"]
        [build_type MinSizeRel "Size-optimized release build"]
    ]
}

# Discover Conan profiles from `$CONAN_HOME/profiles`, `~/.conan2/profiles`, and local `./profiles`.
def conan-profiles []: nothing -> table<name: string, description: string> {
    let home = ($env.CONAN_HOME? | default ("~/.conan2" | path expand))
    let dirs = [($home | path join "profiles") "profiles"]
    mut rows = [[name description]; [default "Default Conan host/build profile"]]
    for d in $dirs {
        if ($d | path exists) {
            let entries = (try { %ls $d } catch { [] })
            for e in $entries {
                if $e.type == "file" {
                    let pname = ($e.name | path basename)
                    $rows = ($rows | append [[name description]; [$pname $"Profile in ($d)"]])
                }
            }
        }
    }
    $rows | uniq-by name
}

# Parse recipe options from `conanfile.py` (`options = {"shared": [True, False], ...}`).
def conan-recipe-options []: nothing -> table<opt: string, choice: string, description: string> {
    mut rows = [
        [opt choice description];
        [shared "True" "Build shared library"]
        [shared "False" "Build static library"]
        [fPIC "True" "Compile with position-independent code"]
        [fPIC "False" "Compile without position-independent code"]
    ]
    if ("conanfile.py" | path exists) {
        let raw = (try { open --raw "conanfile.py" } catch { "" })
        let m = ($raw | str replace --all "\n" " " | parse --regex 'options\s*=\s*\{([^}]*)\}')
        if not ($m | is-empty) {
            let body = ($m | first | get capture0)
            let pairs = ($body | parse --regex '["'']([A-Za-z0-9_+-]+)["'']\s*:\s*\[([^\]]*)\]')
            for p in $pairs {
                let vals = ($p.capture1 | split row "," | each { str trim | str trim --char "'" | str trim --char '"' })
                for v in $vals {
                    if not ($v | is-empty) and $v != "ANY" {
                        $rows = ($rows | append [[opt choice description]; [$p.capture0 $v "Option from conanfile.py"]])
                    }
                }
            }
        }
    }
    $rows | uniq-by opt choice
}

# Profile value (profile name from `~/.conan2/profiles` or filesystem path).
type conan-profile-spec = string@conan-profiles.name | path

# Setting `key=val` (or scoped `pkg_pattern:key=val`) joining setting keys to allowed values.
type conan-setting-spec = [
    key: string@conan-settings-table.key "=" val: string@conan-settings-table.val
] | [
    key: string "=" val: text
]

# Option `[pkg_pattern:]opt=val` joining `conanfile.py` option names to allowed values.
type conan-option-spec = [
    opt: string@conan-recipe-options.opt "=" choice: string@conan-recipe-options.choice
] | [
    pkg: text ":" opt: string@conan-recipe-options.opt "=" choice: string@conan-recipe-options.choice
] | [
    custom: string "=" val: text
]

# Conf `conf_name=val` completing standard Conan 2 `tools.*` / `core.*` keys.
type conan-conf-spec = [
    conf: string@$CONAN_CONF_KEYS "=" val: text
] | [
    custom: string "=" val: text
]

# Build policy (`missing`, `never`, `cascade`, `*`, or package pattern).
type conan-build-policy = string@$CONAN_BUILD_POLICIES | [pattern: string]

# Generator name (`CMakeToolchain`, `CMakeDeps`, `MesonToolchain`, or custom class).
type conan-generator-spec = string@$CONAN_GENERATORS | [custom: string]

# Output format (`json`, `html`, `dot`, `compact`, `text`, or custom formatter).
type conan-format-spec = string@$CONAN_FORMATS | [custom: string]

# Template name for `conan new`.
type conan-template-spec = string@$CONAN_TEMPLATES | [custom: string]

# Common output formatting and verbosity flags accepted across Conan 2 subcommands.
type conan-output-flags = (
    -v?: string@$CONAN_VERBOSITY                    # Diagnostic logger verbosity level
    --format(-f): conan-format-spec                 # Structured command output format
)

# Conan lockfile flags (`add_lockfile_args` in `conan/cli/args.py`).
type conan-lockfile-flags = (
    --lockfile(-l): path                            # Path to input lockfile (use `""` to skip default conan.lock)
    --lockfile-partial                              # Allow resolving dependencies missing from the lockfile
    --lockfile-out: path                            # Output filename for the updated lockfile
    --lockfile-clean                                # Prune unused entries from the generated lockfile
    --lockfile-overrides: string                    # Override locked entries JSON/dict specification
)

# Conan package reference override flags (`add_reference_args` in `conan/cli/args.py`).
type conan-reference-flags = (
    --name: string                                  # Override package name when absent from conanfile
    --version: string                               # Override package version when absent from conanfile
    --user: string                                  # Package user namespace
    --channel: string                               # Package release channel
)

# Conan host/build profile, setting, option, and conf flags (`add_profiles_args` in `conan/cli/args.py`).
type conan-profile-flags = (
    --profile*: conan-profile-spec                                    # Apply profile to host context
    -pr*: conan-profile-spec                                          # Apply profile to host context (-pr)
    "-pr:<ctx: string@$CONAN_CONTEXTS>"*: conan-profile-spec          # Apply profile to host/build/all context (-pr:h, -pr:b, -pr:a)
    "--profile:<ctx: string@$CONAN_LONG_CONTEXTS>"*: conan-profile-spec  # Apply profile to host/build/all context
    --settings(-s)*: conan-setting-spec                               # Override setting in host context (-s key=val)
    "-s:<ctx: string@$CONAN_CONTEXTS>"*: conan-setting-spec           # Override setting in host/build/all context (-s:h, -s:b, -s:a)
    "--settings:<ctx: string@$CONAN_LONG_CONTEXTS>"*: conan-setting-spec  # Override setting in host/build/all context
    --options(-o)*: conan-option-spec                                 # Override recipe option in host context (-o opt=val)
    "-o:<ctx: string@$CONAN_CONTEXTS>"*: conan-option-spec            # Override option in host/build/all context (-o:h, -o:b, -o:a)
    "--options:<ctx: string@$CONAN_LONG_CONTEXTS>"*: conan-option-spec  # Override option in host/build/all context
    --conf(-c)*: conan-conf-spec                                      # Override configuration item in host context (-c key=val)
    "-c:<ctx: string@$CONAN_CONTEXTS>"*: conan-conf-spec              # Override conf in host/build/all context (-c:h, -c:b, -c:a)
    "--conf:<ctx: string@$CONAN_LONG_CONTEXTS>"*: conan-conf-spec     # Override conf in host/build/all context
)

# Common dependency resolution flags (`add_common_install_arguments` & `common_graph_args`).
type conan-graph-flags = (
    ...conan-output-flags
    ...conan-profile-flags
    ...conan-reference-flags
    ...conan-lockfile-flags
    --build(-b)*: conan-build-policy                # Package build-from-source policy (`missing`, `never`, `cascade`, `*`)
    (
        --remote(-r)*: string                       # Restrict dependency lookup to specified remote(s)
        | --no-remote                               # Resolve exclusively in local Conan cache
        | -nr                                       # Resolve exclusively in local Conan cache (-nr)
    )?
    --update(-u)*?: string                          # Check remotes for newer versions/revisions matching pattern
    --requires*: string                             # Provide direct package requirement (`pkg/1.0`) without conanfile
    --tool-requires*: string                        # Provide direct build-tool requirement (`cmake/3.31.0`)
    --build-require                                 # Treat target recipe itself as a build-context tool requirement
)

# Decentralized C and C++ package manager (Conan 2.x).
export extern conan [
    (
        --help(-h)                                  # Show Conan CLI help message
        | --version(-v)                             # Show Conan version and exit
    )?
]

# Manage Conan host and build profiles (`~/.conan2/profiles`).
export extern "conan profile" [
    --help(-h)                                      # Show subcommand help
]

# Auto-detect host OS, architecture, and default compiler to generate a profile.
export extern "conan profile detect" [
    ...conan-output-flags
    --name: string                                  # Profile name to write (default: `default`)
    --force(-f)                                     # Overwrite existing profile if present
    --exist-ok                                      # Succeed quietly if profile already exists
]

# List all profiles in the Conan home profiles directory.
export extern "conan profile list" [
    ...conan-output-flags
]

# Show the resolved filesystem path of a named Conan profile.
export extern "conan profile path" [
    ...conan-output-flags
    profile: conan-profile-spec                     # Profile name to locate
]

# Render the effective aggregated host and build profiles.
export extern "conan profile show" [
    ...conan-output-flags
    ...conan-profile-flags
    --context: string@[host build]                  # Show only one context instead of both
]

# Install dependencies declared in a recipe (`conanfile.py` / `conanfile.txt`) or `--requires`.
@example "Install packages based on `conanfile.txt`" "conan install <value>"
@example "Install packages and create configuration files for a specific generator" "conan install -g <generator>"
@example "Install packages, building from source" "conan install <value> --build"
export extern "conan install" [
    ...conan-graph-flags
    --generator(-g)*: conan-generator-spec          # Run additional build-system generators (`CMakeToolchain`, `CMakeDeps`)
    --output-folder: directory                 # Root output directory for generated toolchain files
    -of: directory                                  # Root output directory for generated toolchain files
    --deployer(-d)*: string                         # Deploy artifacts with built-in or custom deployer (`full_deploy`, `direct_deploy`)
    --deployer-folder: directory                    # Destination directory for deployers
    --deployer-package*: string                     # Filter packages handled by deployers
    path?: path                                     # Path to recipe directory or conanfile.py / conanfile.txt
]

# Export, build, and optionally test a package in the local Conan cache.
export extern "conan create" [
    ...conan-graph-flags
    --test-folder: string                      # Custom test_package folder (pass `""` to skip testing)
    -tf: string                                     # Custom test_package folder
    --build-missing                                 # Shorthand equivalent to `--build=missing`
    path?: path                                     # Path to folder containing conanfile.py
]

# Install dependencies and execute a recipe's `build()` method locally.
export extern "conan build" [
    ...conan-graph-flags
    --output-folder: directory                 # Output directory for generated toolchain and build files
    -of: directory                                  # Output directory for generated files
    --generator(-g)*: conan-generator-spec         # Extra generators to run prior to build()
    path?: path                                     # Path to recipe folder or conanfile.py
]

# Execute a recipe's `source()` method to fetch upstream source code locally.
export extern "conan source" [
    ...conan-output-flags
    ...conan-reference-flags
    path?: path                                     # Path to recipe folder or conanfile.py
]

# Export a recipe (`conanfile.py` and `exports_sources`) into the local Conan cache.
export extern "conan export" [
    ...conan-output-flags
    ...conan-reference-flags
    ...conan-lockfile-flags
    --build-require                                 # Export recipe as a build-require
    (
        --remote(-r)*: string                       # Remote used when resolving lockfile
        | --no-remote                               # Do not query remotes
        | -nr                                       # Do not query remotes (-nr)
    )?
    path?: path                                     # Path to recipe folder or conanfile.py
]

# Package pre-compiled local binaries directly into the Conan cache without re-running `build()`.
export extern "conan export-pkg" [
    ...conan-graph-flags
    --output-folder: directory                 # Build output directory containing compiled artifacts
    -of: directory                                  # Build output directory
    --skip-binaries                                 # Export recipe metadata without packaging files
    path?: path                                     # Path to recipe folder or conanfile.py
]

# Run a `test_package` folder against an existing package reference in cache or remotes.
export extern "conan test" [
    ...conan-graph-flags
    path: directory                                 # Path to `test_package` directory
    reference: string                               # Package reference under test (`pkg/1.2.3`)
]

# Compute package binary IDs for a recipe reference.
export extern "conan pkgid" [
    ...conan-graph-flags
    reference?: string                              # Package reference or recipe path
]

# List recipes, revisions, and package binaries in the local cache or a remote.
export extern "conan list" [
    ...conan-output-flags
    (
        --remote(-r): string                        # Query a named remote instead of local cache
        | --cache(-c)                               # Explicitly query the local Conan cache
    )?
    --graph: path                                   # Filter listed packages using a `conan graph info --format=json` file
    --graph-recipes: string                         # Filter graph recipes by context (`host`, `build`, `*`)
    --graph-binaries: string                        # Filter graph binaries by status (`Cache`, `Download`, `Build`, `*`)
    --filter-settings*: string                 # Filter binary packages by settings (`os=Linux`)
    -fs*: string                                    # Filter binary packages by settings
    --filter-options*: string                  # Filter binary packages by options (`shared=True`)
    -fo*: string                                    # Filter binary packages by options
    --lru: string                                   # Filter local cache items not used within duration (`7d`, `4w`)
    pattern?: string                                # Package/revision/package_id pattern (`zlib/*#*:*`)
]

# Search recipe names matching a wildcard pattern across all configured remotes.
@example "Search for locally installed packages" "conan search <package>"
@example "Search for remote packages" "conan search <package> -r <remote>"
export extern "conan search" [
    ...conan-output-flags
    --remote(-r)*: string                           # Restrict search to specific remote(s)
    pattern: string                                 # Recipe search pattern (`boost*`, `*json*`)
]

# Download recipes and binaries from a remote into the local cache without building a graph.
export extern "conan download" [
    ...conan-output-flags
    --remote(-r): string                            # Source remote name (required)
    --only-recipe                                   # Download recipe revisions only, skipping binaries
    --package-query(-p): string                     # Filter binaries with a query (`os=Linux AND arch=x86_64`)
    --list: path                                    # Package list JSON file produced by `conan list --format=json`
    --metadata*: string                             # Also download matching metadata blobs
    pattern?: string                                # Package pattern (`pkg/1.0#*:*`)
]

# Upload recipes and binary packages from the local cache to a remote server.
export extern "conan upload" [
    ...conan-output-flags
    --remote(-r): string                            # Target remote name
    --only-recipe                                   # Upload recipes only, skipping compiled binaries
    --package-query(-p): string                     # Upload only binaries matching query expression
    --force                                         # Force upload even if revision already exists on remote
    --check                                         # Verify package integrity before uploading
    --confirm(-c)                                   # Upload all matching references without interactive confirmation
    --dry-run                                       # Preview upload list without transferring data
    --list: path                                    # Upload exact set from a `conan list --format=json` file
    --metadata*: string                             # Include metadata files matching pattern
    pattern?: string                                # Package pattern (`pkg/1.0*`)
]

# Remove recipes, revisions, or binary packages from the local cache or a remote.
export extern "conan remove" [
    ...conan-output-flags
    --remote(-r): string                            # Delete from a remote server instead of local cache
    --confirm(-c)                                   # Confirm deletion without interactive prompt
    --package-query(-p): string                     # Delete only binaries matching query expression
    --dry-run                                       # List items that would be deleted without removing them
    --list: path                                    # Remove items listed in a `conan list --format=json` file
    --lru: string                                   # Remove local cache items unused for duration (`30d`)
    pattern?: string                                # Package pattern (`*`, `pkg/1.0#*`)
]

# Manage Conan remote servers and authentication credentials.
export extern "conan remote" [
    --help(-h)                                      # Show subcommand help
]

# Register a new Conan remote server.
export extern "conan remote add" [
    ...conan-output-flags
    --insecure                                      # Disable TLS certificate verification for this remote
    --index: int                                    # Insert remote at 0-based priority index
    --force(-f)                                     # Overwrite existing remote with the same name
    --type(-t): string@$CONAN_REMOTE_TYPES          # Remote implementation type
    --allowed-packages*: string                     # Restrict remote to packages matching patterns
    name: string                                    # Short identifier for the remote
    url: string                                     # Remote server URL or local index directory
]

# Remove one or more configured remotes.
export extern "conan remote remove" [
    ...conan-output-flags
    remote: string                                  # Remote name or wildcard pattern to remove
]

# Update URL, TLS verification, or priority index of an existing remote.
export extern "conan remote update" [
    ...conan-output-flags
    --url: string                                   # Updated remote URL
    (
        --secure                                    # Enable TLS certificate verification
        | --insecure                                # Disable TLS certificate verification
    )?
    --index: int                                    # Move remote to new 0-based index
    --allowed-packages*: string                     # Updated allowed package glob patterns
    remote: string                                  # Remote name to update
]

# Rename an existing Conan remote.
export extern "conan remote rename" [
    ...conan-output-flags
    remote: string                                  # Existing remote name
    new_name: string                                # New remote name
]

# List all configured Conan remotes.
export extern "conan remote list" [...conan-output-flags]

# Enable remotes matching a name or wildcard pattern.
export extern "conan remote enable" [
    ...conan-output-flags
    remote: string                                  # Remote name or pattern to enable
]

# Disable remotes matching a name or wildcard pattern.
export extern "conan remote disable" [
    ...conan-output-flags
    remote: string                                  # Remote name or pattern to disable
]

# Authenticate a user against a Conan remote.
export extern "conan remote login" [
    ...conan-output-flags
    --password(-p): string                          # Password or access token
    remote: string                                  # Remote name or pattern
    username?: string                               # Remote account username
]

# Clear cached authentication tokens for remotes.
export extern "conan remote logout" [
    ...conan-output-flags
    remote: string                                  # Remote name or pattern (`*` for all)
]

# Associate a username with a remote without authenticating immediately.
export extern "conan remote set-user" [
    ...conan-output-flags
    remote: string                                  # Remote name
    username: string                                # Username to associate
]

# List configured users and authentication status across all remotes.
export extern "conan remote list-users" [...conan-output-flags]

# Check and refresh authentication status on matching remotes.
export extern "conan remote auth" [
    ...conan-output-flags
    --with-user                                     # Authenticate only remotes that already have a configured username
    --force                                         # Force re-authentication even when a token exists
    remote: string                                  # Remote name or pattern
]

# Manage global Conan home configuration (`conan.conf`, `global.conf`, profiles, hooks).
export extern "conan config" [
    --help(-h)                                      # Show subcommand help
]

# Install profiles, settings.yml, global.conf, and hooks from a URL, Git repo, archive, or folder.
export extern "conan config install" [
    ...conan-output-flags
    --verify-ssl                                    # Enforce TLS certificate validation
    --type(-t): string@$CONAN_CONFIG_TYPES          # Explicit configuration source type
    --args(-a): string                              # Extra arguments passed to `git clone`
    --source-folder: string                    # Subfolder inside source archive/repo to install from
    -sf: string                                     # Subfolder inside source archive/repo
    --target-folder: string                    # Destination subfolder inside Conan home
    -tf: string                                     # Destination subfolder inside Conan home
    item: string                                    # Path, Git repository URL, or archive URL
]

# Install Conan configuration distributed as a versioned Conan package.
export extern "conan config install-pkg" [
    ...conan-graph-flags
    --force(-f)                                     # Force re-installation of configuration package
    reference?: string                              # Configuration package reference (`myconfig/1.0`)
]

# Print the active Conan home directory path.
export extern "conan config home" [...conan-output-flags]

# List all available built-in `global.conf` (`core.*` and `tools.*`) configuration keys.
export extern "conan config list" [
    ...conan-output-flags
    pattern?: string                                # Filter configuration keys by substring/wildcard
]

# Print active values of `global.conf` keys matching a pattern.
export extern "conan config show" [
    ...conan-output-flags
    pattern: string                                 # Configuration key pattern (`*`, `tools.cmake*`)
]

# Reset the Conan home configuration directory to clean defaults (preserving cache packages).
export extern "conan config clean" [...conan-output-flags]

# Inspect, clean, back up, restore, and sign packages in the local Conan cache.
export extern "conan cache" [
    --help(-h)                                      # Show subcommand help
]

# Return the filesystem path to a recipe's export, source, build, or package folder in the cache.
export extern "conan cache path" [
    ...conan-output-flags
    --folder: string@[export_source source build package metadata]  # Specific cache folder kind to print
    reference: string                               # Recipe or package binary reference (`zlib/1.3.1` or `zlib/1.3.1:*`)
]

# Delete temporary build, source, and download folders from the local cache to reclaim disk space.
export extern "conan cache clean" [
    ...conan-output-flags
    --source(-s)                                    # Remove cached source folders
    --build(-b)                                     # Remove cached build folders
    --download(-d)                                  # Remove download tarballs and temporary files
    --temp(-t)                                      # Remove temporary cache staging folders
    --backup-sources                                # Remove backed-up source tarballs
    pattern?: string                                # Package pattern (defaults to `*`)
]

# Export selected local cache packages into a portable `.tgz` archive.
export extern "conan cache save" [
    ...conan-output-flags
    --file: path                                    # Output archive path (default: `conan_cache_save.tgz`)
    --no-source                                     # Exclude recipe exported sources from archive
    --list: path                                    # Save exact package set from `conan list --format=json`
    pattern?: string                                # Package pattern to archive
]

# Restore packages from a `conan cache save` archive into the local cache.
export extern "conan cache restore" [
    ...conan-output-flags
    file: path                                      # Path to `.tgz` cache archive
]

# Verify that cached binary packages have not been corrupted or modified on disk.
export extern "conan cache check-integrity" [
    ...conan-output-flags
    --list: path                                    # Package list JSON file
    pattern?: string                                # Package pattern to verify
]

# Cryptographically sign packages in the local cache via the configured signing plugin.
export extern "conan cache sign" [
    ...conan-output-flags
    --list: path                                    # Package list JSON file
    pattern?: string                                # Package pattern to sign
]

# Verify cryptographic signatures on cached packages via the configured signing plugin.
export extern "conan cache verify" [
    ...conan-output-flags
    --list: path                                    # Package list JSON file
    pattern?: string                                # Package pattern to verify
]

# Resolve, inspect, and compute build orders over dependency graphs without installing binaries.
export extern "conan graph" [
    --help(-h)                                      # Show subcommand help
]

# Compute and render the full dependency graph (text, JSON, DOT, or interactive HTML).
export extern "conan graph info" [
    ...conan-graph-flags
    --filter*: string                               # Filter displayed node fields in output
    --package-filter*: string                       # Show only nodes matching package reference wildcards
    --deployer(-d)*: string                         # Run deployers over the resolved graph
    --deployer-folder: directory                    # Destination directory for deployers
    --check-updates                                 # Report upstream updates available in remotes
    path?: path                                     # Path to recipe directory or conanfile
]

# Compute a parallelizable topological CI build-order JSON schedule for a dependency graph.
export extern "conan graph build-order" [
    ...conan-graph-flags
    --order-by: string@[recipe configuration]       # Granularity of topological build levels
    --reduce                                        # Keep only nodes requiring a source build
    path?: path                                     # Path to recipe directory or conanfile
]

# Merge multiple `conan graph build-order` JSON files across matrix configurations.
export extern "conan graph build-order-merge" [
    ...conan-output-flags
    --file*: path                                   # Input build-order JSON file(s) to merge
    --reduce                                        # Keep only nodes requiring a source build
]

# List dependencies in the graph that have newer versions available on configured remotes.
export extern "conan graph outdated" [
    ...conan-graph-flags
    path?: path                                     # Path to recipe directory or conanfile
]

# Inspect attributes (`name`, `version`, `options`, `default_options`, `license`) of a `conanfile.py`.
export extern "conan inspect" [
    ...conan-output-flags
    path: path                                      # Path to recipe file or directory
]

# Scaffold a new project or recipe from a built-in or custom Conan template.
export extern "conan new" [
    ...conan-output-flags
    --define(-d)*: [key: string "=" val: text]      # Template variable definition (`name=mypkg`, `version=1.0`)
    --force(-f)                                     # Overwrite existing files in current directory
    template: conan-template-spec                   # Template name (`cmake_lib`, `cmake_exe`, `meson_lib`, ...)
]

# Map package references directly to local in-development working trees (`editable` packages).
export extern "conan editable" [
    --help(-h)                                      # Show subcommand help
]

# Register a local recipe working directory as an editable package in the cache.
export extern "conan editable add" [
    ...conan-output-flags
    ...conan-reference-flags
    --output-folder: directory                 # Build output directory for editable artifacts
    -of: directory                                  # Build output directory
    path: path                                      # Path to local editable recipe directory
]

# Unregister an editable package by local path or package reference.
export extern "conan editable remove" [
    ...conan-output-flags
    --refs(-r)*: string                             # Package reference pattern(s) to stop treating as editable
    path?: path                                     # Path to local editable recipe directory
]

# List all currently active editable packages.
export extern "conan editable list" [...conan-output-flags]

# Manage multi-package Conan workspaces (`conanws.py` / `conanws.yml`).
export extern "conan workspace" [
    --help(-h)                                      # Show subcommand help
]

# Add an editable local package into the active Conan workspace.
export extern "conan workspace add" [
    ...conan-output-flags
    ...conan-reference-flags
    --output-folder: directory                 # Package output directory inside workspace
    -of: directory                                  # Package output directory
    path: path                                      # Local package path to add to workspace
]

# Remove a package from the active Conan workspace.
export extern "conan workspace remove" [
    ...conan-output-flags
    path: string                                    # Package path or reference to remove
]

# Display packages and layout information of the active Conan workspace.
export extern "conan workspace info" [...conan-output-flags]

# Clone/extract a package's sources into the workspace and register it as editable.
export extern "conan workspace open" [
    ...conan-output-flags
    --remote(-r)*: string                           # Remote(s) to fetch recipe from
    reference: string                               # Package reference to check out into workspace
]

# Build all or selected editable packages in the Conan workspace in topological order.
export extern "conan workspace build" [
    ...conan-graph-flags
]

# Clean temporary build directories across all packages in the Conan workspace.
export extern "conan workspace clean" [...conan-output-flags]

# Install external dependencies and generate toolchains for the entire Conan workspace.
export extern "conan workspace install" [
    ...conan-graph-flags
    --generator(-g)*: conan-generator-spec          # Workspace-level generators
    --output-folder: directory                 # Output directory for generated workspace files
    -of: directory                                  # Output directory
]

# Initialize a new Conan workspace file in the specified directory.
export extern "conan workspace init" [
    ...conan-output-flags
    path?: directory                                # Directory in which to initialize `conanws.yml`
]

# Complete editable graph dependencies inside a Conan workspace.
export extern "conan workspace complete" [
    ...conan-graph-flags
]

# Create, merge, and update reproducible dependency lockfiles (`conan.lock`).
export extern "conan lock" [
    --help(-h)                                      # Show subcommand help
]

# Resolve a dependency graph and write a new or updated `conan.lock` file.
export extern "conan lock create" [
    ...conan-graph-flags
    --base                                          # Lock only `name/version` without recipe revisions
    path?: path                                     # Path to recipe directory or conanfile
]

# Merge multiple platform/configuration lockfiles into a unified multi-config lockfile.
export extern "conan lock merge" [
    ...conan-output-flags
    --lockfile*: path                               # Input lockfiles to merge
    --lockfile-out: path                            # Output merged lockfile path (default: `conan.lock`)
]

# Manually add requires, build-requires, or python-requires references into a lockfile.
export extern "conan lock add" [
    ...conan-output-flags
    --lockfile: path                                # Input lockfile to read
    --lockfile-out: path                            # Output lockfile to write
    --requires*: string                             # Host requires reference(s) to add
    --build-requires*: string                       # Build requires reference(s) to add
    --python-requires*: string                      # Python requires reference(s) to add
    --config-requires*: string                      # Config requires reference(s) to add
]

# Remove matching references from a lockfile.
export extern "conan lock remove" [
    ...conan-output-flags
    --lockfile: path                                # Input lockfile to read
    --lockfile-out: path                            # Output lockfile to write
    --requires*: string                             # Host requires pattern(s) to remove
    --build-requires*: string                       # Build requires pattern(s) to remove
    --python-requires*: string                      # Python requires pattern(s) to remove
    --config-requires*: string                      # Config requires pattern(s) to remove
]

# Upgrade specific locked packages in a lockfile by re-evaluating the dependency graph.
export extern "conan lock upgrade" [
    ...conan-graph-flags
    --update-requires*: string                      # Host requires pattern(s) to upgrade
    --update-build-requires*: string                # Build requires pattern(s) to upgrade
    --update-python-requires*: string               # Python requires pattern(s) to upgrade
    path?: path                                     # Path to recipe directory or conanfile
]

# Replace locked references directly in a lockfile without resolving the full graph.
export extern "conan lock update" [
    ...conan-output-flags
    --lockfile: path                                # Input lockfile
    --lockfile-out: path                            # Output lockfile
    --requires*: string                             # Replacement host requires reference(s)
    --build-requires*: string                       # Replacement build requires reference(s)
    --python-requires*: string                      # Replacement python requires reference(s)
]

# Upgrade locked configuration package references in a lockfile.
export extern "conan lock upgrade-config" [
    ...conan-graph-flags
    reference?: string                              # Configuration package reference
]

# Scan Conan dependencies for known CVEs and security vulnerabilities (`conan audit`).
export extern "conan audit" [
    --help(-h)                                      # Show subcommand help
]

# Check specific package references for known CVEs without resolving a full recipe graph.
export extern "conan audit list" [
    ...conan-output-flags
    --provider(-p): string                          # Vulnerability database provider name
    ...references: string                           # Package references to audit (`openssl/3.2.0`)
]

# Resolve a recipe's dependency graph and scan all resolved packages for CVEs.
export extern "conan audit scan" [
    ...conan-graph-flags
    --provider(-p): string                          # Vulnerability database provider name
    --context: string@[host build all]              # Restrict CVE scan to host, build, or all contexts
    path?: path                                     # Path to recipe directory or conanfile
]

# Configure vulnerability database providers and API tokens (`conan audit provider`).
export extern "conan audit provider" [
    ...conan-output-flags
    action?: string@[list add remove auth]          # Provider management action
    name?: string                                   # Provider identifier (`conancenter`, `jfrog`)
    --url: string                                   # Custom vulnerability provider endpoint URL
    --type: string                                  # Provider backend implementation type
    --token: string                                 # Authentication API token for the provider
]

# Display Conan client, Python interpreter, and OS platform versions.
export extern "conan version" [...conan-output-flags]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
