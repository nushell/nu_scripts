# Completions for npm, the Node.js package manager, written in the completion language.
#
# Scripts, dependencies, workspaces, binaries and configuration keys come from the project
# itself: ./package.json, `npm ls --json` and `npm config list --json`. Nothing here reaches
# the registry.

# The scripts of ./package.json, one row each: `name` and `command`.
@refresh --watch [package.json]
export def npm-scripts []: nothing -> table<name: string, command: string> {
    try { open package.json | get scripts | transpose name command } catch { [] }
}

# The dependencies of ./package.json, one row each: `name`, `version` (the range asked for) and
# `kind` (`dependencies`, `devDependencies`, ...).
@refresh --watch [package.json]
export def npm-dependencies []: nothing -> table<name: string, version: string, kind: string> {
    try {
        let manifest = open package.json
        [dependencies devDependencies peerDependencies optionalDependencies]
        | each {|kind| $manifest | get -o $kind | default {} | transpose name version | insert kind $kind }
        | flatten
    } catch { [] }
}

# The scripts `npm run` offers, the command each runs as its description.
@refresh --watch [package.json]
def npm-script-list []: nothing -> table<script: string, description: string> {
    npm-scripts | rename script description
}

# The packages installed at the top of ./node_modules, as `npm ls` reads them (an empty table
# when npm is missing or the output is not JSON; a tree with problems still lists).
@refresh --watch [package.json package-lock.json node_modules/.package-lock.json]
def npm-installed []: nothing -> table<name: string, installed: string> {
    try {
        ^npm ls --json --depth=0 | complete | get stdout | from json | get -o dependencies | default {}
        | transpose name info
        | where {|row| ($row.info | get -o missing) != true }
        | each {|row| {name: $row.name, installed: ($row.info | get -o version | default '')} }
    } catch { [] }
}

# The project's dependencies: those declared in ./package.json and those installed, with the
# installed version, the range asked for and the kind of dependency.
@refresh --watch [package.json package-lock.json node_modules/.package-lock.json]
def npm-deps []: nothing -> table<name: string, installed: string, wanted: string, kind: string, description: string> {
    let declared = npm-dependencies
    let installed = npm-installed
    $declared | get name | append ($installed | get name) | uniq | each {|name|
        let want = $declared | where name == $name | get -o 0
        let have = $installed | where name == $name | get -o 0 | get -o installed | default ''
        let kind = $want | get -o kind | default "not in package.json"
        let wanted = $want | get -o version | default ''
        let state = if $have == '' { 'not installed' } else { $have }
        {name: $name, installed: $have, wanted: $wanted, kind: $kind, description: ($"($state) · ($kind) ($wanted)" | str trim)}
    }
}

# The versions worth offering after `name@`: the installed one, the range package.json asks for,
# and the `latest` dist-tag.
@refresh --watch [package.json package-lock.json node_modules/.package-lock.json]
def npm-versions []: nothing -> table<name: string, version: string, description: string> {
    npm-deps | each {|dep|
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

# The workspaces of ./package.json (`workspaces` as a list of globs or as `{packages: [...]}`):
# each package's name, with its folder as the description.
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
    try { ls node_modules/.bin | each {|f| {name: ($f.name | path basename), description: 'node_modules/.bin'} } } catch { [] }
}

# The top-level fields of ./package.json, each with a short view of its value.
@refresh --watch [package.json]
def npm-pkg-fields []: nothing -> table<field: string, description: string> {
    try {
        open package.json | transpose field value
        | each {|row| {field: $row.field, description: ($row.value | to json --raw | str substring 0..60)} }
    } catch { [] }
}

# Configuration keys known to `npm config list --json`, each with its current value.
@refresh 1min --watch [.npmrc]
def npm-config []: nothing -> table<key: string, value: string, description: string> {
    try {
        ^npm config list --json | complete | get stdout | from json | transpose key value
        | each {|row|
                let value = if ($row.value | describe) =~ '^(list|record|table)' { $row.value | to json --raw } else { $row.value | default '' | into string }
                {key: $row.key, value: $value, description: $"currently ($value)"}
            }
    } catch { [] }
}

const npm_loglevels = [
    [value description];
    [silent "Print nothing"]
    [error "Errors only"]
    [warn "Warnings and errors (default)"]
    [notice "Notices, warnings and errors"]
    [http "Also HTTP requests"]
    [info "Informational messages"]
    [verbose "Verbose output"]
    [silly "Everything"]
]

const npm_dep_types = [
    [value description];
    [prod "dependencies"]
    [dev "devDependencies"]
    [optional "optionalDependencies"]
    [peer "peerDependencies"]
]

const npm_bumps = [
    [value description];
    [major "X.0.0"]
    [minor "x.Y.0"]
    [patch "x.y.Z"]
    [premajor "X.0.0-0"]
    [preminor "x.Y.0-0"]
    [prepatch "x.y.Z-0"]
    [prerelease "Next prerelease of the current version"]
    [from-git "The latest git tag"]
]

const npm_help_terms = [
    [value description];
    [access "Set access level on published packages"]
    [audit "Run a security audit"]
    [cache "Manipulate the package cache"]
    [ci "Clean install a project"]
    [config "Manage the npm configuration files"]
    [dedupe "Reduce duplication in the package tree"]
    [docs "Open documentation for a package"]
    [exec "Run a command from a local or remote package"]
    [explain "Explain installed packages"]
    [init "Create a package.json file"]
    [install "Install a package"]
    [link "Symlink a package folder"]
    [ls "List installed packages"]
    [outdated "Check for outdated packages"]
    [pack "Create a tarball from a package"]
    [pkg "Manage package.json"]
    [publish "Publish a package"]
    [run "Run arbitrary package scripts"]
    [search "Search for packages"]
    [test "Test a package"]
    [uninstall "Remove a package"]
    [update "Update packages"]
    [version "Bump a package version"]
    [view "View registry info"]
    [npmrc "The npm config files"]
    [package-json "Specifics of npm's package.json handling"]
    [scripts "How npm handles the scripts field"]
    [workspaces "Working with workspaces"]
    [folders "Folder structures used by npm"]
]

# The Node.js package manager.
export extern npm [
    (
        --loglevel: string@$npm_loglevels             # How much to log
        | --silent(-s)                                # Log nothing (--loglevel silent)
    )?
    --prefix: directory@cwd                           # Run as if npm was started in this folder
    (
        --workspace(-w)*: string@npm-workspaces.name  # Run the command in this workspace
        | --workspaces                                # Run the command in every workspace
    )?
    --include-workspace-root                          # Include the workspace root with --workspaces
    --registry: string                                # The base URL of the npm registry
    --userconfig: path                                # The user-level configuration file
    --color: string@[always "true" "false"]           # Use colors in output
]

# Print npm's usage or version.
export extern npm [
    (
        --help(-h)       # Print usage
        | --version(-v)  # Print npm's version
    )
]

# Install a package.
@alias [i add in]
export extern "npm install" [
    ...package: [name: string@npm-deps.name ("@" version: string@npm-versions.version)?]  # <pkg>[@<version>|@<tag>], a folder, tarball or git url
    (
        --save(-S)                                      # Save to dependencies (default)
        | --no-save                                     # Don't save to package.json
        | --save-prod(-P)                               # Save to dependencies
        | --save-dev(-D)                                # Save to devDependencies
        | --save-optional(-O)                           # Save to optionalDependencies
        | --save-peer                                   # Save to peerDependencies
    )?
    --save-exact(-E)                                    # Save an exact version
    --save-bundle(-B)                                   # Also save to bundleDependencies
    (
        --global(-g)                                    # Install globally
        | --workspace(-w)*: string@npm-workspaces.name  # Install into this workspace
        | --workspaces                                  # Install into every workspace
    )?
    --include-workspace-root                            # Include the workspace root with --workspaces
    --omit*: string@$npm_dep_types                      # Dependency types to leave out of node_modules
    --include*: string@$npm_dep_types                   # Dependency types to install
    --install-strategy: string@[hoisted nested shallow linked]  # How to lay out node_modules
    (
        --legacy-peer-deps                              # Ignore peerDependencies entirely
        | --strict-peer-deps                            # Fail on conflicting peerDependencies
    )?
    (
        --prefer-offline                                # Prefer cached data over the network
        | --prefer-online                               # Force staleness checks for cached data
        | --offline                                     # Never hit the network
    )?
    (
        --no-package-lock                               # Ignore package-lock.json
        | --package-lock-only                           # Only update package-lock.json
    )?
    --ignore-scripts                                    # Don't run package.json scripts
    --foreground-scripts                                # Run build scripts in the foreground
    --dry-run                                           # Report what would be done
    --force(-f)                                         # Override safety checks
    --[no-]audit                                        # Submit an audit report
    --[no-]fund                                         # Show the funding notice
    --[no-]bin-links                                    # Link package executables into node_modules/.bin
    --install-links                                     # Pack and install file: dependencies instead of linking them
    --before: string                                    # Only install versions published before this date
    --cpu: string                                       # Override the CPU architecture of native modules
    --os: string                                        # Override the OS of native modules
    --help(-h)                                          # Print usage
]

# Clean install a project.
@alias [clean-install ic install-clean]
export extern "npm ci" [
    --omit*: string@$npm_dep_types                    # Dependency types to omit
    --include*: string@$npm_dep_types                 # Dependency types to include
    --ignore-scripts                                  # Don't run package.json scripts
    (
        --legacy-peer-deps                            # Ignore peerDependencies entirely
        | --strict-peer-deps                          # Fail on conflicting peerDependencies
    )?
    (
        --workspace(-w)*: string@npm-workspaces.name  # Install this workspace
        | --workspaces                                # Install every workspace
    )?
    --[no-]audit                                      # Submit an audit report
    --[no-]fund                                       # Show the funding notice
    --help(-h)                                        # Print usage
]

# Remove a package.
@alias [unlink remove rm r un]
export extern "npm uninstall" [
    ...package: string@npm-deps.name                    # The packages to remove
    (
        --save-dev(-D)                                  # Remove from devDependencies
        | --save-optional(-O)                           # Remove from optionalDependencies
        | --no-save                                     # Don't touch package.json
    )?
    (
        --global(-g)                                    # Remove a globally installed package
        | --workspace(-w)*: string@npm-workspaces.name  # Remove from this workspace
        | --workspaces                                  # Remove from every workspace
    )?
    --help(-h)                                          # Print usage
]

# Update packages.
@alias [u up upgrade]
export extern "npm update" [
    ...package: string@npm-deps.name                  # The packages to update (all when none)
    --global(-g)                                      # Update globally installed packages
    --save                                            # Save the new versions to package.json
    --omit*: string@$npm_dep_types                    # Dependency types to omit
    (
        --workspace(-w)*: string@npm-workspaces.name  # Update this workspace
        | --workspaces                                # Update every workspace
    )?
    --dry-run                                         # Report what would be done
    --help(-h)                                        # Print usage
]

# Check for outdated packages.
export extern "npm outdated" [
    ...package: string@npm-deps.name                  # The packages to check (all when none)
    --all(-a)                                         # Show all outdated or installed packages
    (
        --json                                        # Output JSON
        | --parseable(-p)                             # Output parseable results
    )?
    --long(-l)                                        # Show extended information
    --global(-g)                                      # Check globally installed packages
    (
        --workspace(-w)*: string@npm-workspaces.name  # Check this workspace
        | --workspaces                                # Check every workspace
    )?
    --help(-h)                                        # Print usage
]

# List installed packages.
@alias [list la ll]
export extern "npm ls" [
    ...package: string@npm-deps.name                  # Only show the paths to these packages
    (
        --all(-a)                                     # List the whole dependency tree
        | --depth: int                                # Limit the depth of the tree
    )?
    (
        --json                                        # Output JSON
        | --parseable(-p)                             # Output parseable results
    )?
    --long(-l)                                        # Show extended information
    --global(-g)                                      # List the globally installed packages
    --omit*: string@$npm_dep_types                    # Dependency types to omit
    --include*: string@$npm_dep_types                 # Dependency types to include
    --link                                            # Only list linked dependencies
    --package-lock-only                               # Read package-lock.json instead of node_modules
    (
        --workspace(-w)*: string@npm-workspaces.name  # List this workspace
        | --workspaces                                # List every workspace
    )?
    --help(-h)                                        # Print usage
]

# Run arbitrary package scripts.
@alias [run-script rum urn]
export extern "npm run" [
    script?: string@npm-script-list                   # The package.json script to run
    ...script_arguments: string                       # Arguments passed to the script (after `--`)
    (
        --workspace(-w)*: string@npm-workspaces.name  # Run in this workspace
        | --workspaces                                # Run in every workspace
    )?
    --include-workspace-root                          # Include the workspace root with --workspaces
    --if-present                                      # Don't fail when the script is missing
    --ignore-scripts                                  # Don't run pre/post scripts
    --foreground-scripts                              # Run build scripts in the foreground
    --script-shell: path                              # The shell to run scripts with
    --silent                                          # Don't log npm's banner
    --help(-h)                                        # Print usage
]

# Test a package.
@alias [tst t]
export extern "npm test" [
    ...script_arguments: string  # Arguments passed to the test script
    --ignore-scripts      # Don't run pre/post scripts
    --script-shell: path  # The shell to run scripts with
    --help(-h)            # Print usage
]

# Start a package.
export extern "npm start" [
    ...script_arguments: string  # Arguments passed to the start script
    --ignore-scripts      # Don't run pre/post scripts
    --script-shell: path  # The shell to run scripts with
    --help(-h)            # Print usage
]

# Stop a package.
export extern "npm stop" [
    ...script_arguments: string  # Arguments passed to the stop script
    --help(-h)       # Print usage
]

# Restart a package.
export extern "npm restart" [
    ...script_arguments: string  # Arguments passed to the restart script
    --help(-h)       # Print usage
]

# Run a command from a local or remote npm package.
@alias [x]
export extern "npm exec" [
    command?: string@npm-bins.name                    # The command to run (from node_modules/.bin, or a package)
    ...command_arguments: string                      # Its arguments
    --package*: string                                # A package to install before running
    --call(-c): string                                # A script string to run
    (
        --yes(-y)                                     # Install missing packages without prompting
        | --no                                        # Refuse to install missing packages
    )?
    (
        --workspace(-w)*: string@npm-workspaces.name  # Run in this workspace
        | --workspaces                                # Run in every workspace
    )?
    --help(-h)                                        # Print usage
]

# Create a package.json file.
@alias [create innit]
export extern "npm init" [
    initializer?: string        # The create-<initializer> package to use (e.g. vite)
    --yes(-y)                   # Answer yes to every question
    --force(-f)                 # Override safety checks
    --scope: string             # Scope for the new package
    --workspace(-w): directory  # Create the package in a new workspace
    --help(-h)                  # Print usage
]

# Publish a package.
export extern "npm publish" [
    folder?: path                                     # Folder or tarball to publish
    --tag: string@[latest next beta alpha canary]     # Register the package under this dist-tag
    --access: string@[public restricted]              # The access level of the published package
    --dry-run                                         # Report what would be published without publishing
    --otp: string                                     # One-time password from a two-factor authenticator
    --provenance                                      # Link the package to its build with provenance
    (
        --workspace(-w)*: string@npm-workspaces.name  # Publish this workspace
        | --workspaces                                # Publish every workspace
    )?
    --help(-h)                                        # Print usage
]

# Create a tarball from a package.
export extern "npm pack" [
    ...package: path                                  # Packages, folders or tarballs to pack
    --dry-run                                         # Report what would be packed
    --json                                            # Output JSON
    --pack-destination: directory                     # Directory in which to save the tarball
    (
        --workspace(-w)*: string@npm-workspaces.name  # Pack this workspace
        | --workspaces                                # Pack every workspace
    )?
    --help(-h)                                        # Print usage
]

# Run a security audit.
export extern "npm audit" [
    --json                          # Output JSON
    --audit-level: string@[info low moderate high critical]  # The lowest severity that fails the audit
    --omit*: string@$npm_dep_types  # Dependency types to omit
    --dry-run                       # Report what would be fixed
    --force                         # Allow breaking fixes
    --package-lock-only             # Only use package-lock.json
    --help(-h)                      # Print usage
]

# Fix the vulnerabilities an audit finds.
export extern "npm audit fix" [
    --force              # Allow breaking fixes
    --dry-run            # Report what would be fixed
    --package-lock-only  # Only update package-lock.json
    --help(-h)           # Print usage
]

# Verify the registry signatures of the installed packages.
export extern "npm audit signatures" [
    --json      # Output JSON
    --help(-h)  # Print usage
]

# Symlink a package folder.
@alias [ln]
export extern "npm link" [
    ...package: path  # Package folders, or globally linked package names
    --global(-g)      # Link into the global folder
    --save            # Save the link to package.json
    --help(-h)        # Print usage
]

# Remove extraneous packages.
export extern "npm prune" [
    ...package: string@npm-deps.name  # The packages to prune
    --omit*: string@$npm_dep_types    # Dependency types to remove
    --dry-run                         # Report what would be removed
    --json                            # Output JSON
    --help(-h)                        # Print usage
]

# Reduce duplication in the package tree.
@alias [ddp]
export extern "npm dedupe" [
    --dry-run   # Report what would be done
    --help(-h)  # Print usage
]

# Rebuild a package.
@alias [rb]
export extern "npm rebuild" [
    ...package: string@npm-deps.name  # The packages to rebuild (all when none)
    --help(-h)                        # Print usage
]

# Explain installed packages.
@alias [why]
export extern "npm explain" [
    ...package: string@npm-deps.name  # The packages to explain
    --json                            # Output JSON
    --help(-h)                        # Print usage
]

# Retrieve funding information.
export extern "npm fund" [
    package?: string@npm-deps.name  # The package whose funding to show
    --json                          # Output JSON
    --browser: string               # The browser to open the funding URL with
    --help(-h)                      # Print usage
]

# View registry info.
@alias [info show v]
export extern "npm view" [
    package?: [name: string@npm-deps.name ("@" version: string@npm-versions.version)?]  # <pkg>[@<version>]
    ...field: string  # Fields of the package document to show
    --json            # Output JSON
    --help(-h)        # Print usage
]

# Search for packages.
@alias [find s se]
export extern "npm search" [
    ...term: string        # Search terms (a leading / makes a regex)
    --long(-l)             # Show full descriptions
    (
        --json             # Output JSON
        | --parseable(-p)  # Output tab-separated results
    )?
    --searchlimit: int     # The number of results to show
    --help(-h)             # Print usage
]

# Open documentation for a package in a web browser.
@alias [home]
export extern "npm docs" [
    ...package: string@npm-deps.name  # The packages whose documentation to open
    --browser: string                 # The browser to open it with
    --help(-h)                        # Print usage
]

# Open the repository page of a package in the browser.
export extern "npm repo" [
    ...package: string@npm-deps.name  # The packages whose repository to open
    --browser: string                 # The browser to open it with
    --help(-h)                        # Print usage
]

# Display npm root.
export extern "npm root" [
    --global(-g)  # The global root
    --help(-h)    # Print usage
]

# Display prefix.
export extern "npm prefix" [
    --global(-g)  # The global prefix
    --help(-h)    # Print usage
]

# Check the health of your npm environment.
export extern "npm doctor" [
    --help(-h)  # Print usage
]

# Log in to a registry user account.
export extern "npm login" [
    --registry: string                # The registry to log in to
    --scope: string                   # Associate the login with this scope
    --auth-type: string@[web legacy]  # How to authenticate
    --help(-h)                        # Print usage
]

# Log out of the registry.
export extern "npm logout" [
    --registry: string  # The registry to log out of
    --scope: string     # The scope whose login to end
    --help(-h)          # Print usage
]

# Display npm username.
export extern "npm whoami" [
    --registry: string  # The registry to ask
    --help(-h)          # Print usage
]

# Get help on npm.
export extern "npm help" [
    term?: string@$npm_help_terms  # The command or topic to read about
]

# Bump a package version.
export extern "npm version" [
    newversion?: string@$npm_bumps                    # The new version, or how to bump it
    --preid: string@[alpha beta rc next]              # Prerelease identifier
    --no-git-tag-version                              # Don't commit or tag
    --allow-same-version                              # Allow setting the current version
    --sign-git-tag                                    # GPG-sign the tag
    --message(-m): string                             # Commit message (%s is the version)
    (
        --workspace(-w)*: string@npm-workspaces.name  # Version this workspace
        | --workspaces                                # Version every workspace
    )?
    --help(-h)                                        # Print usage
]

# Manage the npm configuration files.
@alias [c]
export extern "npm config" [
    --help(-h)  # Print usage
]

# Print the value of configuration keys.
export extern "npm config get" [
    ...key: string@npm-config.key  # The keys to print
    --global(-g)                   # Read the global config
    --location: string@[global user project] # Which config file to read
]

# Set configuration keys.
export extern "npm config set" [
    ...pair: [key: string@npm-config.key ("=" value: string@npm-config.value)?]  # key=value
    --global(-g)  # Write the global config
    --location: string@[global user project] # Which config file to write
]

# Delete configuration keys.
export extern "npm config delete" [
    ...key: string@npm-config.key  # The keys to delete
    --global(-g)                   # Edit the global config
    --location: string@[global user project] # Which config file to edit
]

# Show the configuration.
@alias [ls]
export extern "npm config list" [
    --json        # Output JSON
    --long(-l)    # Show the defaults too
    --global(-g)  # Only the global config
]

# Open a config file in an editor.
export extern "npm config edit" [
    --global(-g)  # Edit the global config
    --location: string@[global user project] # Which config file to edit
]

# Fix invalid configuration.
export extern "npm config fix" [
    --global(-g)  # Fix the global config
    --location: string@[global user project] # Which config file to fix
]

# Manipulate the package cache.
export extern "npm cache" [
    --help(-h)  # Print usage
]

# Delete the whole cache.
export extern "npm cache clean" [
    --force  # Required: really clean the cache
]

# Verify the contents of the cache.
export extern "npm cache verify" []

# List the cached packages.
export extern "npm cache ls" [
    ...spec: string@npm-deps.name  # Only these packages
]

# Manage package.json.
export extern "npm pkg" [
    --help(-h)  # Print usage
]

# Print fields of package.json.
export extern "npm pkg get" [
    ...field: string@npm-pkg-fields               # The fields to print (dotted paths)
    --json                                        # Output JSON
    --workspace(-w)*: string@npm-workspaces.name  # Read this workspace's package.json
]

# Set fields of package.json.
export extern "npm pkg set" [
    ...pair: [field: string@npm-pkg-fields "=" text]  # field=value
    --json                                            # Parse the values as JSON
    --workspace(-w)*: string@npm-workspaces.name      # Edit this workspace's package.json
]

# Delete fields of package.json.
export extern "npm pkg delete" [
    ...field: string@npm-pkg-fields               # The fields to delete
    --workspace(-w)*: string@npm-workspaces.name  # Edit this workspace's package.json
]

# Fix common errors in package.json.
export extern "npm pkg fix" [
    --workspace(-w)*: string@npm-workspaces.name  # Fix this workspace's package.json
]
