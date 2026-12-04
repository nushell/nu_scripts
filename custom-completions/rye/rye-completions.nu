# Completions for rye, written in the completion language.
#
# rye manages Python projects. `rye run` completes the project's scripts, `rye remove` its
# dependencies (from pyproject.toml or the file `--pyproject` names), `--package` the members of
# the workspace; all refresh when pyproject.toml changes.

# The scripts `rye run` can run: tool.rye.scripts and the project's entry points.
@refresh --watch [pyproject.toml]
export def rye-scripts []: nothing -> table<value: string, description: string> {
    let project = try { open pyproject.toml } catch { return [] }
    let rye = $project | get --optional tool.rye.scripts | default {} | transpose value description
    | each {|s| {value: $s.value, description: ($s.description | if ($in | describe) =~ '^record' { to nuon } else { into string })} }
    let entry = $project | get --optional project.scripts | default {} | transpose value description
    $rye ++ $entry
}

# The dependencies of pyproject.toml (project and tool.rye.dev-dependencies), by name.
@refresh --watch [pyproject.toml]
export def rye-dependencies [--pyproject: string]: nothing -> table<value: string, description: string> {
    try {
        let p = open ($pyproject | default pyproject.toml)
        let main = $p | get -o project.dependencies | default [] | each {|d| {spec: $d, kind: 'dependency'} }
        let dev = $p | get -o tool.rye.dev-dependencies | default [] | each {|d| {spec: $d, kind: 'dev-dependency'} }
        $main ++ $dev | each {|d| {value: ($d.spec | parse --regex '^(?<n>[A-Za-z0-9._-]+)' | get 0.n), description: $"($d.spec) · ($d.kind)"} } | uniq-by value
    } catch { [] }
}

# The member packages of the workspace (tool.rye.workspace.members).
@refresh --watch [pyproject.toml]
export def rye-packages []: nothing -> list<string> {
    try {
        open pyproject.toml | get -o tool.rye.workspace.members | default [] | each {|g| glob $g } | flatten
        | each {|dir| try { open ($dir | path join pyproject.toml) | get project.name } catch { null } } | compact
    } catch { [] }
}

# An experimental package management solution for Python.
export extern rye []

# Add a dependency to the project.
export extern "rye add" [
    package: string@none                                  # Package to add (PEP 508 string)
    (
        --git: string@none                                # Install the given package from this git repository
        | --url: string@none                              # Install the given package from this URL
        | --path: path                                    # Install the given package from this local path
    )?
    --absolute                                            # Force non interpolated absolute paths
    (
        --tag: string@none                                # Install a specific tag
        | --rev: string@none                              # Update to a specific git rev
        | --branch: string@none                           # Update to a specific git branch
    )?
    --features: string@none                               # Adds a dependency with a specific feature
    (
        --dev                                             # Add this as dev dependency
        | --excluded                                      # Add this as an excluded dependency that will not be installed even if it's a sub dependency
        | --optional: string@none                         # Add this to an optional dependency group
    )?
    --pre                                                 # Include pre-releases when finding a package version
    --pin: string@[equal tilde-equal greater-than-equal]  # Pin operator
    --[no-]sync                                           # Runs `sync` even if auto-sync is disabled
    (
        --verbose(-v)                                     # Verbose diagnostics
        | --quiet(-q)                                     # No output
    )?
    --help(-h)                                            # Print help
]

# Read and change the global configuration.
export extern "rye config" [
    (
        --show-path                # Print the path to the config
        | --get: string@none       # Reads a config key
        | --set: string@none       # Sets a config key to a string
        | --set-int: string@none   # Sets a config key to an integer
        | --set-bool: string@none  # Sets a config key to a bool
        | --unset: string@none     # Remove a config key
    )?
    --format: string@[json]        # Request parseable output format rather than lines
    --help(-h)                     # Print help
]

# Format the code with ruff.
export extern "rye fmt" [
    path?: path                               # List of files or directories to limit the operation to
    (
        --all(-a)                             # Perform the operation on all packages
        | --package(-p): string@rye-packages  # Perform the operation on a specific package
    )?
    --pyproject: path                         # Use this pyproject.toml file
    (
        --verbose(-v)                         # Verbose diagnostics
        | --quiet(-q)                         # No output
    )?
    --check                                   # Run format in check mode
    --help(-h)                                # Print help
]

# Create a new project.
export extern "rye init" [
    path?: path               # Where to place the project (defaults to current path . )
    (
        --lib                 # Generate a library project (default)
        | --script            # Generate an executable project
    )?
    --min-py: string@none     # Minimal Python version supported by this project
    --py(-p): string@none     # Python version to use for the virtualenv
    --no-readme               # Do not create a readme
    --no-pin                  # Do not create .python-version file (requires-python will be used)
    --build-system: string@[hatchling setuptools flit pdm maturin]  # Which build system should be used (defaults to hatchling)? 
    --license: string@none    # Which license should be used (SPDX identifier)?
    --name: string@none       # The name of the package
    --private                 # Set "Private :: Do Not Upload" classifier, used for private projects
    --no-import               # Don't import from setup.cfg, setup.py, or requirements files
    --virtual                 # A virtual package: it has dependencies but is not installed or published itself
    --requirements(-r): path  # Requirements files to initialize pyproject.toml with
    --dev-requirements: path  # Development requirements files to initialize pyproject.toml with
    (
        --verbose(-v)         # Verbose diagnostics
        | --quiet(-q)         # No output
    )?
    --help(-h)                # Print help
]

# Lint the code with ruff.
export extern "rye lint" [
    path?: path                               # List of files or directories to limit the operation to
    (
        --all(-a)                             # Perform the operation on all packages
        | --package(-p): string@rye-packages  # Perform the operation on a specific package
    )?
    --pyproject: path                         # Use this pyproject.toml file
    (
        --verbose(-v)                         # Verbose diagnostics
        | --quiet(-q)                         # No output
    )?
    --fix                                     # Apply fixes
    --help(-h)                                # Print help
]

# Run a script or an installed command.
export extern "rye run" [
    script?: string@rye-scripts  # The script to run
    ...script_arguments: string@none  # Its arguments
    --list(-l)                   # List all commands
    --pyproject: path            # Use this pyproject.toml file
    --help                       # Print help
]

# Run the tests with pytest.
export extern "rye test" [
    (
        --all(-a)                             # Perform the operation on all packages
        | --package(-p): string@rye-packages  # Perform the operation on a specific package
    )?
    --pyproject: path                         # Use this pyproject.toml file
    --no-capture(-s)                          # Don't capture the test output
    (
        --verbose(-v)                         # Verbose diagnostics
        | --quiet(-q)                         # No output
    )?
    --help(-h)                                # Print help
]

# Manage global tools.
export extern "rye tools" []

# Install a package as a global tool.
export extern "rye tools install" [
    --force(-f)                # Reinstall the tool if it is installed
    --python(-p): string@none  # Python version to use
    ...package: string@none    # The packages to install
]

# Uninstall a global tool.
export extern "rye tools uninstall" [
    ...package: string@none  # The tools to uninstall
]

# List the installed tools.
export extern "rye tools list" [
    --include-scripts(-s)  # Also show the scripts each tool installed
    --include-version(-v)  # Also show the version of each tool
]

# Manage rye itself.
export extern "rye self" []

# Print shell completions for rye.
export extern "rye self completion" [
    --shell(-s): string@[bash elvish fish powershell zsh nushell]  # The shell (default bash)
]

# Update rye to the latest version.
export extern "rye self update" [
    --version: string@none  # Update to this version
    --tag: string@none      # Update to this tag
    --rev: string@none      # Update to this git revision
    --branch: string@none   # Update to this git branch
    --force                 # Force the update
]

# Uninstall rye.
export extern "rye self uninstall" [
    --yes(-y)  # Don't ask for confirmation
]

# Manage Python toolchains.
export extern "rye toolchain" []

# Fetch a Python toolchain.
export extern "rye toolchain fetch" [
    --force(-f)            # Fetch it again even if it is present
    version?: string@none  # The version to fetch, such as cpython@3.12
]

# List the fetched toolchains.
export extern "rye toolchain list" [
    --include-downloadable   # Also list the toolchains that can be fetched
    --format: string@[json]  # Output format
]

# Register a Python binary as a toolchain.
export extern "rye toolchain register" [
    --name(-n): string@none  # Name of the toolchain
    path: path               # The Python binary
]

# Remove a toolchain.
export extern "rye toolchain remove" [
    version: string@none  # The toolchain to remove
]

# Update the virtualenv to match the lock files.
export extern "rye sync" [
    --update           # Update the dependencies before syncing
    --no-dev           # Do not install the development dependencies
    --no-lock          # Do not update the lock file
    --force            # Force the virtualenv to be recreated
    --pyproject: path  # Use this pyproject.toml file
    (
        --verbose(-v)  # Verbose diagnostics
        | --quiet(-q)  # No output
    )?
    --help(-h)         # Print help
]

# Update the lock files without installing.
export extern "rye lock" [
    --update                                  # Update the locked dependencies
    (
        --all(-a)                             # Lock all workspace packages
        | --package(-p): string@rye-packages  # Lock a specific package
    )?
    --pyproject: path                         # Use this pyproject.toml file
    (
        --verbose(-v)                         # Verbose diagnostics
        | --quiet(-q)                         # No output
    )?
    --help(-h)                                # Print help
]

# Build a package for distribution.
export extern "rye build" [
    (
        --all(-a)                             # Build all workspace packages
        | --package(-p): string@rye-packages  # Build a specific package
    )?
    --out: path                               # Write the distributions to this directory
    --sdist                                   # Build a source distribution
    --wheel                                   # Build a wheel
    --pyproject: path                         # Use this pyproject.toml file
    --help(-h)                                # Print help
]

# Publish packages to a package repository.
export extern "rye publish" [
    --repository: string@none  # The repository to publish to
    --username: string@none    # The username to use
    --token: string@none       # The token to use
    --yes                      # Skip the confirmation prompt
    --skip-existing            # Ignore files that already exist on the repository
    --help(-h)                 # Print help
]

# Remove dependencies from the project.
export extern "rye remove" [
    ...package: string@rye-dependencies  # The packages to remove
    --pyproject: path                    # Use this pyproject.toml file
    (
        --verbose(-v)                    # Verbose diagnostics
        | --quiet(-q)                    # No output
    )?
    --help(-h)                           # Print help
]

# Spawn a shell with the virtualenv activated (deprecated).
export extern "rye shell" [
    --pyproject: path  # Use this pyproject.toml file
    (
        --verbose(-v)  # Verbose diagnostics
        | --quiet(-q)  # No output
    )?
    --help(-h)         # Print help
]

# Print the state of the project.
export extern "rye show" [
    --pyproject: path  # Use this pyproject.toml file
    --help(-h)         # Print help
]

# Pin a Python version to the project.
export extern "rye pin" [
    version: string@none  # The Python version to pin to
    --help(-h)            # Print help
]

# Install a package as a global tool.
export extern "rye install" [
    ...package: string@none      # The packages to install
    (
        --git: string@none       # Install the given package from this git repository
        | --url: string@none     # Install the given package from this URL
        | --path: path           # Install the given package from this local path
    )?
    (
        --tag: string@none       # Install a specific tag
        | --rev: string@none     # Update to a specific git rev
        | --branch: string@none  # Update to a specific git branch
    )?
    --features: string@none      # Adds a dependency with a specific feature
    --force                      # Force the installation
    --python: string@none        # The Python version to use
    --help(-h)                   # Print help
]

# Uninstall a global tool.
export extern "rye uninstall" [
    ...package: string@none  # The packages to uninstall
    (
        --verbose(-v)        # Verbose diagnostics
        | --quiet(-q)        # No output
    )?
    --help(-h)               # Print help
]

# List the packages installed in the virtualenv.
export extern "rye list" [
    --pyproject: path  # Use this pyproject.toml file
    --help(-h)         # Print help
]

# Build a PEP 508 requirement string from its parts.
export extern "rye make-req" [
    ...requirement: string@none  # The PEP 508 requirement strings
    --help(-h)                   # Print help
]

# Fetch a Python toolchain.
export extern "rye fetch" [
    --help(-h)  # Print help
]
