# Completions for npm, the Node.js package manager, written in the completion language.
#
# Scripts, dependencies, workspaces, binaries and configuration keys come from the project
# itself: ./package.json, its lockfile and ./node_modules, and `npm config list --json`. Nothing
# here reaches the registry.

# --- Sources --------------------------------------------------------------------------------------

# The package.json npm runs scripts from: the nearest one, looked for no further up than the first
# directory that has a node_modules.
def npm-manifest []: nothing -> path {
    mut dir = $env.PWD
    while not ($dir | path join package.json | path exists) and not ($dir | path join node_modules | path exists) {
        let parent = $dir | path dirname
        if $parent == $dir { break }
        $dir = $parent
    }
    $dir | path join package.json
}

# The scripts of the nearest package.json, one row each: `name` and `command`.
@refresh --watch [package.json]
export def npm-scripts []: nothing -> table<name: string, command: string> {
    try {
        open --raw (npm-manifest) | from json --strict | get scripts | transpose name command
        | where ($it.command | describe) == string
    } catch { [] }
}

# The dependencies of ./package.json: `name`, `version` (range), and `kind`.
@refresh --watch [package.json]
export def npm-dependencies []: nothing -> table<name: string, version: string, kind: string> {
    try {
        let manifest = open package.json
        [dependencies devDependencies peerDependencies optionalDependencies]
        | each {|kind| $manifest | get -o $kind | default {} | transpose name version | insert kind $kind }
        | flatten
    } catch { [] }
}

# The scripts `npm run` offers, with each script's command as description.
@refresh --watch [package.json]
def npm-script-list []: nothing -> table<script: string, description: string> {
    npm-scripts | rename script description
}

# Packages installed at depth 0 of ./node_modules (read directly from lockfiles / node_modules manifests).
@refresh --watch [package.json package-lock.json node_modules/.package-lock.json]
def npm-installed []: nothing -> table<name: string, installed: string> {
    let lock_file = if ('node_modules/.package-lock.json' | path exists) {
        'node_modules/.package-lock.json'
    } else if ('package-lock.json' | path exists) {
        'package-lock.json'
    } else {
        ''
    }
    if $lock_file != '' {
        let from_lock = try {
            open $lock_file | get -o packages | default {}
            | transpose key info
            | where {|row| ($row.key starts-with 'node_modules/') and not (($row.key | str substring 13..) | str contains 'node_modules/') }
            | each {|row| {name: ($row.key | str substring 13..), installed: ($row.info | get -o version | default '')} }
            | where installed != ''
        } catch { [] }
        if ($from_lock | is-not-empty) { return $from_lock }
    }
    try {
        npm-dependencies | get name | uniq | each {|name|
            let pkg_json = ('node_modules' | path join $name | path join 'package.json')
            if ($pkg_json | path exists) {
                {name: $name, installed: (try { open $pkg_json | get -o version | default '' } catch { '' })}
            } else {
                null
            }
        } | compact
    } catch { [] }
}

# Project dependencies combining ./package.json declarations and installed versions.
@refresh --watch [package.json package-lock.json node_modules/.package-lock.json]
def npm-deps []: nothing -> table<name: string, installed: string, wanted: string, kind: string, description: string> {
    let declared = npm-dependencies
    let installed = npm-installed
    $declared | get name | append ($installed | get name) | uniq | each {|name|
        let want = $declared | where name == $name | get -o 0
        let have = $installed | where name == $name | get -o 0 | get -o installed | default ''
        let kind = $want | get -o kind | default 'not in package.json'
        let wanted = $want | get -o version | default ''
        let state = if $have == '' { 'not installed' } else { $have }
        {name: $name, installed: $have, wanted: $wanted, kind: $kind, description: ($"($state) · ($kind) ($wanted)" | str trim)}
    }
}

# Versions and dist-tags offered after `name@`, joined on `name`.
@refresh --watch [package.json package-lock.json node_modules/.package-lock.json]
def npm-versions []: nothing -> table<name: string, version: string, description: string> {
    let base = (
        npm-deps | each {|dep|
            [
                [version description];
                [$dep.installed 'installed']
                [$dep.wanted $"range in ($dep.kind)"]
                [latest 'dist-tag: latest release']
                [next 'dist-tag: next release']
                [canary 'dist-tag: canary build']
            ]
            | where version != ''
            | insert name $dep.name
        }
        | flatten
    )
    $base
}

# Workspaces declared in ./package.json (`workspaces` array or `{packages: [...]}`).
@refresh --watch [package.json]
def npm-workspaces []: nothing -> table<name: string, description: string> {
    try {
        let spec = open package.json | get -o workspaces | default []
        let globs = if ($spec | describe) =~ '^record' { $spec | get -o packages | default [] } else { $spec }
        $globs
        | each {|pattern| glob --no-file $pattern }
        | flatten
        | each {|dir|
            let folder = $dir | path relative-to $env.PWD
            let name = try { open ($dir | path join package.json) | get name } catch { $folder }
            {name: $name, description: $folder}
        }
    } catch { [] }
}

# The executables of ./node_modules/.bin, for `npm exec`.
@refresh --watch [node_modules/.bin]
def npm-bins []: nothing -> table<name: string, description: string> {
    try { %ls node_modules/.bin | each {|f| {name: ($f.name | path basename), description: 'node_modules/.bin'} } } catch { [] }
}

# Top-level fields of ./package.json with a compact preview of each value.
@refresh --watch [package.json]
def npm-pkg-fields []: nothing -> table<field: string, description: string> {
    try {
        open package.json | transpose field value
        | each {|row| {field: $row.field, description: ($row.value | to json --raw | str substring 0..60)} }
    } catch { [] }
}

# Configuration keys from `npm config list --json`, joined with their current values.
@refresh 1min --watch [.npmrc]
def npm-config []: nothing -> table<key: string, value: string, description: string> {
    let out = try { ^npm config list --json | complete } catch { return [] }
    if $out.exit_code != 0 { return [] }
    try {
        $out.stdout | from json | transpose key value
        | each {|row|
            let value = if ($row.value | describe) =~ '^(list|record|table)' { $row.value | to json --raw } else { $row.value | default '' | into string }
            {key: $row.key, value: $value, description: $"currently ($value)"}
        }
    } catch { [] }
}

const npm_loglevels = {
    silent: "Print nothing"
    error: "Errors only"
    warn: "Warnings and errors (default)"
    notice: "Notices, warnings and errors"
    http: "Also HTTP requests"
    info: "Informational messages"
    verbose: "Verbose output"
    silly: "Everything"
}

const npm_include_types = {
    prod: "dependencies"
    dev: "devDependencies"
    optional: "optionalDependencies"
    peer: "peerDependencies"
}

const npm_omit_types = {
    dev: "devDependencies"
    optional: "optionalDependencies"
    peer: "peerDependencies"
}

const npm_bumps = {
    major: "X.0.0"
    minor: "x.Y.0"
    patch: "x.y.Z"
    premajor: "X.0.0-0"
    preminor: "x.Y.0-0"
    prepatch: "x.y.Z-0"
    prerelease: "Next prerelease of the current version"
    from-git: "The latest git tag"
}

const npm_help_terms = {
    access: "Set access level on published packages"
    approve-scripts: "Approve install scripts for specific dependencies"
    audit: "Run a security audit"
    bugs: "Report bugs for a package in a web browser"
    cache: "Manipulate the package cache"
    ci: "Clean install a project"
    completion: "Tab completion for npm"
    config: "Manage the npm configuration files"
    dedupe: "Reduce duplication in the package tree"
    deny-scripts: "Deny install scripts for specific dependencies"
    deprecate: "Deprecate a version of a package"
    diff: "The registry diff command"
    dist-tag: "Modify package distribution tags"
    docs: "Open documentation for a package"
    doctor: "Check the health of your npm environment"
    edit: "Edit an installed package"
    exec: "Run a command from a local or remote package"
    explain: "Explain installed packages"
    explore: "Browse an installed package"
    find-dupes: "Find duplication in the package tree"
    fund: "Retrieve funding information"
    init: "Create a package.json file"
    install: "Install a package"
    install-ci-test: "Install with a clean slate and run tests"
    install-scripts: "Manage install-script approvals"
    install-test: "Install package(s) and run tests"
    link: "Symlink a package folder"
    login: "Log in to a registry user account"
    logout: "Log out of the registry"
    ls: "List installed packages"
    org: "Manage organizations"
    outdated: "Check for outdated packages"
    owner: "Manage package owners"
    pack: "Create a tarball from a package"
    ping: "Ping npm registry"
    pkg: "Manage package.json"
    prefix: "Display prefix"
    profile: "Change settings on your registry profile"
    prune: "Remove extraneous packages"
    publish: "Publish a package"
    query: "Retrieve a filtered list of packages"
    rebuild: "Rebuild a package"
    repo: "Open package repository page in the browser"
    restart: "Restart a package"
    root: "Display npm root"
    run: "Run arbitrary package scripts"
    sbom: "Generate a Software Bill of Materials (SBOM)"
    search: "Search for packages"
    shrinkwrap: "Lock down dependency versions for publication"
    stage: "Stage packages for publishing"
    star: "Mark your favorite packages"
    stars: "View packages marked as favorites"
    start: "Start a package"
    stop: "Stop a package"
    team: "Manage organization teams and memberships"
    test: "Test a package"
    token: "Manage authentication tokens"
    trust: "Manage OIDC trusted publishing"
    undeprecate: "Undeprecate a version of a package"
    unstar: "Remove an item from your favorite packages"
    uninstall: "Remove a package"
    unpublish: "Remove a package from the registry"
    update: "Update packages"
    version: "Bump a package version"
    view: "View registry info"
    whoami: "Display npm username"
    npmrc: "The npm config files"
    package-json: "Specifics of npm's package.json handling"
    scripts: "How npm handles the scripts field"
    workspaces: "Working with workspaces"
    folders: "Folder structures used by npm"
}

# A package specifier: `[@scope/]pkg[@version-or-tag]`.
type npm-pkg-spec = [name: string@npm-deps.name ("@" version: string@npm-versions.version)?]

# A config `key=value` assignment, joining `value` to `key`'s current setting.
type npm-config-pair = [key: string@npm-config.key ("=" value: string@npm-config.value)?]

# Shared Arborist tree-mutation options (`install`, `ci`, `dedupe`, `update`, `link`).
type npm-arborist-flags = (
    --omit*: string@$npm_omit_types               # Dependency types to omit from node_modules
    --include*: string@$npm_include_types         # Dependency types to include
    --install-strategy: string@[hoisted nested shallow linked]  # Node_modules layout strategy
    --legacy-bundling                             # Install in nested npm v2 style
    --global-style                                # Only hoist direct dependencies to top-level
    (
        --legacy-peer-deps                        # Ignore peerDependencies entirely
        | --strict-peer-deps                      # Fail on conflicting peerDependencies
    )?
    (
        --prefer-offline                          # Prefer cached data over network checks
        | --prefer-online                         # Force staleness checks on cached metadata
        | --offline                               # Use offline cache only
    )?
    --ignore-scripts                              # Do not run lifecycle or install scripts
    --foreground-scripts                          # Run build scripts in the foreground
    --allow-directory: string@[all none root]     # Policy for directory dependencies
    --allow-file: string@[all none root]          # Policy for file: dependencies
    --allow-git: string@[all none root]           # Policy for git dependencies
    --allow-remote: string@[all none root]        # Policy for remote tarball URLs
    --allow-scripts*: list<string@npm-deps.name>  # Packages allowed to run install scripts
    --strict-allow-scripts                        # Enforce explicit install-script approvals
    --dangerously-allow-all-scripts               # Allow all dependency install scripts
    --dry-run                                     # Report changes without modifying disk
    --force(-f)                                   # Override safety and cache checks
    --[no-]audit                                  # Submit an audit report
    --[no-]fund                                   # Show the funding notice
    --[no-]bin-links                              # Create symlinks for package executables
)

# Options of the trusted publishers (`npm trust github`, `gitlab`, `circleci`)
type npm-trust-flags = (
    --allow-publish        # Allow publishing
    --allow-stage-publish  # Allow staged publishing
    --json                 # Output JSON
    --yes(-y)              # Don't ask for confirmation
    --help(-h)             # Print usage
)

# Shared config location options (`npm config` / `get` / `set`).
type npm-config-location-flags = (
    --global(-g)                                  # Use the global configuration
    --location(-L): string@[global user project]  # Which configuration file to target
    --help(-h)                                    # Print usage
)

# --- npm ------------------------------------------------------------------------------------------

# Print npm's usage or version.
@prefix
@example "List all active hooks" "npm hook ls"
@example "Add a new hook for a package" "npm hook add <package_name> <event> <target_url>"
@example "Remove a specific hook by its ID" "npm hook rm <hook_id>"
@example "Update a hook with new information" "npm hook update <hook_id> <target_url>"
export extern npm [
    (
        --help(-h)       # Print usage
        | --version(-v)  # Print npm's version
    )
]

# The Node.js package manager.
@prefix
@global [--loglevel --silent --prefix --workspace --workspaces --include-workspace-root --registry --userconfig --color --otp]
export extern npm [
    (
        --loglevel: string@$npm_loglevels             # How much to log
        | --silent(-s)                                # Log nothing (--loglevel silent)
    )?
    --prefix(-C): directory@cwd                       # Run as if npm was started in this folder
    (
        --workspace(-w)*: string@npm-workspaces.name  # Run the command in this workspace
        | --workspaces                                # Run the command in every workspace
    )?
    --include-workspace-root                          # Include the workspace root with --workspaces
    --registry: string                                # The base URL of the npm registry
    --userconfig: path                                # The user-level configuration file
    --color: string@[always "true" "false"]           # Use colors in output
    --otp: string                                     # Two-factor authentication one-time password
    --help(-h)                                        # Print usage
]

# --- npm: dependencies ----------------------------------------------------------------------------

# Install a package.
@example "Download a specific version of a package and add it to the list of dependencies in `package.json`" "npm i <package_name>@<version>"
@example "Download the latest version of a package and add it to the list of dev dependencies in `package.json`" "npm i <package_name> -D"
@example "Download the latest version of a package and install it globally (set install location with `npm config set prefix`)" "npm i <package_name> -g"
@example "Install a package in the current directory" "npm install <package>"
@example "Install a package, and save it in the `dependencies` section of `package.json`" "npm install --save <package>"
@example "Install a package, and save it in the `devDependencies` section of `package.json`" "npm install --save-dev <package>"
@example "Update `npm` (will override the one shipped with Node.js)" "npm install -g npm"
@example "Install all dependencies packages for specific folder" "npm install --prefix <folder>"
@example "Install all dev dependencies packages" "npm install --save-dev"
@example "Install all dev dependencies for a specific folder" "npm install --save-dev --prefix <folder>"
@example "Install a specified package" "npm install <package_name>"
@example "Install a specified dev package" "npm install <package_name> --save-dev"
@example "Install globally a specified package" "npm install <package_name> -g"
@example "Install for a specific folder" "npm install <package_name> --prefix <folder>"
@example "Install a specified dev package for a specific folder" "npm install <package_name> --save-dev --prefix <folder>"
export extern "npm install(i add in ins inst insta instal isnt isnta isntal isntall)" [
    ...package: npm-pkg-spec            # <pkg>[@<version>|@<tag>], a folder, tarball or git url
    (
        --save(-S)                      # Save to dependencies (default)
        | --no-save                     # Don't save to package.json
        | --save-prod(-P)               # Save to dependencies
        | --save-dev(-D)                # Save to devDependencies
        | --save-optional(-O)           # Save to optionalDependencies
        | --save-peer                   # Save to peerDependencies
    )?
    --save-exact(-E)                    # Save an exact version
    --save-bundle(-B)                   # Also save to bundleDependencies
    --global(-g)                        # Install globally
    --prefer-dedupe                     # Prefer deduplicating packages over newer versions
    (
        --no-package-lock               # Ignore package-lock.json
        | --package-lock-only           # Only update package-lock.json
        | --package-lock                # Write package-lock.json
    )?
    --install-links                     # Pack and install file: dependencies instead of linking them
    --before: string                    # Only install versions published before this date
    --min-release-age: int              # Only versions at least this many days old
    --min-release-age-exclude*: string  # Packages exempt from --min-release-age
    --cpu: string                       # Override the CPU architecture of native modules
    --os: string                        # Override the OS of native modules
    --libc: string                      # Override the libc of native modules
    ...npm-arborist-flags
    --help(-h)                          # Print usage
]

# Clean install a project.
@example "Install project dependencies but skip the specified dependency type" "npm ci --omit <dev_optional_peer>"
@example "Install project dependencies without running any pre-/post-scripts defined in `package.json`" "npm ci --ignore-scripts"
export extern "npm ci(clean-install ic install-clean isntall-clean)" [
    ...npm-arborist-flags
    --help(-h)  # Print usage
]

# Clean install a project and run tests.
@example "Install dependencies and run tests" "npm cit"
@example "Display detailed logs during installation and testing" "npm cit --verbose"
export extern "npm install-ci-test(cit clean-install-test sit)" [
    ...npm-arborist-flags
    --help(-h)  # Print usage
]

# Install package(s) and immediately run tests.
@example "Install all dependencies and then run tests" "npm it"
@example "Install a specific package and then run tests" "npm it <package_name>"
@example "Install a package and save it as a dependency before running tests" "npm it <package_name> -S"
@example "Install dependencies globally and then run tests" "npm it -g"
export extern "npm install-test(it)" [
    ...package: npm-pkg-spec
    --save-dev(-D)    # Save to devDependencies
    --save-exact(-E)  # Save exact version
    ...npm-arborist-flags
    --help(-h)        # Print usage
]

# Remove a package.
@example "Unlink a package from the current project" "npm r <package_name>"
@example "Remove a package globally" "npm r <package_name> -g"
@example "Remove multiple packages at once" "npm r <package_name1> <package_name2>"
@example "Uninstall a package" "npm uninstall <package>"
export extern "npm uninstall(unlink remove rm r un)" [
    ...package: string@npm-deps.name  # The packages to remove
    (
        --save(-S)                    # Remove from package.json (default)
        | --save-dev(-D)              # Remove from devDependencies
        | --save-optional(-O)         # Remove from optionalDependencies
        | --no-save                   # Don't touch package.json
    )?
    --global(-g)                      # Remove a globally installed package
    --help(-h)                        # Print usage
]

# Update packages.
@example "Update a specific package in the current project" "npm up <package>"
@example "Update a package globally" "npm up <package> -g"
@example "Update multiple packages at once" "npm up <package1> <package2>"
export extern "npm update(u up upgrade udpate)" [
    ...package: string@npm-deps.name    # The packages to update (all when none)
    --global(-g)                        # Update globally installed packages
    --[no-]save                         # Save the new versions to package.json
    --[no-]package-lock                 # Update package-lock.json
    --before: string                    # Only consider versions published before this date
    --min-release-age: int              # Only versions at least this many days old
    --min-release-age-exclude*: string  # Packages exempt from --min-release-age
    ...npm-arborist-flags
    --help(-h)                          # Print usage
]

# Check for outdated packages.
@example "Find packages that are outdated regardless of the current project" "npm outdated -a"
export extern "npm outdated" [
    ...package: string@npm-deps.name    # The packages to check (all when none)
    --all(-a)                           # Show all outdated or installed packages
    (
        --json                          # Output JSON
        | --parseable(-p)               # Output parseable results
    )?
    --long(-l)                          # Show extended information
    --global(-g)                        # Check globally installed packages
    --before: string                    # Only consider versions published before this date
    --min-release-age: int              # Only versions at least this many days old
    --min-release-age-exclude*: string  # Packages exempt from --min-release-age
    --help(-h)                          # Print usage
]

# List installed packages.
@example "Print all installed packages including peer dependencies" "npm ls -a"
@example "Print all globally installed packages" "npm ls -g"
@example "Print dependencies with extended information" "npm ls -l"
@example "Print dependencies in parseable format" "npm ls -p"
@example "Print dependencies in JSON format" "npm ls --json"
@example "List all top-level globally installed packages" "npm ls -g --depth <0>"
export extern "npm ls(list)" [
    ...package: npm-pkg-spec               # Only show the paths to these packages
    (
        --all(-a)                          # List the whole dependency tree
        | --depth: int                     # Limit the depth of the tree
    )?
    (
        --json                             # Output JSON
        | --parseable(-p)                  # Output parseable results
    )?
    --long(-l)                             # Show extended information
    --global(-g)                           # List the globally installed packages
    --omit*: string@$npm_omit_types        # Dependency types to omit
    --include*: string@$npm_include_types  # Dependency types to include
    --link                                 # Only list linked dependencies
    --package-lock-only                    # Read package-lock.json instead of node_modules
    --[no-]unicode                         # Use Unicode tree-drawing characters
    --help(-h)                             # Print usage
]

# List installed packages with extended details (`ls --long`).
export extern "npm ll(la)" [
    ...package: npm-pkg-spec
    --all(-a)                              # Show full dependency tree
    --depth: int                           # Maximum tree depth
    (
        --json                             # Output JSON
        | --parseable(-p)                  # Output parseable paths
    )?
    --global(-g)                           # List globally installed packages
    --omit*: string@$npm_omit_types        # Dependency types to omit
    --include*: string@$npm_include_types  # Dependency types to include
    --link                                 # Show only symlinked dependencies
    --package-lock-only                    # Read from package-lock.json only
    --[no-]unicode                         # Use Unicode tree characters
    --help(-h)                             # Print usage
]

# Reduce duplication in the package tree.
@example "Deduplicate packages in `node_modules`" "npm ddp"
@example "Follow `package-lock.json` or `npm-shrinkwrap.json` during deduplication" "npm ddp --lock"
@example "Run deduplication in strict mode" "npm ddp --strict"
@example "Skip optional/peer dependencies during deduplication" "npm ddp --omit <optional_peer>"
@example "Enable detailed logging for troubleshooting" "npm ddp --loglevel verbose"
@example "Limit deduplication to a specific package" "npm ddp <package_name>"
export extern "npm dedupe(ddp)" [
    --[no-]package-lock  # Write package-lock.json
    ...npm-arborist-flags
    --help(-h)           # Print usage
]

# Find duplication in the package tree without modifying it (`dedupe --dry-run`).
@example "Include `devDependencies` in duplicate detection" "npm find-dupes --include dev"
@example "List all duplicate instances of a specific package in `node_modules`" "npm find-dupes <package_name>"
@example "Exclude optional dependencies from duplicate detection" "npm find-dupes --omit optional"
@example "Set the logging level for output" "npm find-dupes --loglevel <silent_error_warn_info_verbose>"
@example "Output duplicate information in JSON format" "npm find-dupes --json"
@example "Limit duplicate search to specific scopes" "npm find-dupes --scope <scope1_scope2>"
@example "Exclude specific scopes from duplicate detection" "npm find-dupes --omit-scope <scope1_scope2>"
export extern "npm find-dupes" [
    ...npm-arborist-flags
    --help(-h)  # Print usage
]

# Lock down dependency versions for publication.
@example "Run in production mode (excludes devDependencies)" "npm shrinkwrap --production"
@example "Force recreate the shrinkwrap file even if it already exists" "npm shrinkwrap --force"
export extern "npm shrinkwrap" [
    --help(-h)  # Print usage
]

# Remove extraneous packages.
@example "Remove extraneous packages and devDependencies (useful for production builds)" "npm prune --production"
@example "Simulate pruning, showing what would be removed without making any changes" "npm prune --dry-run"
@example "Output the changes as JSON" "npm prune --json"
@example "Remove specific packages by name" "npm prune <package_name>"
export extern "npm prune" [
    ...package: string@npm-deps.name       # The packages to prune
    --omit*: string@$npm_omit_types        # Dependency types to remove
    --include*: string@$npm_include_types  # Dependency types to retain
    --foreground-scripts                   # Run scripts in foreground
    --ignore-scripts                       # Skip lifecycle scripts
    --dry-run                              # Report what would be removed
    --json                                 # Output JSON
    --help(-h)                             # Print usage
]

# Rebuild a package.
@example "Rebuild a specific package" "npm rb <package>"
@example "Rebuild all installed packages" "npm rb"
@example "Rebuild with verbose output" "npm rb --verbose"
@example "Rebuild a package in a specific directory" "npm rb --prefix <path_to_directory> <package>"
@example "Rebuild without using the npm cache" "npm rb --no-cache"
@example "Rebuild in global mode" "npm rb -g"
export extern "npm rebuild(rb)" [
    ...package: npm-pkg-spec                      # The packages to rebuild (all when none)
    --global(-g)                                  # Rebuild globally installed packages
    --[no-]bin-links                              # Recreate executable links
    --foreground-scripts                          # Run build scripts in foreground
    --ignore-scripts                              # Skip build scripts
    --allow-scripts*: list<string@npm-deps.name>  # Packages allowed to run install scripts
    --strict-allow-scripts                        # Enforce explicit install-script approvals
    --dangerously-allow-all-scripts               # Allow all dependency install scripts
    --help(-h)                                    # Print usage
]

# Symlink a package folder.
@example "Symlink the current package globally" "npm ln"
@example "Link a globally linked package into another project's `node_modules`" "npm ln <package_name>"
export extern "npm link(ln)" [
    ...package: path  # Package folders, or globally linked package names
    --save(-S)        # Save the link to package.json
    --save-exact(-E)  # Save exact version
    --global(-g)      # Link into the global folder
    ...npm-arborist-flags
    --help(-h)        # Print usage
]

# Explain installed packages.
@example "Explain why a specific package is installed" "npm why <package_name>"
@example "Show explanation in JSON format" "npm why <package_name> --json"
@example "Include peer dependencies in the explanation" "npm why <package_name> --include peer"
@example "Limit explanation depth to 2 levels deep" "npm why <package_name> --depth 2"
export extern "npm explain(why)" [
    ...package: npm-pkg-spec  # The packages to explain
    --json                    # Output JSON
    --help(-h)                # Print usage
]

# Query installed dependencies using a CSS-like dependency selector.
@example "Print direct dependencies" "npm query ':root > *'"
@example "Print all direct production/development dependencies" "npm query ':root > .<prod_dev>'"
@example "Print dependencies with a specific name" "npm query '#<package>'"
@example "Print dependencies with a specific name and within a semantic versioning range" "npm query '#<package>@<semantic_version>'"
@example "Print dependencies which have no dependencies" "npm query ':empty'"
@example "Find all dependencies with postinstall scripts and uninstall them" r#'npm query ":attr(scripts, [postinstall])" | jq 'map(.name) | join("\n")' -r | xargs -I _ npm uninstall _'#
@example "Find all Git dependencies and print which application requires them" r#'npm query ":type(git)" | jq 'map(.name)' | xargs -I _ npm why _'#
export extern "npm query" [
    selector: string                    # CSS-like selector (e.g. ':root > .prod')
    --global(-g)                        # Query global packages
    --package-lock-only                 # Query package-lock.json without node_modules
    --[no-]expect-results               # Exit non-zero if query matches 0 (or >0) packages
    --before: string                    # Filter by publication date
    --min-release-age: int              # Only versions at least this many days old
    --min-release-age-exclude*: string  # Packages exempt from --min-release-age
    --help(-h)                          # Print usage
]

# Approve install scripts for specific dependencies.
export extern "npm approve-scripts" [
    ...package: string@npm-deps.name  # Dependencies whose install scripts to approve
    --help(-h)                        # Print usage
]

# Deny install scripts for specific dependencies.
export extern "npm deny-scripts" [
    ...package: string@npm-deps.name  # Dependencies whose install scripts to deny
    --help(-h)                        # Print usage
]

# Manage install-script approvals for dependencies.
export extern "npm install-scripts" [
    action?: string@[approve deny list]  # Subcommand action
    ...package: string@npm-deps.name     # Dependencies to approve or deny
    --all(-a)                            # Apply to all dependencies with scripts
    --allow-scripts-pin                  # Pin approvals to exact package versions
    --dry-run                            # Show changes without saving
    --json                               # Output JSON
    --help(-h)                           # Print usage
]

# --- npm: scripts & execution ---------------------------------------------------------------------

# Run arbitrary package scripts.
@example "Run a script" "npm run <script_name>"
@example "Pass arguments to a script" "npm run <script_name> -- <argument> <--option>"
@example "Run a script" "npm run <script>"
@example "Run a script for a specific folder" "npm run <script> --prefix <folder>"
export extern "npm run(run-script rum urn)" [
    script?: string@npm-script-list  # The package.json script to run
    ...script_arguments: string      # Arguments passed to the script (after `--`)
    --if-present                     # Don't fail when the script is missing
    --ignore-scripts                 # Don't run pre/post scripts
    --foreground-scripts             # Run build scripts in the foreground
    --script-shell: path             # The shell to run scripts with
    --help(-h)                       # Print usage
]

# Test a package.
export extern "npm test(tst t)" [
    ...script_arguments: string  # Arguments passed to the test script
    --ignore-scripts             # Don't run pre/post scripts
    --script-shell: path         # The shell to run scripts with
    --help(-h)                   # Print usage
]

# Start a package.
export extern "npm start" [
    ...script_arguments: string  # Arguments passed to the start script
    --ignore-scripts             # Don't run pre/post scripts
    --script-shell: path         # The shell to run scripts with
    --help(-h)                   # Print usage
]

# Stop a package.
export extern "npm stop" [
    ...script_arguments: string  # Arguments passed to the stop script
    --ignore-scripts             # Don't run pre/post scripts
    --script-shell: path         # The shell to run scripts with
    --help(-h)                   # Print usage
]

# Restart a package.
export extern "npm restart" [
    ...script_arguments: string  # Arguments passed to the restart script
    --ignore-scripts             # Don't run pre/post scripts
    --script-shell: path         # The shell to run scripts with
    --help(-h)                   # Print usage
]

# Run a command from a local or remote npm package.
@example "Execute the command from a local or remote `npm` package" "npm x <command> <argument1> <argument2>"
@example "Specify the package explicitly (useful if multiple commands with the same name exist)" "npm x --package <package> <command>"
@example "Run a command if it exists in the current path or in `node_modules/.bin`" "npm x --no-install <command> <argument1> <argument2>"
@example "Execute a specific command, suppressing any output from `npm` itself" "npm x --quiet <command> <argument1> <argument2>"
@example "Display help" "npm x --help"
export extern "npm exec(x)" [
    command?: string@npm-bins.name                # The command to run (from node_modules/.bin, or a package)
    ...command_arguments: string                  # Its arguments
    --package*: npm-pkg-spec                      # A package to install before running
    --call(-c): string                            # A script string to run
    (
        --yes(-y)                                 # Install missing packages without prompting
        | --no                                    # Refuse to install missing packages
    )?
    --allow-scripts*: list<string@npm-deps.name>  # Packages allowed to run install scripts
    --strict-allow-scripts                        # Enforce explicit install-script approvals
    --dangerously-allow-all-scripts               # Allow all dependency install scripts
    --help(-h)                                    # Print usage
]

# Open an installed package in `$EDITOR` and rebuild on exit.
@example "Edit a locally installed package in the default editor" "npm edit <package_name>"
export extern "npm edit" [
    package: string@npm-deps.name  # Installed package (or pkg/subpkg) to edit
    --editor: string@command   # Editor executable to launch
    --help(-h)                     # Print usage
]

# Spawn an interactive shell or command inside an installed package's directory.
@example "Browse an installed package" "npm explore <package_name>"
@example "Browse a package and run a command inside it" "npm explore <package_name> -- <command>"
export extern "npm explore" [
    package: string@npm-deps.name  # Installed package to explore
    --shell: path                  # Shell executable to run
    --help(-h)                     # Print usage
    --
    ...command: string@command     # Command to run inside the package folder
]

# --- npm: project, audit, sbom & publishing -------------------------------------------------------

# Create a package.json file.
@example "Create a scoped package during initialization" "npm init --scope <organization> -y"
@example "Initialize a new package with default values" "npm init -y"
@example "Initialize a new package using a specific initializer" "npm init <create-react-app> <my-app>"
export extern "npm init(create innit)" [
    initializer?: string                   # The create-<initializer> package to use (e.g. vite)
    --yes(-y)                              # Answer yes to every question
    --force(-f)                            # Override safety checks
    --scope: string                        # Scope for the new package
    --init-author-name: string             # Default author name
    --init-author-url: string              # Default author URL
    --init-license: string                 # Default license (e.g. MIT, ISC)
    --init-type: string@[commonjs module]  # Default module type
    --init-version: string                 # Default initial semver version
    --init-private                         # Set `"private": true` in package.json
    --[no-]workspaces-update               # Run install after creating a workspace package
    --help(-h)                             # Print usage
    --
    ...initializer_args: string            # Arguments forwarded to create-<initializer>
]

# Run a security audit.
@example "Output audit results in JSON format" "npm audit --json"
@example "Configure the audit to only fail on vulnerabilities above a specified severity" "npm audit --audit-level <info_low_moderate_high_critical>"
export extern "npm audit" [
    --json                                 # Output JSON
    --audit-level: string@[info low moderate high critical none]  # The lowest severity that fails the audit
    --omit*: string@$npm_omit_types        # Dependency types to omit
    --include*: string@$npm_include_types  # Dependency types to include
    --dry-run                              # Report what would be fixed
    --force(-f)                            # Allow breaking fixes
    --[no-]package-lock                    # Write package-lock.json
    --package-lock-only                    # Only use package-lock.json
    --foreground-scripts                   # Run scripts in foreground
    --ignore-scripts                       # Skip lifecycle scripts
    --include-attestations                 # Include provenance attestations
    --help(-h)                             # Print usage
]

# Fix the vulnerabilities an audit finds.
@example "Force an automatic fix to dependencies with vulnerabilities" "npm audit fix -f"
@example "Update the lock file without modifying the `node_modules` directory" "npm audit fix --package-lock-only"
@example "Simulate the fix process without making any changes" "npm audit fix --dry-run"
export extern "npm audit fix" [
    --force(-f)                      # Allow breaking fixes
    --dry-run                        # Report what would be fixed
    --package-lock-only              # Only update package-lock.json
    --omit*: string@$npm_omit_types  # Dependency types to exclude
    --foreground-scripts             # Run scripts in foreground
    --ignore-scripts                 # Skip lifecycle scripts
    --json                           # Output JSON
    --help(-h)                       # Print usage
]

# Verify the registry signatures of the installed packages.
export extern "npm audit signatures" [
    --json                  # Output JSON
    --include-attestations  # Verify provenance attestations too
    --help(-h)              # Print usage
]

# Generate a Software Bill of Materials (SBOM) in CycloneDX or SPDX format.
@example "Exclude both `dev` and `optional` dependencies" "npm sbom --omit dev --omit optional"
@example "Generate an SBOM based only on the `package-lock.json`" "npm sbom --package-lock-only"
export extern "npm sbom" [
    --sbom-format: string@[cyclonedx spdx]               # Output SBOM schema format
    --sbom-type: string@[library application framework]  # Root component type
    --omit*: string@$npm_omit_types                      # Dependency types to omit
    --package-lock-only                                  # Generate from lockfile without node_modules
    --help(-h)                                           # Print usage
]

# Diff two package versions, directories, or git state.
@example "Compare two specific package versions" "npm diff --diff <package_name>@<version1> --diff <package_name>@<version2>"
@example "Compare current local package with a specific version" "npm diff --diff <package_name>@<version>"
@example "Compare a package in the current directory with the registry version" "npm diff --diff <package_name>"
@example "Show only filenames that differ" "npm diff --diff-name-only --diff <package_name>@<version1> --diff <package_name>@<version2>"
@example "Compare specific files or directories only" "npm diff <path_to_file_or_directory> --diff <package_name>@<version1> --diff <package_name>@<version2>"
@example "Ignore whitespace when comparing" "npm diff --diff-ignore-all-space --diff <package_name>@<version1> --diff <package_name>@<version2>"
export extern "npm diff" [
    ...paths: path             # Optional file path filters within packages
    --diff*: npm-pkg-spec      # Package spec(s) or versions to compare (up to two)
    --diff-name-only           # Print only modified file names
    --diff-unified: int        # Context lines around diff hunks (default: 3)
    --diff-ignore-all-space    # Ignore all whitespace differences
    --diff-no-prefix           # Omit a/ and b/ path prefixes
    --diff-src-prefix: string  # Custom source path prefix
    --diff-dst-prefix: string  # Custom destination path prefix
    --diff-text                # Treat all files as text
    --global(-g)               # Compare against globally installed package
    --tag: string              # Default dist-tag to compare against (default: latest)
    --help(-h)                 # Print usage
]

# Publish a package.
@example "Publish a package from a specific directory" "npm publish <path_to_package_directory>"
@example "Publish a scoped package with public access" "npm publish --access public"
@example "Publish a scoped package with restricted (private) access" "npm publish --access restricted"
@example "Publish a package to a custom registry" "npm publish --registry <https_registry_npmjs_org>"
@example "Simulate what would be published without uploading" "npm publish --dry-run"
@example "Publish a package with a specific distribution tag (e.g., beta)" "npm publish --tag <beta>"
@example "Publish with a one-time password for 2FA-enabled accounts" "npm publish --otp <one_time_password>"
export extern "npm publish" [
    package?: path                                 # Folder or tarball to publish
    --tag: string@[latest next beta alpha canary]  # Register the package under this dist-tag
    --access: string@[public restricted private]   # The access level of the published package
    --dry-run                                      # Report what would be published without publishing
    --provenance                                   # Link the package to its build with provenance
    --provenance-file: path                        # Path to pre-generated provenance bundle
    --help(-h)                                     # Print usage
]

# Remove a published package or version from the registry.
@example "Unpublish a specific package version" "npm unpublish <package_name>@<version>"
@example "Unpublish the entire package" "npm unpublish <package_name> -f"
@example "Unpublish a package that is scoped" "npm unpublish @<scope>/<package_name>"
@example "Specify a timeout period before unpublishing" "npm unpublish <package_name> --timeout <time_in_milliseconds>"
@example "Simulate what would be unpublished without actually doing it" "npm unpublish <package_name> --dry-run"
export extern "npm unpublish" [
    package?: npm-pkg-spec  # `<pkg>[@<version>]` to unpublish
    --force(-f)             # Required to unpublish an entire package
    --dry-run               # Simulate unpublish without modifying registry
    --help(-h)              # Print usage
]

# Deprecate a version range of a published package.
@example "Deprecate a specific version of a package" 'npm deprecate <package_name>@<version> "<deprecation_message>"'
@example "Deprecate a range of versions of a package" 'npm deprecate <package_name>@"<<version_range>" "<deprecation_message>"'
@example "Un-deprecate a specific version of a package" 'npm deprecate <package_name>@<version> ""'
export extern "npm deprecate" [
    package: npm-pkg-spec  # `<pkg>[@<version-range>]` to deprecate
    message: string        # Deprecation warning message
    --dry-run              # Simulate deprecation without modifying registry
    --help(-h)             # Print usage
]

# Remove deprecation warning from a version range of a published package.
export extern "npm undeprecate" [
    package: npm-pkg-spec  # `<pkg>[@<version-range>]` to undeprecate
    --dry-run              # Simulate undeprecation
    --help(-h)             # Print usage
]

# Create a tarball from a package.
@example "Create a tarball from a specific package folder" "npm pack <path_to_package_directory>"
@example "Simulate the tarball creation without creating it" "npm pack --dry-run"
@example "Create a tarball without running lifecycle scripts" "npm pack --ignore-scripts"
@example "Specify a custom registry to fetch package metadata from" "npm pack --registry <https_registry_npmjs_org>"
export extern "npm pack" [
    ...package: path               # Package specs, folders, or tarballs to pack
    --dry-run                      # Report what would be packed
    --json                         # Output JSON
    --pack-destination: directory  # Directory in which to save the tarball
    --ignore-scripts               # Skip prepack/prepare/postpack scripts
    --foreground-scripts           # Run lifecycle scripts in foreground
    --help(-h)                     # Print usage
]

# Bump a package version.
@example "Bump the minor version" "npm version minor"
@example "Set a specific version" "npm version <version>"
@example "Bump the patch version without creating a Git tag" "npm version patch --no-git-tag-version"
@example "Bump the major version with a custom commit message" 'npm version major -m "<Upgrade_to_s_for_reasons>"'
export extern "npm version(verison)" [
    newversion?: string@$npm_bumps        # The new version, or how to bump it
    --preid: string@[alpha beta rc next]  # Prerelease identifier
    --[no-]git-tag-version                # Create (or skip) git commit and tag
    --[no-]commit-hooks                   # Run git commit hooks when committing
    --allow-same-version                  # Allow setting the current version
    --sign-git-tag                        # GPG-sign the tag
    --message(-m): string                 # Commit message (%s is the version)
    --json                                # Output JSON
    --ignore-scripts                      # Skip version lifecycle scripts
    --[no-]workspaces-update              # Update workspaces lockfile after bumping
    --help(-h)                            # Print usage
]

# Stage packages for deferred 2FA publishing.
export extern "npm stage" [
    --help(-h)  # Print usage
]

# Stage a package for publishing, deferring 2FA approval.
export extern "npm stage publish" [
    package?: path                                 # Folder or tarball to stage
    --tag: string@[latest next beta alpha canary]  # Dist-tag for staged release
    --access: string@[public restricted private]   # Package access level
    --dry-run                                      # Simulate staging
    --help(-h)                                     # Print usage
]

# Approve and publish a staged package release.
export extern "npm stage approve" [
    id: string  # Staged package identifier
    --help(-h)  # Print usage
]

# Reject and delete a staged package release.
export extern "npm stage reject" [
    id: string  # Staged package identifier
    --help(-h)  # Print usage
]

# List staged package versions.
export extern "npm stage list" [
    package?: npm-pkg-spec  # Filter to a specific package
    --json                  # Output JSON
    --help(-h)              # Print usage
]

# View details of a specific staged package.
export extern "npm stage view" [
    id: string  # Staged package identifier
    --json      # Output JSON
    --help(-h)  # Print usage
]

# Download the tarball of a staged package for inspection.
export extern "npm stage download" [
    id: string  # Staged package identifier
    --json      # Output JSON
    --help(-h)  # Print usage
]

# Configure OIDC trusted publishing relationships for a package.
export extern "npm trust" [
    --help(-h)  # Print usage
]

# Trust a GitHub Actions workflow to publish a package.
export extern "npm trust github" [
    package?: string@npm-deps.name  # The package (default: the current one)
    (--file: string)                # The workflow file in .github/workflows
    --repository(--repo): string    # The repository, as owner/repo
    --environment(--env): string    # The deployment environment
    ...npm-trust-flags
]

# Trust a GitLab CI/CD pipeline to publish a package.
export extern "npm trust gitlab" [
    package?: string@npm-deps.name  # The package (default: the current one)
    (--file: string)                # The pipeline file
    --project: string               # The project, as group/project
    --environment(--env): string    # The deployment environment
    ...npm-trust-flags
]

# Trust a CircleCI pipeline to publish a package.
export extern "npm trust circleci" [
    package?: string@npm-deps.name      # The package (default: the current one)
    (--org-id: string)                  # The organization's UUID
    (--project-id: string)              # The project's UUID
    (--pipeline-definition-id: string)  # The pipeline definition's UUID
    (--vcs-origin: string)              # The repository origin, as github.com/owner/repo
    --context-id*: string               # A context's UUID
    ...npm-trust-flags
]

# List the trusted relationships of a package.
export extern "npm trust list" [
    package?: string@npm-deps.name  # The package (default: the current one)
    --json                          # Output JSON
    --help(-h)                      # Print usage
]

# Revoke a trusted relationship of a package.
export extern "npm trust revoke" [
    package?: string@npm-deps.name  # The package (default: the current one)
    (--id: string)                  # The relationship to revoke
    --help(-h)                      # Print usage
]

# --- npm: registry inspection, metadata & accounts -----------------------------------------------

# View registry info.
@example "View information about the latest version of a package" "npm v <package>"
@example "View information about a specific version of a package" "npm v <package>@<version>"
@example "View all available versions of a package" "npm v <package> versions"
@example "View the description of a package" "npm v <package> description"
@example "View the dependencies of the latest version of a package" "npm v <package> dependencies"
@example "View the repository URL of a package" "npm v <package> repository"
@example "View the maintainers of a package" "npm v <package> maintainers"
export extern "npm view(info show v)" [
    package?: npm-pkg-spec  # <pkg>[@<version>]
    ...field: string        # Fields of the package document to show
    --json                  # Output JSON
    --help(-h)              # Print usage
]

# Search for packages.
@example "Search for a package by name" "npm s <package>"
@example "Search for packages by a specific keyword" "npm s <keyword>"
@example "Search for packages, including detailed information (e.g., description, author, version)" "npm s <package> --long"
@example "Search for packages maintained by a specific author" "npm s --author <author>"
@example "Search for packages with a specific organization" "npm s --scope <organization>"
@example "Search for packages with a specific combination of terms" "npm s <term1> <term2>"
export extern "npm search(find s se)" [
    ...term: string          # Search terms (a leading / makes a regex)
    --long(-l)               # Show full descriptions
    (
        --json               # Output JSON
        | --parseable(-p)    # Output tab-separated results
    )?
    --[no-]description       # Include package descriptions in search matching
    --searchlimit: int       # The number of results to show
    --searchopts: string     # Space-separated additional search options
    --searchexclude: string  # Terms to exclude from results
    (
        --prefer-offline     # Prefer cached search data
        | --prefer-online    # Force fresh registry query
        | --offline          # Offline mode
    )?
    --help(-h)               # Print usage
]

# Retrieve funding information.
@example "Open the funding URL for a specific package in the default web browser" "npm fund <package>"
@example "List dependencies with a funding URL for a specific workspace for the project in the current directory" "npm fund -w <workspace>"
export extern "npm fund" [
    package?: npm-pkg-spec  # The package whose funding to show
    --json                  # Output JSON
    --browser: string       # The browser to open the funding URL with
    --[no-]unicode          # Use Unicode tree characters
    --which: int            # 1-indexed funding source URL to open
    --help(-h)              # Print usage
]

# Open documentation for a package in a web browser.
@example "Open a specific package's documentation page" "npm docs <package>"
@example "Open documentation for multiple packages at once" "npm docs <package1> <package2>"
export extern "npm docs(home)" [
    ...package: npm-pkg-spec  # The packages whose documentation to open
    --browser: string         # The browser to open it with
    --help(-h)                # Print usage
]

# Open the repository page of a package in the browser.
@example "Open the repository page of a specific package from the registry" "npm repo <package_name>"
@example "Open repository pages for multiple packages" "npm repo <package_name1> <package_name2>"
@example "Print the repository URL instead of opening it in the browser" "npm repo --browser false"
@example "Open the repository page for a package in a specific browser" "npm repo --browser <browser_name>"
@example "Open the repository page of a package in a specific workspace" "npm repo --workspace <workspace_name>"
export extern "npm repo" [
    ...package: npm-pkg-spec  # The packages whose repository to open
    --browser: string         # The browser to open it with
    --help(-h)                # Print usage
]

# Open package bug tracker in a web browser.
@example "Report bugs for a specific package by opening the bug tracker for the specified package" "npm bugs <package_name>"
export extern "npm bugs(issues)" [
    ...package: npm-pkg-spec  # Packages whose issue tracker to open
    --browser: string         # Browser to open URL with
    --help(-h)                # Print usage
]

# Modify package distribution tags.
export extern "npm dist-tag(dist-tags)" [
    --help(-h)  # Print usage
]

# Add or update a dist-tag on a package version.
@example "Add a distribution tag to a specific package version" "npm dist-tag add <package_name>@<version> <tag>"
@example "Add a tag using the configured tag from npm config" "npm dist-tag add <package_name>@<version>"
@example "Add a tag with two-factor authentication" "npm dist-tag add <package_name>@<version> <tag> --otp <one_time_password>"
export extern "npm dist-tag add" [
    package: npm-pkg-spec  # `<pkg>@<version>`
    tag: string            # Dist-tag name (e.g. latest, next, beta)
    --help(-h)             # Print usage
]

# Remove a dist-tag from a package.
@example "Remove a distribution tag from a package" "npm dist-tag rm <package_name> <tag>"
export extern "npm dist-tag rm" [
    package: string@npm-deps.name  # Package name
    tag: string                    # Dist-tag to delete
    --help(-h)                     # Print usage
]

# List dist-tags for a package.
@example "List all distribution tags for a package" "npm dist-tag ls <package_name>"
export extern "npm dist-tag ls" [
    package?: string@npm-deps.name  # Package name (default: current package)
    --help(-h)                      # Print usage
]

# Manage access levels on published packages.
export extern "npm access" [
    --json      # Output JSON
    --help(-h)  # Print usage
]

# List packages accessible by a user, scope, or team.
@example "List packages for a user or scope" "npm access list packages <user_scope_scope_team> <package_name>"
export extern "npm access list packages" [
    entity?: string                 # `<user>|<scope>|<scope:team>`
    package?: string@npm-deps.name  # Filter to one package
    --json                          # Output JSON
    --help(-h)                      # Print usage
]

# List collaborators and permissions on a package.
@example "List collaborators on a package" "npm access list collaborators <package_name> <username>"
export extern "npm access list collaborators" [
    package?: string@npm-deps.name  # Package name
    user?: string                   # Filter to one username
    --json                          # Output JSON
    --help(-h)                      # Print usage
]

# Get visibility or 2FA status of a package.
@example "Get status of a package" "npm access get status <package_name>"
export extern "npm access get" [
    prop: string@[status mfa permissions visibility]  # Property to query
    package?: string@npm-deps.name                    # Package name
    --json                                            # Output JSON
    --help(-h)                                        # Print usage
]

# Set public/private status or 2FA requirement on a package.
@example "Set package status (public or private)" "npm access set status=<public_private> <package_name>"
@example "Configure two-factor authentication requirement" "npm access set mfa=<none_publish_automation> <package_name>"
export extern "npm access set" [
    assignment: string@["status=public" "status=private" "mfa=none" "mfa=publish" "mfa=automation"]  # Setting=value
    package?: string@npm-deps.name  # Package name
    --json                          # Output JSON
    --help(-h)                      # Print usage
]

# Grant a team read-only or read-write access to a package.
@example "Grant access to a package" "npm access grant <read-only_read-write> <scope_team> <package_name>"
export extern "npm access grant" [
    permission: string@[read-only read-write]  # Permission level
    team: string                               # `scope:team`
    package?: string@npm-deps.name             # Package name
    --help(-h)                                 # Print usage
]

# Revoke a team's access to a package.
@example "Revoke access to a package" "npm access revoke <scope_team> <package_name>"
export extern "npm access revoke" [
    team: string                    # `scope:team`
    package?: string@npm-deps.name  # Package name
    --help(-h)                      # Print usage
]

# Manage package owners (maintainers).
export extern "npm owner(author)" [
    --help(-h)  # Print usage
]

# Add a user as a package owner.
@example "Add a new user as a maintainer of a package" "npm owner add <username> <package_name>"
export extern "npm owner add" [
    user: string                    # Registry username
    package?: string@npm-deps.name  # Package name
    --help(-h)                      # Print usage
]

# Remove a user from package owners.
@example "Remove a user from a package's owner list" "npm owner rm <username> <package_name>"
export extern "npm owner rm" [
    user: string                    # Registry username
    package?: string@npm-deps.name  # Package name
    --help(-h)                      # Print usage
]

# List owners of a package.
@example "List all owners of a package" "npm owner ls <package_name>"
export extern "npm owner ls" [
    package?: string@npm-deps.name  # Package name
    --help(-h)                      # Print usage
]

# Manage organization memberships.
@example "Add a new user to an organization" "npm org set <organization_name> <username>"
@example "Change a user's role in an organization" "npm org set <organization_name> <username> <developer_admin_owner>"
@example "Remove a user from an organization" "npm org rm <organization_name> <username>"
@example "List all users in an organization" "npm org ls <organization_name>"
@example "List all users in an organization, output in JSON format" "npm org ls <organization_name> --json"
@example "Display a user's role in an organization" "npm org ls <organization_name> <username>"
export extern "npm org(ogr)" [
    action: string@[set rm ls]             # Action to perform
    orgname: string                        # Organization name
    username?: string                      # Username
    role?: string@[developer admin owner]  # Role (for `set`)
    (
        --json                             # Output JSON
        | --parseable(-p)                  # Output tab-separated table
    )?
    --help(-h)                             # Print usage
]

# Manage organization teams and team memberships.
@example "Add a user to a team in an organization" "npm team add <organization_team> <username>"
@example "Remove a user from a team" "npm team rm <organization_team> <username>"
@example "Create a new team in an organization" "npm team create <organization_team>"
@example "Delete a team from an organization" "npm team destroy <organization_team>"
@example "List all teams in an organization" "npm team ls <organization>"
@example "List all users in a specific team" "npm team ls <organization_team>"
export extern "npm team" [
    action: string@[create destroy add rm ls]  # Team action
    entity?: string                            # `<scope:team>` or `<scope>`
    user?: string                              # Username (for `add` / `rm`)
    (
        --json                                 # Output JSON
        | --parseable(-p)                      # Output parseable lines
    )?
    --help(-h)                                 # Print usage
]

# Manage registry authentication tokens.
export extern "npm token" [
    --help(-h)  # Print usage
]

# List active authentication tokens.
export extern "npm token list" [
    (
        --json             # Output JSON
        | --parseable(-p)  # Output tab-separated lines
    )?
    --help(-h)             # Print usage
]

# Revoke an authentication token.
@example "Delete a specific token using its token ID" "npm token revoke <token_id>"
export extern "npm token revoke" [
    token: string  # Token ID or full token value
    --help(-h)     # Print usage
]

# Create a legacy or granular authentication token.
@example "Create a token with read-only access" "npm token create --read-only"
@example "Create a token with publish access" "npm token create --publish"
export extern "npm token create" [
    --read-only                  # Restrict legacy token to read-only operations
    --cidr*: string              # Restrict token usage to CIDR IP ranges
    --name: string               # Granular token name
    --token-description: string  # Granular token description
    --expires: int               # Expiration in days
    --packages*: string          # Allowed packages
    --packages-all               # Grant access to all user packages
    --scopes*: string            # Allowed scopes
    --orgs*: string              # Allowed organizations
    --packages-and-scopes-permission: string@[read-only read-write read-write-stage-only no-access]  # Package permission
    --orgs-permission: string@[read-only read-write no-access]  # Organization permission
    --bypass-2fa                 # Allow granular token to bypass 2FA on publish
    --password: string           # Account password
    --help(-h)                   # Print usage
]

# Manage user profile settings on the registry.
@example "View the npm profile details" "npm profile get"
@example "View a specific property of the profile" "npm profile get <property>"
@example "Set or update a profile property" "npm profile set <property> <value>"
@example "Set the public email address" "npm profile set email <email>"
@example "Set the public name" "npm profile set fullname <name>"
@example "Set a new password interactively" "npm profile set password"
@example "Enable two-factor authentication (2FA) (defaults to `auth-and-writes`)" "npm profile enable-2fa <auth-only_auth-and-writes>"
@example "Disable two-factor authentication (2FA)" "npm profile disable-2fa"
export extern "npm profile" [
    action: string@[get set enable-2fa disable-2fa]  # Profile action
    property?: string@[auth-only auth-and-writes email fullname homepage freenode twitter github]  # Property or 2FA mode
    value?: string                                   # New property value (for `set`)
    (
        --json                                       # Output JSON
        | --parseable(-p)                            # Output parseable lines
    )?
    --help(-h)                                       # Print usage
]

# Log in to a registry user account.
@example "Create a new user in the specified registry and save credentials to `.npmrc`" "npm adduser --registry <registry_url>"
@example "Log in to a private registry with a specific scope" "npm login --scope <organization> --registry <https_registry_example_com>"
@example "Log in using a custom registry" "npm login --registry <registry_url>"
@example "Log in using a specific authentication strategy" "npm login --auth-type <legacy_web>"
export extern "npm login(adduser add-user)" [
    --scope: string                   # Associate the login with this scope
    --auth-type: string@[web legacy]  # How to authenticate
    --help(-h)                        # Print usage
]

# Log out of the registry.
@example "Log out from a specific scope and remove the auth token" "npm logout --scope <organization>"
@example "Log out using a custom registry" "npm logout --registry <registry_url>"
export extern "npm logout" [
    --scope: string  # The scope whose login to end
    --help(-h)       # Print usage
]

# Display npm username.
@example "Display username of the current user in the specific registry" "npm whoami --registry <registry_url>"
export extern "npm whoami" [
    --help(-h)  # Print usage
]

# Mark your favorite packages.
@example "Star a public package from the default registry" "npm star <package_name>"
@example "Star a package within a specific scope" "npm star @<scope>/<package_name>"
@example "Star a package from a specific registry" "npm star <package_name> --registry <registry_url>"
@example "Star a private package that requires authentication" "npm star <package_name> --auth-type <legacy_oauth_web_saml>"
@example "Star a package by providing an OTP for two-factor authentication" "npm star <package_name> --otp <otp>"
@example "Star a package with detailed logging" "npm star <package_name> --loglevel verbose"
@example "List all your starred packages" "npm star --list"
@example "List your starred packages from a specific registry" "npm star --list --registry <registry_url>"
export extern "npm star" [
    ...package: npm-pkg-spec  # The packages to star
    --[no-]unicode            # Use Unicode characters
    --help(-h)                # Print usage
]

# View packages marked as favorites.
@example "Show your starred packages from a specific registry" "npm stars --registry <registry_url>"
@example "Show packages starred by a specific user" "npm stars <username>"
@example "Show packages starred by a specific user from a specific registry" "npm stars <username> --registry <registry_url>"
@example "Display help" "npm stars -h"
export extern "npm stars" [
    user?: string  # The user whose stars to list (default: you)
    --help(-h)     # Print usage
]

# Remove an item from your favorite packages.
@example "Unstar a public package from the default registry" "npm unstar <package_name>"
@example "Unstar a package within a specific scope" "npm unstar @<scope>/<package_name>"
@example "Unstar a package from a specific registry" "npm unstar <package_name> --registry <registry_url>"
@example "Unstar a private package that requires authentication" "npm unstar <package_name> --auth-type <legacy_oauth_web_saml>"
@example "Unstar a package by providing an OTP for two-factor authentication" "npm unstar <package_name> --otp <otp>"
@example "Unstar a package with a specific logging level" "npm unstar <package_name> --loglevel <silent_error_warn_notice_http_timing_info_verbose_silly>"
export extern "npm unstar" [
    ...package: npm-pkg-spec  # The packages to unstar
    --help(-h)                # Print usage
]

# Ping the configured npm registry.
@example "Ping custom `npm` registry" "npm ping --registry <custom_registry_url>"
export extern "npm ping" [
    --help(-h)  # Print usage
]

# --- npm: environment, config, cache, pkg & help -------------------------------------------------

# Display npm root.
@example "Display path to the global `node_modules` directory" "npm root -g"
export extern "npm root" [
    --global(-g)  # The global root
    --help(-h)    # Print usage
]

# Display prefix.
@example "Print the global prefix" "npm prefix -g"
export extern "npm prefix" [
    --global(-g)  # The global prefix
    --help(-h)    # Print usage
]

# Check the health of your npm environment.
@example "Check the connection to the `npm` registry" "npm doctor connection"
@example "Check the versions of Node.js and `npm` in use" "npm doctor versions"
@example "Check for permissions issues with `npm` directories and cache" "npm doctor permissions"
@example "Validate the cached package files and checksums" "npm doctor cache"
export extern "npm doctor" [
    ...check: string@[connection ping registry versions environment permissions cache]  # The checks to run (all when none)
    --help(-h)  # Print usage
]

# Output shell tab-completion script.
@example "Add completion to the shell profile (Bash)" "npm completion o>> ~/.bashrc"
@example "Add completion to the shell profile (Zsh)" "npm completion o>> ~/.zshrc"
@example "Write completions script to a specific file" "npm completion o> <path_to_file>"
export extern "npm completion" [
    --help(-h)  # Print usage
]

# Get help on npm.
@example "Display the documentation for a specific command" "npm help <command>"
export extern "npm help(hlep)" [
    ...term: string@$npm_help_terms  # The command or topic to read about
    --viewer: string@[man browser]   # How to show the help
    --help(-h)                       # Print usage
]

# Search npm help documentation for text.
@example "Search for commands or topics related to a keyword" "npm help-search <keyword>"
@example "Search with multiple words" "npm help-search <keyword1> <keyword2>"
export extern "npm help-search" [
    text: string  # Search query
    --long(-l)    # Show matching context lines
    --help(-h)    # Print usage
]

# Shorthand for `npm config get`.
export extern "npm get" [
    ...key: string@npm-config.key  # Configuration keys to print
    --long(-l)                     # Show default values too
    ...npm-config-location-flags
]

# Shorthand for `npm config set`.
export extern "npm set" [
    ...pair: npm-config-pair  # `key=value` assignments
    ...npm-config-location-flags
]

# Manage the npm configuration files.
@example "Configure the browser used to open URLs by setting your preferred browser for `npm` commands" "npm c set browser <browser_name>"
@example "Control URL opening: set `browser` to `true` for the system URL opener, or `false` to print URLs in the terminal" "npm c set browser <true_false>"
@example "Show all configuration settings" "npm c list"
@example "List all configuration settings as `JSON`" "npm c list --json"
@example "Get the value of a specific configuration key" "npm c get <key>"
@example "Set a configuration key to a specific value" "npm c set <key> <value>"
@example "Delete a configuration key" "npm c delete <key>"
@example "Edit the npm configuration file in the default editor (use the `--global` flag to edit the global config)" "npm c edit"
@example "Attempt to repair invalid configuration items" "npm c fix"
export extern "npm config(c)" [
    --help(-h)  # Print usage
]

# Print the value of configuration keys.
export extern "npm config get" [
    ...key: string@npm-config.key  # The keys to print
    --json                         # Output JSON
    ...npm-config-location-flags
]

# Set configuration keys.
@example "Set the `authToken` using env variable `NPM_TOKEN`" 'npm config set //npm.intra/:_authToken=\${NPM_TOKEN}'
export extern "npm config set" [
    ...pair: npm-config-pair  # key=value
    --json                    # Output JSON
    ...npm-config-location-flags
]

# Delete configuration keys.
export extern "npm config delete" [
    ...key: string@npm-config.key  # The keys to delete
    ...npm-config-location-flags
]

# Show the configuration.
export extern "npm config list(ls)" [
    --json        # Output JSON
    --long(-l)    # Show the defaults too
    --global(-g)  # Only the global config
    --help(-h)    # Print usage
]

# Open a config file in an editor.
export extern "npm config edit" [
    --editor: string@command  # Editor program to open `.npmrc` with
    ...npm-config-location-flags
]

# Fix invalid configuration.
export extern "npm config fix" [
    ...npm-config-location-flags
]

# Manipulate the package cache.
@example "List all entries in the npx cache" "npm cache npx ls"
export extern "npm cache" [
    --cache: directory  # Override path to the cache directory
    --help(-h)          # Print usage
]

# Add package tarballs or specs to the local cache.
@example "Add a specific package to the cache" "npm cache add <package_name>"
export extern "npm cache add" [
    ...package: npm-pkg-spec  # Package specs to fetch into cache
    --cache: directory        # Override path to the cache directory
    --help(-h)                # Print usage
]

# Delete the whole cache.
@example "Clear a specific cached item by key" "npm cache clean <key>"
@example "Clear the entire npm cache" "npm cache clean -f"
export extern "npm cache clean" [
    ...key: string      # Specific cache keys to delete
    --force(-f)         # Required: really clean the cache
    --cache: directory  # Override path to the cache directory
    --help(-h)          # Print usage
]

# Verify the contents of the cache.
export extern "npm cache verify" [
    --cache: directory  # Override path to the cache directory
    --help(-h)          # Print usage
]

# List the cached packages.
@example "List cached packages matching a specific name and version" "npm cache ls <name>@<version>"
export extern "npm cache ls" [
    ...spec: npm-pkg-spec  # Only these packages
    --cache: directory     # Override path to the cache directory
    --help(-h)             # Print usage
]

# Manage package.json.
export extern "npm pkg" [
    --help(-h)  # Print usage
]

# Print fields of package.json.
@example "Get the value of a specific property" "npm pkg get <name>"
@example "Get multiple properties at once" "npm pkg get <name_version>"
@example "Get multiple values across all workspaces" "npm pkg get <name> <version> --ws"
@example "Get a nested or array property value" "npm pkg get <contributors_0_email>"
export extern "npm pkg get" [
    ...field: string@npm-pkg-fields  # The fields to print (dotted paths)
    --json                           # Output JSON
    --help(-h)                       # Print usage
]

# Set fields of package.json.
@example "Set a property to a specific value" "npm pkg set <property>=<value>"
@example "Set multiple properties at once" "npm pkg set <property1>=<value1> <property2>=<value2>"
export extern "npm pkg set" [
    ...pair: [field: string@npm-pkg-fields "=" text]  # field=value
    --json                                            # Parse the values as JSON
    --force(-f)                                       # Bypass manifest validation checks
    --help(-h)                                        # Print usage
]

# Delete fields of package.json.
@example "Delete a property from `package.json`" "npm pkg delete <scripts_build>"
export extern "npm pkg delete" [
    ...field: string@npm-pkg-fields  # The fields to delete
    --force(-f)                      # Bypass manifest validation checks
    --help(-h)                       # Print usage
]

# Fix common errors in package.json.
export extern "npm pkg fix" [
    --force(-f)  # Apply fixes aggressively
    --help(-h)   # Print usage
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
