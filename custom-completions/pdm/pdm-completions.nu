# Completions for pdm, written in the completion language.
#
# pdm manages Python packages and dependencies. Dependency groups (`-G`), dependencies (`remove`,
# `update`) and scripts (`run`) come from pyproject.toml (of the project `--project` names) and
# refresh when it changes.

# --- Sources ---

const PDM_CACHE_TYPES = [hashes http wheels metadata packages]
const PDM_EXPORT_FORMATS = [requirements pylock]
const PDM_IMPORT_FORMATS = [pipfile poetry flit setuppy requirements pylock uv]
const PDM_BUILD_BACKENDS = [pdm-backend setuptools flit-core hatchling meson-python scikit-build-core maturin]
const PDM_VENV_BACKENDS = [virtualenv venv conda uv]
const PDM_SHELLS = [bash zsh fish powershell]
const PDM_PEP582_SHELLS = [AUTO bash zsh fish tcsh csh powershell cmd]
const PDM_LOCK_STRATEGIES = [
    cross_platform
    no_cross_platform
    static_urls
    no_static_urls
    direct_minimal_versions
    no_direct_minimal_versions
    inherit_metadata
    no_inherit_metadata
]

const PDM_CONFIG_SETTINGS = [
    [key description values];
    [cache_dir "Root directory of cached files" []]
    [log_dir "Root directory of log files" []]
    [check_update "Check automatically for newer PDM versions" [true false]]
    [build_isolation "Isolate PEP 517 build environments" [true false]]
    [request_timeout "Network request timeout in seconds" [15 30 60]]
    [use_uv "Use uv for faster resolution and installation" [true false]]
    [lock.format "Lockfile format" [pdm pylock]]
    [global_project.fallback "Use global project if no local project exists" [true false]]
    [global_project.fallback_verbose "Print notice when falling back to global project" [true false]]
    [global_project.path "Path to global project directory" []]
    [global_project.user_site "Install packages into user site-packages" [true false]]
    [strategy.update "Default package update strategy" [reuse eager all reuse-installed]]
    [strategy.save "Default version specifier strategy on `pdm add`" [minimum compatible safe_compatible exact wildcard]]
    [strategy.exclude_newer "Exclude packages uploaded after UTC timestamp or duration" []]
    [strategy.resolve_max_rounds "Maximum resolution rounds" [10000]]
    [strategy.inherit_metadata "Inherit groups and markers from parent dependencies" [true false]]
    [install.parallel "Perform installations and removals in parallel" [true false]]
    [install.cache "Cache wheel installations and link into environment" [true false]]
    [install.cache_method "Filesystem linking mode for cached wheels" [symlink hardlink]]
    [python.providers "Comma-separated provider names for findpython" []]
    [python.use_pyenv "Search pyenv interpreters" [true false]]
    [python.use_venv "Prefer virtual environments when available" [true false]]
    [python.use_python_version "Respect `.python-version` files" [true false]]
    [python.auto_install "Automatically install matching Python when missing" [true false]]
    [python.install_root "Directory where PDM installs managed Pythons" []]
    [pypi.url "Default PyPI Simple API URL" ["https://pypi.org/simple"]]
    [pypi.verify_ssl "Verify TLS certificates for PyPI" [true false]]
    [pypi.ignore_stored_index "Ignore additional indexes configured in config" [true false]]
    [pypi.json_api "Query PyPI JSON API for metadata" [true false]]
    [venv.location "Parent directory for centralized virtualenvs" []]
    [venv.backend "Default backend used to create virtualenvs" [virtualenv venv conda uv]]
    [venv.in_project "Create `.venv` inside project root" [true false]]
    [venv.prompt "Custom prompt template for virtualenvs" []]
    [venv.with_pip "Install pip inside newly created virtualenvs" [true false]]
]

# Read `pyproject.toml` of `--project` (or of the working directory).
def pdm-pyproject [project?: path]: nothing -> record {
    try { open (($project | default .) | path join pyproject.toml) } catch { {} }
}

# Known PDM configuration keys.
@refresh once
def pdm-config-keys []: nothing -> table<key: string, description: string> {
    $PDM_CONFIG_SETTINGS | select key description
}

# Known values for PDM configuration keys, narrowed by `key`.
@refresh once
def pdm-config-values []: nothing -> table<key: string, value: string, description: string> {
    $PDM_CONFIG_SETTINGS
    | each {|s|
        $s.values | each {|v|
            {key: $s.key, value: ($v | into string), description: $s.description}
        }
    }
    | flatten
}

# Dependency groups in `pyproject.toml` (`dependency-groups`, `tool.pdm.dev-dependencies`, `project.optional-dependencies`).
@refresh --watch [pyproject.toml]
export def pdm-current-groups [--project(-p): path]: nothing -> table<value: string, description: string> {
    let p = pdm-pyproject $project
    let dg = $p | get -o dependency-groups | default {} | columns | each {|g| {value: $g, description: 'PEP 735 dependency group'} }
    let dev = $p | get -o tool.pdm.dev-dependencies | default {} | columns | each {|g| {value: $g, description: 'PDM dev dependency group'} }
    let opt = $p | get -o project.optional-dependencies | default {} | columns | each {|g| {value: $g, description: 'Optional extra group'} }
    [{value: ':all', description: 'Select all groups'}] ++ $dg ++ $dev ++ $opt | uniq-by value
}

# Direct dependencies declared in `pyproject.toml`.
@refresh --watch [pyproject.toml]
export def pdm-dependencies [--project(-p): path]: nothing -> table<value: string, description: string> {
    let p = pdm-pyproject $project
    let main = $p | get -o project.dependencies | default []
    let opt = $p | get -o project.optional-dependencies | default {} | values | flatten
    let dg = $p | get -o dependency-groups | default {} | values | flatten | where {|d| ($d | describe) == string }
    let dev = $p | get -o tool.pdm.dev-dependencies | default {} | values | flatten
    $main ++ $opt ++ $dg ++ $dev
    | each {|d|
        let name = $d | parse --regex '^(?<n>[A-Za-z0-9][A-Za-z0-9._-]*)' | get 0?.n? | default ''
        {value: $name, description: $d}
    }
    | where value != ''
    | uniq-by value
}

# Scripts defined in `tool.pdm.scripts`.
@refresh --watch [pyproject.toml]
export def pdm-current-scripts [--project(-p): path]: nothing -> table<value: string, description: string> {
    try {
        let p = pdm-pyproject $project
        let pdm_tasks = (
            $p
            | get -o tool.pdm.scripts
            | default {}
            | transpose name spec
            | where not ($it.name | str starts-with '_')
            | each {|r|
                let desc = if ($r.spec | describe) == string {
                    $r.spec
                } else {
                    $r.spec | get -o help cmd shell call composite | compact | first | default '' | to text
                }
                {value: $r.name, description: $desc}
            }
        )
        let entrypoints = (
            $p
            | get -o project.scripts
            | default {}
            | transpose value description
        )
        $pdm_tasks ++ $entrypoints | uniq-by value
    } catch { [] }
}

# Hook/task names for `--skip` (`:all`, `:pre`, `:post`, plus script names).
@refresh --watch [pyproject.toml]
def pdm-skip-targets [--project(-p): path]: nothing -> table<value: string, description: string> {
    let builtins = [
        [value description];
        [":all" "Skip all hooks and tasks"]
        [":pre" "Skip all pre_* hooks"]
        [":post" "Skip all post_* hooks"]
    ]
    $builtins ++ (pdm-current-scripts --project $project) | uniq-by value
}

# Virtual environments associated with the project (`pdm venv list`).
@refresh 10sec
def pdm-venvs [--project(-p): path]: nothing -> table<value: string, description: string> {
    let proj_args = if $project != null { [-p ($project | into string)] } else { [] }
    try {
        let out = ^pdm ...$proj_args venv list | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout
        | lines
        | parse --regex '^\s*\*?\s*(?<value>[A-Za-z0-9._-]+):\s*(?<description>.+)$'
    } catch { [] }
}

# Python interpreters installed or discoverable via `pdm python list`.
@refresh 30sec
def pdm-pythons []: nothing -> table<value: string, description: string> {
    try {
        let out = ^pdm python list | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout
        | lines
        | parse --regex '^(?<value>\S+)\s+\((?<description>[^)]+)\)$'
    } catch { [] }
}

# Shared verbosity and project selection flags (`BaseCommand.arguments` + root flags).
type pdm-base-flags = (
    (
        --verbose(-v)*              # More detailed output (repeatable)
        | --quiet(-q)               # Suppress output
    )?
    (
        --global(-g)                # Use the global project
        | --project(-p): directory  # Directory of the project (default: the working directory)
    )?
    --config(-c): path              # Alternate configuration file
    --no-cache                      # Disable cache for this command
    --ignore-python(-I)             # Ignore interpreter saved in `.pdm-python`
    --non-interactive(-n)           # Do not prompt interactively; use defaults
    --help(-h)                      # Show help message and exit
)

# Shared installation and build flags (`install_group` + `lockfile` + `venv` + `skip`).
type pdm-install-flags = (
    --lockfile(-L): path                        # Lock file to use (default pdm.lock)
    --venv: string@pdm-venvs                    # Run in the virtualenv of this name
    --skip(-k)*: list<string@pdm-skip-targets>  # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --no-editable                               # Install packages as non-editable
    --no-self                                   # Do not install the current project itself
    --fail-fast(-x)                             # Abort on first installation error
    --no-isolation                              # Build without isolation from the current environment
    --config-setting(-C)*: [key: text ("=" value: text)?]  # Build backend setting (`key=value`)
    --override*: path                           # Constraint file in pip-requirements format (repeatable)
)

# Shared resolution and version-saving flags (`add`, `update`).
type pdm-resolve-flags = (
    --frozen-lockfile(--no-lock)    # Do not create or update lockfile
    (
        --save-compatible           # Save compatible version specifiers (`~=`)
        | --save-safe-compatible    # Save safe compatible version specifiers
        | --save-wildcard           # Save wildcard version specifiers (`*`)
        | --save-exact              # Save exact version specifiers (`==`)
        | --save-minimum            # Save minimum version specifiers (`>=`)
    )?
    (
        --update-reuse              # Reuse pinned versions already in lockfile
        | --update-eager            # Update target packages and transitive dependencies
        | --update-all              # Update all dependencies and sub-dependencies
        | --update-reuse-installed  # Reuse already-installed package versions
    )?
    (
        --pre(--prerelease)         # Allow pre-releases
        | --stable                  # Only allow stable versions to be pinned
    )?
    --unconstrained(-u)             # Ignore existing version constraints in `pyproject.toml`
)

# Shared dependency-group selection flags (`groups_group`).
type pdm-group-flags = (
    --group(-G --with)*: list<string@pdm-current-groups>  # Dependency group to select (repeatable)
    --without*: list<string@pdm-current-groups>    # Exclude specified dependency groups
    --no-default                                   # Exclude default `project.dependencies`
    (
        --dev(-d)                                  # Select the dev dependencies
        | --prod(--production)                     # Exclude dev dependencies
    )?
)

# --- pdm ---

# A modern Python package and dependency manager.
export extern pdm [
    ...pdm-base-flags
    --pep582?: string@$PDM_PEP582_SHELLS  # Print the shell code that enables PEP 582
]

# Print version or help.
export extern pdm [
    (
        --version(-V)  # Print the version
        | --help(-h)   # Print help
    )
]

# Add packages to pyproject.toml and install them.
export extern "pdm add" [
    ...packages: string                     # Packages to add
    ...pdm-base-flags
    ...pdm-install-flags
    ...pdm-resolve-flags
    --editable(-e)*: path                   # Local or VCS editable requirement (repeatable)
    --dev(-d)                               # Select the dev dependencies
    --group(-G): string@pdm-current-groups  # Dependency group to add into
    --no-sync                               # Write `pyproject.toml`/lockfile without syncing environment
    --dry-run                               # Show planned changes without modifying files
]

# Build distributions of the project.
export extern "pdm build" [
    ...pdm-base-flags
    --no-isolation                              # Build without isolation from the current environment
    --skip(-k)*: list<string@pdm-skip-targets>  # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --no-sdist                                  # Don't build a source distribution
    --no-wheel                                  # Don't build a wheel
    --dest(-d): directory                       # Directory to write the distributions to
    --no-clean                                  # Don't clean the target directory first
    --config-setting(-C)*: [key: text ("=" value: text)?]  # Setting for the build backend: key=value
]

# Manage the cache.
export extern "pdm cache" [
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Clear the cache.
export extern "pdm cache clear" [
    type?: string@$PDM_CACHE_TYPES  # Cache category to clear (all if omitted)
    (
        --verbose(-v)*              # More detailed output (repeatable)
        | --quiet(-q)               # Suppress output
    )?
    --help(-h)                      # Show help message and exit
]

# Remove files from the cache.
export extern "pdm cache remove" [
    pattern: string     # Filename glob pattern to remove
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# List the files in the cache.
export extern "pdm cache list" [
    pattern?: string    # Filename glob pattern to filter by (default `*`)
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Show information about the cache.
export extern "pdm cache info" [
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Generate a shell completion script for PDM.
export extern "pdm completion" [
    shell?: string@$PDM_SHELLS  # Shell name (guessed from `$SHELL` if omitted)
    --help(-h)                  # Show help message and exit
]

# Show or change the configuration.
export extern "pdm config" [
    key?: string@pdm-config-keys.key        # Configuration key to read or update
    value?: string@pdm-config-values.value  # New configuration value
    ...pdm-base-flags
    --local(-l)                             # Change the project-local configuration
    --delete(-d)                            # Delete the configuration key
    --edit(-e)                              # Open the configuration in an editor
]

# Export the locked packages to another format.
export extern "pdm export" [
    ...pdm-base-flags
    ...pdm-group-flags
    --lockfile(-L): path                      # Lock file to use (default pdm.lock)
    --format(-f): string@$PDM_EXPORT_FORMATS  # Output format
    --without-hashes(--no-hashes)             # Don't include artifact hashes
    --no-markers                              # Omit environment markers (deprecated)
    --no-extras                               # Strip extras from exported requirements
    --output(-o): path                        # Write the output to this file
    --pyproject                               # Read packages from pyproject.toml instead of the lock file
    --expandvars                              # Expand environment variables in requirements
    (
        --self                                # Include the current project itself
        | --editable-self                     # Include the current project as editable (`-e .`)
    )?
]

# Fix the project configuration.
export extern "pdm fix" [
    problem?: string  # Specific problem name to fix (all if omitted)
    ...pdm-base-flags
    --dry-run         # Show what would change without changing anything
]

# Import the project metadata from another format.
export extern "pdm import" [
    filename: path                            # Source file to import (e.g. `Pipfile`, `requirements.txt`)
    ...pdm-base-flags
    --dev(-d)                                 # Select the dev dependencies
    --group(-G): string@pdm-current-groups    # Dependency group to import into
    --format(-f): string@$PDM_IMPORT_FORMATS  # Output format
]

# Show information about the project.
export extern "pdm info" [
    ...pdm-base-flags
    --venv: string@pdm-venvs  # Inspect named virtual environment
    (
        --python              # Python interpreter or version to use
        | --where             # Print the project root
        | --packages          # Show only these packages
        | --env               # Print the environment markers
        | --json              # Print as JSON
    )?
]

# Create a pyproject.toml for pdm.
export extern "pdm init" [
    ...pdm-base-flags
    --skip(-k)*: list<string@pdm-skip-targets>  # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --non-interactive(-n)                       # Don't ask questions
    --python: string@pdm-pythons                # Python interpreter or version to use
    (
        --dist                                  # Create an installable distribution package
        | --lib                                 # Create a library project
    )?
    --backend: string@$PDM_BUILD_BACKENDS       # Backend of the virtualenv
    --license: string                           # SPDX license identifier
    --name: string                              # Project name
    --project-version: string                   # Initial project version
    --no-git                                    # Do not initialize a Git repository
    --overwrite(-r)                             # Overwrite existing files
    (
        --copier                                # Use copier to apply the template
        | --cookiecutter                        # Use cookiecutter to apply the template
    )?
    template?: path                             # Template to start from
    ...generator_args: string                   # Arguments for the template generator
]

# Install the dependencies of the lock file.
export extern "pdm install" [
    ...pdm-base-flags
    ...pdm-install-flags
    ...pdm-group-flags
    (
        --frozen-lockfile  # Do not create or update lockfile
        | --no-lock        # Don't update the lock file
    )?
    --dry-run              # Show planned operations without modifying environment
    --check                # Check that the lock file is up to date, and fail if not
    --plugins              # Also list or update the plugins
]

# List the packages installed in the environment.
export extern "pdm list" [
    ...patterns: string@pdm-dependencies        # Package name globs to filter by
    ...pdm-base-flags
    --venv: string@pdm-venvs                    # Run in the virtualenv of this name
    (
        --freeze                                # Print in requirements.txt format
        | --tree                                # Display dependency graph as a tree
        | --graph                               # Show as a graph
    )?
    (
        --csv                                   # Print as CSV
        | --json                                # Print as JSON
        | --markdown                            # Print as Markdown
    )?
    --reverse(-r)                               # Show reverse dependencies
    --resolve                                   # Resolve the requirements and show them
    --fields: list<string@[name version location licenses groups]>  # Fields to show, comma-separated
    --sort: list<string@[name version]>         # Sort the output by this field
    --include: list<string@pdm-current-groups>  # Include only the packages matching these patterns
    --exclude: list<string@pdm-current-groups>  # Leave out the packages matching these patterns
]

# Resolve and lock the dependencies.
export extern "pdm lock" [
    ...pdm-base-flags
    ...pdm-group-flags
    --lockfile(-L): path                                # Lock file to use (default pdm.lock)
    --no-isolation                                      # Build without isolation from the current environment
    --config-setting(-C)*: [key: text ("=" value: text)?]  # Build backend setting (`key=value`)
    --override*: path                                   # Constraint file in pip-requirements format
    --skip(-k)*: list<string@pdm-skip-targets>          # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --strategy(-S)*: list<string@$PDM_LOCK_STRATEGIES>  # Lockfile strategies (`no_` prefix disables)
    --no-cross-platform                                 # Lock only for the current platform
    --[no-]static-urls                                  # Deprecated alias of `-S [no_]static_urls`
    --refresh                                           # Refresh the cached content hashes in the lock file
    --check                                             # Check that the lock file is up to date, and fail if not
    (
        --update-reuse                                  # Reuse versions already pinned in lockfile
        | --update-reuse-installed                      # Reuse versions installed in environment
    )?
    --exclude-newer: string                             # Exclude releases newer than UTC timestamp or `Nd`/`Nh`/`Nw`
    --exclude-newer-override*: [package: string@pdm-dependencies "=" date: text]  # Per-package cutoff (`PACKAGE=DATE` or `PACKAGE=false`)
    --python: string                                    # Target Python version specifier (e.g. `>=3.10`)
    --platform: string                                  # Target platform (e.g. `linux`, `macos`, `manylinux_2_17_x86_64`)
    --implementation: string@[cpython pypy pyston]      # Target Python implementation
    --append                                            # Append target result to existing lockfile
]

# Create a new Python project at the target directory path.
export extern "pdm new" [
    project_path: path                          # Path at which to create the new project
    (
        --verbose(-v)*                          # Increase output detail
        | --quiet(-q)                           # Suppress output
    )?
    --skip(-k)*: list<string@pdm-skip-targets>  # Comma-separated hooks to skip
    --non-interactive(-n)                       # Use default answers without prompting
    --python: string@pdm-pythons                # Python version or path to use
    --dist(--lib)                               # Create an installable distribution package
    --backend: string@$PDM_BUILD_BACKENDS       # PEP 517 build backend
    --license: string                           # SPDX license identifier
    --name: string                              # Project name
    --project-version: string                   # Initial project version
    --no-git                                    # Do not initialize a Git repository
    --overwrite(-r)                             # Overwrite existing files
    (
        --copier                                # Generate from template with Copier
        | --cookiecutter                        # Generate from template with Cookiecutter
    )?
    template?: path                             # Local path or Git URL of project template
    --help(-h)                                  # Show help message and exit
]

# Check for outdated packages and latest available versions.
export extern "pdm outdated" [
    ...patterns: string@pdm-dependencies  # Package globs to check
    ...pdm-base-flags
    --json                                # Output outdated report in JSON format
    --include-sub                         # Include transitive sub-dependencies
]

# Build and publish the project to PyPI.
export extern "pdm publish" [
    ...pdm-base-flags
    --skip(-k)*: list<string@pdm-skip-targets>  # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --repository(-r): string                    # Repository name or URL to publish to
    --username(-u): string                      # Username for the repository
    --password(-P): string                      # Password for the repository
    --sign(-S)                                  # Sign the distributions with GPG
    --identity(-i): string                      # GPG identity to sign with
    --comment(-c): string                       # Comment for the uploaded distributions
    --no-build                                  # Don't build the distributions
    --dest(-d): directory                       # Directory holding built artifacts (default `dist`)
    --skip-existing                             # Ignore files already uploaded to repository
    (
        --no-verify-ssl                         # Disable TLS certificate verification
        | --no-very-ssl                         # Don't verify the repository's SSL certificate
    )?
    --ca-certs: path                            # CA certificates to trust
]

# Manage PDM-installed Python interpreters.
export extern "pdm python(py)" [
    --help(-h)  # Show help message and exit
]

# List all Python interpreters installed by PDM.
export extern "pdm python list" [
    (
        --verbose(-v)*  # Increase output detail
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Download and install a Python interpreter via PDM.
export extern "pdm python install" [
    version?: string    # Version request (e.g. `cpython@3.12.3`)
    --list(-l)          # List all downloadable Python versions
    --min               # Pick lowest matching version when `version` is omitted
    (
        --verbose(-v)*  # Increase output detail
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Remove a PDM-managed Python interpreter.
export extern "pdm python remove" [
    version: string@pdm-pythons  # Installed Python version to remove
    (
        --verbose(-v)*           # Increase output detail
        | --quiet(-q)            # Suppress output
    )?
    --help(-h)                   # Show help message and exit
]

# Link an external local Python interpreter into PDM.
export extern "pdm python link" [
    interpreter: path   # Path to Python interpreter executable
    --name: string      # Custom link name (e.g. `cpython@3.12-custom`)
    (
        --verbose(-v)*  # Increase output detail
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Search for a matching Python interpreter and print its path.
export extern "pdm python find" [
    request: string@pdm-pythons  # Version request (e.g. `3.12`, `cpython@3.13`)
    --managed                    # Search only PDM-managed installations
    (
        --verbose(-v)*           # Increase output detail
        | --quiet(-q)            # Suppress output
    )?
    --help(-h)                   # Show help message and exit
]

# Remove packages from pyproject.toml.
export extern "pdm remove" [
    ...packages: string@pdm-dependencies    # Packages to remove
    ...pdm-base-flags
    ...pdm-install-flags
    --frozen-lockfile(--no-lock)            # Do not update lockfile
    --dev(-d)                               # Select the dev dependencies
    --group(-G): string@pdm-current-groups  # Dependency group to remove from
    --no-sync                               # Only update the lock file, don't install
    --dry-run                               # Show planned removals without modifying environment
]

# Run a script or command in the project environment; the words after it are its own.
@options-first
export extern "pdm run" [
    script?: string@pdm-current-scripts         # Script or command to run
    ...args: string                             # Arguments for the script
    ...pdm-base-flags
    --skip(-k)*: list<string@pdm-skip-targets>  # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --venv: string@pdm-venvs                    # Run in the virtualenv of this name
    --list(-l)                                  # List the scripts
    --json(-j)                                  # Print as JSON
    --site-packages(-s)                         # Include the system site-packages
    --recreate                                  # Recreate isolated environment for PEP 723 scripts
    --env*: [name: string@env "=" value: text]  # Set environment variable (`KEY=VALUE`, repeatable)
    --env-file: path                            # Load environment variables from dotenv file
    --working-dir: directory                    # Working directory for the command
]

# Run an arbitrary command inside the project's environment.
export extern "pdm run" [
    ...pdm-base-flags
    --skip(-k)*: list<string@pdm-skip-targets>  # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --venv: string@pdm-venvs                    # Run in the virtualenv of this name
    --list(-l)                                  # List the scripts
    --json(-j)                                  # Print as JSON
    --site-packages(-s)                         # Include the system site-packages
    --recreate                                  # Recreate isolated environment for PEP 723 scripts
    --env*: [name: string@env "=" value: text]  # Set environment variable (`KEY=VALUE`, repeatable)
    --env-file: path                            # Load environment variables from dotenv file
    --working-dir: directory                    # Working directory for the command
    ...command: string@command                  # Command and arguments to run
]

# Search PyPI for packages.
export extern "pdm search" [
    query: string       # Search query string
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Manage pdm itself.
export extern "pdm self" [
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# List the packages in pdm's environment.
export extern "pdm self list" [
    --plugins           # Also list or update the plugins
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Install packages into pdm's environment.
export extern "pdm self add" [
    ...packages: string  # Packages to install into pdm
    --pip-args: string   # Arguments passed to pip
    (
        --verbose(-v)*   # More detailed output (repeatable)
        | --quiet(-q)    # Suppress output
    )?
    --help(-h)           # Show help message and exit
]

# Remove packages from pdm's environment.
export extern "pdm self remove" [
    ...packages: string  # Packages to remove from pdm
    --pip-args: string   # Arguments passed to pip
    --yes(-y)            # Don't ask for confirmation
    (
        --verbose(-v)*   # More detailed output (repeatable)
        | --quiet(-q)    # Suppress output
    )?
    --help(-h)           # Show help message and exit
]

# Update pdm.
export extern "pdm self update" [
    --head              # Show HEAD of the dependency graph
    --pre               # Allow pre-releases
    --no-frozen-deps    # Do not pin PDM's own dependencies to frozen versions
    --pip-args: string  # Arguments passed to pip
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Show a package's metadata.
export extern "pdm show" [
    package?: string@pdm-dependencies  # Package to show (default the project)
    ...pdm-base-flags
    --venv: string@pdm-venvs           # Run in the virtualenv of this name
    --name                             # Name of the virtualenv
    --version                          # Print the version
    --summary                          # Show the summary
    --license                          # Show the license
    --platform                         # Show the platform
    --keywords                         # Show the keywords
]

# Synchronize the environment with the lock file.
export extern "pdm sync" [
    ...pdm-base-flags
    ...pdm-install-flags
    ...pdm-group-flags
    (
        --clean               # Remove the packages not in the lock file
        | --only-keep(--clean-unselected)  # Remove packages that are not in the lock file
    )?
    --reinstall(-r)           # Reinstall the existing packages
    --dry-run                 # Show planned operations without modifying environment
]

# Update packages in the lock file.
export extern "pdm update" [
    ...packages: string@pdm-dependencies  # Specific packages to update (all if omitted)
    ...pdm-base-flags
    ...pdm-install-flags
    ...pdm-resolve-flags
    ...pdm-group-flags
    --top(-t)                             # Only update direct dependencies listed in `pyproject.toml`
    --dry-run(--outdated)                 # Show version diff without modifying lockfile
    --no-sync                             # Update lockfile without syncing environment
]

# Choose the Python interpreter of the project.
export extern "pdm use" [
    python?: string@pdm-pythons                 # Python interpreter or version
    ...pdm-base-flags
    --skip(-k)*: list<string@pdm-skip-targets>  # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    (
        --first(-f)                             # Use the first matching interpreter
        | --auto-install-min                    # Auto-install lowest matching interpreter if missing
        | --auto-install-max                    # Auto-install highest matching interpreter if missing
    )?
    --ignore-remembered(-i)                     # Ignore the remembered interpreter selection
    --no-version-file                           # Do not write `.python-version`
    --venv: string@pdm-venvs                    # Run in the virtualenv of this name
]

# Manage the virtualenvs.
export extern "pdm venv" [
    --project(-p): directory          # Project root directory
    (
        --path: string@pdm-venvs      # Print root directory of named virtualenv
        | --python: string@pdm-venvs  # Python interpreter or version to use
    )?
    --help(-h)                        # Show help message and exit
]

# Create a virtualenv.
export extern "pdm venv create" [
    python?: string@pdm-pythons            # Python interpreter or version
    --with(-w): string@$PDM_VENV_BACKENDS  # Install these optional groups
    --force(-f)                            # Force the operation
    --name(-n): string                     # Name of the virtualenv
    --with-pip                             # Install pip in the virtualenv
    (
        --verbose(-v)*                     # More detailed output (repeatable)
        | --quiet(-q)                      # Suppress output
    )?
    --help(-h)                             # Show help message and exit
    ...venv_args: string                   # Arguments for the virtualenv backend
]

# List the virtualenvs of the project.
export extern "pdm venv list" [
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]

# Remove a virtualenv.
export extern "pdm venv remove" [
    env: string@pdm-venvs  # Name of the virtualenv
    --yes(-y)              # Don't ask for confirmation
    (
        --verbose(-v)*     # More detailed output (repeatable)
        | --quiet(-q)      # Suppress output
    )?
    --help(-h)             # Show help message and exit
]

# Print the command that activates a virtualenv.
export extern "pdm venv activate" [
    env?: string@pdm-venvs  # Name of the virtualenv
    (
        --verbose(-v)*      # More detailed output (repeatable)
        | --quiet(-q)       # Suppress output
    )?
    --help(-h)              # Show help message and exit
]

# Remove every virtualenv of the project.
export extern "pdm venv purge" [
    --force(-f)         # Force the operation
    --interactive(-i)   # Choose interactively
    (
        --verbose(-v)*  # More detailed output (repeatable)
        | --quiet(-q)   # Suppress output
    )?
    --help(-h)          # Show help message and exit
]
