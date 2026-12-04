# Completions for yarn 2+ (berry), written in the completion language.
#
# This is for yarn 2 and later, not the classic yarn 1 (see
# https://yarnpkg.com/getting-started/migration). Scripts, dependencies and workspaces come from
# the project (./package.json, `yarn bin --json`, `yarn workspaces list --json`), settings from
# `yarn config --json`, installed plugins from .yarnrc.yml. Package names for `yarn add`/`dlx`
# and the official plugins come from a local cache that `refresh-cache` fills; run it once
# after installing these completions.

# Where `refresh-cache` keeps the package and plugin lists.
def yarn-cache-dir []: nothing -> path {
    $nu.config-path | path dirname | path join yarnCache
}

# Fill the caches of npm package names and official yarn plugins used by the completions.
export def refresh-cache []: nothing -> nothing {
    let dir = yarn-cache-dir
    mkdir $dir
    ^npm install --global all-the-package-names
    ^all-the-package-names | lines | wrap package | to csv | save --force ($dir | path join npmCache.csv)
    ^yarn plugin list --json | lines | each { from json } | to csv | save --force ($dir | path join yarnPluginCache.csv)
}

# NDJSON lines a yarn command prints, as records; empty on any failure.
def --wrapped yarn-ndjson [...args: string]: nothing -> list<any> {
    let out = try { ^yarn ...$args | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try { $out.stdout | lines | where $it != '' | each { from json } } catch { [] }
}

# The scripts of ./package.json, with the command each runs, and the binaries of the
# dependencies.
@refresh --watch [package.json yarn.lock]
def yarn-runnables []: nothing -> table<value: string, description: string> {
    let scripts = try { open package.json | get scripts | transpose value description } catch { [] }
    let binaries = yarn-ndjson bin --json | each {|b| {value: $b.name, description: $'Binary from ($b.source)'} }
    $scripts ++ ($binaries | where value not-in $scripts.value)
}

# The binaries of the dependencies, with the package providing each.
@refresh --watch [package.json yarn.lock]
def yarn-binaries []: nothing -> table<value: string, description: string> {
    yarn-ndjson bin --json | each {|b| {value: $b.name, description: $b.source} }
}

# The dependencies of ./package.json, with their range and kind.
@refresh --watch [package.json]
def yarn-deps []: nothing -> table<value: string, description: string> {
    try {
        let manifest = open package.json
        [dependencies devDependencies peerDependencies optionalDependencies]
        | each {|kind| $manifest | get -o $kind | default {} | transpose value range | each {|d| {value: $d.value, description: $'($d.range) ($kind)'} } }
        | flatten
    } catch { [] }
}

# Package names from the registry, as `refresh-cache` saved them.
@refresh once
def yarn-registry-packages []: nothing -> table<value: string> {
    try { open (yarn-cache-dir | path join npmCache.csv) | select package | rename value } catch { [] }
}

# The official plugins, as `refresh-cache` saved them.
@refresh once
def yarn-official-plugins []: nothing -> table<value: string, description: string> {
    try {
        open (yarn-cache-dir | path join yarnPluginCache.csv)
        | each {|p| {value: $p.name, description: (if ($p.experimental? | default false) == true { 'Experimental plugin' } else { 'Official plugin' })} }
    } catch { [] }
}

# The plugins installed in the project (.yarnrc.yml).
@refresh --watch [.yarnrc.yml]
def yarn-installed-plugins []: nothing -> table<value: string, description: string> {
    try { open .yarnrc.yml | get plugins | each {|p| {value: $p.spec, description: $p.path} } } catch { [] }
}

# The configuration settings, with their descriptions.
@refresh --watch [.yarnrc.yml]
def yarn-settings []: nothing -> table<value: string, description: string> {
    yarn-ndjson config --json | each {|s| {value: $s.key, description: ($s.description? | default '')} }
}

# The hashes of the project's peer requirements, with what each requires.
@refresh --watch [yarn.lock]
def yarn-peer-requirements []: nothing -> table<value: string, description: string> {
    let out = try { ^yarn explain peer-requirements | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    $out.stdout | lines | parse --regex '^(?<who>.+): (?<value>\w+) → (?<what>.*)$' | each {|r| {value: $r.value, description: $'($r.who) → ($r.what)'} }
}

# The workspaces of the project, with their locations.
@refresh --watch [package.json]
def yarn-workspaces []: nothing -> table<value: string, description: string> {
    yarn-ndjson workspaces list --json | each {|w| {value: $w.name, description: $w.location} }
}

# The scripts of the workspace named on the line.
@refresh --watch [package.json]
def yarn-workspace-scripts [--workspace: string]: nothing -> table<value: string, description: string> {
    let found = yarn-ndjson workspaces list --json | where name == $workspace | get 0?
    if $found == null { return [] }
    try { open ($found.location | path join package.json) | get scripts | transpose value description } catch { [] }
}

const yarn_modes = [
    [value description];
    [skip-build "Don't run the build scripts"]
    [update-lockfile "Only update the lockfile, skipping the link step"]
]

const yarn_version_strategies = [
    [value description];
    [major "Bump the major version"]
    [minor "Bump the minor version"]
    [patch "Bump the patch version"]
    [premajor "Bump to a prerelease of the next major version"]
    [preminor "Bump to a prerelease of the next minor version"]
    [prepatch "Bump to a prerelease of the next patch version"]
    [prerelease "Bump the prerelease number"]
    [decline "Don't bump the version"]
]

# Run a package.json script or a binary (`yarn build` is `yarn run build`).
export extern yarn [
    --cwd: directory                # Run the command in this directory
    script?: string@yarn-runnables  # A package.json script or a binary
    ...script_arguments: string     # Arguments for the script
]

# Print help or the version.
export extern yarn [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print the version
    )
]

# Add dependencies to the project.
export extern "yarn add" [
    --json                                      # Format the output as an NDJSON stream
    (
        --exact(-E)                             # Don't use any semver modifier on the resolved range
        | --tilde(-T)                           # Use the ~ semver modifier on the resolved range
        | --caret(-C)                           # Use the ^ semver modifier on the resolved range
    )?
    (
        --dev(-D)                               # Add the packages as dev dependencies
        | --peer(-P)                            # Add the packages as peer dependencies
        | --prefer-dev                          # Add or upgrade the packages as dev dependencies
    )?
    --optional(-O)                              # Add or upgrade the packages as optional dependencies
    --interactive(-i)                           # Reuse the package from other workspaces of the project
    --cached                                    # Reuse the highest version already used in the project
    --mode: string@$yarn_modes                  # Change what artifacts installs generate
    ...packages: string@yarn-registry-packages  # Packages to add
]

# Print the path to a binary script.
export extern "yarn bin" [
    --json                         # Format the output as an NDJSON stream
    --verbose(-v)                  # Print the binary name and the locator of its package
    binary?: string@yarn-binaries  # The binary
]

# Manage the cache.
export extern "yarn cache" []

# Remove the shared cache files.
export extern "yarn cache clean" [
    (
        --mirror  # Remove the global cache files instead of the local ones
        | --all   # Remove the global and the local cache files
    )?
]

# Print the current configuration.
export extern "yarn config" [
    --verbose(-v)  # Print the description of each setting too
    --json         # Format the output as an NDJSON stream
    --why          # Print why each setting is set as it is
]

# Read a configuration setting.
export extern "yarn config get" [
    --json                      # Format the output as JSON
    --no-redacted               # Don't redact secrets such as tokens
    name: string@yarn-settings  # The setting
]

# Change a configuration setting.
export extern "yarn config set" [
    --json                      # Read the value as JSON
    --home(-H)                  # Update the home configuration instead of the project's
    name: string@yarn-settings  # The setting
    value: string@none          # The new value
]

# Unset a configuration setting.
export extern "yarn config unset" [
    --home(-H)                  # Update the home configuration instead of the project's
    name: string@yarn-settings  # The setting
]

# Check that the project constraints are met.
export extern "yarn constraints" [
    --fix   # Fix the unambiguous issues automatically
    --json  # Format the output as an NDJSON stream
]

# Query the constraints fact database.
export extern "yarn constraints query" [
    --json              # Format the output as an NDJSON stream
    query: string@none  # The Prolog query
]

# Print the source code of the constraints.
export extern "yarn constraints source" [
    --verbose(-v)  # Also print the fact database compiled from the manifests
]

# Deduplicate dependencies with overlapping ranges.
export extern "yarn dedupe" [
    --strategy(-s): string@[highest]  # How to deduplicate
    --check(-c)                       # Exit with 1 when duplicates are found, changing nothing
    --json                            # Format the output as an NDJSON stream
    --mode: string@$yarn_modes        # Change what artifacts installs generate
    ...patterns: string@yarn-deps     # Packages to deduplicate (all by default)
]

# Run a package in a temporary environment.
export extern "yarn dlx" [
    --package(-p)*: string@yarn-registry-packages  # Install this package before running the command
    --quiet(-q)                                    # Only report critical errors, not the install logs
    command: string@yarn-registry-packages         # The package binary to run
    ...command_arguments: string                   # Arguments for the command
]

# Run a shell script.
export extern "yarn exec" [
    ...command: string@command  # The command to run
]

# Explain an error code.
export extern "yarn explain" [
    --json              # Format the output as an NDJSON stream
    code?: string@none  # The error code, such as YN0002
]

# Explain a set of peer requirements.
export extern "yarn explain peer-requirements" [
    hash?: string@yarn-peer-requirements  # The hash of the peer requirements
]

# Show information about packages.
export extern "yarn info" [
    --all(-A)                                         # Print the versions of a package from the whole project
    --recursive(-R)                                   # Print every package, transitive dependencies too
    --extra(-X)*: string@[cache dependents manifest]  # Extra data from plugins
    --cache                                           # Print the cache entry of each package (path, size, checksum)
    --dependents                                      # Print the dependents of each package
    --manifest                                        # Print data from the package archive (license, homepage …)
    --name-only                                       # Only print the names of the packages
    --virtuals                                        # Print each instance of the virtual packages
    --json                                            # Format the output as an NDJSON stream
    ...packages: string@yarn-deps                     # Packages to show
]

# Create a new package.
export extern "yarn init" [
    --private(-p)               # Make the package private
    --workspace(-w)             # Make the package a workspace root
    --install(-i): string@none  # Install this yarn version and its dependencies
]

# Install the project dependencies.
export extern "yarn install" [
    --json                      # Format the output as an NDJSON stream
    --immutable                 # Fail if the lockfile would be modified
    --immutable-cache           # Fail if the cache folder would be modified
    --check-cache               # Refetch the packages and check their checksums
    --inline-builds             # Print the output of the dependencies' build steps
    --mode: string@$yarn_modes  # Change what artifacts installs generate
]

# Connect the local project to another one.
export extern "yarn link" [
    --all(-A)                   # Link every workspace of the target project
    --private(-p)               # Also link the private workspaces of the target project
    --relative(-r)              # Link with relative paths instead of absolute ones
    ...destinations: directory  # The projects to link
]

# Run node with the hook already set up.
export extern "yarn node" [
    --eval(-e): string@none      # Evaluate this script
    --print(-p): string@none     # Evaluate this script and print the result
    --require(-r)*: string@none  # Preload this module
    --inspect                    # Activate the Node.js inspector
    --inspect-brk                # Activate the inspector and break before user code starts
    script?: path                # The script to run (a REPL when left out)
    ...script_arguments: string  # Arguments of the script
]

# Interact with the npm registry.
export extern "yarn npm" []

# Audit the installed packages for vulnerabilities.
export extern "yarn npm audit" [
    (
        --all(-A)                                         # Audit the dependencies of every workspace
        | --recursive(-R)                                 # Audit transitive dependencies too
    )?
    --environment: string@[all production development]    # Which dependencies to cover
    --json                                                # Format the output as an NDJSON stream
    --severity: string@[info low moderate high critical]  # Lowest severity to show
    --no-deprecations                                     # Don't report deprecated packages
]

# Show information about a package from the registry.
export extern "yarn npm info" [
    --json                                      # Format the output as an NDJSON stream
    --fields(-f): list<string@none>             # Manifest fields to show
    ...packages: string@yarn-registry-packages  # The packages
]

# Store login information for the npm registry.
export extern "yarn npm login" [
    --scope(-s): string@none  # Log in to the registry of this scope
    --publish                 # Log in to the publish registry
]

# Log out of the npm registry.
export extern "yarn npm logout" [
    (
        --scope(-s): string@none  # Log out of the registry of this scope
        | --publish               # Log out of the publish registry
        | --all(-A)               # Log out of every registry
    )?
]

# Publish the active workspace to the npm registry.
export extern "yarn npm publish" [
    --access: string@[public restricted]  # Access level of the published package
    --tag: string@none                    # The dist-tag to attach the package to
    --tolerate-republish                  # Warn and exit when the version is already published
    --otp: string@none                    # The one-time password
]

# Manage the dist-tags of a package.
export extern "yarn npm tag" []

# Add a dist-tag to a version of a package.
export extern "yarn npm tag add" [
    package: string@yarn-deps  # The package and version (name@version)
    tag: string@none           # The tag
]

# List the dist-tags of a package.
export extern "yarn npm tag list" [
    --json                      # Format the output as an NDJSON stream
    package?: string@yarn-deps  # The package
]

# Remove a dist-tag from a package.
export extern "yarn npm tag remove" [
    package: string@yarn-deps  # The package
    tag: string@none           # The tag
]

# Print the name of the authenticated user.
export extern "yarn npm whoami" [
    --scope(-s): string@none  # Use the registry of this scope
    --publish                 # Use the publish registry
]

# Make a tarball of the active workspace.
export extern "yarn pack" [
    --install-if-needed  # Run yarn install first if the package has build scripts
    --dry-run(-n)        # Print the files without making the archive
    --json               # Format the output as an NDJSON stream
    --out(-o): path      # Where to write the archive
]

# Prepare a package for patching.
export extern "yarn patch" [
    --json                     # Format the output as an NDJSON stream
    package: string@yarn-deps  # The package to patch
]

# Make a patch from a directory.
export extern "yarn patch-commit" [
    --save(-s)              # Add the patch to the resolutions
    patchFolder: directory  # The directory holding the patched package
]

# Manage plugins.
export extern "yarn plugin" []

# Download a plugin.
export extern "yarn plugin import" [
    name: string@yarn-official-plugins  # An official plugin's name, a URL or a path
]

# Build a plugin from sources.
export extern "yarn plugin import from sources" [
    --path: directory                   # Where to clone the repository
    --repository: string@none           # The repository to clone
    --branch: string@none               # The branch to clone
    --no-minify                         # Build a non-minified plugin, for debugging
    --force(-f)                         # Clone the repository again instead of fetching
    name: string@yarn-official-plugins  # The plugin
]

# List the official plugins.
export extern "yarn plugin list" [
    --json  # Format the output as an NDJSON stream
]

# Remove a plugin.
export extern "yarn plugin remove" [
    name: string@yarn-installed-plugins  # The plugin
]

# List the active plugins.
export extern "yarn plugin runtime" [
    --json  # Format the output as an NDJSON stream
]

# Rebuild the project's native packages.
export extern "yarn rebuild" [
    ...packages: string@yarn-deps  # Packages to rebuild (all by default)
]

# Remove dependencies from the project.
export extern "yarn remove" [
    --all(-A)                      # Remove from every workspace of the project
    --mode: string@$yarn_modes     # Change what artifacts installs generate
    ...packages: string@yarn-deps  # Packages to remove
]

# Run a package.json script or a binary.
export extern "yarn run" [
    --inspect                      # Pass --inspect to node
    --inspect-brk                  # Pass --inspect-brk to node
    --top-level(-T)                # Look in the root workspace instead of the current one
    --binaries-only(-B)            # Ignore the scripts and only look for binaries
    script: string@yarn-runnables  # The script or binary
    ...script_arguments: string    # Arguments for the script
]

# Open the search interface.
export extern "yarn search" []

# Change settings of the project.
export extern "yarn set" []

# Enforce a package resolution.
export extern "yarn set resolution" [
    --save(-s)                    # Persist the resolution in the top-level manifest
    descriptor: string@yarn-deps  # The descriptor to resolve
    resolution: string@none       # The resolution
]

# Lock the yarn version the project uses.
export extern "yarn set version" [
    --only-if-needed                              # Only lock the version if it isn't locked already
    --yarn-path                                   # Set yarnPath to the downloaded release
    version: string@[stable canary classic self]  # A release, a version, a URL or a file
]

# Build yarn from sources.
export extern "yarn set version from sources" [
    --path: directory          # Where to clone the repository
    --repository: string@none  # The repository to clone
    --branch: string@none      # The branch to clone
    --plugin*: string@none     # Also build this plugin
    --no-minify                # Build a non-minified bundle, for debugging
    --force(-f)                # Clone the repository again instead of fetching
    --skip-plugins             # Don't update the contrib plugins
]

# Add the yarn files to the version control system.
export extern "yarn stage" [
    (
        --commit(-c)   # Commit the staged files
        | --reset(-r)  # Remove every file from the staging area
    )?
    --dry-run(-n)      # Print the commit message and files without staging
]

# Disconnect the local project from another one.
export extern "yarn unlink" [
    --all(-A)                              # Unlink every workspace of the target project
    ...leadingArguments: string@yarn-deps  # The packages or projects to unlink
]

# Unpack packages on disk.
export extern "yarn unplug" [
    --all(-A)                      # Unplug direct dependencies from the whole project
    --recursive(-R)                # Unplug transitive dependencies too
    --json                         # Format the output as an NDJSON stream
    ...patterns: string@yarn-deps  # The packages
]

# Upgrade dependencies across the project.
export extern "yarn up" [
    --interactive(-i)              # Offer choices depending on the upgrade paths found
    (
        --exact(-E)                # Don't use any semver modifier on the resolved range
        | --tilde(-T)              # Use the ~ semver modifier on the resolved range
        | --caret(-C)              # Use the ^ semver modifier on the resolved range
    )?
    --recursive(-R)                # Resolve every resolution of the packages again
    --mode: string@$yarn_modes     # Change what artifacts installs generate
    ...packages: string@yarn-deps  # Packages to upgrade
]

# Open the upgrade interface.
export extern "yarn upgrade-interactive" []

# Bump the version of the active workspace.
export extern "yarn version" [
    (
        --deferred(-d)                         # Bump the version during the next release cycle
        | --immediate(-i)                      # Bump the version now
    )?
    strategy: string@$yarn_version_strategies  # The bump, or an exact version
]

# Apply the deferred version bumps at once.
export extern "yarn version apply" [
    --all                         # Apply the changes of every workspace
    --dry-run                     # Print the versions without changing anything
    --prerelease[=]: string@none  # Add a prerelease identifier to the new versions
    --recursive(-R)               # Release the transitive workspaces too
    --json                        # Format the output as an NDJSON stream
]

# Check that the relevant packages have been bumped.
export extern "yarn version check" [
    --interactive(-i)  # Choose the bumps interactively
]

# Print why a package is needed.
export extern "yarn why" [
    --recursive(-R)            # List every path to the dependency, per workspace
    --json                     # Format the output as an NDJSON stream
    --peers                    # Also print the peer dependencies of that name
    package: string@yarn-deps  # The package
]

# Run a command in a workspace.
export extern "yarn workspace" [
    workspace: string@yarn-workspaces       # The workspace
    command: string@yarn-workspace-scripts  # A script of the workspace, or a yarn command
    ...command_arguments: string            # Arguments of the command
]

# Manage the workspaces.
export extern "yarn workspaces" []

# Install a single workspace and its dependencies.
export extern "yarn workspaces focus" [
    --json                                 # Format the output as an NDJSON stream
    --production                           # Only install regular dependencies, not dev ones
    --all(-A)                              # Install the entire project
    ...workspaces: string@yarn-workspaces  # The workspaces to focus
]

# Run a command in every workspace.
export extern "yarn workspaces foreach" [
    (
        --all(-A)                       # Run in every workspace of the project
        | --recursive(-R)               # Follow dependencies instead of the workspaces field
        | --since[=]: string@none       # Only workspaces changed since this ref (default the main branch)
    )?
    --from*: string@yarn-workspaces     # Glob of the workspaces to start from
    --worktree(-W)                      # Run in every workspace of the current worktree
    --verbose(-v)                       # Prefix each output line with its workspace
    --parallel(-p)                      # Run the commands in parallel
    --interlaced(-i)                    # Print the output as it comes (with --parallel)
    --jobs(-j): string@[unlimited]      # Most commands to run at once (with --parallel)
    (
        --topological(-t)               # Wait for the workspaces each depends on (regular)
        | --topological-dev             # Wait for the workspaces each depends on (regular and dev)
    )?
    --include*: string@yarn-workspaces  # Only run in workspaces matching this glob
    --exclude*: string@yarn-workspaces  # Don't run in workspaces matching this glob
    --no-private                        # Skip the private workspaces
    --dry-run(-n)                       # Print the commands without running them
    command: string@yarn-runnables      # The script or yarn command to run
    ...command_arguments: string        # Arguments of the command
]

# List the workspaces.
export extern "yarn workspaces list" [
    --since[=]: string@none  # Only workspaces changed since this ref
    --recursive(-R)          # Follow dependencies instead of the workspaces field
    --no-private             # Skip the private workspaces
    --verbose(-v)            # Also print the dependencies between workspaces
    --json                   # Format the output as an NDJSON stream
]
