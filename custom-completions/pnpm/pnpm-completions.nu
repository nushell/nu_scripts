# Completions for pnpm, the fast, disk-space-efficient package manager, written in the completion language.
#
# Scripts, dependencies, workspace packages and binaries come from the project itself:
# ./package.json, pnpm-workspace.yaml, `pnpm list --json` and node_modules/.bin. Nothing here
# reaches the registry.

# The scripts of ./package.json, one row each: `script` and the command it runs as `description`.
@refresh --watch [package.json]
def pnpm-scripts []: nothing -> table<script: string, description: string> {
    try { open package.json | get scripts | transpose script description } catch { [] }
}

# The dependencies declared in ./package.json: `name`, the range asked for and the kind.
@refresh --watch [package.json]
def pnpm-declared []: nothing -> table<name: string, wanted: string, kind: string> {
    try {
        let manifest = open package.json
        [dependencies devDependencies optionalDependencies peerDependencies]
        | each {|kind| $manifest | get -o $kind | default {} | transpose name wanted | insert kind $kind }
        | flatten
    } catch { [] }
}

# The packages installed for this project, as `pnpm list --json --depth=0` reads them (an empty
# table when pnpm is missing or answers no JSON).
@refresh --watch [package.json pnpm-lock.yaml node_modules/.modules.yaml]
def pnpm-installed []: nothing -> table<name: string, installed: string> {
    try {
        let projects = ^pnpm list --json --depth=0 | complete | get stdout | from json
        $projects | get -o 0 | default {}
        | select -o dependencies devDependencies optionalDependencies
        | values | compact | each { transpose name info } | flatten
        | each {|row| {name: $row.name, installed: ($row.info | get -o version | default '')} }
    } catch { [] }
}

# The project's dependencies, declared and installed, with the installed version, the range asked
# for and the kind of dependency.
@refresh --watch [package.json pnpm-lock.yaml node_modules/.modules.yaml]
def pnpm-deps []: nothing -> table<name: string, installed: string, wanted: string, kind: string, description: string> {
    let declared = pnpm-declared
    let installed = pnpm-installed
    $declared | get name | append ($installed | get name) | uniq | each {|name|
        let want = $declared | where name == $name | get -o 0
        let have = $installed | where name == $name | get -o 0 | get -o installed | default ''
        let kind = $want | get -o kind | default 'not in package.json'
        let wanted = $want | get -o wanted | default ''
        let state = if $have == '' { 'not installed' } else { $have }
        {name: $name, installed: $have, wanted: $wanted, kind: $kind, description: ($"($state) · ($kind) ($wanted)" | str trim)}
    }
}

# The versions worth offering after `name@`: the installed one, the range package.json asks for,
# and the `latest` dist-tag.
@refresh --watch [package.json pnpm-lock.yaml node_modules/.modules.yaml]
def pnpm-versions []: nothing -> table<name: string, version: string, description: string> {
    pnpm-deps | each {|dep|
        [
            [version description];
            [$dep.installed 'installed']
            [$dep.wanted $"range in ($dep.kind)"]
            [latest 'dist-tag: the latest release']
        ]
        | where version != ''
        | insert name $dep.name
    }
    | flatten
}

# The packages of the workspace (the `packages` globs of pnpm-workspace.yaml, `!` globs left
# out), each with its folder as the description.
@refresh --watch [pnpm-workspace.yaml]
def pnpm-packages []: nothing -> table<name: string, description: string> {
    try {
        let globs = open pnpm-workspace.yaml | get -o packages | default []
        let excluded = $globs | where {|g| $g starts-with '!' } | each {|g| glob --no-file ($g | str substring 1..) } | flatten
        $globs
        | where {|g| not ($g starts-with '!') }
        | each {|g| glob --no-file $g }
        | flatten
        | where {|dir| $dir not-in $excluded and ($dir | path join package.json | path exists) }
        | each {|dir|
                let folder = $dir | path relative-to $env.PWD
                let name = try { open ($dir | path join package.json) | get name } catch { $folder }
                {name: $name, description: $folder}
            }
    } catch { [] }
}

# The executables of ./node_modules/.bin, for `pnpm exec`.
@refresh --watch [node_modules/.bin]
def pnpm-bins []: nothing -> table<name: string, description: string> {
    try { ls node_modules/.bin | each {|f| {name: ($f.name | path basename), description: 'node_modules/.bin'} } } catch { [] }
}

# Configuration keys known to `pnpm config list --json`, each with its current value.
@refresh 1min --watch [.npmrc]
def pnpm-config []: nothing -> table<key: string, value: string, description: string> {
    try {
        ^pnpm config list --json | complete | get stdout | from json | transpose key value
        | each {|row|
                let value = if ($row.value | describe) =~ '^(list|record|table)' { $row.value | to json --raw } else { $row.value | default '' | into string }
                {key: $row.key, value: $value, description: $"currently ($value)"}
            }
    } catch { [] }
}

# Scripts of package.json, with the command they run (kept for existing configurations).
export def "nu-complete get scripts" [] {
    pnpm-scripts | rename value description
}

# Dependencies of package.json, with their range and kind (kept for existing configurations).
export def "nu-complete get deps" [] {
    pnpm-deps | select name description | rename value description
}

# A workspace selector for --filter: a package (`foo`), with its dependencies (`foo...`, only
# them: `foo^...`) or its dependents (`...foo`, `...^foo`), a folder glob (`{packages/*}`),
# the packages changed since a commit (`[origin/main]`), or `!` before any of these to exclude.
type pnpm-filter = [
    ("!")?
    ("..." ("^")?)?
    (name: string@pnpm-packages.name | "{" text "}" ("[" text "]")? | "[" text "]")
    (("^")? "...")?
]

const pnpm_reporters = [
    [value description];
    [default "The default reporter"]
    [silent "Print nothing"]
    [append-only "Always append output to the end, no cursor movements"]
    [ndjson "The most verbose reporter, in ndjson"]
]

# Fast, disk space efficient package manager.
export extern pnpm [
    script?: string@pnpm-scripts                      # A package.json script (pnpm runs unknown commands as scripts)
    ...script_arguments: string                       # Arguments for the script
    --dir(-C): directory@cwd                          # Run as if pnpm was started in this folder
    --workspace-root(-w)                              # Run on the root of the workspace
    --recursive(-r)                                   # Run the command for each project in the workspace
    --filter(-F)*: pnpm-filter                        # Restrict the command to matching packages
    (
        --reporter: string@$pnpm_reporters            # Output reporter
        | --silent(-s)                                # Only print errors
        | --loglevel: string@[debug info warn error]  # What to log
    )?
    --[no-]color                                      # Colored output
    (
        --stream                                      # Stream output from child processes immediately
        | --aggregate-output                          # Aggregate output from child processes
    )?
]

# Print pnpm's help or version.
export extern pnpm [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print version
    )
]

# Run a package.json script.
@alias [run-script]
export extern "pnpm run" [
    script?: string@pnpm-scripts  # The package.json script to run
    ...script_arguments: string   # Arguments for the script
    --recursive(-r)               # Run the script in every workspace project
    --filter(-F)*: pnpm-filter    # Restrict to matching packages
    --if-present                  # Don't fail when the script is undefined
    (
        --parallel                # Ignore concurrency and topological sorting
        | --sequential            # Run sequentially
    )?
    --stream                      # Stream output immediately, prefixed with the package
    --resume-from: string@pnpm-packages.name # Resume from this project
    --report-summary              # Save execution results to pnpm-exec-summary.json
    --no-bail                     # Don't stop on the first failure
    --help(-h)                    # Print help
]

# Install packages.
export extern "pnpm add" [
    ...package: [name: string@pnpm-deps.name ("@" version: string@pnpm-versions.version)?]  # <pkg>[@<version>|@<tag>]
    --save-exact(-E)            # Install the exact version
    (
        --global(-g)            # Install as a global package
        | --recursive(-r)       # Add to every workspace project
    )?
    --filter(-F)*: pnpm-filter  # Add to matching packages
    --workspace                 # Only add if the package is in the workspace
    (
        --save-dev(-D)          # Save to devDependencies
        | --save-optional(-O)   # Save to optionalDependencies
        | --save-peer           # Save to peerDependencies and devDependencies
        | --save-prod(-P)       # Save to dependencies (default)
    )?
    --save-catalog              # Save to the default catalog
    --ignore-scripts            # Don't run lifecycle scripts
    --help(-h)                  # Print help
]

# Remove packages.
@alias [rm uninstall un]
export extern "pnpm remove" [
    ...package: string@pnpm-deps.name  # The packages to remove
    --recursive(-r)                    # Remove from every workspace project
    --filter(-F)*: pnpm-filter         # Remove from matching packages
    --global(-g)                       # Remove a global package
    (
        --save-dev(-D)                 # Only remove from devDependencies
        | --save-optional(-O)          # Only remove from optionalDependencies
        | --save-prod(-P)              # Only remove from dependencies
    )?
    --help(-h)                         # Print help
]

# Install all dependencies of the project.
@alias [i]
export extern "pnpm install" [
    --[no-]frozen-lockfile                        # Refuse to update the lockfile
    --prefer-frozen-lockfile                      # Skip resolution when the lockfile satisfies package.json
    (
        --lockfile-only                           # Only update pnpm-lock.yaml
        | --fix-lockfile                          # Fix broken lockfile entries
    )?
    (
        --prod(-P)                                # Install only the production dependencies
        | --dev(-D)                               # Install only the development dependencies
    )?
    --no-optional                                 # Skip optionalDependencies
    (
        --offline                                 # Use only packages already in the store
        | --prefer-offline                        # Prefer cached data
    )?
    --ignore-scripts                              # Don't run lifecycle scripts
    --force                                       # Force reinstall
    --recursive(-r)                               # Install in every workspace project
    --filter(-F)*: pnpm-filter                    # Install in matching packages
    --resolution-only                             # Re-run resolution
    --node-linker: string@[isolated hoisted pnp]  # How node_modules is laid out
    --help(-h)                                    # Print help
]

# Update packages to their latest versions within the ranges.
@alias [up upgrade]
export extern "pnpm update" [
    ...package: string@pnpm-deps.name  # The packages to update (all when none)
    --latest(-L)                       # Update to the latest version, ignoring the ranges
    --recursive(-r)                    # Update the dependencies of every workspace project
    --filter(-F)*: pnpm-filter         # Update matching packages
    --global(-g)                       # Update global packages
    --interactive(-i)                  # Pick the packages to update
    --workspace                        # Link workspace packages
    (
        --prod(-P)                     # Only update dependencies
        | --dev(-D)                    # Only update devDependencies
    )?
    --no-optional                      # Don't update optionalDependencies
    --depth: int                       # How deep to update
    --help(-h)                         # Print help
]

# List installed packages.
@alias [ls]
export extern "pnpm list" [
    ...package: string@pnpm-deps.name  # Only show these packages
    --global(-g)                       # List the globally installed packages
    --recursive(-r)                    # List packages of every workspace project
    --filter(-F)*: pnpm-filter         # List matching packages
    --depth: int                       # Limit the depth of the tree
    --long                             # Show extended information
    (
        --json                         # Print the tree as JSON
        | --parseable                  # Output parseable paths
    )?
    (
        --prod(-P)                     # Show only the production dependencies
        | --dev(-D)                    # Show only the development dependencies
    )?
    --help(-h)                         # Print help
]

# Show the packages that depend on a package.
export extern "pnpm why" [
    ...package: string@pnpm-deps.name  # The packages to explain
    --recursive(-r)                    # Look in every workspace project
    --filter(-F)*: pnpm-filter         # Look in matching packages
    (
        --json                         # Output JSON
        | --parseable                  # Output parseable paths
    )?
    --long                             # Show extended information
    (
        --prod(-P)                     # Only production dependencies
        | --dev(-D)                    # Only development dependencies
    )?
    --help(-h)                         # Print help
]

# Check for outdated packages.
export extern "pnpm outdated" [
    ...package: string@pnpm-deps.name         # The packages to check (all when none)
    --recursive(-r)                           # Check every workspace project
    --filter(-F)*: pnpm-filter                # Check matching packages
    --long                                    # Show extended information
    (
        --json                                # Output JSON
        | --format: string@[table list json]  # Output format
    )?
    --compatible                              # Only versions within the ranges
    (
        --prod(-P)                            # Only production dependencies
        | --dev(-D)                           # Only development dependencies
    )?
    --help(-h)                                # Print help
]

# Run a command in the context of the project.
export extern "pnpm exec" [
    command?: string@pnpm-bins.name  # The command to run (from node_modules/.bin)
    ...command_arguments: string     # Its arguments
    --recursive(-r)                  # Run in every workspace project
    --filter(-F)*: pnpm-filter       # Run in matching packages
    --parallel                       # Ignore concurrency and topological sorting
    --shell-mode(-c)                 # Run the command inside a shell
    --help(-h)                       # Print help
]

# Fetch a package from the registry and run its command.
export extern "pnpm dlx" [
    ...command: string  # Package (and arguments) to fetch and run
    --package*: string  # A package to install before running
    --shell-mode(-c)    # Run the command inside a shell
    --help(-h)          # Print help
]

# Create a project from a create-* starter kit.
export extern "pnpm create" [
    name: string     # The starter kit (create-<name>)
    ...starter_arguments: string  # Arguments of the starter kit
    --help(-h)       # Print help
]

# Run the test script.
@alias [t tst]
export extern "pnpm test" [
    ...script_arguments: string  # Arguments for the test script
    --recursive(-r)  # Test every workspace project
    --help(-h)       # Print help
]

# Run the start script.
export extern "pnpm start" [
    ...script_arguments: string  # Arguments for the start script
    --help(-h)       # Print help
]

# Create a package.json file.
export extern "pnpm init" [
    --help(-h)  # Print help
]

# Generate pnpm-lock.yaml from another package manager's lockfile.
export extern "pnpm import" [
    --help(-h)  # Print help
]

# Remove extraneous packages.
export extern "pnpm prune" [
    --prod         # Remove the devDependencies
    --no-optional  # Remove the optionalDependencies
    --help(-h)     # Print help
]

# Rebuild packages.
@alias [rb]
export extern "pnpm rebuild" [
    ...package: string@pnpm-deps.name  # The packages to rebuild (all when none)
    --recursive(-r)                    # Rebuild in every workspace project
    --help(-h)                         # Print help
]

# Link a local package into node_modules.
@alias [ln]
export extern "pnpm link" [
    target?: directory  # The package folder to link
    --global(-g)        # Link from the global store
    --help(-h)          # Print help
]

# Unlink packages linked with pnpm link.
@alias [dislink]
export extern "pnpm unlink" [
    ...package: string@pnpm-deps.name  # The packages to unlink
    --recursive(-r)                    # Unlink in every workspace project
    --help(-h)                         # Print help
]

# Check the installed packages for known security issues.
export extern "pnpm audit" [
    --audit-level: string@[low moderate high critical]  # The lowest severity to report
    --fix                                               # Add overrides that force fixed versions
    --json                                              # Output JSON
    (
        --dev(-D)                                       # Only audit devDependencies
        | --prod(-P)                                    # Only audit dependencies
    )?
    --no-optional                                       # Don't audit optionalDependencies
    --ignore-registry-errors                            # Exit 0 when the registry answers an error
    --help(-h)                                          # Print help
]

# Check the licenses of the installed packages.
export extern "pnpm licenses" [
    --help(-h)  # Print help
]

# List the licenses of the installed packages.
@alias [ls]
export extern "pnpm licenses list" [
    --json           # Output JSON
    --long           # Show more details
    (
        --prod(-P)   # Only production dependencies
        | --dev(-D)  # Only development dependencies
    )?
]

# Create a tarball from a package.
export extern "pnpm pack" [
    --pack-destination: directory  # Directory in which to save the tarball
    --out: path                    # The tarball's path
    --json                         # Output JSON
    --help(-h)                     # Print help
]

# Publish a package to the registry.
export extern "pnpm publish" [
    dir?: path                                     # Directory or tarball to publish
    --tag: string@[latest next beta alpha canary]  # Register the package under this dist-tag
    --access: string@[public restricted]           # The access level of the published package
    --dry-run                                      # Report what would be published without publishing
    --no-git-checks                                # Don't check the git branch and state
    --publish-branch: string                       # The primary branch of the repository
    --otp: string                                  # One-time password
    --recursive(-r)                                # Publish every workspace package
    --filter(-F)*: pnpm-filter                     # Publish matching packages
    --force                                        # Publish even if the version already exists
    --help(-h)                                     # Print help
]

# Print the effective node_modules folder.
export extern "pnpm root" [
    --global(-g)  # The global one
    --help(-h)    # Print help
]

# Print the folder executables are linked into.
export extern "pnpm bin" [
    --global(-g)  # The global one
    --help(-h)    # Print help
]

# Manage the package store.
export extern "pnpm store" [
    --help(-h)  # Print help
]

# Add packages to the store.
export extern "pnpm store add" [
    ...package: string  # <pkg>[@<version>]
]

# Print the path to the active store.
export extern "pnpm store path" []

# Remove unreferenced packages from the store.
export extern "pnpm store prune" [
    --force  # Also remove cached metadata
]

# Check for modified packages in the store.
export extern "pnpm store status" []

# Manage Node.js versions.
export extern "pnpm env" [
    --help(-h)  # Print help
]

# Install and use a Node.js version.
export extern "pnpm env use" [
    version: string@[lts latest rc nightly]  # The version (or a semver, or a codename)
    --global(-g)                             # Make it the global one
]

# List Node.js versions.
@alias [ls]
export extern "pnpm env list" [
    --remote  # Those available to install
]

# Remove a Node.js version.
@alias [rm]
export extern "pnpm env remove" [
    version: string  # The version to remove
    --global(-g)     # From the global ones
]

# Manage the configuration files.
@alias [c]
export extern "pnpm config" [
    --help(-h)  # Print help
]

# Print the value of a configuration key.
export extern "pnpm config get" [
    key: string@pnpm-config.key  # The key to print
    --global(-g)                 # Read the global config
    --json                       # Output JSON
]

# Set a configuration key.
export extern "pnpm config set" [
    key: string@pnpm-config.key          # The key to set
    value?: string@pnpm-config.value     # Its new value
    --global(-g)                         # Write the global config
    --location: string@[global project]  # Which config file to write
]

# Delete a configuration key.
export extern "pnpm config delete" [
    key: string@pnpm-config.key  # The key to delete
    --global(-g)                 # Edit the global config
]

# Show the configuration.
export extern "pnpm config list" [
    --json        # Output JSON
    --global(-g)  # Only the global config
]
