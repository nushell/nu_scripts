# Completions for yarn 2+ (berry), written in the completion language.
#
# This is for yarn 2 and later, not the classic yarn 1 (see
# https://yarnpkg.com/getting-started/migration). Scripts, dependencies and workspaces come from
# the project (./package.json, `yarn bin --json`, `yarn workspaces list --json`), settings from
# `yarn config --json`, installed plugins from .yarnrc.yml. Package names for `yarn add`/`dlx`
# and the official plugins come from a local cache that `refresh-cache` fills; run it once
# after installing these completions.

# --- Sources --------------------------------------------------------------------------------------

# Directory where `refresh-cache` optionally stores registry package and plugin lists.
def yarn-cache-dir []: nothing -> path {
    $nu.config-path | path dirname | path join yarnCache
}

# Optionally populate local CSV caches of npm package names and official yarn plugins.
export def refresh-cache []: nothing -> nothing {
    let dir = yarn-cache-dir
    mkdir $dir
    ^npm install --global all-the-package-names
    ^all-the-package-names | lines | wrap package | to csv | save --force ($dir | path join npmCache.csv)
    ^yarn plugin list --json | lines | each { from json } | to csv | save --force ($dir | path join yarnPluginCache.csv)
}

# Parse NDJSON lines printed by a read-only `yarn ... --json` command; empty on any failure.
def --wrapped yarn-ndjson [...args: string]: nothing -> list<any> {
    let out = try { ^yarn ...$args | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try { $out.stdout | lines | where $it != '' | each { from json } } catch { [] }
}

# Scripts of ./package.json plus dependency binaries from `yarn bin --json` (or node_modules/.bin).
@refresh --watch [package.json yarn.lock]
def yarn-runnables []: nothing -> table<value: string, description: string> {
    let scripts = try { open package.json | get scripts | transpose value description } catch { [] }
    let binaries = yarn-binaries | each {|b| {value: $b.value, description: $"Binary from ($b.description)"} }
    $scripts ++ ($binaries | where value not-in $scripts.value)
}

# Binaries exposed by dependencies (`yarn bin --json`, falling back to `./node_modules/.bin`).
@refresh --watch [package.json yarn.lock]
def yarn-binaries []: nothing -> table<value: string, description: string> {
    let live = yarn-ndjson bin --json | each {|b| {value: $b.name, description: $b.source} }
    if ($live | is-not-empty) { return $live }
    try { %ls node_modules/.bin | each {|f| {value: ($f.name | path basename), description: 'node_modules/.bin'} } } catch { [] }
}

# Dependencies declared in ./package.json, with their semver range and section.
@refresh --watch [package.json]
def yarn-declared []: nothing -> table<name: string, wanted: string, kind: string, description: string> {
    try {
        let manifest = open package.json
        [dependencies devDependencies peerDependencies optionalDependencies]
        | each {|kind|
            $manifest | get -o $kind | default {} | transpose name wanted
            | each {|d| {name: $d.name, wanted: ($d.wanted | into string), kind: $kind, description: $"($d.wanted) · ($kind)"} }
        }
        | flatten
    } catch { [] }
}

# Project dependencies as `{value, description}` for commands taking installed package names.
@refresh --watch [package.json]
def yarn-deps []: nothing -> table<value: string, description: string> {
    yarn-declared | select name description | rename value description
}

# Workspaces of the project (`yarn workspaces list --json`, falling back to ./package.json globs).
@refresh --watch [package.json]
def yarn-workspaces []: nothing -> table<value: string, description: string> {
    let live = yarn-ndjson workspaces list --json | each {|w| {value: $w.name, description: $w.location} }
    if ($live | is-not-empty) { return $live }
    try {
        let spec = open package.json | get -o workspaces | default []
        let globs = if ($spec | describe) =~ '^record' { $spec | get -o packages | default [] } else { $spec }
        $globs
        | each {|pattern| glob --no-file $pattern }
        | flatten
        | where {|dir| ($dir | path join package.json | path exists) }
        | each {|dir|
            let folder = $dir | path relative-to $env.PWD
            let name = try { open ($dir | path join package.json) | get name } catch { $folder }
            {value: $name, description: $folder}
        }
    } catch { [] }
}

# Candidate package names for `yarn add` / `yarn npm info`: project deps, workspaces, and optional registry cache.
@refresh --watch [package.json]
def yarn-packages []: nothing -> table<name: string, description: string> {
    let deps = yarn-declared | select name description
    let ws = yarn-workspaces | each {|w| {name: $w.value, description: $"workspace ($w.description)"} }
    let cached = try {
        open (yarn-cache-dir | path join npmCache.csv) | select package | rename name | insert description 'npm registry'
    } catch { [] }
    $deps ++ ($ws | where name not-in $deps.name) ++ ($cached | where name not-in $deps.name)
}

# Version ranges, protocols, and dist-tags offered after `name@`, joined on `name`.
@refresh --watch [package.json]
def yarn-versions []: nothing -> table<name: string, version: string, description: string> {
    let dep_rows = (
        yarn-declared | each {|d|
            [
                [version description];
                [$d.wanted $"range in ($d.kind)"]
                ['workspace:^' 'workspace semver caret']
                ['workspace:*' 'workspace exact version']
                [latest 'dist-tag: latest release']
                [next 'dist-tag: next release']
            ]
            | where version != ''
            | insert name $d.name
        }
        | flatten
    )
    let ws_rows = (
        yarn-workspaces | each {|w|
            [
                [version description];
                ['workspace:^' $"workspace ($w.description)"]
                ['workspace:*' $"workspace ($w.description)"]
                ['workspace:~' $"workspace ($w.description)"]
            ]
            | insert name $w.value
        }
        | flatten
    )
    $dep_rows ++ $ws_rows
}

const yarn_builtin_plugins = [[value description];
    [constraints "Official plugin: Prolog/TypeScript workspace constraints"]
    [dlx "Official plugin: temporary package execution"]
    [exec "Official plugin: exec: protocol resolver"]
    [interactive-tools "Official plugin: search and upgrade-interactive UIs"]
    [stage "Official plugin: VCS staging integration"]
    [typescript "Official plugin: automatic @types/* management"]
    [version "Official plugin: deferred release versioning"]
    [workspace-tools "Official plugin: workspaces foreach and focus"]
    [compat "Official plugin: compatibility patches"]
]

# Official Yarn plugins (from `refresh-cache` when present, falling back to built-in official list).
@refresh once
def yarn-official-plugins []: nothing -> table<value: string, description: string> {
    let cached = try {
        open (yarn-cache-dir | path join yarnPluginCache.csv)
        | each {|p| {value: $p.name, description: (if ($p.experimental? | default false) == true { 'Experimental plugin' } else { 'Official plugin' })} }
    } catch { [] }
    if ($cached | is-not-empty) { $cached } else { $yarn_builtin_plugins }
}

# Plugins currently configured in `.yarnrc.yml`.
@refresh --watch [.yarnrc.yml]
def yarn-installed-plugins []: nothing -> table<value: string, description: string> {
    try {
        open .yarnrc.yml | get -o plugins | default []
        | each {|p|
            if ($p | describe) =~ '^record' {
                {value: ($p.spec? | default ($p.path? | default '')), description: ($p.path? | default '')}
            } else {
                {value: ($p | into string), description: '.yarnrc.yml'}
            }
        }
    } catch { [] }
}

const yarn_known_settings = [[value description];
    [nodeLinker "How Node packages are linked (pnp, pnpm, node-modules)"]
    [cacheFolder "Path where downloaded package archives are stored"]
    [enableGlobalCache "Share package cache across all projects (true/false)"]
    [enableImmutableInstalls "Refuse lockfile modifications during install (true/false)"]
    [enableScripts "Allow dependencies to run postinstall build scripts (true/false)"]
    [enableStrictSsl "Verify HTTPS certificates on registry requests (true/false)"]
    [enableTelemetry "Send anonymous usage telemetry (true/false)"]
    [nmMode "Hardlink strategy for node-modules linker (classic, hardlinks-local, hardlinks-global)"]
    [npmRegistryServer "Base URL of the npm registry"]
    [npmAlwaysAuth "Send credentials on every registry request"]
    [npmAuthToken "Bearer authentication token for the registry"]
    [npmPublishAccess "Default access level when publishing (public, restricted)"]
    [npmPublishRegistry "Registry URL used by yarn npm publish"]
    [pnpMode "Plug'n'Play resolution strictness (strict, loose)"]
    [pnpEnableEsmLoader "Generate .pnp.loader.mjs for ESM support"]
    [yarnPath "Path to the project-pinned Yarn binary"]
    [compressionLevel "Zip compression level for cache archives (0-9, mixed)"]
    [httpTimeout "Timeout in milliseconds for HTTP requests"]
    [httpRetry "Retry count on transient HTTP failures"]
    [defaultSemverRangePrefix "Default range prefix for yarn add (^, ~, '')"]
]

# Configuration settings from `yarn config --json`, falling back to `.yarnrc.yml` + well-known keys.
@refresh --watch [.yarnrc.yml]
def yarn-settings []: nothing -> table<value: string, description: string> {
    let live = yarn-ndjson config --json | each {|s| {value: $s.key, description: ($s.description? | default '')} }
    if ($live | is-not-empty) { return $live }
    let local = try { open .yarnrc.yml | transpose value val | each {|r| {value: $r.value, description: 'Configured in .yarnrc.yml'} } } catch { [] }
    $yarn_known_settings ++ ($local | where value not-in $yarn_known_settings.value)
}

# Peer requirement hashes (`p1a2b3`) from `yarn explain peer-requirements`.
@refresh --watch [yarn.lock]
def yarn-peer-requirements []: nothing -> table<value: string, description: string> {
    let out = try { ^yarn explain peer-requirements | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines
    | parse --regex '^(?<who>.+): (?<value>\w+) → (?<what>.*)$'
    | each {|r| {value: $r.value, description: $"($r.who) → ($r.what)"} }
}

# Scripts of a specific named workspace, bound from the `workspace` positional of `yarn workspace`.
@refresh --watch [package.json]
def yarn-workspace-scripts [workspace?: string]: nothing -> table<value: string, description: string> {
    if $workspace == null { return [] }
    let found = yarn-workspaces | where value == $workspace | get -o 0
    if $found == null { return [] }
    try { open ($found.description | path join package.json) | get scripts | transpose value description } catch { [] }
}

const yarn_modes = {
    skip-build: "Don't run the build scripts"
    update-lockfile: "Only update the lockfile, skipping the link step"
}

const yarn_version_strategies = {
    major: "Bump the major version"
    minor: "Bump the minor version"
    patch: "Bump the patch version"
    premajor: "Bump to a prerelease of the next major version"
    preminor: "Bump to a prerelease of the next minor version"
    prepatch: "Bump to a prerelease of the next patch version"
    prerelease: "Bump the prerelease number"
    decline: "Don't bump the version"
}

# A Yarn Berry package descriptor: `[@scope/]pkg[@range-or-protocol]`.
type yarn-pkg-spec = [name: string@yarn-packages.name ("@" version: string@yarn-versions.version)?]

# Parallel job limit for `yarn workspaces foreach -j`: integer count or `unlimited`.
type yarn-jobs = int | string@[unlimited]

# --- yarn -----------------------------------------------------------------------------------------

# Print help or the version.
@example "Install a module globally" "yarn global add <module_name>"
@example "Install globally a specified package" "yarn global add <package_name>"
export extern yarn [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print the version
    )
]

# Run a package.json script or a binary (`yarn build` is `yarn run build`); the words after it are
# its own.
@options-first
export extern yarn [
    --cwd: directory@cwd            # Run the command in this directory
    script?: string@yarn-runnables  # A package.json script or a binary
    ...script_arguments: string     # Arguments for the script
]

# --- yarn: dependencies & installation ------------------------------------------------------------

# Add dependencies to the project.
@example "Install a module and save it as a dependency to the `package.json` file (add `--dev` to save as a dev dependency)" "yarn add <module_name>@<version>"
@example "Install a specified package" "yarn add <package_name>"
@example "Install a specified dev package" "yarn add <package_name> --dev"
export extern "yarn add" [
    ...packages: yarn-pkg-spec  # Packages to add
    --json                      # Format the output as an NDJSON stream
    (
        --fixed(-F)             # Store exact version for resolutions/tags
        | --exact(-E)           # Don't use any semver modifier on the resolved range
        | --tilde(-T)           # Use the ~ semver modifier on the resolved range
        | --caret(-C)           # Use the ^ semver modifier on the resolved range
    )?
    (
        --dev(-D)               # Add the packages as dev dependencies
        | --peer(-P)            # Add the packages as peer dependencies
        | --prefer-dev          # Add or upgrade the packages as dev dependencies
    )?
    --optional(-O)              # Add or upgrade the packages as optional dependencies
    --interactive(-i)           # Reuse the package from other workspaces of the project
    --cached                    # Reuse the highest version already used in the project
    --no-time-gate              # Bypass npmMinimalAgeGate release cooldown check
    --mode: string@$yarn_modes  # Change what artifacts installs generate
    --help(-h)                  # Print help
]

# Install the project dependencies.
@example "Install all dev dependencies packages" "yarn install --save-dev"
export extern "yarn install" [
    --json                      # Format the output as an NDJSON stream
    --immutable                 # Fail if the lockfile would be modified
    --immutable-cache           # Fail if the cache folder would be modified
    --refresh-lockfile          # Refresh package metadata in yarn.lock
    --check-cache               # Refetch the packages and check their checksums
    --check-resolutions         # Validate that lockfile resolutions are consistent
    --inline-builds             # Print the output of the dependencies' build steps
    --mode: string@$yarn_modes  # Change what artifacts installs generate
    --help(-h)                  # Print help
]

# Remove dependencies from the project.
@example "Uninstall a module and remove it from the `package.json` file" "yarn remove <module_name>"
export extern "yarn remove" [
    ...packages: string@yarn-deps  # Packages to remove
    --all(-A)                      # Remove from every workspace of the project
    --mode: string@$yarn_modes     # Change what artifacts installs generate
    --help(-h)                     # Print help
]

# Upgrade dependencies across the project.
export extern "yarn up" [
    ...packages: yarn-pkg-spec  # Packages to upgrade
    --interactive(-i)           # Offer choices depending on the upgrade paths found
    (
        --fixed(-F)             # Store exact version
        | --exact(-E)           # Don't use any semver modifier on the resolved range
        | --tilde(-T)           # Use the ~ semver modifier on the resolved range
        | --caret(-C)           # Use the ^ semver modifier on the resolved range
    )?
    --recursive(-R)             # Resolve every resolution of the packages again
    --no-time-gate              # Bypass npmMinimalAgeGate release cooldown check
    --mode: string@$yarn_modes  # Change what artifacts installs generate
    --help(-h)                  # Print help
]

# Open the upgrade interface.
export extern "yarn upgrade-interactive" [
    --mode: string@$yarn_modes  # Control which install artifacts are generated
    --help(-h)                  # Print help
]

# Open the search interface.
export extern "yarn search" [
    --help(-h)  # Print help
]

# Deduplicate dependencies with overlapping ranges.
export extern "yarn dedupe" [
    ...patterns: string@yarn-deps           # Packages to deduplicate (all by default)
    --strategy(-s): string@[highest fewer]  # How to deduplicate
    --check(-c)                             # Exit with 1 when duplicates are found, changing nothing
    --json                                  # Format the output as an NDJSON stream
    --mode: string@$yarn_modes              # Change what artifacts installs generate
    --help(-h)                              # Print help
]

# Rebuild the project's native packages.
export extern "yarn rebuild" [
    ...packages: string@yarn-deps  # Packages to rebuild (all by default)
    --help(-h)                     # Print help
]

# Show information about packages.
export extern "yarn info" [
    ...packages: string@yarn-deps                     # Packages to show
    --all(-A)                                         # Print the versions of a package from the whole project
    --recursive(-R)                                   # Print every package, transitive dependencies too
    --extra(-X)*: string@[cache dependents manifest]  # Extra data from plugins
    --cache                                           # Print the cache entry of each package (path, size, checksum)
    --dependents                                      # Print the dependents of each package
    --manifest                                        # Print data from the package archive (license, homepage …)
    --name-only                                       # Only print the names of the packages
    --virtuals                                        # Print each instance of the virtual packages
    --json                                            # Format the output as an NDJSON stream
    --help(-h)                                        # Print help
]

# Print why a package is needed.
@example "Identify whether a module is a dependency and list other modules that depend upon it" "yarn why <module_name>"
export extern "yarn why" [
    package: string@yarn-deps  # The package
    --recursive(-R)            # List every path to the dependency, per workspace
    --json                     # Format the output as an NDJSON stream
    --peers                    # Also print the peer dependencies of that name
    --help(-h)                 # Print help
]

# Connect the local project to another one.
export extern "yarn link" [
    ...destinations: directory  # The projects to link
    --all(-A)                   # Link every workspace of the target project
    --private(-p)               # Also link the private workspaces of the target project
    --relative(-r)              # Link with relative paths instead of absolute ones
    --help(-h)                  # Print help
]

# Disconnect the local project from another one.
export extern "yarn unlink" [
    ...packages: string@yarn-deps  # Packages or directories to unlink
    --all(-A)                      # Unlink every workspace of the target project
    --help(-h)                     # Print help
]

# Unpack packages on disk.
export extern "yarn unplug" [
    ...patterns: string@yarn-deps  # The packages
    --all(-A)                      # Unplug direct dependencies from the whole project
    --recursive(-R)                # Unplug transitive dependencies too
    --json                         # Format the output as an NDJSON stream
    --help(-h)                     # Print help
]

# Prepare a package for patching.
export extern "yarn patch" [
    package: string@yarn-deps  # The package to patch
    --update(-u)               # Re-apply existing patch onto the extracted folder
    --json                     # Format the output as an NDJSON stream
    --help(-h)                 # Print help
]

# Make a patch from a directory.
export extern "yarn patch-commit" [
    patch_folder: directory  # Temporary folder printed by `yarn patch`
    --save(-s)               # Add the patch to the resolutions
    --help(-h)               # Print help
]

# --- yarn: scripts, binaries & execution ----------------------------------------------------------

# Run a package.json script or a binary; the words after it are its own.
@options-first
@example "Run a script" "yarn run <script>"
export extern "yarn run" [
    script?: string@yarn-runnables  # The script or binary
    ...script_arguments: string     # Arguments for the script
    --inspect[=]: string            # Pass --inspect to node
    --inspect-brk[=]: string        # Pass --inspect-brk to node
    --require: string               # Preload a Node module via `NODE_OPTIONS --require`
    --top-level(-T)                 # Look in the root workspace instead of the current one
    --binaries-only(-B)             # Ignore the scripts and only look for binaries
    --json                          # List the scripts as NDJSON (with no script)
    --help(-h)                      # Print help
]

# Print the path to a binary script.
export extern "yarn bin" [
    binary?: string@yarn-binaries  # The binary
    --verbose(-v)                  # Print the binary name and the locator of its package
    --json                         # Format the output as an NDJSON stream
    --help(-h)                     # Print help
]

# Run a shell script.
export extern "yarn exec" [
    --help(-h)                  # Print help
    ...command: string@command  # The command to run
]

# Run a package in a temporary environment; the words after it are its own.
@options-first
export extern "yarn dlx" [
    command: string@yarn-packages.name  # The package binary to run
    ...command_arguments: string        # Arguments for the command
    --package(-p)*: yarn-pkg-spec       # Install this package before running the command
    --quiet(-q)                         # Only report critical errors, not the install logs
    --help(-h)                          # Print help
]

# Create a project from a create-* starter kit (`yarn dlx create-<name>`); the words after it
# are the starter's.
@options-first
export extern "yarn create" [
    name: string                  # The starter kit: `vite` runs create-vite, `@scope` runs @scope/create
    ...starter_arguments: string  # Arguments of the starter kit
    --package(-p): yarn-pkg-spec  # The package that provides the starter
    --quiet(-q)                   # Only report critical errors, not the install logs
    --help(-h)                    # Print help
]

# Run node with the hook already set up; the words after the script are its own.
@options-first
export extern "yarn node" [
    --eval(-e): string           # Evaluate this script
    --print(-p): string          # Evaluate this script and print the result
    --require(-r)*: string       # Preload this module
    --inspect[=]: string         # Activate the Node.js inspector
    --inspect-brk[=]: string     # Activate the inspector and break before user code starts
    script?: path                # The script to run (a REPL when left out)
    --help(-h)                   # Print help
    ...script_arguments: string  # Arguments of the script
]

# Create a new package.
export extern "yarn init" [
    initializer?: string   # Optional starter kit name
    --private(-p)          # Make the package private
    --workspace(-w)        # Make the package a workspace root
    --install(-i): string  # Install this yarn version and its dependencies
    --name(-n): string     # Set package `"name"` field
    --yes(-y)              # Accept defaults non-interactively
    -2                     # Initialize with latest Yarn Berry release
    --help(-h)             # Print help
]

# --- yarn: workspaces & constraints ---------------------------------------------------------------

# Run a script of a workspace.
export extern "yarn workspace" [
    workspace: string@yarn-workspaces       # The workspace
    command: string@yarn-workspace-scripts  # A script of the workspace
    ...command_arguments: string            # Arguments of the script
]

# Run a yarn command in a workspace.
export extern "yarn workspace" [
    workspace: string@yarn-workspaces  # The workspace
    ...command: string@(argv-of yarn)  # The yarn command
]

# Manage the workspaces.
export extern "yarn workspaces" [
    --help(-h)  # Print help
]

# Install a single workspace and its dependencies.
export extern "yarn workspaces focus" [
    ...workspaces: string@yarn-workspaces  # The workspaces to focus
    --json                                 # Format the output as an NDJSON stream
    --production                           # Only install regular dependencies, not dev ones
    --all(-A)                              # Install the entire project
    --help(-h)                             # Print help
]

# Run a command in every workspace; the words of the command are its own.
@options-first
export extern "yarn workspaces foreach" [
    --from*: string@yarn-workspaces     # Glob of the workspaces to start from
    --all(-A)                           # Run in every workspace of the project
    --recursive(-R)                     # Follow dependencies instead of the workspaces field
    --worktree(-W)                      # Run in every workspace of the current worktree
    --since[=]: string                  # Only workspaces changed since this ref (default the main branch)
    --verbose(-v)*                      # Prefix each output line with its workspace
    --parallel(-p)                      # Run the commands in parallel
    --interlaced(-i)                    # Print the output as it comes (with --parallel)
    --jobs(-j): yarn-jobs               # Most commands to run at once (with --parallel)
    (
        --topological(-t)               # Wait for the workspaces each depends on (regular)
        | --topological-dev             # Wait for the workspaces each depends on (regular and dev)
    )?
    --include*: string@yarn-workspaces  # Only run in workspaces matching this glob
    --exclude*: string@yarn-workspaces  # Don't run in workspaces matching this glob
    --no-private                        # Skip the private workspaces
    --dry-run(-n)                       # Print the commands without running them
    --help(-h)                          # Print help
    ...command: string@(argv-of yarn)   # The script or yarn command to run
]

# List the workspaces.
export extern "yarn workspaces list" [
    --since[=]: string  # Only workspaces changed since this ref
    --recursive(-R)     # Follow dependencies instead of the workspaces field
    --no-private        # Skip the private workspaces
    --verbose(-v)       # Also print the dependencies between workspaces
    --json              # Format the output as an NDJSON stream
    --help(-h)          # Print help
]

# Check that the project constraints are met.
export extern "yarn constraints" [
    --fix       # Fix the unambiguous issues automatically
    --json      # Format the output as an NDJSON stream
    --help(-h)  # Print help
]

# Query the constraints fact database.
export extern "yarn constraints query" [
    query: string  # The Prolog query
    --json         # Format the output as an NDJSON stream
    --help(-h)     # Print help
]

# Print the source code of the constraints.
export extern "yarn constraints source" [
    --verbose(-v)  # Also print the fact database compiled from the manifests
    --help(-h)     # Print help
]

# --- yarn: config, cache, plugins, set, version & stage ------------------------------------------

# Manage the cache.
export extern "yarn cache" [
    --help(-h)  # Print help
]

# Remove the shared cache files.
export extern "yarn cache clean(clear)" [
    (
        --mirror  # Remove the global cache files instead of the local ones
        | --all   # Remove the global and the local cache files
    )?
    --help(-h)    # Print help
]

# Print the current configuration.
export extern "yarn config" [
    ...names: string@yarn-settings  # Filter output to specific setting names
    --no-defaults                   # Omit settings that still hold their default values
    --json                          # Format the output as an NDJSON stream
    --verbose(-v)                   # Print the description of each setting too
    --why                           # Print why each setting is set as it is
    --help(-h)                      # Print help
]

# Read a configuration setting.
export extern "yarn config get" [
    name: string@yarn-settings  # The setting
    --why                       # Print explanation of why the setting has its value
    --json                      # Format the output as JSON
    --no-redacted               # Don't redact secrets such as tokens
    --help(-h)                  # Print help
]

# Change a configuration setting.
export extern "yarn config set" [
    name: string@yarn-settings  # The setting
    value: string               # The new value
    --json                      # Read the value as JSON
    --home(-H)                  # Update the home configuration instead of the project's
    --help(-h)                  # Print help
]

# Unset a configuration setting.
export extern "yarn config unset" [
    name: string@yarn-settings  # The setting
    --home(-H)                  # Update the home configuration instead of the project's
    --help(-h)                  # Print help
]

# Explain an error code.
export extern "yarn explain" [
    code?: string  # The error code, such as YN0002
    --json         # Format the output as an NDJSON stream
    --help(-h)     # Print help
]

# Explain a set of peer requirements.
export extern "yarn explain peer-requirements" [
    hash?: string@yarn-peer-requirements  # The hash of the peer requirements
    --help(-h)                            # Print help
]

# Manage plugins.
export extern "yarn plugin" [
    --help(-h)  # Print help
]

# Verify that imported plugins match upstream checksums.
export extern "yarn plugin check" [
    --json      # Format output as an NDJSON stream
    --help(-h)  # Print help
]

# Download a plugin.
export extern "yarn plugin import" [
    name: string@yarn-official-plugins  # An official plugin's name, a URL or a path
    --[no-]checksum                     # Verify (or skip verifying) checksum if already imported
    --help(-h)                          # Print help
]

# Build a plugin from sources.
export extern "yarn plugin import from sources" [
    name: string@yarn-official-plugins  # The plugin
    --path: directory                   # Where to clone the repository
    --repository: string                # The repository to clone
    --branch: string                    # The branch to clone
    --no-minify                         # Build a non-minified plugin, for debugging
    --force(-f)                         # Clone the repository again instead of fetching
    --help(-h)                          # Print help
]

# List the official plugins.
export extern "yarn plugin list" [
    --json      # Format the output as an NDJSON stream
    --help(-h)  # Print help
]

# Remove a plugin.
export extern "yarn plugin remove" [
    name: string@yarn-installed-plugins  # The plugin
    --help(-h)                           # Print help
]

# List the active plugins.
export extern "yarn plugin runtime" [
    --json      # Format the output as an NDJSON stream
    --help(-h)  # Print help
]

# Change settings of the project.
export extern "yarn set" [
    --help(-h)  # Print help
]

# Enforce a package resolution.
export extern "yarn set resolution" [
    descriptor: yarn-pkg-spec  # The descriptor to resolve
    resolution: string         # The resolution
    --save(-s)                 # Persist the resolution in the top-level manifest
    --help(-h)                 # Print help
]

# Lock the yarn version the project uses.
export extern "yarn set version" [
    version: string@[stable canary classic berry self latest]  # A release, a version, a URL or a file
    --yarn-path       # Set yarnPath to the downloaded release
    --only-if-needed  # Only lock the version if it isn't locked already
    --help(-h)        # Print help
]

# Build yarn from sources.
export extern "yarn set version from sources" [
    --path: directory     # Where to clone the repository
    --repository: string  # The repository to clone
    --branch: string      # The branch to clone
    --plugin*: string     # Also build this plugin
    --dry-run(-n)         # Show build commands without executing them
    --no-minify           # Build a non-minified bundle, for debugging
    --force(-f)           # Clone the repository again instead of fetching
    --skip-plugins        # Don't update the contrib plugins
    --help(-h)            # Print help
]

# Make a tarball of the active workspace.
export extern "yarn pack" [
    --install-if-needed  # Run yarn install first if the package has build scripts
    --dry-run(-n)        # Print the files without making the archive
    --json               # Format the output as an NDJSON stream
    --out(-o): path      # Where to write the archive
    --help(-h)           # Print help
]

# Add the yarn files to the version control system.
export extern "yarn stage" [
    (
        --commit(-c)   # Commit the staged files
        | --reset(-r)  # Remove every file from the staging area
    )?
    --dry-run(-n)      # Print the commit message and files without staging
    --help(-h)         # Print help
]

# Bump the version of the active workspace.
export extern "yarn version" [
    strategy: string@$yarn_version_strategies  # The bump, or an exact version
    (
        --deferred(-d)                         # Bump the version during the next release cycle
        | --immediate(-i)                      # Bump the version now
    )?
    --all                                      # Apply across all deferred workspaces (immediate mode)
    --recursive(-R)                            # Release transitive dependent workspaces too
    --exact                                    # Use exact version numbers when updating workspace ranges
    --prerelease: string                       # Prerelease pattern (e.g. `rc.%n`)
    --dry-run                                  # Print planned version updates without writing manifests
    --force                                    # Apply even when no version files exist
    --json                                     # Format output as an NDJSON stream
    --help(-h)                                 # Print help
]

# Apply the deferred version bumps at once.
export extern "yarn version apply" [
    --all                    # Apply the changes of every workspace
    --recursive(-R)          # Release the transitive workspaces too
    --exact                  # Write exact workspace versions instead of ranges
    --prerelease[=]: string  # Add a prerelease identifier to the new versions
    --dry-run                # Print the versions without changing anything
    --force                  # Proceed even if constraints or checks report warnings
    --json                   # Format the output as an NDJSON stream
    --help(-h)               # Print help
]

# Check that the relevant packages have been bumped.
export extern "yarn version check" [
    --interactive(-i)  # Choose the bumps interactively
    --help(-h)         # Print help
]

# Generate editor SDK wrappers for Plug'n'Play TypeScript/ESLint/Prettier support.
export extern "yarn sdks" [
    ...integrations: string@[base vim vscode]  # Editor SDKs to generate (`base` + editors)
    --verbose(-v)                              # Verbose SDK generation output
    --help(-h)                                 # Print help
]

# --- yarn npm (registry commands) -----------------------------------------------------------------

# Interact with the npm registry.
export extern "yarn npm" [
    --help(-h)  # Print help
]

# Audit the installed packages for vulnerabilities.
export extern "yarn npm audit" [
    --all(-A)                                             # Audit the dependencies of every workspace
    --recursive(-R)                                       # Audit transitive dependencies too
    --environment: string@[all production development]    # Which dependencies to cover
    --json                                                # Format the output as an NDJSON stream
    --no-deprecations                                     # Don't report deprecated packages
    --severity: string@[info low moderate high critical]  # Lowest severity to show
    --exclude*: string@yarn-deps                          # Exclude specific packages from audit
    --ignore*: string                                     # Ignore specific advisory IDs
    --help(-h)                                            # Print help
]

# Show information about a package from the registry.
export extern "yarn npm info" [
    ...packages: yarn-pkg-spec  # The packages
    --fields(-f): list<string>  # Manifest fields to show
    --json                      # Format the output as an NDJSON stream
    --help(-h)                  # Print help
]

# Store login information for the npm registry.
export extern "yarn npm login" [
    --scope(-s): string  # Log in to the registry of this scope
    --publish            # Log in to the publish registry
    --always-auth        # Set `npmAlwaysAuth: true` for this registry
    --web-login          # Force browser-based web authentication
    --help(-h)           # Print help
]

# Log out of the npm registry.
export extern "yarn npm logout" [
    (
        --scope(-s): string  # Log out of the registry of this scope
        | --publish          # Log out of the publish registry
        | --all(-A)          # Log out of every registry
    )?
    --help(-h)               # Print help
]

# Publish the active workspace to the npm registry.
export extern "yarn npm publish" [
    --access: string@[public restricted]  # Access level of the published package
    --tag: string                         # The dist-tag to attach the package to
    --tolerate-republish                  # Warn and exit when the version is already published
    --otp: string                         # The one-time password
    --provenance                          # Generate SLSA provenance statement
    --dry-run(-n)                         # Simulate publish without uploading tarball
    --staged                              # Stage package release for deferred 2FA approval
    --json                                # Format output as an NDJSON stream
    --help(-h)                            # Print help
]

# Manage staged npm package releases.
export extern "yarn npm stage" [
    --help(-h)  # Print help
]

# Approve and publish a staged npm release.
export extern "yarn npm stage approve" [
    id: string     # The staged release
    --otp: string  # One-time password
    --help(-h)     # Print help
]

# List staged npm releases.
export extern "yarn npm stage list" [
    package?: string@yarn-deps  # Optional package filter
    --json                      # Format output as an NDJSON stream
    --help(-h)                  # Print help
]

# Reject and delete a staged npm release.
export extern "yarn npm stage reject" [
    id: string     # The staged release
    --otp: string  # One-time password
    --help(-h)     # Print help
]

# Manage the dist-tags of a package.
export extern "yarn npm tag" [
    --help(-h)  # Print help
]

# Add a dist-tag to a version of a package.
export extern "yarn npm tag add" [
    package: yarn-pkg-spec  # The package and version (name@version)
    tag: string             # The tag
    --help(-h)              # Print help
]

# List the dist-tags of a package.
export extern "yarn npm tag list" [
    package?: string@yarn-deps  # The package
    --json                      # Format the output as an NDJSON stream
    --help(-h)                  # Print help
]

# Remove a dist-tag from a package.
export extern "yarn npm tag remove" [
    package: string@yarn-deps  # The package
    tag: string                # The tag
    --help(-h)                 # Print help
]

# Print the name of the authenticated user.
export extern "yarn npm whoami" [
    --scope(-s): string  # Use the registry of this scope
    --publish            # Use the publish registry
    --help(-h)           # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
