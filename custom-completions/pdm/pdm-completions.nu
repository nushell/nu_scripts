# Completions for pdm, written in the completion language.
#
# pdm manages Python packages and dependencies. Dependency groups (`-G`), dependencies (`remove`,
# `update`) and scripts (`run`) come from pyproject.toml (of the project `--project` names) and
# refresh when it changes.

# The dependency groups of the project: dependency-groups, PDM dev groups and optional groups.
@refresh --watch [pyproject.toml]
export def pdm-current-groups [--project(-p): string]: nothing -> table<value: string, description: string> {
    let p = try { pdm-pyproject $project } catch { {} }
    let dg = $p | get -o dependency-groups | default {} | columns | each {|g| {value: $g, description: 'Dependency group'} }
    let dev = $p | get -o tool.pdm.dev-dependencies | default {} | columns | each {|g| {value: $g, description: 'Dev dependency group'} }
    let opt = $p | get -o project.optional-dependencies | default {} | columns | each {|g| {value: $g, description: 'Optional dependency group'} }
    $dg ++ $dev ++ $opt | uniq-by value
}

# pyproject.toml of the project given with `--project` (or of this directory).
def pdm-pyproject [project?: string] {
    open ($project | default . | path join pyproject.toml)
}

# The dependencies of the project (main, optional and dev), by name.
@refresh --watch [pyproject.toml]
export def pdm-dependencies [--project(-p): string]: nothing -> list<string> {
    let p = try { pdm-pyproject $project } catch { {} }
    let main = $p | get -o project.dependencies | default []
    let opt = $p | get -o project.optional-dependencies | default {} | values | flatten
    let dg = $p | get -o dependency-groups | default {} | values | flatten | where {|d| ($d | describe) == string }
    let dev = $p | get -o tool.pdm.dev-dependencies | default {} | values | flatten
    $main ++ $opt ++ $dg ++ $dev | each {|d| $d | parse --regex '^(?<n>[A-Za-z0-9._-]+)' | get 0?.n } | compact | uniq
}

# The scripts of tool.pdm.scripts, described by what they run.
@refresh --watch [pyproject.toml]
export def pdm-current-scripts [--project(-p): string]: nothing -> table<value: string, description: string> {
    try {
        pdm-pyproject $project | get tool.pdm.scripts | transpose name s
        | each {|r| {value: $r.name, description: (if ($r.s | describe) == string { $r.s } else { $r.s | get -o cmd shell call composite help | compact | first | to text })} }
    } catch { [] }
}

# A modern Python package and dependency manager.
export extern pdm [
    (
        --version(-V)  # Print the version
        | --help(-h)   # Print help
    )?
]

# Add packages to pyproject.toml and install them.
export extern "pdm add" [
    ...package: string@none                       # Packages to add
    --verbose(-v)*                                # More detailed output (repeatable)
    (
        --global(-g)                              # Use the global project (~/.pdm/global-project)
        | --project(-p): path                     # Directory of the project (default: the working directory)
    )?
    --lockfile(-L): path                          # Lock file to use (default pdm.lock)
    (
        --save-compatible                         # Save compatible version specifiers (~=)
        | --save-wildcard                         # Save wildcard version specifiers (*)
        | --save-exact                            # Save exact versions (==)
        | --save-minimum                          # Save minimum versions (>=)
    )?
    (
        --update-reuse                            # Reuse pinned versions where possible
        | --update-eager                          # Update the packages and their dependencies
        | --update-all                            # Update every dependency
    )?
    --pre                                         # Allow pre-releases
    --prerelease                                  # Allow pre-releases
    --unconstrained(-u)                           # Ignore the version constraints of dependencies
    --dry-run                                     # Show what would change without changing anything
    --venv: string@none                           # Run in the virtualenv of this name
    --skip(-k)                                    # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    (
        --dev(-d)                                 # Select the dev dependencies
        | --group(-G): string@pdm-current-groups  # Dependency group to select (repeatable)
    )?
    --no-sync                                     # Only update the lock file, don't install
    --[no-]editable(-e)
    --no-self                                     # Don't install the project itself
    --fail-fast(-x)                               # Stop at the first install error
    --no-isolation                                # Build without isolation from the current environment
]

# Build distributions of the project.
export extern "pdm build" [
    --verbose(-v)*                     # More detailed output (repeatable)
    --project(-p): path                # Directory of the project (default: the working directory)
    --no-isolation                     # Build without isolation from the current environment
    --skip(-k)                         # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    (
        --no-sdist                     # Don't build a source distribution
        | --no-wheel                   # Don't build a wheel
    )?
    --dest(-d): string@none            # Directory to write the distributions to
    --no-clean                         # Don't clean the target directory first
    --config-setting(-C): string@none  # Setting for the build backend: key=value
]

# Show or change the configuration.
export extern "pdm config" [
    --verbose(-v)*             # More detailed output (repeatable)
    (
        --global(-g)           # Use the global project (~/.pdm/global-project)
        | --project(-p): path  # Directory of the project (default: the working directory)
    )?
    --local(-l)                # Change the project-local configuration
    --delete(-d)               # Delete the configuration key
    --edit(-e)                 # Open the configuration in an editor
]

# Manage the cache.
export extern "pdm cache" [
    --verbose(-v)*  # More detailed output (repeatable)
]

# List the files in the cache.
export extern "pdm cache list" [
    --verbose(-v)*  # More detailed output (repeatable)
]

# Clear the cache.
export extern "pdm cache clear" [
    --verbose(-v)*  # More detailed output (repeatable)
    ...targets: string@[hashes http wheels metadata packages]  # Distributions to publish
]

# Remove files from the cache.
export extern "pdm cache remove" [
    --verbose(-v)*  # More detailed output (repeatable)
]

# Show information about the cache.
export extern "pdm cache info" [
    --verbose(-v)*  # More detailed output (repeatable)
]

# Export the locked packages to another format.
export extern "pdm export" [
    --verbose(-v)*                          # More detailed output (repeatable)
    (
        --global(-g)                        # Use the global project (~/.pdm/global-project)
        | --project(-p): path               # Directory of the project (default: the working directory)
    )?
    --lockfile(-L): path                    # Lock file to use (default pdm.lock)
    --format: string@[pipfile poetry flit setuppy requirements]  # Output format
    --without-hashes                        # Don't include artifact hashes
    --output(-o): string@none               # Write the output to this file
    --pyproject                             # Read packages from pyproject.toml instead of the lock file
    --expandvars                            # Expand environment variables in requirements
    --group(-G): string@pdm-current-groups  # Dependency group to select (repeatable)
    --no-default                            # Don't include the default dependencies
    (
        --dev(-d)                           # Select the dev dependencies
        | --prod                            # Select only the production dependencies
    )?
]

# Fix the project configuration.
export extern "pdm fix" [
    --verbose(-v)*             # More detailed output (repeatable)
    (
        --global(-g)           # Use the global project (~/.pdm/global-project)
        | --project(-p): path  # Directory of the project (default: the working directory)
    )?
    --dry-run                  # Show what would change without changing anything
]

# Import the project metadata from another format.
export extern "pdm import" [
    file: path                              # File to read
    --verbose(-v)*                          # More detailed output (repeatable)
    (
        --global(-g)                        # Use the global project (~/.pdm/global-project)
        | --project(-p): path               # Directory of the project (default: the working directory)
    )?
    --dev(-d)                               # Select the dev dependencies
    --group(-G): string@pdm-current-groups  # Dependency group to select (repeatable)
    --format: string@[pipfile poetry flit setuppy requirements]  # Output format
]

# Show information about the project.
export extern "pdm info" [
    --verbose(-v)*             # More detailed output (repeatable)
    (
        --global(-g)           # Use the global project (~/.pdm/global-project)
        | --project(-p): path  # Directory of the project (default: the working directory)
    )?
    (
        --python               # Python interpreter or version to use
        | --where              # Print the project root
        | --packages           # Show only these packages
        | --env                # Print the environment markers
    )?
    --json                     # Print as JSON
]

# Create a pyproject.toml for pdm.
export extern "pdm init" [
    --verbose(-v)*                  # More detailed output (repeatable)
    (
        --global(-g)                # Use the global project (~/.pdm/global-project)
        | --project(-p): path       # Directory of the project (default: the working directory)
    )?
    --skip(-k)                      # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    (
        --copier                    # Use copier to apply the template
        | --cookiecutter            # Use cookiecutter to apply the template
    )?
    --non-interactive(-n)           # Don't ask questions
    --python: string@none           # Python interpreter or version to use
    --backend: string@none          # Backend of the virtualenv
    --lib                           # Create a library project
    template?: path                 # Template to start from
    ...generator_args: string@none  # Arguments for the template generator
]

# Install the dependencies of the lock file.
export extern "pdm install" [
    --verbose(-v)*                          # More detailed output (repeatable)
    (
        --global(-g)                        # Use the global project (~/.pdm/global-project)
        | --project(-p): path               # Directory of the project (default: the working directory)
    )?
    --dry-run                               # Show what would change without changing anything
    --lockfile(-L): path                    # Lock file to use (default pdm.lock)
    --skip(-k)                              # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --venv: string@none                     # Run in the virtualenv of this name
    --no-lock                               # Don't update the lock file
    --check                                 # Check that the lock file is up to date, and fail if not
    --plugins                               # Also list or update the plugins
    --group(-G): string@pdm-current-groups  # Dependency group to select (repeatable)
    --no-default                            # Don't include the default dependencies
    (
        --dev(-d)                           # Select the dev dependencies
        | --prod                            # Select only the production dependencies
    )?
    --no-editable                           # Install packages as non-editable
    --no-self                               # Don't install the project itself
    --fail-fast(-x)                         # Stop at the first install error
    --no-isolation                          # Build without isolation from the current environment
]

# List the packages installed in the environment.
export extern "pdm list" [
    --verbose(-v)*             # More detailed output (repeatable)
    (
        --global(-g)           # Use the global project (~/.pdm/global-project)
        | --project(-p): path  # Directory of the project (default: the working directory)
    )?
    --venv: string@none        # Run in the virtualenv of this name
    (
        --freeze               # Print in requirements.txt format
        | --graph              # Show as a graph
        | --csv                # Print as CSV
        | --json               # Print as JSON
        | --markdown           # Print as Markdown
    )?
    --reverse(-r)              # Show reverse dependencies
    --resolve                  # Resolve the requirements and show them
    --fields: string@none      # Fields to show, comma-separated
    --sort: string@none        # Sort the output by this field
    --include: string@none     # Include only the packages matching these patterns
    --exclude: string@none     # Leave out the packages matching these patterns
]

# Resolve and lock the dependencies.
export extern "pdm lock" [
    --verbose(-v)*                          # More detailed output (repeatable)
    (
        --global(-g)                        # Use the global project (~/.pdm/global-project)
        | --project(-p): path               # Directory of the project (default: the working directory)
    )?
    --lockfile(-L): path                    # Lock file to use (default pdm.lock)
    --no-isolation                          # Build without isolation from the current environment
    --skip(-k)                              # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --refresh                               # Refresh the cached content hashes in the lock file
    --check                                 # Check that the lock file is up to date, and fail if not
    --no-cross-platform                     # Lock only for the current platform
    --[no-]static-urls
    --group(-G): string@pdm-current-groups  # Dependency group to select (repeatable)
    --no-default                            # Don't include the default dependencies
    (
        --dev(-d)                           # Select the dev dependencies
        | --prod                            # Select only the production dependencies
    )?
]

# Build and publish the project to PyPI.
export extern "pdm publish" [
    --verbose(-v)*                 # More detailed output (repeatable)
    (
        --global(-g)               # Use the global project (~/.pdm/global-project)
        | --project(-p): path      # Directory of the project (default: the working directory)
    )?
    --skip(-k)                     # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --repository(-r): string@none  # Repository name or URL to publish to
    --username(-u): string@none    # Username for the repository
    --password(-P): string@none    # Password for the repository
    --sign(-S)                     # Sign the distributions with GPG
    --identity(-i): string@none    # GPG identity to sign with
    --comment(-c): string@none     # Comment for the uploaded distributions
    --no-build                     # Don't build the distributions
    --no-very-ssl                  # Don't verify the repository's SSL certificate
    --ca-certs: path               # CA certificates to trust
]

# Remove packages from pyproject.toml.
export extern "pdm remove" [
    ...package: string@pdm-dependencies     # Packages to remove
    --verbose(-v)*                          # More detailed output (repeatable)
    (
        --global(-g)                        # Use the global project (~/.pdm/global-project)
        | --project(-p): path               # Directory of the project (default: the working directory)
    )?
    --dry-run                               # Show what would change without changing anything
    --lockfile(-L): path                    # Lock file to use (default pdm.lock)
    --skip(-k)                              # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --venv: string@none                     # Run in the virtualenv of this name
    --dev(-d)                               # Select the dev dependencies
    --group(-G): string@pdm-current-groups  # Dependency group to select (repeatable)
    --no-sync                               # Only update the lock file, don't install
    --no-editable                           # Install packages as non-editable
    --no-self                               # Don't install the project itself
    --fail-fast(-x)                         # Stop at the first install error
    --no-isolation                          # Build without isolation from the current environment
]

# Run a script or command in the project environment.
export extern "pdm run" [
    --verbose(-v)*                      # More detailed output (repeatable)
    (
        --global(-g)                    # Use the global project (~/.pdm/global-project)
        | --project(-p): path           # Directory of the project (default: the working directory)
    )?
    --skip(-k)                          # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --venv: string@none                 # Run in the virtualenv of this name
    --list(-l)                          # List the scripts
    --json(-j)                          # Print as JSON
    --site-packages(-s)                 # Include the system site-packages
    script: string@pdm-current-scripts  # Script or command to run
    ...script_arguments: string@none    # Arguments of the script
]

# Search PyPI for packages.
export extern "pdm search" [
    ...package: string@none  # Words to search for
    --verbose(-v)*           # More detailed output (repeatable)
]

# Manage pdm itself.
export extern "pdm self" [
    --verbose(-v)*  # More detailed output (repeatable)
]

# List the packages in pdm's environment.
export extern "pdm self list" [
    --verbose(-v)*  # More detailed output (repeatable)
    --plugins       # Also list or update the plugins
]

# Install packages into pdm's environment.
export extern "pdm self add" [
    --verbose(-v)*            # More detailed output (repeatable)
    --pip-args: string@none   # Arguments passed to pip
    ...packages: string@none  # Packages to install into pdm
]

# Remove packages from pdm's environment.
export extern "pdm self remove" [
    --verbose(-v)*            # More detailed output (repeatable)
    --pip-args: string@none   # Arguments passed to pip
    --yes(-y)                 # Don't ask for confirmation
    ...packages: string@none  # Packages to remove from pdm
]

# Update pdm.
export extern "pdm self update" [
    --verbose(-v)*           # More detailed output (repeatable)
    --pip-args: string@none  # Arguments passed to pip
    --head                   # Show HEAD of the dependency graph
    --pre                    # Allow pre-releases
]

# Show a package's metadata.
export extern "pdm show" [
    --verbose(-v)*             # More detailed output (repeatable)
    (
        --global(-g)           # Use the global project (~/.pdm/global-project)
        | --project(-p): path  # Directory of the project (default: the working directory)
    )?
    --venv: string@none        # Run in the virtualenv of this name
    (
        --name                 # Name of the virtualenv
        | --version            # Print the version
        | --summary            # Show the summary
        | --license            # Show the license
        | --platform           # Show the platform
        | --keywords           # Show the keywords
    )?
    package?: string@none      # Package to show (default the project)
]

# Synchronize the environment with the lock file.
export extern "pdm sync" [
    --verbose(-v)*                          # More detailed output (repeatable)
    (
        --global(-g)                        # Use the global project (~/.pdm/global-project)
        | --project(-p): path               # Directory of the project (default: the working directory)
    )?
    --dry-run                               # Show what would change without changing anything
    --lockfile(-L): path                    # Lock file to use (default pdm.lock)
    --skip(-k)                              # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --venv: string@none                     # Run in the virtualenv of this name
    --clean                                 # Remove the packages not in the lock file
    --only-keep                             # Remove packages that are not in the lock file
    --reinstall(-r)                         # Reinstall the existing packages
    --group(-G): string@pdm-current-groups  # Dependency group to select (repeatable)
    --no-default                            # Don't include the default dependencies
    (
        --dev(-d)                           # Select the dev dependencies
        | --prod                            # Select only the production dependencies
    )?
    --no-editable                           # Install packages as non-editable
    --no-self                               # Don't install the project itself
    --fail-fast(-x)                         # Stop at the first install error
    --no-isolation                          # Build without isolation from the current environment
]

# Update packages in the lock file.
export extern "pdm update" [
    ...package: string@pdm-dependencies     # Packages to update (default all)
    --verbose(-v)*                          # More detailed output (repeatable)
    (
        --global(-g)                        # Use the global project (~/.pdm/global-project)
        | --project(-p): path               # Directory of the project (default: the working directory)
    )?
    --lockfile(-L): path                    # Lock file to use (default pdm.lock)
    (
        --save-compatible                   # Save compatible version specifiers (~=)
        | --save-wildcard                   # Save wildcard version specifiers (*)
        | --save-exact                      # Save exact versions (==)
        | --save-minimum                    # Save minimum versions (>=)
    )?
    (
        --update-reuse                      # Reuse pinned versions where possible
        | --update-eager                    # Update the packages and their dependencies
        | --update-all                      # Update every dependency
    )?
    --pre                                   # Allow pre-releases
    --prerelease                            # Allow pre-releases
    --unconstrained(-u)                     # Ignore the version constraints of dependencies
    --dry-run                               # Show what would change without changing anything
    --venv: string@none                     # Run in the virtualenv of this name
    --skip(-k)                              # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --dev(-d)                               # Select the dev dependencies
    --group(-G): string@pdm-current-groups  # Dependency group to select (repeatable)
    --no-sync                               # Only update the lock file, don't install
    --[no-]editable(-e)
    --no-self                               # Don't install the project itself
    --fail-fast(-x)                         # Stop at the first install error
    --no-isolation                          # Build without isolation from the current environment
]

# Choose the Python interpreter of the project.
export extern "pdm use" [
    --verbose(-v)*             # More detailed output (repeatable)
    (
        --global(-g)           # Use the global project (~/.pdm/global-project)
        | --project(-p): path  # Directory of the project (default: the working directory)
    )?
    --skip(-k)                 # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --first(-f)                # Use the first matching interpreter
    --ignore-remembered(-i)    # Ignore the remembered interpreter selection
    --venv: string@none        # Run in the virtualenv of this name
    python?: string@none       # Python interpreter or version
]

# Manage the virtualenvs.
export extern "pdm venv" [
    --verbose(-v)*             # More detailed output (repeatable)
    (
        --global(-g)           # Use the global project (~/.pdm/global-project)
        | --project(-p): path  # Directory of the project (default: the working directory)
    )?
    --skip(-k)                 # Skip these hooks, comma-separated (:all for every hook, :pre/:post for groups)
    --first(-f)                # Use the first matching interpreter
    --ignore-remembered(-i)    # Ignore the remembered interpreter selection
    --venv: string@none        # Run in the virtualenv of this name
    --python: string@none      # Python interpreter or version to use
]

# Create a virtualenv.
export extern "pdm venv create" [
    --verbose(-v)*             # More detailed output (repeatable)
    --force(-f)                # Force the operation
    --name(-n): string@none    # Name of the virtualenv
    --with-pip                 # Install pip in the virtualenv
    --with: string@none        # Install these optional groups
    python: string@none        # Python interpreter or version
    ...venv_args: string@none  # Arguments for the virtualenv backend
]

# List the virtualenvs of the project.
export extern "pdm venv list" [
    --verbose(-v)*  # More detailed output (repeatable)
]

# Remove a virtualenv.
export extern "pdm venv remove" [
    --verbose(-v)*    # More detailed output (repeatable)
    --yes(-y)         # Don't ask for confirmation
    env: string@none  # Name of the virtualenv
]

# Print the command that activates a virtualenv.
export extern "pdm venv activate" [
    --verbose(-v)*    # More detailed output (repeatable)
    env: string@none  # Name of the virtualenv
]

# Remove every virtualenv of the project.
export extern "pdm venv purge" [
    --verbose(-v)*     # More detailed output (repeatable)
    --force(-f)        # Force the operation
    --interactive(-i)  # Choose interactively
]
