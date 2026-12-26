# Completions for vcpkg, the C and C++ package manager, in the completion language.

const VCPKG_STD_TRIPLETS = {
    "x64-linux": "64-bit x86_64 Linux (static libs, dynamic CRT)"
    "x64-linux-dynamic": "64-bit x86_64 Linux (shared libraries)"
    "arm64-linux": "64-bit AArch64 Linux"
    "x86-linux": "32-bit x86 Linux"
    "riscv64-linux": "64-bit RISC-V Linux"
    "x64-osx": "64-bit Intel macOS (static)"
    "x64-osx-dynamic": "64-bit Intel macOS (dylib)"
    "arm64-osx": "64-bit Apple Silicon macOS (static)"
    "arm64-osx-dynamic": "64-bit Apple Silicon macOS (dylib)"
    "x64-windows": "64-bit Windows MSVC (DLLs, dynamic CRT)"
    "x64-windows-static": "64-bit Windows MSVC (static libs, static CRT)"
    "x64-windows-static-md": "64-bit Windows MSVC (static libs, dynamic CRT)"
    "arm64-windows": "64-bit ARM64 Windows MSVC"
    "arm64-windows-static": "64-bit ARM64 Windows MSVC (static)"
    "x86-windows": "32-bit x86 Windows MSVC"
    "x64-mingw-dynamic": "64-bit MinGW-w64 (shared libraries)"
    "x64-mingw-static": "64-bit MinGW-w64 (static libraries)"
    "wasm32-emscripten": "32-bit WebAssembly via Emscripten"
    "arm64-android": "64-bit ARMv8 Android NDK"
    "x64-android": "64-bit x86_64 Android NDK"
    "arm64-ios": "64-bit ARM64 Apple iOS"
}

const VCPKG_FEATURE_FLAGS = {
    manifests: "Enable vcpkg.json manifest mode"
    "-manifests": "Disable vcpkg.json manifest mode"
    versions: "Enable port versioning support"
    "-versions": "Disable port versioning support"
    binarycaching: "Enable binary package caching"
    "-binarycaching": "Disable binary package caching"
    compilertracking: "Track active compiler hash in ABI keys"
    "-compilertracking": "Disable compiler hash tracking"
    registries: "Enable custom package registries"
    "-registries": "Disable custom package registries"
    dependencygraph: "Record dependency graph metrics"
    "-dependencygraph": "Disable dependency graph metrics"
}

const VCPKG_HASH_ALGOS = {
    SHA512: "512-bit SHA-2 digest (vcpkg portfile standard)"
    SHA256: "256-bit SHA-2 digest"
    SHA1: "160-bit SHA-1 digest"
}

const VCPKG_DEPEND_FORMATS = {
    list: "Indented plain-text dependency list"
    tree: "ASCII dependency tree hierarchy"
    dot: "Graphviz DOT directed graph"
    dgml: "Visual Studio Directed Graph Markup Language XML"
    mermaid: "Mermaid flowchart diagram"
}

const VCPKG_DEPEND_SORTS = {
    lexicographical: "Alphabetical port name order"
    topological: "Topological dependency build order"
    reverse: "Reverse topological order"
    "x-tree": "Tree traversal display order"
}

# Built-in fallback port & feature catalog merged with workspace `vcpkg.json` and `ports/`.
def vcpkg-fallback-catalog []: nothing -> table<port: string, feature: string, description: string> {
    [
        [port feature description];
        [abseil core "Abseil C++ common libraries"]
        [boost core "Boost peer-reviewed C++ libraries"]
        [catch2 core "Modern C++ unit test framework"]
        [curl core "libcurl multiprotocol file transfer library"]
        [curl ssl "TLS/SSL support for libcurl"]
        [curl http2 "HTTP/2 support via nghttp2"]
        [curl ssh "SSH/SFTP support via libssh2"]
        [curl zstd "Zstandard HTTP compression"]
        [curl brotli "Brotli HTTP compression"]
        [fmt core "Fast type-safe C++ formatting library"]
        [glfw3 core "Multi-platform OpenGL/Vulkan windowing library"]
        [glfw3 wayland "Wayland display server backend"]
        [grpc core "High-performance RPC framework"]
        [grpc codegen "gRPC protoc plugin code generator"]
        [gtest core "GoogleTest C++ testing and mocking framework"]
        ["nlohmann-json" core "JSON for Modern C++ header library"]
        [openssl core "OpenSSL TLS and cryptography toolkit"]
        [openssl tools "OpenSSL command-line binary tools"]
        [protobuf core "Protocol Buffers data serialization"]
        [protobuf zlib "Zlib compressed stream support in protobuf"]
        [sdl2 core "Simple DirectMedia Layer 2 multimedia library"]
        [sdl2 vulkan "Vulkan surface creation support in SDL2"]
        [spdlog core "Fast C++ logging library"]
        [spdlog wchar "Wide-character logging support"]
        [sqlite3 core "Embedded SQL database engine"]
        [sqlite3 json1 "JSON SQL functions in SQLite"]
        [sqlite3 fts5 "Full-Text Search v5 extension in SQLite"]
        [zlib core "General-purpose DEFLATE compression library"]
        [zstd core "Zstandard fast real-time compression library"]
    ]
}

# Discover target/host triplets from standard list plus `triplets/*.cmake` and `$VCPKG_ROOT/triplets`.
def vcpkg-triplets []: nothing -> table<name: string, description: string> {
    mut rows = (
        $VCPKG_STD_TRIPLETS
        | transpose name description
    )
    let vroot = ($env.VCPKG_ROOT? | default "")
    let dirs = if ($vroot | is-empty) {
        ["triplets" "triplets/community"]
    } else {
        ["triplets" "triplets/community" ($vroot | path join "triplets") ($vroot | path join "triplets" "community")]
    }
    for d in $dirs {
        if ($d | path exists) {
            let files = (try { %ls $d } catch { [] })
            for f in $files {
                let base = ($f.name | path basename)
                if ($base | str ends-with ".cmake") {
                    let tname = ($base | str replace --regex '\.cmake$' '')
                    $rows = ($rows | append [[name description]; [$tname $"Triplet from ($d)"]])
                }
            }
        }
    }
    $rows | uniq-by name
}

# Discover ports and per-port features from `vcpkg.json` and local `ports/` directory.
def vcpkg-catalog []: nothing -> table<port: string, feature: string, description: string> {
    mut rows = (vcpkg-fallback-catalog)

    if ("vcpkg.json" | path exists) {
        let doc = (try { open "vcpkg.json" } catch { {} })
        let deps = ($doc.dependencies? | default [])
        for d in $deps {
            let dtype = ($d | describe)
            if $dtype == "string" {
                $rows = ($rows | append [[port feature description]; [$d "core" "Dependency from vcpkg.json"]])
            } else {
                let pname = ($d.name? | default "")
                if not ($pname | is-empty) {
                    $rows = ($rows | append [[port feature description]; [$pname "core" "Dependency from vcpkg.json"]])
                    let dfeats = ($d.features? | default [])
                    for ft in $dfeats {
                        let fname = if ($ft | describe) == "string" { $ft } else { $ft.name? | default "" }
                        if not ($fname | is-empty) {
                            $rows = ($rows | append [[port feature description]; [$pname $fname $"Feature of ($pname) in vcpkg.json"]])
                        }
                    }
                }
            }
        }
        let self_name = ($doc.name? | default "")
        let top_feats = ($doc.features? | default {})
        if not ($top_feats | is-empty) {
            for kv in ($top_feats | transpose fname fval) {
                let p = if ($self_name | is-empty) { "manifest" } else { $self_name }
                let fdesc = ($kv.fval.description? | default $"Manifest feature ($kv.fname)")
                $rows = ($rows | append [[port feature description]; [$p $kv.fname $fdesc]])
            }
        }
    }

    let vroot = ($env.VCPKG_ROOT? | default "")
    let port_dirs = if ("ports" | path exists) {
        ["ports"]
    } else if (not ($vroot | is-empty)) and (($vroot | path join "ports") | path exists) {
        [($vroot | path join "ports")]
    } else {
        []
    }
    for pd in $port_dirs {
        let entries = (try { %ls $pd | first 400 } catch { [] })
        for e in $entries {
            if $e.type == "dir" {
                let pname = ($e.name | path basename)
                $rows = ($rows | append [[port feature description]; [$pname "core" $"Port in ($pd)"]])
                let mf = ($e.name | path join "vcpkg.json")
                if ($mf | path exists) {
                    let pdoc = (try { open $mf } catch { {} })
                    let pfeats = ($pdoc.features? | default {})
                    if not ($pfeats | is-empty) {
                        for kv in ($pfeats | transpose fname fval) {
                            let fdesc = ($kv.fval.description? | default $"Feature of ($pname)")
                            $rows = ($rows | append [[port feature description]; [$pname $kv.fname $fdesc]])
                        }
                    }
                }
            }
        }
    }

    $rows | uniq-by port feature
}

# Open triplet name backed by `vcpkg-triplets`.
type vcpkg-triplet-spec = string@vcpkg-triplets.name | [custom: string]

# Package spec `port[feature1,feature2]:triplet` joining port name to port-specific features.
type vcpkg-package-spec = [
    port: string@vcpkg-catalog.port
    ("[" feature: list<string@vcpkg-catalog.feature> "]")?
    (":" triplet: vcpkg-triplet-spec)?
] | [
    port: string
    ("[" feats: list<string> "]")?
    (":" triplet: string)?
]

# Open port name without feature brackets.
type vcpkg-port-name = string@vcpkg-catalog.port | [custom: string]

# Global vcpkg options valid across all vcpkg commands.
type vcpkg-global-flags = (
    --triplet: vcpkg-triplet-spec                   # Default target architecture triplet
    --host-triplet: vcpkg-triplet-spec              # Host machine architecture triplet for build tools
    --overlay-ports*: directory                     # Directory of overlay port definitions searched first
    --overlay-triplets*: directory                  # Directory of custom triplet `.cmake` files
    --binarysource*: string                         # Binary cache provider configuration string
    --asset-sources: string                         # Asset download mirror/cache configuration string
    --downloads-root: directory                     # Directory for caching downloaded archives and tools
    --vcpkg-root: directory                         # Override vcpkg root repository directory
    --x-buildtrees-root: directory                  # Directory for temporary port build trees
    --buildtrees-root: directory                    # Directory for temporary port build trees
    --x-install-root: directory                     # Output root directory for installed headers and libraries
    --install-root: directory                       # Output root directory for installed headers and libraries
    --x-packages-root: directory                    # Staging root directory for compiled per-port packages
    --packages-root: directory                      # Staging root directory for compiled per-port packages
    --x-manifest-root: directory                    # Directory containing `vcpkg.json` manifest
    --manifest-root: directory                      # Directory containing `vcpkg.json` manifest
    --builtin-ports-root: directory                 # Directory of built-in ports registry
    --builtin-registry-versions-dir: directory      # Directory containing baseline/version JSON database
    --registries-cache: directory                   # Cache directory for fetched Git package registries
    --scripts-root: directory                       # Override vcpkg CMake helper scripts directory
    --feature-flags: list<string@$VCPKG_FEATURE_FLAGS>  # Toggle experimental or optional vcpkg features
    --classic                                       # Force classic command-line mode even when vcpkg.json exists
    --x-json                                        # Emit structured JSON diagnostics on standard output
    --x-wait-for-lock                               # Wait for filesystem lock instead of failing immediately
    --wait-for-lock                                 # Wait for filesystem lock instead of failing immediately
    --ignore-lock-failures                          # Continue execution even if lock acquisition fails
    --disable-metrics                               # Disable anonymous telemetry reporting
    --sendmetrics                                   # Enable telemetry reporting
    --printmetrics                                  # Print collected telemetry payload at exit
    --debug                                         # Print verbose internal debugging diagnostics
    --debug-env                                     # Dump child process environment variables during builds
)

# Cross-platform C and C++ library manager for Windows, Linux, and macOS.
@global
export extern vcpkg [
    ...vcpkg-global-flags
    (
        --help(-h)                                  # Print vcpkg command overview
        | --version                                 # Print vcpkg-tool version and exit
    )?
]

# Build and install C/C++ packages (`port[feat1,feat2]:triplet`) or manifest dependencies.
@example "Build and add package `libcurl` to the `vcpkg` environment" "vcpkg install curl"
@example "Build and add `zlib` using the `emscripten` toolchain" "vcpkg install --triplet=wasm32-emscripten zlib"
export extern "vcpkg install" [
    --dry-run                                       # Print planned install/build actions without executing them
    --head                                          # Build requested ports from upstream repository HEAD
    --no-downloads                                  # Use only pre-populated archives in downloads-root
    --only-downloads                                # Download required source archives and tools without building
    --only-binarycaching                            # Fail if any package is missing from configured binary caches
    --recurse                                       # Allow removing and rebuilding existing dependent packages
    --keep-going                                    # Continue building independent ports after a build failure
    --editable                                      # Preserve extracted sources without re-applying patches
    --clean-after-build                             # Remove buildtrees, packages, and downloads after each build
    --clean-buildtrees-after-build                  # Remove buildtrees directory after each port succeeds
    --clean-packages-after-build                    # Remove staging packages directory after installing
    --clean-downloads-after-build                   # Remove downloaded source archives after extraction
    --x-feature*: string                            # Activate an additional `vcpkg.json` manifest feature
    --x-no-default-features                         # Do not install `default-features` from `vcpkg.json`
    --enforce-port-checks                           # Fail build on post-build port lint warnings
    --allow-unsupported                             # Proceed instead of failing on unsupported triplet ports
    --no-print-usage                                # Suppress CMake find_package() usage hints after install
    --x-write-nuget-packages-config: path           # Emit NuGet `packages.config` listing binary cache keys
    ...pkgs: vcpkg-package-spec                     # Ports (`port[feat1,feat2]:triplet`) to install in classic mode
]

# Uninstall packages from classic installed tree.
export extern "vcpkg remove" [
    --recurse                                       # Also remove installed packages that depend on removed ports
    --dry-run                                       # Preview removal plan without deleting installed files
    --outdated                                      # Remove all installed packages whose portfiles changed
    ...pkgs: vcpkg-package-spec                     # Installed packages to remove
]

# List installed packages that differ from current local portfiles.
export extern "vcpkg update" []

# Rebuild and upgrade all outdated installed packages in classic mode.
export extern "vcpkg upgrade" [
    --no-dry-run                                    # Actually perform the upgrades instead of previewing them
    --no-keep-going                                 # Stop immediately on the first upgrade build failure
    --allow-unsupported                             # Allow ports marked unsupported on target triplet
    ...pkgs: vcpkg-package-spec                     # Specific outdated ports to upgrade
]

# Search available ports in the registry by name or description substring.
@example "Search for a package" "vcpkg search <pkg_name>"
export extern "vcpkg search" [
    --x-full-desc                                   # Do not truncate multi-line port descriptions
    pattern?: vcpkg-port-name                       # Optional port name or keyword filter
]

# List all packages currently installed in the active install root.
export extern "vcpkg list" [
    --x-full-desc                                   # Show untruncated package descriptions
    filter?: vcpkg-port-name                        # Optional substring filter over installed packages
]

# Integrate vcpkg toolchains, MSBuild props, and shell completions.
export extern "vcpkg integrate" [
    action: string@[install remove project powershell bash zsh x-fish]  # Integration target action
]

# Export installed packages into a standalone redistributable SDK archive or NuGet package.
export extern "vcpkg export" [
    --dry-run                                       # Preview export actions without writing archives
    --raw                                           # Export as an uncompressed directory tree
    --nuget                                         # Export as a `.nupkg` NuGet package
    --ifw                                           # Export as a Qt Installer Framework bundle
    --zip                                           # Export as a `.zip` archive
    --7zip                                          # Export as a `.7z` archive
    --x-all-installed                               # Export every installed package without listing names
    --output: string                                # Base output name for exported bundle
    --output-dir: directory                         # Destination directory for exported bundle
    --nuget-id: string                              # Custom NuGet package ID
    --nuget-version: string                         # Custom NuGet package version
    --nuget-description: string                     # Custom NuGet package description
    --dereference-symlinks                          # Copy symlink targets instead of symbolic links
    ...pkgs: vcpkg-package-spec                     # Installed packages to include in export
]

# Open a port's directory in an editor for portfile development.
export extern "vcpkg edit" [
    --buildtrees                                    # Open the port's buildtrees working folder instead
    --all                                           # Open portfile, vcpkg.json, and buildtrees together
    port: vcpkg-port-name                           # Port name to open
]

# Scaffold a brand-new portfile and manifest from a source archive URL.
export extern "vcpkg create" [
    port: string                                    # Name of the new port to create
    url: string                                     # Upstream source tarball/zip URL
    filename?: string                               # Local archive filename inside downloads-root
]

# Initialize a new `vcpkg.json` and `vcpkg-configuration.json` manifest in the current project.
export extern "vcpkg new" [
    --application                                   # Create an application manifest (no name/version required)
    --name: string                                  # Project or library manifest name
    --version: string                               # Project version string
    --version-relaxed                               # Interpret `--version` as relaxed semver/dot version
    --version-date                                  # Interpret `--version` as `YYYY-MM-DD` date version
    --version-string                                # Interpret `--version` as an arbitrary opaque version string
    --single-file                                   # Embed registry baseline inside `vcpkg.json` instead of `vcpkg-configuration.json`
]

# Add a port or artifact dependency to the project's `vcpkg.json` manifest.
export extern "vcpkg add" [
    kind: string@[port artifact]                    # Dependency category (`port` or `artifact`)
    ...items: vcpkg-package-spec                    # Port(s) or artifact name(s) to add to manifest
    --version: string                               # Minimum version constraint to record
    --overwrite-version                             # Replace an existing version constraint if present
]

# Adjust the installed package set to match the exact set of specifications passed on the command line.
export extern "vcpkg x-set-installed" [
    --dry-run                                       # Print planned additions/removals without executing
    --no-print-usage                                # Suppress CMake integration usage summaries
    --only-downloads                                # Only populate source download cache
    --enforce-port-checks                           # Enforce strict post-build port checks
    --allow-unsupported                             # Allow unsupported triplet combinations
    --x-write-nuget-packages-config: path           # Write NuGet binary cache config XML
    ...pkgs: vcpkg-package-spec                     # Desired complete set of installed packages
]

# Display the dependency graph of one or more ports in text, tree, DOT, DGML, or Mermaid format.
export extern "vcpkg depend-info" [
    --format: string@$VCPKG_DEPEND_FORMATS          # Dependency graph output representation
    --max-recurse: int                              # Maximum dependency depth to traverse (-1 for unlimited)
    --show-depth                                    # Annotate each line with recursion depth
    --sort: string@$VCPKG_DEPEND_SORTS              # Node ordering strategy
    ...pkgs: vcpkg-package-spec                     # Root package specifications to inspect
]

# Launch a subshell or run a command inside vcpkg's build environment.
export extern "vcpkg env" [
    --bin                                           # Prepend installed `bin/` to PATH
    --debug-bin                                     # Prepend installed `debug/bin/` to PATH
    --include                                       # Add installed `include/` to INCLUDE
    --tools                                         # Add vcpkg fetched build tools to PATH
    --python                                        # Add vcpkg Python directory to PYTHONPATH
    command?: string                                # Optional command string to execute in the environment
]

# Canonicalize and format `vcpkg.json` manifest files.
export extern "vcpkg format-manifest" [
    --all                                           # Format every port manifest under `ports/`
    --convert-control                               # Convert legacy `CONTROL` files into `vcpkg.json`
    ...files: path                                  # Specific `vcpkg.json` files to format
]

# Compute cryptographic hash of a local file (`SHA512` by default for portfiles).
export extern "vcpkg hash" [
    file: path                                      # File to hash
    algo?: string@$VCPKG_HASH_ALGOS                 # Digest algorithm (default: `SHA512`)
]

# Find which installed package owns a given file substring or path.
export extern "vcpkg owns" [
    substr: string                                  # Filename or path fragment to search in installed manifest
]

# Build and test all or baseline-filtered ports for continuous integration runs.
export extern "vcpkg ci" [
    --dry-run                                       # Compute CI build plan without building ports
    --x-randomize                                   # Randomize build order to uncover missing dependencies
    --allow-unexpected-passing                      # Do not fail when a `ci.baseline.txt` fail entry passes
    --skip-failures                                 # Skip ports marked `fail` in `ci.baseline.txt`
    --ci-baseline: path                             # Path to `ci.baseline.txt` expectations file
    --failure-logs: directory                       # Copy failure build logs into this directory
    --x-xunit: path                                 # Write JUnit/xUnit XML results file
    --x-xunit-all                                   # Include skipped/cached ports in xUnit output
    --output-hashes: path                           # Dump ABI hashes JSON to path
    --parent-hashes: path                           # Parent commit ABI hashes JSON to skip unchanged ports
    --exclude: list<vcpkg-port-name>                # Comma-separated ports to skip
    --host-exclude: list<vcpkg-port-name>           # Comma-separated host ports to skip
]

# Verify integrity and tree hashes of the `versions/` database against `ports/`.
export extern "vcpkg ci-verify-versions" [
    --verbose                                       # Print per-port verification messages
    --verify-git-trees                              # Cross-check recorded `git-tree` SHAs against Git history
    ...ports: vcpkg-port-name                       # Optional subset of ports to verify
]

# Display vcpkg maintainer contact information.
export extern "vcpkg contact" []

# Fetch and print the path to a vcpkg-managed standalone tool (`cmake`, `ninja`, `git`, `7zip`).
export extern "vcpkg fetch" [
    --x-stderr-status                               # Emit download progress lines to stderr instead of stdout
    tool: string@[cmake ninja git 7zip powershell-core nuget aria2 node python3 pkgconfig]  # Tool identifier to fetch
]

# Show Git commit history of versions for a port (`vcpkg x-history`).
export extern "vcpkg x-history" [
    port: vcpkg-port-name                           # Port name whose version history to display
]

# Query structured metadata about installed packages or registry ports (`vcpkg x-package-info`).
export extern "vcpkg x-package-info" [
    --x-installed                                   # Query installed packages rather than portfiles
    --x-transitive                                  # Include transitive dependencies in output
    ...pkgs: vcpkg-package-spec                     # Package names or `port:triplet` specs to inspect
]

# Update `builtin-baseline` and registry baselines in `vcpkg.json` / `vcpkg-configuration.json` to HEAD.
export extern "vcpkg x-update-baseline" [
    --add-initial-baseline                          # Add a `builtin-baseline` field if not already present
    --dry-run                                       # Preview baseline updates without modifying files
]

# Download or store a file by SHA-512 hash using configured asset caches (`vcpkg x-download`).
export extern "vcpkg x-download" [
    file: path                                      # Destination or source local file path
    --sha512: string                                # Expected 128-hex-char SHA-512 digest
    --skip-sha512                                   # Skip SHA-512 verification (trusted internal mirrors only)
    --store                                         # Upload local file into configured writable asset cache
    --url*: string                                  # Candidate upstream download URL(s)
    --header*: string                               # Custom HTTP request header(s)
]

# Print the vcpkg-tool version banner.
export extern "vcpkg version" []

# Display detailed help on a vcpkg command or topic.
export extern "vcpkg help" [
    topic?: string@[triplet triplets install export integrate manifest versioning registries binarycaching assetcaching]  # Help topic or command name
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
