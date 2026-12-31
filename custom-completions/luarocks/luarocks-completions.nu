# Completions for luarocks, the Lua package manager (luarocks/luarocks src/luarocks/cmd.lua & cmd/*.lua).
# Load with `use luarocks-completions.nu *`.

const LUAROCKS_DEPS_MODES = {
    all: "Use all trees from rocks_trees for finding dependencies"
    one: "Use only the active target tree"
    order: "Use the active tree and trees below it in rocks_trees"
    none: "Ignore dependencies altogether"
}

const LUAROCKS_LUA_VERSIONS = [
    "5.1"
    "5.2"
    "5.3"
    "5.4"
    "5.5"
]

const LUAROCKS_SPEC_LUA_VERSIONS = [
    "5.1"
    "5.2"
    "5.3"
    "5.4"
    "5.5"
    "5.1,5.2"
    "5.2,5.3"
    "5.3,5.4"
    "5.4,5.5"
    "5.1,5.2,5.3"
    "5.2,5.3,5.4"
    "5.3,5.4,5.5"
    "5.1,5.2,5.3,5.4"
    "5.2,5.3,5.4,5.5"
    "5.1,5.2,5.3,5.4,5.5"
]

const LUAROCKS_CONFIG_SCOPES = {
    system: "System-wide LuaRocks configuration file"
    user: "Per-user LuaRocks configuration file (~/.luarocks/)"
    project: "Project-local configuration file (.luarocks/)"
}

const LUAROCKS_CONFIG_KEYS = {
    lua_version: "Default Lua version used by LuaRocks commands"
    lua_dir: "Prefix directory of the Lua installation"
    local_by_default: "Use user tree by default instead of system tree"
    deps_mode: "Default dependency resolution mode (all, one, order, none)"
    keep_other_versions: "Keep previously installed versions of rocks"
    check_certificates: "Validate SSL/TLS certificates on HTTPS downloads"
    connection_timeout: "Network timeout in seconds (0 for no timeout)"
    cmake_generator: "CMake generator name for cmake build backend"
    hooks_enabled: "Allow rockspec build/post-install hooks"
    link_lua_explicitly: "Link C modules explicitly against liblua"
    no_manifest: "Skip updating the tree manifest file"
    rocks_servers: "Configured remote rocks repositories"
    rocks_trees: "Configured local and system rocks trees"
    external_deps_dirs: "Search prefixes for external C libraries and headers"
    deploy_bin_dir: "Directory where rock command-line scripts are deployed"
    deploy_lua_dir: "Directory where pure-Lua rock modules are deployed"
    deploy_lib_dir: "Directory where compiled C rock modules are deployed"
    "variables.LUA": "Path to the Lua interpreter executable"
    "variables.LUA_DIR": "Root directory of the Lua installation"
    "variables.LUA_INCDIR": "Directory containing lua.h"
    "variables.LUA_LIBDIR": "Directory containing liblua"
    "variables.LUA_BINDIR": "Directory containing Lua binaries"
    "variables.CC": "C compiler executable"
    "variables.LD": "Linker executable"
    "variables.CFLAGS": "Compiler flags for C modules"
    "variables.LIBFLAG": "Shared-library linker flags"
    "variables.CMAKE": "CMake executable path"
    "variables.MAKE": "Make executable path"
    "variables.OPENSSL_DIR": "OpenSSL installation prefix"
    "variables.OPENSSL_INCDIR": "OpenSSL header directory"
    "variables.OPENSSL_LIBDIR": "OpenSSL library directory"
}

const LUAROCKS_TEST_TYPES = {
    busted: "Run test suite with the Busted unit testing framework"
    command: "Run test suite via a custom command or Lua script"
}

const LUAROCKS_ARCHS = [
    all
    src
    linux-x86_64
    linux-aarch64
    linux-x86
    macosx-x86_64
    macosx-arm64
    win32-x86_64
    win32-x86
    freebsd-x86_64
]

const LUAROCKS_SUBCOMMANDS = [
    build
    completion
    config
    doc
    download
    help
    init
    install
    lint
    list
    make
    new_version
    pack
    path
    purge
    remove
    search
    show
    test
    unpack
    upload
    which
    write_rockspec
]

# Scan rocks-<ver>/<rock>/<version> inside a LuaRocks tree directory.
def luarocks-scan-tree [tree_dir: string, label: string]: nothing -> list<record<rock: string, version: string, description: string>> {
    let base = ($tree_dir | path join "lib" "luarocks")
    if not ($base | path exists) { return [] }
    let ver_dirs = try { %ls --short-names $base | where type == dir and name =~ '^rocks-' } catch { return [] }
    $ver_dirs | each {|vd|
        let lua_v = ($vd.name | str replace 'rocks-' '')
        let vpath = ($base | path join $vd.name)
        let rocks = try { %ls --short-names $vpath | where type == dir } catch { [] }
        $rocks | each {|r|
            let rpath = ($vpath | path join $r.name)
            let vers = try { %ls --short-names $rpath | where type == dir } catch { [] }
            $vers | each {|ver|
                {rock: $r.name, version: $ver.name, description: $"Installed in ($label) \(Lua ($lua_v))"}
            }
        } | flatten
    } | flatten
}

# Discover installed rocks and their versions from --tree, lua_modules/, ~/.luarocks, and system trees.
def luarocks-installed [--tree: string, --project-tree: string]: nothing -> table<rock: string, version: string, description: string> {
    if ($tree | is-not-empty) and ($tree not-in ["user" "system"]) {
        return (luarocks-scan-tree $tree $tree)
    }
    let proj = if ($project_tree | is-not-empty) { $project_tree } else { "lua_modules" }
    let home_tree = (($env.HOME? | default "") | path join ".luarocks")
    (luarocks-scan-tree $proj "lua_modules")
    | append (if ($home_tree | is-not-empty) { luarocks-scan-tree $home_tree "~/.luarocks" } else { [] })
    | append (luarocks-scan-tree "/usr/local" "/usr/local")
    | append (luarocks-scan-tree "/usr" "/usr")
}

# Discover local .rockspec and .rock files in the current directory, rockspec/, and rockspecs/.
def luarocks-local-specs []: nothing -> table<value: string, description: string> {
    let dirs = ["." "rockspec" "rockspecs"]
    $dirs | each {|d|
        if ($d | path exists) {
            let entries = try { %ls --short-names $d | where type == file and name =~ '\.(rockspec|rock)$' } catch { [] }
            $entries | each {|e|
                let p = if $d == "." { $e.name } else { $"($d)/($e.name)" }
                let kind = if ($e.name | str ends-with ".rockspec") { "Local rockspec" } else { "Local rock archive" }
                {value: $p, description: $kind}
            }
        } else { [] }
    } | flatten
}

# Discover installed Lua modules for `luarocks which`.
def luarocks-modules []: nothing -> table<value: string, description: string> {
    if not ("lua_modules/share/lua" | path exists) { return [] }
    let vdirs = try { %ls --short-names "lua_modules/share/lua" | where type == dir } catch { return [] }
    $vdirs | each {|vd|
        let root = $"lua_modules/share/lua/($vd.name)"
        let lvl1 = try { %ls --short-names $root } catch { [] }
        let top = (
            $lvl1
            | where type == file and name =~ '\.lua$'
            | each {|f| {value: ($f.name | str replace --regex '\.lua$' ''), description: $"Module in lua_modules \(Lua ($vd.name))"} }
        )
        let sub = (
            $lvl1
            | where type == dir
            | each {|d|
                let files = try { %ls --short-names ($root | path join $d.name) | where type == file and name =~ '\.lua$' } catch { [] }
                $files | each {|f|
                    let stem = ($f.name | str replace --regex '\.lua$' '')
                    let mod = if $stem == "init" { $d.name } else { $"($d.name).($stem)" }
                    {value: $mod, description: $"Module in lua_modules \(Lua ($vd.name))"}
                }
            } | flatten
        )
        $top | append $sub
    } | flatten | uniq-by value
}

type luarocks-var-override = [var: string "=" val: text]

# Shared build/make installation flags from luarocks/cmd/make.lua
type luarocks-make-flags = (
    --no-install  # Compile only; do not install the rock
    --no-doc  # Install the rock without its documentation
    --pack-binary-rock  # Produce a binary .rock file in the current directory instead of installing
    --keep  # Do not remove previously installed versions of the rock
    (
        --force  # Force removal of old versions even if dependencies break, or reinstall
        | --force-fast  # Force removal without checking or reporting broken dependencies
    )?
    --verify  # Verify cryptographic signature of the rockspec or .src.rock
    --sign  # Produce a detached signature file alongside a packed .rock
    --check-lua-versions  # Report if the rock is available for another Lua version when not found
    --pin  # Write exact resolved dependency versions to luarocks.lock
    --no-manifest  # Skip creating or updating the tree manifest
    --only-deps(--deps-only)  # Install only the dependencies of the rock
    --deps-mode: string@$LUAROCKS_DEPS_MODES  # Dependency tree lookup strategy
    --nodeps  # Alias for --deps-mode=none (ignore dependencies)
)

# Shared rockspec template options from luarocks/cmd/write_rockspec.lua
type luarocks-rockspec-flags = (
    --output: path  # Output filename for the generated rockspec
    --license: string  # License identifier string (e.g. "MIT/X11", "Apache-2.0")
    --summary: string  # Short one-line package summary
    --detailed: string  # Longer multi-line package description
    --homepage: string  # Project homepage URL
    --lua-versions: string@$LUAROCKS_SPEC_LUA_VERSIONS  # Supported Lua version range
    --rockspec-format: string@["1.0" "1.1" "3.0"] | string  # Rockspec format version
    --tag: string  # Git/SCM tag to use and extract version from
    --lib: list<string>  # Comma-separated list of external C libraries to link against
)

# LuaRocks package manager global options (inherited by all subcommands).
@global
export extern luarocks [
    --dev  # Enable sub-repositories on rocks servers for in-development versions
    --server(--from): string  # Fetch rocks and rockspecs from this server first
    --only-server(--only-from): string  # Fetch rocks and rockspecs exclusively from this server
    --only-sources(--only-sources-from): string  # Restrict source downloads to URLs matching this prefix
    --namespace: string  # Rocks server namespace to query or install from
    --lua-dir: directory  # Prefix directory of the Lua installation to use
    --lua-version: string@$LUAROCKS_LUA_VERSIONS  # Lua version to target (e.g. 5.1, 5.4)
    --tree(--to): directory | string@[user system]  # Rocks tree path or named tree to operate on
    (
        --local  # Operate on the rocks tree in the user's home directory (~/.luarocks)
        | --global  # Operate on the system rocks tree even when local_by_default is true
    )?
    --no-project  # Ignore any project-local lua_modules tree in the current directory
    --project-tree: directory  # Explicit project-local rocks tree directory
    --force-lock  # Overwrite stale exclusive access locks on the target tree
    --verbose  # Display verbose output of all commands executed
    --timeout: int  # Network timeout in seconds (0 means wait indefinitely)
    --pin  # Pin exact dependency versions in luarocks.lock
    --help(-h)  # Show help message and exit
]

# Show LuaRocks version information.
export extern luarocks [
    --version  # Show LuaRocks version information and exit
]

# Build and install a rock, compiling its C modules if any.
export extern "luarocks build" [
    --branch: string  # Override source.branch in the loaded rockspec
    ...luarocks-make-flags
    rock?: string@luarocks-local-specs.value | path | string  # Rock name, .rockspec file, or .src.rock file
    version?: string  # Rock version to build (or VAR=VALUE build variable)
    ...vars: luarocks-var-override  # Build variable overrides (e.g. OPENSSL_DIR=/usr/local)
]

# Query or modify the active LuaRocks configuration.
export extern "luarocks config" [
    --scope: string@$LUAROCKS_CONFIG_SCOPES  # Which config file to rewrite (system, user, project)
    --unset  # Delete the specified key from the target configuration file
    --json  # Format configuration output as JSON
    --lua-incdir  # Print the configured LUA_INCDIR path
    --lua-libdir  # Print the configured LUA_LIBDIR path
    --lua-ver  # Print the configured Lua version
    --system-config  # Print path to the system configuration file
    --user-config  # Print path to the user configuration file
    --rock-trees  # List configured rocks trees
    key?: string@$LUAROCKS_CONFIG_KEYS | string  # Configuration key to query or set (e.g. variables.LUA_INCDIR)
    value?: string  # Configuration value to write
]

# Show documentation for an installed rock.
export extern "luarocks doc" [
    --home  # Open the project homepage in a browser
    --list  # List documentation files without opening them
    --porcelain  # Produce machine-readable output
    rock: string@luarocks-installed.rock | string  # Name of the installed rock
    version?: string@luarocks-installed.version | string  # Installed version of the rock
]

# Download a specific .rock or .rockspec file from a rocks server.
export extern "luarocks download" [
    --all  # Download all matching files from the server
    (
        --source  # Download .src.rock source archive
        | --rockspec  # Download .rockspec specification file
        | --arch: string@$LUAROCKS_ARCHS | string  # Download binary rock for a specific architecture
    )?
    --check-lua-versions  # Report if the rock is available for other Lua versions
    rock?: string  # Name of the rock to download
    version?: string  # Version of the rock to download
]

# Initialize a directory for a Lua project using LuaRocks.
export extern "luarocks init" [
    --wrapper-dir: directory  # Directory where ./lua and ./luarocks wrapper scripts are generated
    --reset  # Regenerate .luarocks/config-5.x.lua and ./lua wrapper scripts
    --no-wrapper-scripts  # Do not generate ./lua and ./luarocks wrapper scripts
    --no-gitignore  # Do not generate or update .gitignore
    ...luarocks-rockspec-flags
    name?: string  # Project name (defaults to current directory name)
    version?: string  # Initial project version
]

# Install a rock from a repository or local .rock/.rockspec file.
@example "Install lua package" "luarocks install luasocket"
export extern "luarocks install" [
    --keep  # Do not remove previously installed versions of the rock
    (
        --force  # Force removal of old versions even if dependencies break, or reinstall
        | --force-fast  # Force removal without checking or reporting broken dependencies
    )?
    --only-deps(--deps-only)  # Install only the dependencies of the rock
    --no-doc  # Install the rock without its documentation
    --verify  # Verify cryptographic signature of the rockspec or .src.rock
    --check-lua-versions  # Report if the rock is available for another Lua version
    --deps-mode: string@$LUAROCKS_DEPS_MODES  # Dependency tree lookup strategy
    --nodeps  # Alias for --deps-mode=none
    --no-manifest  # Skip creating or updating the tree manifest
    --pin  # Create luarocks.lock pinning exact dependency versions
    --pack-binary-rock  # Pack a binary .rock instead of installing
    --branch: string  # Override source.branch
    --sign  # Produce a signature file when packing
    rock: string@luarocks-local-specs.value | path | string  # Rock name or local .rock/.rockspec path
    version?: string  # Version of the rock to install
    ...vars: luarocks-var-override  # Build variable overrides (e.g. CC=clang)
]

# Check syntax and schema validity of a rockspec file.
export extern "luarocks lint" [
    rockspec: string@luarocks-local-specs.value | path  # Rockspec file to check
]

# List currently installed rocks across active trees.
export extern "luarocks list" [
    --outdated  # List only installed rocks with a newer version available on the server
    --porcelain  # Produce machine-readable tab-separated output
    filter?: string@luarocks-installed.rock | string  # Substring of an installed rock name to filter by
    version?: string@luarocks-installed.version | string  # Rock version to filter by
]

# Compile and install the package in the current directory using a local rockspec.
export extern "luarocks make" [
    ...luarocks-make-flags
    rockspec?: string@luarocks-local-specs.value | path  # Rockspec file to build (auto-detected if omitted)
    ...vars: luarocks-var-override  # Build variable overrides (e.g. CFLAGS=-O2)
]

# Auto-write a rockspec for a new version of an existing rock.
export extern "luarocks new_version" [
    --dir: directory  # Output directory for the newly generated rockspec
    --tag: string  # New SCM tag to use in the updated rockspec
    rock?: string@luarocks-local-specs.value | path | string  # Package name or existing rockspec path
    new_version?: string  # New version string for the rockspec
    new_url?: string  # Replacement download URL for the new version
]

# Create a .src.rock or binary .rock archive from a rockspec or installed rock.
export extern "luarocks pack" [
    --sign  # Produce a detached signature file alongside the .rock archive
    rock: string@luarocks-local-specs.value | string@luarocks-installed.rock | path | string  # Rockspec file or installed rock name
    version?: string@luarocks-installed.version | string  # Installed rock version to pack
]

# Print shell exports for LUA_PATH, LUA_CPATH, and PATH for the active rocks trees.
export extern "luarocks path" [
    --no-bin  # Do not export the PATH variable
    --append  # Append LuaRocks paths to existing paths instead of prepending
    --lr-path  # Print raw LUA_PATH components (not formatted as shell commands)
    --lr-cpath  # Print raw LUA_CPATH components (not formatted as shell commands)
    --lr-bin  # Print raw binary PATH components (not formatted as shell commands)
    --bin  # Include binary PATH in shell exports
    --full  # Include system default and environment paths in --lr-path / --lr-cpath
]

# Remove all installed rocks (or old versions) from a mandatory --tree.
export extern "luarocks purge" [
    --old-versions  # Keep the highest-numbered version of each rock and remove older ones
    (
        --force  # Force removal of old versions even if dependencies break
        | --force-fast  # Force removal without reporting dependency issues
    )?
]

# Uninstall an installed rock from the target tree.
export extern "luarocks remove" [
    (
        --force  # Force removal even if other installed rocks depend on it
        | --force-fast  # Force removal without checking or reporting broken dependencies
    )?
    --deps-mode: string@$LUAROCKS_DEPS_MODES  # Dependency tree lookup strategy
    --nodeps  # Alias for --deps-mode=none
    rock: string@luarocks-installed.rock | string  # Installed rock name to uninstall
    version?: string@luarocks-installed.version | string  # Specific installed version to uninstall
]

# Query configured LuaRocks servers for available packages.
@example "Search for lua package" "luarocks search luasec"
export extern "luarocks search" [
    --source  # Return only rockspecs and source rocks (.src.rock)
    --binary  # Return only pure-Lua and prebuilt binary rocks
    --all  # List all packages on the server suitable for this platform
    --porcelain  # Produce machine-readable output
    rock?: string  # Package name or search query
    version?: string  # Package version to search for
]

# Show metadata, modules, or paths of an installed rock.
export extern "luarocks show" [
    --home  # Show project homepage URL
    --modules  # List all Lua modules provided by the rock
    --deps  # List runtime dependencies of the rock
    --build-deps  # List build-only dependencies of the rock
    --test-deps  # List test dependencies of the rock
    --rockspec  # Show full path to the installed rockspec file
    --mversion  # Show the installed package version
    --rock-tree  # Show the local tree where the rock is installed
    --rock-namespace  # Show the rock namespace
    --rock-dir  # Show the data directory of the installed rock
    --rock-license  # Show the rock license string
    --issues  # Show the project issue tracker URL
    --labels  # List metadata labels of the rock
    --porcelain  # Produce machine-readable output
    rock: string@luarocks-installed.rock | string  # Name of the installed rock
    version?: string@luarocks-installed.version | string  # Installed version of the rock
]

# Run the test suite for the Lua project in the current directory.
export extern "luarocks test" [
    --prepare  # Install test dependencies only without running tests
    --test-type: string@$LUAROCKS_TEST_TYPES | string  # Override test runner type (e.g. busted, command)
    rockspec?: string@luarocks-local-specs.value | path  # Project rockspec file (auto-detected if omitted)
    --
    ...args: string  # Arguments forwarded to the test runner
]

# Unpack the contents of a rock archive or remote rock into a new directory.
export extern "luarocks unpack" [
    --force  # Unpack files even if the destination directory already exists
    --check-lua-versions  # Report if the rock is available for another Lua version
    rock: string@luarocks-local-specs.value | path | string  # Local .rock/.rockspec file or remote rock name
    version?: string  # Remote rock version to download and unpack
]

# Pack a source rock and upload it with its rockspec to LuaRocks.org.
export extern "luarocks upload" [
    --skip-pack  # Upload the rockspec only without packing or uploading a .src.rock
    --api-key: string  # API key to authenticate with and store in config
    --temp-key: string  # Temporary API key for this upload only (not stored)
    --code: string  # Two-factor authentication (2FA) code
    --force  # Replace an existing rockspec of the same revision
    --sign  # Upload detached cryptographic signatures alongside files
    --dry-run  # Simulate the upload without sending files
    --debug  # Print verbose HTTP upload debugging output
    rockspec: string@luarocks-local-specs.value | path  # Rockspec file to upload
    src_rock?: string@luarocks-local-specs.value | path  # Pre-packed .src.rock archive to upload
]

# Report which file would be loaded by luarocks.loader for a given module name.
export extern "luarocks which" [
    modname: string@luarocks-modules.value | string  # Dotted Lua module name (e.g. socket.http)
]

# Generate a starter .rockspec file template for a project.
export extern "luarocks write_rockspec" [
    ...luarocks-rockspec-flags
    name?: string  # Package name
    version?: string  # Package version
    location?: path | string  # Source URL or local directory path
]

# Generate shell completion script for bash, zsh, or fish.
export extern "luarocks completion" [
    shell: string@[bash zsh fish]  # Target shell for generated completions
]

# Display help for a LuaRocks subcommand.
export extern "luarocks help" [
    command?: string@$LUAROCKS_SUBCOMMANDS  # Subcommand to display help for
]

# Some examples are from cheat.sheets (https://github.com/chubin/cheat.sheets), under the MIT license.
