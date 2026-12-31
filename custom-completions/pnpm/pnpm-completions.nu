# Completions for pnpm, the fast, disk-space-efficient package manager, written in the completion language.
#
# Scripts, dependencies, workspace packages, catalogs, binaries and settings come from the project
# itself: ./package.json (or package.json5, package.yaml), pnpm-workspace.yaml, node_modules/.bin,
# `pnpm list --json` and `pnpm config list --json`. Nothing here reaches the registry.

# --- Sources --------------------------------------------------------------------------------------

# The manifest pnpm reads, the first there is of its three names, or none while it can't be parsed.
# Of package.json5, only what is JSON too can be read.
def pnpm-manifest []: nothing -> record {
    try {
        match ([package.json package.json5 package.yaml] | where ($it | path exists) | first) {
            package.yaml => (open --raw package.yaml | from yaml)
            $json => (open --raw $json | from json --strict)
        }
    } catch { {} }
}

# The scripts of the manifest: `script` and the command it runs as `description`.
@refresh --watch [package.json package.json5 package.yaml]
def pnpm-scripts []: nothing -> table<script: string, description: string> {
    try {
        pnpm-manifest | get scripts | transpose script description
        | where ($it.description | describe) == string
    } catch { [] }
}

# The dependencies the manifest declares: `name`, `wanted` (range), and `kind`.
@refresh --watch [package.json package.json5 package.yaml]
def pnpm-declared []: nothing -> table<name: string, wanted: string, kind: string> {
    try {
        let manifest = pnpm-manifest
        [dependencies devDependencies optionalDependencies peerDependencies]
        | each {|kind| $manifest | get -o $kind | default {} | transpose name wanted | insert kind $kind }
        | flatten
    } catch { [] }
}

# Packages installed at depth 0 via `pnpm list --json --depth=0` (empty when pnpm is absent).
@refresh --watch [package.json package.json5 package.yaml pnpm-lock.yaml node_modules/.modules.yaml]
def pnpm-installed []: nothing -> table<name: string, installed: string> {
    let out = try { ^pnpm list --json --depth=0 | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try {
        let projects = $out.stdout | from json
        $projects | get -o 0 | default {}
        | select -o dependencies devDependencies optionalDependencies
        | values | compact | each { transpose name info } | flatten
        | each {|row| {name: $row.name, installed: ($row.info | get -o version | default '')} }
    } catch { [] }
}

# Project dependencies combining ./package.json declarations and installed versions.
@refresh --watch [package.json package.json5 package.yaml pnpm-lock.yaml node_modules/.modules.yaml]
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

# Versions and dist-tags offered after `name@`, narrowed by `name`.
@refresh --watch [package.json package.json5 package.yaml pnpm-lock.yaml node_modules/.modules.yaml]
def pnpm-versions []: nothing -> table<name: string, version: string, description: string> {
    pnpm-deps | each {|dep|
        [
            [version description];
            [$dep.installed 'installed']
            [$dep.wanted $"range in ($dep.kind)"]
            ['workspace:*' 'workspace protocol']
            ['catalog:' 'default workspace catalog']
            [latest 'dist-tag: latest release']
            [next 'dist-tag: next release']
        ]
        | where version != ''
        | insert name $dep.name
    }
    | flatten
}

# Workspace packages from `pnpm-workspace.yaml` (or `./package.json` `workspaces`), excluding `!` globs.
@refresh --watch [pnpm-workspace.yaml package.json]
def pnpm-packages []: nothing -> table<name: string, description: string> {
    try {
        let ws_globs = try { open pnpm-workspace.yaml | get -o packages | default [] } catch { [] }
        let globs = if ($ws_globs | is-not-empty) {
            $ws_globs
        } else {
            let spec = open package.json | get -o workspaces | default []
            if ($spec | describe) =~ '^record' { $spec | get -o packages | default [] } else { $spec }
        }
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

# Named catalogs from `pnpm-workspace.yaml` (`catalogs.<name>`).
@refresh --watch [pnpm-workspace.yaml]
def pnpm-catalogs []: nothing -> table<value: string, description: string> {
    try {
        let cats = open pnpm-workspace.yaml | get -o catalogs | default {}
        $cats | transpose value entries | each {|c| {value: $c.value, description: 'Named workspace catalog'} }
    } catch { [] }
}

# The executables of ./node_modules/.bin, for `pnpm exec`.
@refresh --watch [node_modules/.bin]
def pnpm-bins []: nothing -> table<name: string, description: string> {
    try { %ls node_modules/.bin | each {|f| {name: ($f.name | path basename), description: 'node_modules/.bin'} } } catch { [] }
}

# Top-level fields of the manifest, for `pnpm pkg`.
@refresh --watch [package.json package.json5 package.yaml]
def pnpm-pkg-fields []: nothing -> table<field: string, description: string> {
    try {
        pnpm-manifest | transpose field value
        | each {|row| {field: $row.field, description: ($row.value | to json --raw | str substring 0..60)} }
    } catch { [] }
}

# Configuration keys from `pnpm config list --json`, joined with current values.
@refresh 1min --watch [.npmrc pnpm-workspace.yaml]
def pnpm-config []: nothing -> table<key: string, value: string, description: string> {
    let out = try { ^pnpm config list --json | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try {
        $out.stdout | from json | transpose key value
        | each {|row|
            let value = if ($row.value | describe) =~ '^(list|record|table)' { $row.value | to json --raw } else { $row.value | default '' | into string }
            {key: $row.key, value: $value, description: $"currently ($value)"}
        }
    } catch { [] }
}

# Scripts of package.json (retained for backwards-compatible user configs).
export def "nu-complete get scripts" [] {
    pnpm-scripts | rename value description
}

# Dependencies of package.json (retained for backwards-compatible user configs).
export def "nu-complete get deps" [] {
    pnpm-declared | where kind != peerDependencies | get name | uniq
}

# A workspace selector for `--filter` / `--filter-prod`:
# `[!][...[^]](pkg | {dir})[[since]][[^]...]` or `[!][...][since][...]`.
type pnpm-filter = [
    ("!")?
    ("..." ("^")?)?
    (
        (name: string@pnpm-packages.name | "{" dir: text "}") ("[" since: text "]")?
        | "[" since: text "]"
    )
    (("^")? "...")?
]

# A package specifier: `[@scope/]pkg[@version-or-protocol]`.
type pnpm-pkg-spec = [name: string@pnpm-deps.name ("@" version: string@pnpm-versions.version)?]

# A tree depth: a number or `Infinity`.
type pnpm-depth = int | string@[Infinity]

const pnpm_reporters = {
    default: "The default reporter"
    silent: "Print nothing"
    append-only: "Always append output to the end, no cursor movements"
    ndjson: "The most verbose reporter, in ndjson"
}

const pnpm_bumps = {
    major: "X.0.0"
    minor: "x.Y.0"
    patch: "x.y.Z"
    premajor: "X.0.0-0"
    preminor: "x.Y.0-0"
    prepatch: "x.y.Z-0"
    prerelease: "Next prerelease of current version"
    from-git: "Version from latest git tag"
}

# --- pnpm -----------------------------------------------------------------------------------------

# Print pnpm's help or version.
export extern pnpm [
    (
        --help(-h)       # Print help
        | --version(-v)  # Print pnpm version
    )
]

# Fast, disk space efficient package manager. A word that is no command runs the script of that
# name, and the words after it are the script's.
@options-first
@global [--dir --workspace-root --recursive --filter --filter-prod --reporter --silent --loglevel --color --stream --aggregate-output --use-stderr]
export extern pnpm [
    script?: string@pnpm-scripts                      # A package.json script to run
    ...script_arguments: string                       # Arguments for the script
    --dir(-C): directory@cwd                          # Run as if pnpm was started in this folder
    --workspace-root(-w)                              # Run on the root of the workspace
    --recursive(-r)                                   # Run the command for each project in the workspace
    --filter(-F)*: pnpm-filter                        # Restrict the command to matching packages
    --filter-prod*: pnpm-filter                       # Restrict scope ignoring devDependencies edges
    (
        --reporter: string@$pnpm_reporters            # Output reporter
        | --silent(-s)                                # Only print errors
        | --loglevel: string@[debug info warn error]  # What to log
    )?
    --[no-]color                                      # Colored output
    --use-stderr                                      # Redirect all log output to stderr
    (
        --stream                                      # Stream output from child processes immediately
        | --aggregate-output                          # Aggregate output from child processes
    )?
    --help(-h)                                        # Print help
]

# --- pnpm: dependencies ---------------------------------------------------------------------------

# Install packages.
@example "Download a specific version of a package and add it to the list of dependencies in `package.json`" "pnpm add <module_name>@<version>"
@example "Download a package and add it to the list of dev dependencies in `package.json`" "pnpm add <module_name> -D"
@example "Download a package and install it globally" "pnpm add <module_name> -g"
export extern "pnpm add" [
    ...package: pnpm-pkg-spec                  # <pkg>[@<version>|@<tag>]
    (
        --save-prod(-P)                        # Save to dependencies (default)
        | --save-dev(-D)                       # Save to devDependencies
        | --save-optional(-O)                  # Save to optionalDependencies
        | --save-peer                          # Save to peerDependencies and devDependencies
    )?
    (
        --save-exact(-E)                       # Install the exact version
        | --save-workspace-protocol            # Use workspace: protocol when available
    )?
    --save-catalog                             # Save to the default catalog
    --save-catalog-name: string@pnpm-catalogs  # Save version into a named workspace catalog
    --global(-g)                               # Install as a global package
    --workspace                                # Only add if the package is in the workspace
    --allow-build*: string                     # Allow install scripts for named dependencies
    --config                                   # Save as a configuration dependency
    --ignore-scripts                           # Don't run lifecycle scripts
    (
        --offline                              # Use only packages already in the local store
        | --prefer-offline                     # Skip staleness checks when cached
    )?
    --help(-h)                                 # Print help
]

# Install all dependencies of the project.
export extern "pnpm install(i)" [
    --[no-]frozen-lockfile                        # Refuse to update the lockfile
    --prefer-frozen-lockfile                      # Skip resolution when the lockfile satisfies package.json
    (
        --lockfile-only                           # Only update pnpm-lock.yaml
        | --fix-lockfile                          # Fix broken lockfile entries
        | --merge-git-branch-lockfiles            # Merge git-branch lockfile files
    )?
    (
        --prod(-P)                                # Install only the production dependencies
        | --dev(-D)                               # Install only the development dependencies
    )?
    --[no-]optional                               # Include or skip optionalDependencies
    (
        --offline                                 # Use only packages already in the store
        | --prefer-offline                        # Prefer cached data
    )?
    --ignore-scripts                              # Don't run lifecycle scripts
    --ignore-pnpmfile                             # Ignore `.pnpmfile.cjs` hooks
    --ignore-workspace                            # Ignore workspace context and install standalone
    --force                                       # Force reinstall
    --resolution-only                             # Re-run resolution
    --shamefully-hoist                            # Hoist all dependencies to root node_modules
    --node-linker: string@[isolated hoisted pnp]  # How node_modules is laid out
    --help(-h)                                    # Print help
]

# Clean node_modules and run a frozen-lockfile install.
export extern "pnpm ci(clean-install ic install-clean)" [
    (
        --prod(-P)    # Install production dependencies only
        | --dev(-D)   # Install devDependencies only
    )?
    --no-optional     # Skip optionalDependencies
    --ignore-scripts  # Skip lifecycle scripts
    --offline         # Offline mode
    --help(-h)        # Print help
]

# Run `pnpm install` followed immediately by `pnpm test`.
export extern "pnpm install-test(it)" [
    --no-bail               # Continue running workspace tests after a failure
    --ignore-scripts        # Skip install lifecycle scripts
    --[no-]frozen-lockfile  # Enforce frozen lockfile
    --help(-h)              # Print help
]

# Remove packages.
@example "Uninstall a package and remove it from the list of dependencies in `package.json`" "pnpm rm <module_name>"
export extern "pnpm remove(rm uninstall un uni)" [
    ...package: string@pnpm-deps.name  # The packages to remove
    --global(-g)                       # Remove a global package
    (
        --save-dev(-D)                 # Only remove from devDependencies
        | --save-optional(-O)          # Only remove from optionalDependencies
        | --save-prod(-P)              # Only remove from dependencies
    )?
    --config                           # Remove from configDependencies
    --help(-h)                         # Print help
]

# Update packages to their latest versions within the ranges.
export extern "pnpm update(up upgrade)" [
    ...package: pnpm-pkg-spec  # The packages to update (all when none)
    --latest(-L)               # Update to the latest version, ignoring the ranges
    --global(-g)               # Update global packages
    --interactive(-i)          # Pick the packages to update
    --workspace                # Link workspace packages
    (
        --prod(-P)             # Only update dependencies
        | --dev(-D)            # Only update devDependencies
    )?
    --no-optional              # Don't update optionalDependencies
    --no-save                  # Update lockfile without changing package.json ranges
    --depth: pnpm-depth        # How deep to update
    --help(-h)                 # Print help
]

# List installed packages.
@example "Print a tree of locally installed modules" "pnpm ls"
@example "List top-level globally installed modules" "pnpm ls -g --depth <0>"
export extern "pnpm list(ls)" [
    ...package: pnpm-pkg-spec  # Only show these packages
    --global(-g)               # List the globally installed packages
    --depth: pnpm-depth        # Limit the depth of the tree
    --long                     # Show extended information
    (
        --json                 # Print the tree as JSON
        | --parseable          # Output parseable paths
    )?
    (
        --prod(-P)             # Show only the production dependencies
        | --dev(-D)            # Show only the development dependencies
    )?
    --no-optional              # Exclude optionalDependencies
    --only-projects            # Display only workspace projects in the graph
    --exclude-peers            # Exclude peer dependencies from output
    --help(-h)                 # Print help
]

# List installed packages in long format (`list --long`).
export extern "pnpm ll(la)" [
    ...package: pnpm-pkg-spec
    --global(-g)         # List globally installed packages
    --depth: pnpm-depth  # Maximum display depth
    (
        --json           # Output JSON
        | --parseable    # Output parseable paths
    )?
    (
        --prod(-P)       # Show production dependencies only
        | --dev(-D)      # Show development dependencies only
    )?
    --help(-h)           # Print help
]

# Show the packages that depend on a package.
export extern "pnpm why" [
    ...package: pnpm-pkg-spec  # The packages to explain
    --global(-g)               # Inspect global packages
    --depth: pnpm-depth        # Maximum reverse-tree depth
    (
        --json                 # Output JSON
        | --parseable          # Output parseable paths
    )?
    --long                     # Show extended information
    (
        --prod(-P)             # Only production dependencies
        | --dev(-D)            # Only development dependencies
    )?
    --exclude-peers            # Exclude peer dependencies
    --help(-h)                 # Print help
]

# Check for outdated packages.
@example "Check for outdated dependencies found in every workspace package" "pnpm outdated -r"
@example "Filter outdated packages using a package selector" "pnpm outdated --filter <package_selector>"
@example "List outdated packages globally" "pnpm outdated -g"
@example "Print details of outdated packages" "pnpm outdated --long"
@example "Print outdated dependencies in a specific format" "pnpm outdated --format <format>"
@example "Print only versions that satisfy specifications in `package.json`" "pnpm outdated --compatible"
@example "Check only outdated dev dependencies" "pnpm outdated -D"
export extern "pnpm outdated" [
    ...package: string@pnpm-deps.name         # The packages to check (all when none)
    --global(-g)                              # Check globally installed packages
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
    --no-optional                             # Skip optionalDependencies
    --sort-by: string@[name]                  # Sort outdated entries
    --help(-h)                                # Print help
]

# Deduplicate packages with overlapping versions in pnpm-lock.yaml.
export extern "pnpm dedupe" [
    --check           # Fail with non-zero exit code if deduplication changes are possible
    --lockfile-only   # Update pnpm-lock.yaml without modifying node_modules
    --ignore-scripts  # Skip lifecycle scripts
    --help(-h)        # Print help
]

# Fetch packages from pnpm-lock.yaml into the virtual store without package.json.
export extern "pnpm fetch" [
    (
        --prod(-P)     # Fetch production dependencies only
        | --dev(-D)    # Fetch development dependencies only
    )?
    --ignore-pnpmfile  # Ignore `.pnpmfile.cjs` hooks
    --help(-h)         # Print help
]

# Remove extraneous packages.
export extern "pnpm prune" [
    --prod            # Remove the devDependencies
    --no-optional     # Remove the optionalDependencies
    --ignore-scripts  # Skip lifecycle scripts
    --help(-h)        # Print help
]

# Rebuild packages.
export extern "pnpm rebuild(rb)" [
    ...package: pnpm-pkg-spec  # The packages to rebuild (all when none)
    --pending                  # Only rebuild packages whose build scripts haven't run
    --help(-h)                 # Print help
]

# Safely remove node_modules directories from the project or workspace.
export extern "pnpm clean(purge)" [
    --dry-run   # Show directories that would be removed
    --help(-h)  # Print help
]

# Link a local package into node_modules.
export extern "pnpm link(ln)" [
    target?: path  # The package folder to link
    --global(-g)   # Link from the global store
    --help(-h)     # Print help
]

# Unlink packages linked with pnpm link.
export extern "pnpm unlink(dislink)" [
    ...package: string@pnpm-deps.name  # The packages to unlink
    --help(-h)                         # Print help
]

# Generate pnpm-lock.yaml from another package manager's lockfile.
export extern "pnpm import" [
    --help(-h)  # Print help
]

# Deploy a workspace package into a standalone target directory.
export extern "pnpm deploy" [
    target: directory  # Destination directory for deployed package
    (
        --prod(-P)     # Deploy production dependencies only
        | --dev(-D)    # Deploy devDependencies only
    )?
    --legacy           # Force legacy deploy mode when inject-workspace-packages is off
    --ignore-scripts   # Skip lifecycle scripts
    --help(-h)         # Print help
]

# Unpack a package into a temporary directory for creating a patch.
export extern "pnpm patch" [
    package: pnpm-pkg-spec     # `<pkg>[@<version>]` to patch
    --edit-dir(-d): directory  # Directory in which to extract the package
    --ignore-existing          # Ignore existing patches when extracting
    --help(-h)                 # Print help
]

# Generate a `.patch` file from an edited patch directory and update `patchedDependencies`.
export extern "pnpm patch-commit" [
    patch_dir: directory      # Directory containing the modified package
    --patches-dir: directory  # Custom directory to write `.patch` files into
    --help(-h)                # Print help
]

# Remove existing patch definitions from `patchedDependencies`.
export extern "pnpm patch-remove" [
    ...package: pnpm-pkg-spec  # Patched package keys (`pkg@version`) to remove
    --help(-h)                 # Print help
]

# Interactively approve dependencies allowed to run install scripts.
export extern "pnpm approve-builds" [
    --all         # Automatically approve all pending dependency build scripts
    --global(-g)  # Approve build scripts for globally installed packages
    --help(-h)    # Print help
]

# List dependencies whose build scripts were blocked during installation.
export extern "pnpm ignored-builds" [
    --help(-h)  # Print help
]

# Check for unmet or conflicting peer dependency requirements.
export extern "pnpm peers" [
    --json        # Output JSON
    --global(-g)  # Inspect global packages
    --help(-h)    # Print help
]

# --- pnpm: scripts & execution --------------------------------------------------------------------

# Run a package.json script; the words after it are the script's.
@options-first
export extern "pnpm run(run-script)" [
    script?: string@pnpm-scripts              # The package.json script to run
    ...script_arguments: string               # Arguments for the script
    --if-present                              # Don't fail when the script is undefined
    (
        --parallel                            # Ignore concurrency and topological sorting
        | --sequential                        # Run sequentially
    )?
    --resume-from: string@pnpm-packages.name  # Resume from this project
    --report-summary                          # Save execution results to pnpm-exec-summary.json
    --no-bail                                 # Don't stop on the first failure
    --[no-]reporter-hide-prefix               # Hide or show package name prefix in streamed logs
    --shell-emulator                          # Run the script with pnpm's cross-platform shell emulator
    --help(-h)                                # Print help
]

# Concurrently run a pnpm command across all workspace projects.
export extern "pnpm recursive(multi m)" [
    --help(-h)                         # Print help
    ...command: string@(argv-of pnpm)  # pnpm subcommand and arguments to run recursively
]

# Run a command in the context of the project; the words after it are the command's.
@options-first
export extern "pnpm exec" [
    command?: string@pnpm-bins.name           # The command to run (from node_modules/.bin)
    ...command_arguments: string              # Its arguments
    --parallel                                # Ignore concurrency and topological sorting
    --shell-mode(-c)                          # Run the command inside a shell
    --resume-from: string@pnpm-packages.name  # Resume recursive execution from this package
    --report-summary                          # Save execution summary to pnpm-exec-summary.json
    --no-bail                                 # Continue running across workspaces on failure
    --help(-h)                                # Print help
]

# Fetch a package from the registry and run its command; the words after it are the command's.
@options-first
export extern "pnpm dlx" [
    command: string               # The package (or its binary) to fetch and run
    ...command_arguments: string  # Its arguments
    --package*: pnpm-pkg-spec     # A package to install before running
    --allow-build*: string        # Allow build scripts for named packages while provisioning
    --shell-mode(-c)              # Run the command inside a shell
    --cpu*: string                # Target CPU architecture(s), comma-separated
    --os*: string                 # Target OS name(s), comma-separated
    --libc*: string               # Target libc implementation(s), comma-separated
    --help(-h)                    # Print help
]

# Create a project from a create-* starter kit; the words after it are the starter's.
@options-first
export extern "pnpm create" [
    name: string                  # The starter kit: `vite` runs create-vite, `@scope` runs @scope/create
    ...starter_arguments: string  # Arguments of the starter kit
    --allow-build*: string        # Allow build scripts of these packages
    --help(-h)                    # Print help
]

# Run the test script.
export extern "pnpm test(t tst)" [
    ...script_arguments: string  # Arguments for the test script
    --help(-h)                   # Print help
]

# Run the start script.
export extern "pnpm start" [
    ...script_arguments: string  # Arguments for the start script
    --help(-h)                   # Print help
]

# Run the package's `stop` script.
export extern "pnpm stop" [
    ...script_arguments: string  # Arguments for the stop script
    --help(-h)                   # Print help
]

# Restart a package (`stop`, `restart`, `start`).
export extern "pnpm restart" [
    ...script_arguments: string  # Arguments for the scripts
    --if-present                 # Do not fail if one of the lifecycle scripts is absent
    --help(-h)                   # Print help
]

# Open an installed package's directory in `$EDITOR`.
export extern "pnpm edit" [
    package: string@pnpm-deps.name  # Installed package to open
    --editor: string@command    # Editor program
    --help(-h)                      # Print help
]

# --- pnpm: audit, licenses, sbom, pack & publishing ----------------------------------------------

# Create a package.json file.
export extern "pnpm init" [
    --bare                                 # Omit standard fields for minimal root workspace manifest
    --init-package-manager                 # Pin current pnpm version in `packageManager`
    --init-type: string@[commonjs module]  # Set `"type"` field in package.json
    --help(-h)                             # Print help
]

# Check the installed packages for known security issues.
@example "Automatically fix vulnerabilities" "pnpm audit fix"
@example "Generate a security report in JSON format" "pnpm audit --json o> <path_to_audit-report_json>"
@example "Audit only dev dependencies" "pnpm audit -D"
@example "Audit only production dependencies" "pnpm audit -P"
@example "Exclude optional dependencies from the audit" "pnpm audit --no-optional"
@example "Ignore registry errors during the audit process" "pnpm audit --ignore-registry-errors"
@example "Filter advisories by severity (low, moderate, high, critical)" "pnpm audit --audit-level <severity>"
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
    --ignore*: string                                   # Advisory CVE/GHSA IDs to ignore
    --ignore-unfixable                                  # Ignore vulnerabilities without a published fix
    --help(-h)                                          # Print help
]

# Check the licenses of the installed packages.
export extern "pnpm licenses(licences)" [
    --help(-h)  # Print help
]

# List the licenses of the installed packages.
export extern "pnpm licenses list(ls)" [
    --json           # Output JSON
    --long           # Show more details
    (
        --prod(-P)   # Only production dependencies
        | --dev(-D)  # Only development dependencies
    )?
    --no-optional    # Exclude optionalDependencies
    --help(-h)       # Print help
]

# Generate a Software Bill of Materials (SBOM).
export extern "pnpm sbom" [
    --sbom-format: string@[cyclonedx spdx]     # Output SBOM schema format
    --sbom-type: string@[library application]  # Root component classification
    --prod(-P)                                 # Include production dependencies only
    --no-optional                              # Exclude optionalDependencies
    --lockfile-only                            # Generate from pnpm-lock.yaml only
    --help(-h)                                 # Print help
]

# Create a tarball from a package.
export extern "pnpm pack" [
    --pack-destination: directory  # Directory in which to save the tarball
    --out: path                    # The tarball's path
    --pack-gzip-level: int         # Gzip compression level (0-9)
    --dry-run                      # List archive contents without writing tarball
    --json                         # Output JSON
    --help(-h)                     # Print help
]

# Publish a package to the registry.
export extern "pnpm publish" [
    target?: path                                  # Directory or `.tgz` archive to publish
    --tag: string@[latest next beta alpha canary]  # Register the package under this dist-tag
    --access: string@[public restricted]           # The access level of the published package
    --dry-run                                      # Report what would be published without publishing
    --no-git-checks                                # Don't check the git branch and state
    --publish-branch: string                       # The primary branch of the repository
    --otp: string                                  # One-time password
    --provenance                                   # Generate provenance attestation
    --report-summary                               # Write published packages list to pnpm-publish-summary.json
    --force                                        # Publish even if the version already exists
    --json                                         # Output JSON
    --help(-h)                                     # Print help
]

# Bump package version.
export extern "pnpm version" [
    bump?: string@$pnpm_bumps        # Version or bump keyword
    --preid: string@[alpha beta rc]  # Prerelease identifier
    --[no-]git-tag-version           # Create git commit and tag
    --allow-same-version             # Do not fail if version is unchanged
    --sign-git-tag                   # GPG-sign git tag
    --message(-m): string            # Custom git commit message
    --json                           # Output JSON
    --help(-h)                       # Print help
]

# View registry metadata for a package.
export extern "pnpm view(info show v)" [
    package: pnpm-pkg-spec  # `<pkg>[@<version>]`
    ...field: string        # Package document fields to display
    --json                  # Output JSON
    --help(-h)              # Print help
]

# Search the registry for packages.
export extern "pnpm search(s se find)" [
    ...terms: string  # Search query terms
    --json            # Output JSON
    --long            # Show extended descriptions
    --parseable       # Output tab-separated lines
    --help(-h)        # Print help
]

# Retrieve funding details for installed packages.
export extern "pnpm fund" [
    package?: pnpm-pkg-spec  # Specific package to inspect
    --json                   # Output JSON
    --help(-h)               # Print help
]

# Open package documentation in a web browser.
export extern "pnpm docs(home)" [
    ...package: pnpm-pkg-spec  # Packages whose docs to open
    --browser: string          # Browser to use
    --help(-h)                 # Print help
]

# Open package repository in a web browser.
export extern "pnpm repo" [
    ...package: pnpm-pkg-spec  # Packages whose repo to open
    --browser: string          # Browser to use
    --help(-h)                 # Print help
]

# Open package issue tracker in a web browser.
export extern "pnpm bugs(issues)" [
    ...package: pnpm-pkg-spec  # Packages whose issue tracker to open
    --browser: string          # Browser to use
    --help(-h)                 # Print help
]

# Deprecate a version of a package in the registry.
export extern "pnpm deprecate" [
    package: pnpm-pkg-spec  # `<pkg>[@<version>]`
    message: string         # Deprecation message
    --otp: string           # One-time password
    --help(-h)              # Print help
]

# Remove deprecation from a package version.
export extern "pnpm undeprecate" [
    package: pnpm-pkg-spec  # `<pkg>[@<version>]`
    --otp: string           # One-time password
    --help(-h)              # Print help
]

# Remove a published package or version from the registry.
export extern "pnpm unpublish" [
    package?: pnpm-pkg-spec  # `<pkg>[@<version>]`
    --force(-f)              # Force unpublishing entire package
    --otp: string            # One-time password
    --help(-h)               # Print help
]

# Manage package distribution tags.
export extern "pnpm dist-tag(dist-tags)" [
    --help(-h)  # Print help
]

# Add a distribution tag to a package version.
export extern "pnpm dist-tag add" [
    package: pnpm-pkg-spec  # `<pkg>@<version>`
    tag: string             # Tag name
    --help(-h)              # Print help
]

# Remove a distribution tag from a package.
export extern "pnpm dist-tag rm" [
    package: string@pnpm-deps.name  # Package name
    tag: string                     # Tag name
    --help(-h)                      # Print help
]

# List distribution tags for a package.
export extern "pnpm dist-tag ls" [
    package?: string@pnpm-deps.name  # Package name
    --help(-h)                       # Print help
]

# --- pnpm: store, cache, catalog, runtime, config, pkg & environment ------------------------------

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

# Print the current package prefix directory.
export extern "pnpm prefix" [
    --global(-g)  # Global prefix directory
    --help(-h)    # Print help
]

# Configure shell PATH for global pnpm binaries.
export extern "pnpm setup" [
    --force(-f)  # Overwrite existing shell profile entries
    --help(-h)   # Print help
]

# Update pnpm itself to the latest or specified version.
export extern "pnpm self-update" [
    version?: string  # Target pnpm version or dist-tag
    --help(-h)        # Print help
]

# Run diagnostics on the pnpm installation and environment.
export extern "pnpm doctor" [
    --json      # Output JSON diagnostics
    --help(-h)  # Print help
]

# Generate shell completion script.
export extern "pnpm completion" [
    shell: string@[bash fish pwsh zsh]  # Target shell
    --help(-h)                          # Print help
]

# Display authenticated registry username.
export extern "pnpm whoami" [
    --registry: string  # Registry URL
    --help(-h)          # Print help
]

# Test connectivity to the configured registry.
export extern "pnpm ping" [
    --registry: string  # Registry URL
    --help(-h)          # Print help
]

# Log in to an npm registry.
export extern "pnpm login(adduser)" [
    --registry: string  # Registry URL
    --scope: string     # Scope to associate with registry
    --help(-h)          # Print help
]

# Log out of an npm registry.
export extern "pnpm logout" [
    --registry: string  # Registry URL
    --scope: string     # Scope to log out from
    --help(-h)          # Print help
]

# Manage the package store.
export extern "pnpm store" [
    --help(-h)  # Print help
]

# Add packages to the store.
export extern "pnpm store add" [
    ...package: pnpm-pkg-spec  # <pkg>[@<version>]
    --help(-h)                 # Print help
]

# Print the path to the active store.
export extern "pnpm store path" [
    --help(-h)  # Print help
]

# Remove unreferenced packages from the store.
export extern "pnpm store prune" [
    --force     # Also remove cached metadata
    --help(-h)  # Print help
]

# Check for modified packages in the store.
export extern "pnpm store status" [
    --help(-h)  # Print help
]

# Inspect and manage the registry metadata cache.
export extern "pnpm cache" [
    --help(-h)  # Print help
]

# List cached package metadata entries.
export extern "pnpm cache list" [
    ...packages: string@pnpm-deps.name  # Package names or globs
    --help(-h)                          # Print help
]

# List registries with cached metadata.
export extern "pnpm cache list-registries" [
    --help(-h)  # Print help
]

# Print the metadata cache directory path.
export extern "pnpm cache path" [
    --help(-h)  # Print help
]

# Inspect cached metadata JSON for a package.
export extern "pnpm cache view" [
    package: string@pnpm-deps.name  # Package name to inspect
    --help(-h)                      # Print help
]

# Delete cached metadata for matching packages.
export extern "pnpm cache delete" [
    ...packages: string@pnpm-deps.name  # Package names or globs to delete
    --help(-h)                          # Print help
]

# Prune stale entries from the metadata cache.
export extern "pnpm cache prune" [
    --dry-run   # Report entries that would be removed
    --help(-h)  # Print help
]

# Manage workspace dependency catalogs.
export extern "pnpm catalog" [
    --help(-h)  # Print help
]

# Migrate shared workspace dependencies into `pnpm-workspace.yaml` catalogs.
export extern "pnpm catalog migrate" [
    --help(-h)  # Print help
]

# Manage JavaScript/Node.js runtimes.
export extern "pnpm runtime(rt)" [
    action?: string@[use add list remove ls rm]  # Runtime action
    ...spec: string@[lts latest rc nightly]      # Runtime selector (e.g. node@lts)
    --global(-g)                                 # Apply globally
    --remote                                     # List remote available versions
    --help(-h)                                   # Print help
]

# Manage Node.js versions.
export extern "pnpm env" [
    --help(-h)  # Print help
]

# Install and use a Node.js version.
export extern "pnpm env use" [
    version: string@[lts latest rc nightly]  # The version (or a semver, or a codename)
    --global(-g)                             # Make it the global one
    --help(-h)                               # Print help
]

# Add Node.js version(s) without activating as default.
export extern "pnpm env add" [
    ...version: string@[lts latest rc nightly]  # Node.js versions to install
    --global(-g)                                # Install globally
    --help(-h)                                  # Print help
]

# List Node.js versions.
export extern "pnpm env list(ls)" [
    --remote    # Those available to install
    --help(-h)  # Print help
]

# Remove a Node.js version.
export extern "pnpm env remove(rm remove)" [
    ...version: string  # The version to remove
    --global(-g)        # From the global ones
    --help(-h)          # Print help
]

# Shorthand for `pnpm config get`.
export extern "pnpm get" [
    key: string@pnpm-config.key  # Configuration key
    --global(-g)                 # Read global config
    --json                       # Output JSON
    --help(-h)                   # Print help
]

# Shorthand for `pnpm config set`.
export extern "pnpm set" [
    key: string@pnpm-config.key          # Configuration key (or `key=value`)
    value?: string@pnpm-config.value     # New value
    --global(-g)                         # Write global config
    --location: string@[global project]  # Target config file
    --json                               # Parse value as JSON
    --help(-h)                           # Print help
]

# Manage the configuration files.
export extern "pnpm config(c)" [
    --help(-h)  # Print help
]

# Print the value of a configuration key.
export extern "pnpm config get" [
    key?: string@pnpm-config.key         # The key to print
    --global(-g)                         # Read the global config
    --location: string@[global project]  # Target config file
    --json                               # Output JSON
    --help(-h)                           # Print help
]

# Set a configuration key.
export extern "pnpm config set" [
    key: string@pnpm-config.key          # The key to set
    value?: string@pnpm-config.value     # Its new value
    --global(-g)                         # Write the global config
    --location: string@[global project]  # Which config file to write
    --json                               # Parse value as JSON
    --help(-h)                           # Print help
]

# Delete a configuration key.
export extern "pnpm config delete" [
    key: string@pnpm-config.key          # The key to delete
    --global(-g)                         # Edit the global config
    --location: string@[global project]  # Target config file
    --help(-h)                           # Print help
]

# Show the configuration.
export extern "pnpm config list(ls)" [
    --json                               # Output JSON
    --global(-g)                         # Only the global config
    --location: string@[global project]  # Target config file
    --help(-h)                           # Print help
]

# Read and modify `package.json` fields.
export extern "pnpm pkg" [
    --help(-h)  # Print help
]

# Read field(s) from `package.json`.
export extern "pnpm pkg get" [
    ...field: string@pnpm-pkg-fields  # Dotted property paths to read
    --json                            # Output JSON
    --help(-h)                        # Print help
]

# Set field(s) in `package.json`.
export extern "pnpm pkg set" [
    ...pair: [field: string@pnpm-pkg-fields "=" text]  # `field=value` assignments
    --json                                             # Parse values as JSON
    --force(-f)                                        # Bypass validation
    --help(-h)                                         # Print help
]

# Delete field(s) from `package.json`.
export extern "pnpm pkg delete" [
    ...field: string@pnpm-pkg-fields  # Dotted property paths to delete
    --force(-f)                       # Bypass validation
    --help(-h)                        # Print help
]

# Fix common issues in `package.json`.
export extern "pnpm pkg fix" [
    --help(-h)  # Print help
]

# Add or update a script in `package.json`.
export extern "pnpm set-script(ss)" [
    script: string@pnpm-scripts  # Script name
    command: string              # Shell command for the script
    --help(-h)                   # Print help
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
