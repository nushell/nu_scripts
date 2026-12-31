# Completions for rye, written in the completion language.
#
# rye manages Python projects. `rye run` completes the project's scripts, `rye remove` and
# `rye lock --update` its dependencies, `--optional` its extras and `--package` the members of
# the workspace, all from pyproject.toml; they refresh when it changes.

# --- Sources ---

const RYE_BUILD_SYSTEMS = [hatchling setuptools flit pdm maturin]
const RYE_KEYRING_PROVIDERS = [disabled subprocess]
const RYE_SHELLS = [bash elvish fish powershell zsh nushell]
const RYE_BUMPS = [major minor patch]

const RYE_PINS = {
    equal: "Pin exact version (==)"
    tilde-equal: "Pin compatible release (~=)"
    greater-than-equal: "Pin minimum version (>=)"
    exact: "Alias of `equal` (==)"
    "==": "Pin exact version (==)"
    eq: "Alias of `equal` (==)"
    tilde: "Alias of `tilde-equal` (~=)"
    compatible: "Alias of `tilde-equal` (~=)"
    "~=": "Pin compatible release (~=)"
    ">=": "Pin minimum version (>=)"
    ge: "Alias of `greater-than-equal` (>=)"
    gte: "Alias of `greater-than-equal` (>=)"
}

const RYE_CONFIG_KEYS = [
    [key kind description];
    [default.requires-python str "Default `requires-python` constraint for new projects"]
    [default.toolchain str "Default Python toolchain version"]
    [default.build-system str "Default build backend (hatchling, setuptools, flit, pdm, maturin)"]
    [default.license str "Default SPDX license identifier"]
    [default.author str "Default author (`Name <email>`)"]
    [default.dependency-operator str "Default version pin operator (`>=`, `~=`, `==`)"]
    [behavior.autosync bool "Automatically sync virtualenv after `add` and `remove`"]
    [behavior.global-python bool "Enable global Python shims outside projects"]
    [behavior.force-rye-managed bool "Always prefer Rye-managed Python over system Python"]
    [behavior.venv-mark-sync-ignore bool "Write cloud-sync ignore markers inside `.venv`"]
    [behavior.use-uv bool "Use uv for dependency resolution and installation"]
    [behavior.fetch-with-build-info bool "Fetch full Python build metadata archives"]
    [proxy.http str "HTTP proxy URL"]
    [proxy.https str "HTTPS proxy URL"]
]

# Known global config keys for `rye config`.
@refresh once
def rye-config-keys []: nothing -> table<key: string, description: string> {
    $RYE_CONFIG_KEYS | select key description
}

# Boolean global config keys for `rye config --set-bool`.
@refresh once
def rye-config-bool-keys []: nothing -> table<key: string, description: string> {
    $RYE_CONFIG_KEYS | where kind == bool | select key description
}

# Registered Python toolchains from `rye toolchain list --format json`.
@refresh 30sec
def rye-installed-toolchains []: nothing -> table<value: string, description: string> {
    try {
        let out = ^rye toolchain list --format json | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout
        | from json
        | each {|t| {value: $t.name, description: ($t.path? | default 'installed toolchain')} }
    } catch { [] }
}

# Scripts `rye run` can execute: `tool.rye.scripts` and `project.scripts`.
@refresh --watch [pyproject.toml]
export def rye-scripts [--pyproject: path]: nothing -> table<value: string, description: string> {
    let project = try { open ($pyproject | default pyproject.toml) } catch { return [] }
    let rye = $project | get -o tool.rye.scripts | default {} | transpose value description
    | each {|s|
        let desc = if ($s.description | describe) =~ '^record' {
            $s.description | get -o cmd call chain | compact | first | default '' | into string
        } else {
            $s.description | into string
        }
        {value: $s.value, description: $desc}
    }
    let entry = $project | get -o project.scripts | default {} | transpose value description
    | each {|s| {value: $s.value, description: ($s.description | into string)} }
    $rye ++ $entry | uniq-by value
}

# Optional dependency extra groups (`project.optional-dependencies`).
@refresh --watch [pyproject.toml]
def rye-extras [--pyproject: path]: nothing -> table<value: string, description: string> {
    try {
        open ($pyproject | default pyproject.toml)
        | get -o project.optional-dependencies
        | default {}
        | transpose value deps
        | each {|r| {value: $r.value, description: $"($r.deps | length) dependencies"} }
    } catch { [] }
}

# Direct dependencies declared in pyproject.toml (`project.dependencies`, `optional-dependencies`, `tool.rye.dev-dependencies`).
@refresh --watch [pyproject.toml]
export def rye-dependencies [--pyproject: path]: nothing -> table<value: string, description: string> {
    try {
        let p = open ($pyproject | default pyproject.toml)
        let main = $p | get -o project.dependencies | default [] | each {|d| {spec: $d, kind: 'dependency'} }
        let dev = $p | get -o tool.rye.dev-dependencies | default [] | each {|d| {spec: $d, kind: 'dev-dependency'} }
        let opt = $p | get -o project.optional-dependencies | default {} | items {|g, deps|
            $deps | each {|d| {spec: $d, kind: $"optional:($g)"} }
        } | flatten
        $main ++ $dev ++ $opt
        | each {|d|
            let name = $d.spec | parse --regex '^(?<n>[A-Za-z0-9][A-Za-z0-9._-]*)' | get 0?.n? | default ''
            {value: $name, description: $"($d.spec) · ($d.kind)"}
        }
        | where value != ''
        | uniq-by value
    } catch { [] }
}

# Workspace member package names (`tool.rye.workspace.members`).
@refresh --watch [pyproject.toml]
export def rye-packages [--pyproject: path]: nothing -> table<value: string, description: string> {
    try {
        let root_file = $pyproject | default pyproject.toml
        let root_dir = $root_file | path expand | path dirname
        open $root_file
        | get -o tool.rye.workspace.members
        | default []
        | each {|pat| glob ($root_dir | path join $pat | into string) }
        | flatten
        | each {|dir|
            try {
                let name = open ($dir | path join pyproject.toml) | get project.name
                {value: $name, description: ($dir | path relative-to $root_dir)}
            } catch { null }
        }
        | compact
        | uniq-by value
    } catch { [] }
}

# Shared verbosity and help options.
type rye-output-flags = (
    (
        --verbose(-v)  # Enable verbose diagnostics
        | --quiet(-q)  # Suppress all output
    )?
    --help(-h)         # Print help
)

# Shared resolver flags for `add`, `remove`, `lock`, `sync`, and `test`.
type rye-resolver-flags = (
    --pre                                              # Include pre-releases during resolution
    --with-sources                                     # Record index source URLs in lockfile
    --generate-hashes                                  # Generate package hashes in lockfile
    --keyring-provider: string@$RYE_KEYRING_PROVIDERS  # Credential lookup provider (default disabled)
)

# Shared git/source requirement options for `add`, `install`, `tools install`, and `make-req`.
type rye-req-source-flags = (
    (
        --git: string       # Install the given package from this git repository
        | --url: string     # Install the given package from this URL
        | --path: path      # Install the given package from this local path
    )?
    --absolute              # Force non-interpolated absolute local paths (with --path)
    (
        --tag: string       # Check out specific Git tag (with --git)
        | --rev: string     # Check out specific Git revision (with --git)
        | --branch: string  # Check out specific Git branch (with --git)
    )?
    --features*: string     # Adds a dependency with a specific feature
)

# --- rye ---

# An experimental package management solution for Python.
export extern rye [
    --env-file*: path  # Load environment variables from `.env` file (repeatable)
]

# Show help or print version details.
export extern rye [
    (
        --help(-h)   # Print help
        | --version  # Print version and platform info
    )
]

# Add a dependency to the project.
export extern "rye add" [
    ...packages: string                  # PEP 508 packages to add
    ...rye-req-source-flags
    (
        --dev(-d)                        # Add this as dev dependency
        | --excluded                     # Add this as an excluded dependency that will not be installed even if it's a sub dependency
        | --optional: string@rye-extras  # Add this to an optional dependency group
    )?
    --pin: string@$RYE_PINS              # Pin operator
    --[no-]sync                          # Runs `sync` even if auto-sync is disabled
    ...rye-resolver-flags
    ...rye-output-flags
]

# Build a package for distribution.
export extern "rye build" [
    --sdist                                    # Build a source distribution
    --wheel                                    # Build a wheel
    (
        --all(-a)                              # Build all workspace packages
        | --package(-p)*: string@rye-packages  # Build a specific package
    )?
    --out(-o): directory                       # Write the distributions to this directory
    --pyproject: path                          # Use this pyproject.toml file
    --clean(-c)                                # Clean output directory before building
    ...rye-output-flags
]

# Read and change the global configuration.
@at-most-one [--show-path --format]
@at-most-one [--show-path --get]
@at-most-one [--show-path --set]
@at-most-one [--show-path --set-int]
@at-most-one [--show-path --set-bool]
@at-most-one [--show-path --unset]
export extern "rye config" [
    --show-path                           # Print the path to the config
    --format: string@[json]               # Request parseable output format rather than lines
    --get*: string@rye-config-keys.key    # Reads a config key
    --set*: [key: string@rye-config-keys.key "=" value: text]  # Sets a config key to a string
    --set-int*: [key: string@rye-config-keys.key "=" value: int]  # Sets a config key to an integer
    --set-bool*: [key: string@rye-config-bool-keys.key "=" value: string@[true false]]  # Sets a config key to a bool
    --unset*: string@rye-config-keys.key  # Remove a config key
    --help(-h)                            # Print help
]

# Fetch a Python toolchain.
export extern "rye fetch" [
    version?: string          # Toolchain version to fetch (e.g. `cpython@3.12`)
    --force(-f)               # Re-fetch toolchain even if already installed
    --target-path: directory  # Custom destination directory for toolchain
    --[no-]build-info         # Fetch full Python build info archive
    ...rye-output-flags
]

# Format the code with ruff.
export extern "rye fmt(format)" [
    ...paths: path                             # Files or directories to format
    (
        --all(-a)                              # Perform the operation on all packages
        | --package(-p)*: string@rye-packages  # Perform the operation on a specific package
    )?
    --pyproject: path                          # Use this pyproject.toml file
    --check                                    # Run format in check mode
    ...rye-output-flags
    --
    ...extra_args: string                      # Extra arguments forwarded to `ruff format`
]

# Create a new project.
@at-most-one [--no-import --requirements]
@at-most-one [--no-import --dev-requirements]
export extern "rye init" [
    path?: directory                           # Where to place the project (defaults to current path . )
    (
        --lib                                  # Generate a library project (default)
        | --script                             # Generate an executable project
    )?
    --min-py: string                           # Minimal Python version supported by this project
    --py(-p): string                           # Python version to use for the virtualenv
    --no-readme                                # Do not create a readme
    --no-pin                                   # Do not create .python-version file (requires-python will be used)
    --build-system: string@$RYE_BUILD_SYSTEMS  # Which build system should be used (defaults to hatchling)?
    --license: string                          # Which license should be used (SPDX identifier)?
    --name: string                             # The name of the package
    --private                                  # Set "Private :: Do Not Upload" classifier, used for private projects
    --no-import                                # Don't import from setup.cfg, setup.py, or requirements files
    --virtual                                  # A virtual package: it has dependencies but is not installed or published itself
    --requirements(-r)*: path                  # Requirements files to initialize pyproject.toml with
    --dev-requirements*: path                  # Development requirements files to initialize pyproject.toml with
    ...rye-output-flags
]

# Install a package as a global tool.
export extern "rye install" [
    requirement: string                                # Package name to install globally
    ...rye-req-source-flags
    --include-dep*: string                             # Additional package whose scripts should be shimmed
    --extra-requirement*: string                       # Extra PEP 508 dependency to install into tool venv
    --python(-p): string                               # The Python version to use
    --force(-f)                                        # Force the installation
    --keyring-provider: string@$RYE_KEYRING_PROVIDERS  # Credential lookup provider
    ...rye-output-flags
]

# Lint the code with ruff.
export extern "rye lint(check)" [
    ...paths: path                             # Files or directories to lint
    (
        --all(-a)                              # Perform the operation on all packages
        | --package(-p)*: string@rye-packages  # Perform the operation on a specific package
    )?
    --pyproject: path                          # Use this pyproject.toml file
    --fix                                      # Apply fixes
    ...rye-output-flags
    --
    ...extra_args: string                      # Extra arguments forwarded to `ruff check`
]

# List the packages installed in the virtualenv.
export extern "rye list" [
    --pyproject: path  # Use this pyproject.toml file
    --help(-h)         # Print help
]

# Update the lock files without installing.
export extern "rye lock" [
    --update*: string@rye-dependencies  # Update the locked dependencies
    --update-all                        # Upgrade all packages to latest compatible versions
    --features*: string@rye-extras      # Enable extra features while locking
    --all-features                      # Enable all extra features while locking
    --universal                         # Generate cross-platform universal lockfile
    --reset                             # Ignore prior lockfile versions when resolving
    --pyproject: path                   # Use this pyproject.toml file
    ...rye-resolver-flags
    ...rye-output-flags
]

# Build a PEP 508 requirement string from its parts.
export extern "rye make-req" [
    ...requirements: string  # Base package names or specifiers
    ...rye-req-source-flags
    --help(-h)               # Print help
]

# Pin a Python version to the project.
export extern "rye pin" [
    version: string              # The Python version to pin to
    --relaxed                    # Write relaxed `major.minor` pin instead of exact patch
    --no-update-requires-python  # Do not update `requires-python` in `pyproject.toml`
    --pyproject: path            # Use explicit `pyproject.toml` file
    --help(-h)                   # Print help
]

# Publish packages to a package repository.
export extern "rye publish" [
    ...dist: path             # Distribution files to upload (default `dist/*`)
    --repository(-r): string  # The repository to publish to
    --repository-url: string  # Explicit upload endpoint URL
    --username(-u): string    # The username to use
    --token: string           # The token to use
    --sign                    # Sign artifacts with GPG before upload
    --identity(-i): string    # GPG identity to sign with
    --cert: path              # Alternate CA certificate bundle
    --skip-existing           # Ignore files that already exist on the repository
    --yes(-y)                 # Skip the confirmation prompt
    ...rye-output-flags
]

# Remove dependencies from the project.
export extern "rye remove" [
    ...packages: string@rye-dependencies  # Packages to remove
    (
        --dev(-d)                         # Remove from `dev-dependencies`
        | --optional: string@rye-extras   # Remove from optional dependency extra group
    )?
    --[no-]sync                           # Sync or skip syncing virtualenv after removal
    --pyproject: path                     # Use this pyproject.toml file
    ...rye-resolver-flags
    ...rye-output-flags
]

# Run a script or an installed command.
@options-first
export extern "rye run" [
    script?: string@rye-scripts  # The script to run
    ...args: string              # Arguments passed to the script
    --list(-l)                   # List all commands
    --pyproject: path            # Use this pyproject.toml file
    --help(-h)                   # Print help
]

# Run any command inside the project's virtualenv.
export extern "rye run" [
    --list(-l)                  # List all commands
    --pyproject: path           # Use this pyproject.toml file
    --help(-h)                  # Print help
    ...command: string@command  # Command and arguments to run in virtualenv
]

# Spawn a shell with the virtualenv activated (deprecated).
export extern "rye shell" [
    --pyproject: path  # Use this pyproject.toml file
    ...rye-output-flags
]

# Manage rye itself.
export extern "rye self" [
    --help(-h)  # Print help
]

# Print shell completions for rye.
export extern "rye self completion" [
    --shell(-s): string@$RYE_SHELLS  # The shell (default bash)
    --help(-h)                       # Print help
]

# Perform initial bootstrap installation of `rye`.
export extern "rye self install" [
    --yes(-y)                    # Skip interactive confirmation prompts
    --toolchain: path            # Register local Python binary before bootstrap
    --toolchain-version: string  # Toolchain version to bootstrap with
    --[no-]modify-path           # Modify shell `PATH` configuration
    --help(-h)                   # Print help
]

# Update rye to the latest version.
export extern "rye self update" [
    --version: string       # Update to this version
    (
        --tag: string       # Update to this tag
        | --rev: string     # Update to this git revision
        | --branch: string  # Update to this git branch
    )?
    --force                 # Force the update
    --help(-h)              # Print help
]

# Uninstall rye.
export extern "rye self uninstall" [
    --yes(-y)   # Don't ask for confirmation
    --help(-h)  # Print help
]

# Print the state of the project.
export extern "rye show" [
    --installed-deps   # Also list packages installed in virtualenv
    --pyproject: path  # Use this pyproject.toml file
    --help(-h)         # Print help
]

# Update the virtualenv to match the lock files.
export extern "rye sync" [
    --force(-f)                         # Force the virtualenv to be recreated
    --no-dev                            # Do not install the development dependencies
    --no-lock                           # Do not update the lock file
    --update*: string@rye-dependencies  # Update the dependencies before syncing
    --update-all                        # Upgrade all packages before syncing
    --features*: string@rye-extras      # Enable extra features
    --all-features                      # Enable all extra features
    --universal                         # Lock for all platforms
    --reset                             # Ignore prior locked versions when resolving
    --pyproject: path                   # Use this pyproject.toml file
    ...rye-resolver-flags
    ...rye-output-flags
]

# Run the tests with pytest.
export extern "rye test" [
    (
        --all(-a)                              # Perform the operation on all packages
        | --package(-p)*: string@rye-packages  # Perform the operation on a specific package
    )?
    --pyproject: path                          # Use this pyproject.toml file
    --no-capture(-s)                           # Don't capture the test output
    ...rye-resolver-flags
    ...rye-output-flags
    --
    ...extra_args: string                      # Extra arguments forwarded to `pytest`
]

# Manage Python toolchains.
export extern "rye toolchain" [
    --help(-h)  # Print help
]

# Fetch a Python toolchain.
export extern "rye toolchain fetch" [
    version?: string          # The version to fetch, such as cpython@3.12
    --force(-f)               # Fetch it again even if it is present
    --target-path: directory  # Custom destination directory for toolchain
    --[no-]build-info         # Fetch full Python build info archive
    ...rye-output-flags
]

# List the fetched toolchains.
export extern "rye toolchain list" [
    --include-downloadable   # Also list the toolchains that can be fetched
    --format: string@[json]  # Output format
    --help(-h)               # Print help
]

# Register a Python binary as a toolchain.
export extern "rye toolchain register" [
    path: path          # The Python binary
    --name(-n): string  # Name of the toolchain
    --help(-h)          # Print help
]

# Remove a toolchain.
export extern "rye toolchain remove" [
    version: string@rye-installed-toolchains  # The toolchain to remove
    --force(-f)                               # Remove even if currently in use
    --help(-h)                                # Print help
]

# Manage global tools.
export extern "rye tools" [
    --help(-h)  # Print help
]

# Install a package as a global tool.
export extern "rye tools install" [
    requirement: string                                # Package name to install globally
    ...rye-req-source-flags
    --include-dep*: string                             # Additional package whose scripts should be shimmed
    --extra-requirement*: string                       # Extra PEP 508 dependency to install into tool venv
    --python(-p): string                               # Python version to use
    --force(-f)                                        # Reinstall the tool if it is installed
    --keyring-provider: string@$RYE_KEYRING_PROVIDERS  # Credential lookup provider
    ...rye-output-flags
]

# Uninstall a global tool.
export extern "rye tools uninstall" [
    name: string  # Installed tool package to remove
    ...rye-output-flags
]

# List the installed tools.
export extern "rye tools list" [
    --include-scripts(-s)  # Also show the scripts each tool installed
    --include-version(-v)  # Also show the version of each tool
    --help(-h)             # Print help
]

# Uninstall a global tool.
export extern "rye uninstall" [
    name: string  # Installed tool package to remove
    ...rye-output-flags
]

# Get or bump the project version in `pyproject.toml`.
export extern "rye version" [
    version?: string               # Explicit version string to set
    --bump(-b): string@$RYE_BUMPS  # Semantic version component to bump
    --help(-h)                     # Print help
]
