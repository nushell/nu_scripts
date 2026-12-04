# Completions for poetry, written in the completion language.
#
# poetry manages Python packaging and dependencies. Dependency groups and dependencies come from
# pyproject.toml (of the project `--directory` names) and refresh when it changes; `poetry config KEY
# VALUE` completes each setting's own values (booleans, worker counts, cache paths, source URLs);
# caches and environments come from poetry itself.

# The settings `poetry config` reads and changes.
const poetry_settings = [
    [key kind description];
    [cache-dir path "Directory of poetry's caches"]
    [experimental.system-git-client bool "Use the system git client"]
    [installer.max-workers int "Most parallel install workers"]
    [installer.modern-installation bool "Use the modern installer"]
    [installer.no-binary binary "Packages to install from source"]
    [installer.only-binary binary "Packages to install only from wheels"]
    [installer.parallel bool "Install in parallel"]
    [keyring.enabled bool "Use the system keyring"]
    [solver.lazy-wheel bool "Download only the metadata of wheels"]
    [virtualenvs.create bool "Create a virtualenv when there is none"]
    [virtualenvs.in-project bool "Create the virtualenv in the project's .venv"]
    [virtualenvs.options.always-copy bool "Copy files into the virtualenv, don't link"]
    [virtualenvs.options.no-pip bool "Don't install pip in new virtualenvs"]
    [virtualenvs.options.system-site-packages bool "Give virtualenvs the system site-packages"]
    [virtualenvs.path path "Directory of the virtualenvs"]
    [virtualenvs.prefer-active-python bool "Use the Python that is active"]
    [virtualenvs.prompt prompt "Prompt of the virtualenvs"]
    [repositories.pypi.url url "URL of the pypi repository"]
    [repositories.testpypi.url url "URL of the testpypi repository"]
    [http-basic.pypi.username user "Username for pypi"]
    [http-basic.pypi.password secret "Password for pypi"]
    [http-basic.testpypi.username user "Username for testpypi"]
    [http-basic.testpypi.password secret "Password for testpypi"]
    [pypi-token.pypi secret "API token for pypi"]
    [pypi-token.testpypi secret "API token for testpypi"]
    [certificates.pypi.cert path "CA bundle for pypi"]
    [certificates.testpypi.cert path "CA bundle for testpypi"]
    [certificates.pypi.client-cert path "Client certificate for pypi"]
    [certificates.testpypi.client-cert path "Client certificate for testpypi"]
    [warnings.export bool "Warn that export is a plugin"]
]

# The package sources poetry knows by default.
const poetry_sources = [
    [value description];
    [https://pypi.org/legacy "PyPI"]
    [https://test.pypi.org/legacy/ "TestPyPI"]
]

# poetry's cache directory on this system.
def poetry-cache-dir []: nothing -> path {
    match $nu.os-info.name {
        macos => ($nu.home-dir | path join Library Caches pypoetry)
        windows => ($nu.home-dir | path join AppData Local pypoetry Cache)
        _ => ($env.XDG_CACHE_HOME? | default ($nu.home-dir | path join .cache) | path join pypoetry)
    }
}

# The values each setting takes, keyed by `key`.
@refresh once
def poetry-setting-values []: nothing -> table<key: string, value: string, description: string> {
    let user = $env.USER? | default $env.USERNAME? | default ''
    $poetry_settings | each {|s|
        let values = match $s.kind {
            bool => [[value description]; ["true" "Yes"] ["false" "No"]]
            binary => [[value description]; [":all:" "Every package"] [":none:" "No package"] ["true" "Yes"] ["false" "No"]]
            int => ([4 8 16 32] | each {|n| {value: ($n | into string), description: 'workers'} })
            path => (if $s.key == cache-dir { [{value: (poetry-cache-dir), description: 'Default'}] } else if $s.key == virtualenvs.path { [{value: (poetry-cache-dir | path join virtualenvs), description: 'Default'}] } else { [] })
            prompt => [{value: '{project_name}-py{python_version}', description: 'Default'}]
            url => $poetry_sources
            user => [{value: $user, description: 'Current user'}]
            _ => []
        }
        $values | each {|v| {key: $s.key, value: $v.value, description: $v.description} }
    } | flatten
}

# The dependency groups of pyproject.toml, main first.
@refresh --watch [pyproject.toml]
export def poetry-default-dependency-groups [--directory(-C): string]: nothing -> list<string> {
    let p = try { open ($directory | default . | path join pyproject.toml) } catch { {} }
    let poetry_groups = $p | get --optional tool.poetry.group | default {} | columns
    let pep735 = $p | get --optional dependency-groups | default {} | columns
    [main] ++ $poetry_groups ++ $pep735 | uniq
}

# The dependencies of pyproject.toml (project.dependencies, tool.poetry.dependencies and groups).
@refresh --watch [pyproject.toml]
export def poetry-dependencies [--directory(-C): string]: nothing -> list<string> {
    let p = try { open ($directory | default . | path join pyproject.toml) } catch { {} }
    let pep621 = $p | get --optional project.dependencies | default [] | each {|d| $d | parse --regex '^(?<n>[A-Za-z0-9._-]+)' | get 0?.n } | compact
    let main = $p | get --optional tool.poetry.dependencies | default {} | columns | where $it != python
    let groups = $p | get --optional tool.poetry.group | default {} | values | each {|g| $g | get --optional dependencies | default {} | columns } | flatten
    $pep621 ++ $main ++ $groups | uniq
}

# The SPDX license ids (fetched once from spdx.org, as the old completer did).
@refresh once
export def poetry-licenses []: nothing -> list<string> {
    try { http get --max-time 3sec https://spdx.org/licenses/licenses.json | get licenses.licenseId } catch { [] }
}

# poetry's caches.
@refresh 10sec
export def poetry-caches []: nothing -> list<string> {
    try {
        let out = ^poetry cache list | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' } else { [] }
    } catch { [] }
}

# The virtualenvs of the project.
@refresh 10sec
export def poetry-virtual-environments []: nothing -> list<string> {
    try {
        let out = ^poetry env list --full-path | complete
        if $out.exit_code == 0 { $out.stdout | lines | where $it != '' | each { split row ' ' | first } } else { [] }
    } catch { [] }
}

# Manage Python dependencies and packaging.
export extern poetry [
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Print help or the version.
export extern poetry [
    (
        --help(-h)       # Print help
        | --version(-V)  # Print the version
    )
]

# Show information about poetry.
export extern "poetry about" [
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Add dependencies to pyproject.toml and install them.
export extern "poetry add" [
    ...name: string@none                                  # The packages to add
    --group(-G): string@poetry-default-dependency-groups  # The group to add the dependency to. [default: "main"]
    --editable(-e)                                        # Add vcs/path dependencies as editable
    --extras(-E): string@none                             # Extras to activate for the dependency. (multiple values allowed)
    --optional                                            # Add as an optional dependency
    --python: string@[3.8 3.9 3.10 3.11 3.12 3.13]        # Python version for which the dependency must be installed
    --platform: string@none                               # Platforms for which the dependency must be installed
    --source: string@$poetry_sources                      # Name of the source to use to install the package
    --allow-prereleases                                   # Accept prereleases
    --dry-run                                             # Output the operations but do not execute anything (implicitly enables --verbose)
    --lock                                                # Do not perform operations (only update the lockfile)
    --help(-h)                                            # Print help
    (
        --quiet(-q)                                       # Do not output any message
        | --verbose(-v)*                                  # More verbose output (repeatable)
    )?
    --version(-V)                                         # Print the version
    --[no-]ansi                                           # Force ANSI output
    --no-interaction(-n)                                  # Do not ask any interactive question
    --no-plugins                                          # Disables plugins
    --no-cache                                            # Disables Poetry source caches
    --directory(-C): directory                            # The working directory for the Poetry command (defaults to the current working directory)
]

# Build the package as a source distribution and a wheel.
export extern "poetry build" [
    --format(-f): string@[sdist wheel]  # Limit the format to either sdist or wheel
    --output(-o): path                  # Set output directory for build artifacts. Default is `dist`. [default: "dist"]
    --help(-h)                          # Print help
    (
        --quiet(-q)                     # Do not output any message
        | --verbose(-v)*                # More verbose output (repeatable)
    )?
    --version(-V)                       # Print the version
    --[no-]ansi                         # Force ANSI output
    --no-interaction(-n)                # Do not ask any interactive question
    --no-plugins                        # Disables plugins
    --no-cache                          # Disables Poetry source caches
    --directory(-C): directory          # The working directory for the Poetry command (defaults to the current working directory)
]

# Validate pyproject.toml and its consistency with poetry.lock.
export extern "poetry check" [
    --lock                      # Checks that poetry.lock exists for the current version of pyproject.toml
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Show or change poetry's settings.
export extern "poetry config" [
    key?: string@$poetry_settings.key           # The setting
    value?: string@poetry-setting-values.value  # Its new value
    (
        --list                                  # List configuration settings
        | --unset                               # Unset configuration setting
    )?
    --local                                     # Set/Get from the project's local configuration
    --help(-h)                                  # Print help
    (
        --quiet(-q)                             # Do not output any message
        | --verbose(-v)*                        # More verbose output (repeatable)
    )?
    --version(-V)                               # Print the version
    --[no-]ansi                                 # Force ANSI output
    --no-interaction(-n)                        # Do not ask any interactive question
    --no-plugins                                # Disables plugins
    --no-cache                                  # Disables Poetry source caches
    --directory(-C): directory                  # The working directory for the Poetry command (defaults to the current working directory)
]

# Export the lock file to another format.
@at-most-one [--only --with]
@at-most-one [--only --without]
export extern "poetry export" [
    --format(-f): string@[requirements.txt constraints.txt]  # Format to export to. Currently, only constraints.txt and requirements.txt are supported. [default: "requirements.txt"]
    --output(-o): path                                  # The name of the output file
    --without-hashes                                    # Exclude hashes from the exported file
    --without-urls                                      # Exclude source repository urls from the exported file
    --without: string@poetry-default-dependency-groups  # The dependency groups to ignore. (multiple values allowed)
    --with: string@poetry-default-dependency-groups     # The optional dependency groups to include. (multiple values allowed)
    --only: string@poetry-default-dependency-groups     # The only dependency groups to include. (multiple values allowed)
    (
        --extras(-E): string@none                       # Extra sets of dependencies to include. (multiple values allowed)
        | --all-extras                                  # Include all sets of extra dependencies
    )?
    --with-credentials                                  # Include credentials for extra indices
    --help(-h)                                          # Print help
    (
        --quiet(-q)                                     # Do not output any message
        | --verbose(-v)*                                # More verbose output (repeatable)
    )?
    --version(-V)                                       # Print the version
    --[no-]ansi                                         # Force ANSI output
    --no-interaction(-n)                                # Do not ask any interactive question
    --no-plugins                                        # Disables plugins
    --no-cache                                          # Disables Poetry source caches
    --directory(-C): directory                          # The working directory for the Poetry command (defaults to the current working directory)
]

# Print help for a command.
export extern "poetry help" [
    command_name?: string@[about add build check config export help init install list lock new publish remove run search shell show update version "cache clear" "cache list" "debug info" "debug resolve" "env info" "env list" "env remove" "env use" "self add" "self install" "self lock" "self remove" "self show" "self show plugins" "self update" "source add" "source remove" "source show"]  # The command name. [default: "help"]
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Create a pyproject.toml in the working directory.
export extern "poetry init" [
    --name: string@none                             # Name of the package
    --description: string@none                      # Description of the package
    --author: string@none                           # Author name of the package
    --python: string@[3.8 3.9 3.10 3.11 3.12 3.13]  # Compatible Python versions
    --dependency: string@none                       # Package to require, with an optional version constraint, e.g. requests:^2.10.0 or requests=2.11.1. (multiple values allowed)
    --license(-s): string@poetry-licenses           # License of the package
    --help(-h)                                      # Print help
    (
        --quiet(-q)                                 # Do not output any message
        | --verbose(-v)*                            # More verbose output (repeatable)
    )?
    --version(-V)                                   # Print the version
    --[no-]ansi                                     # Force ANSI output
    --no-interaction(-n)                            # Do not ask any interactive question
    --no-plugins                                    # Disables plugins
    --no-cache                                      # Disables Poetry source caches
    --directory(-C): directory                      # The working directory for the Poetry command (defaults to the current working directory)
]

# Install the project's dependencies.
@at-most-one [--only --with]
@at-most-one [--only --without]
export extern "poetry install" [
    --without: string@poetry-default-dependency-groups  # The dependency groups to ignore. (multiple values allowed)
    --with: string@poetry-default-dependency-groups     # The optional dependency groups to include. (multiple values allowed)
    --only: string@poetry-default-dependency-groups     # The only dependency groups to include. (multiple values allowed)
    --sync                                              # Synchronize the environment with the locked packages and the specified groups
    (
        --no-root                                       # Do not install the root package (the current project)
        | --only-root                                   # Exclude all dependencies
    )?
    --dry-run                                           # Output the operations but do not execute anything (implicitly enables --verbose)
    (
        --extras(-E): string@none                       # Extra sets of dependencies to include. (multiple values allowed)
        | --all-extras                                  # Install all extra dependencies
    )?
    --compile                                           # Compile Python source files to bytecode. (This option has no effect if modern-installation is disabled because the old installer always compiles.)
    --help(-h)                                          # Print help
    (
        --quiet(-q)                                     # Do not output any message
        | --verbose(-v)*                                # More verbose output (repeatable)
    )?
    --version(-V)                                       # Print the version
    --[no-]ansi                                         # Force ANSI output
    --no-interaction(-n)                                # Do not ask any interactive question
    --no-plugins                                        # Disables plugins
    --no-cache                                          # Disables Poetry source caches
    --[no-]directory(-C): directory                     # The working directory for the Poetry command (defaults to the current working directory)
]

# List the commands.
export extern "poetry list" [
    namespace?: string@[cache debug env self source]  # The namespace name
    --help(-h)                                        # Print help
    (
        --quiet(-q)                                   # Do not output any message
        | --verbose(-v)*                              # More verbose output (repeatable)
    )?
    --version(-V)                                     # Print the version
    --[no-]ansi                                       # Force ANSI output
    --no-interaction(-n)                              # Do not ask any interactive question
    --no-plugins                                      # Disables plugins
    --no-cache                                        # Disables Poetry source caches
    --directory(-C): directory                        # The working directory for the Poetry command (defaults to the current working directory)
]

# Lock the dependencies of pyproject.toml.
export extern "poetry lock" [
    --no-update                 # Do not update locked versions, only refresh lock file
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Create a new Python project.
export extern "poetry new" [
    path: path                  # The path to create the project at
    --name: string@none         # Set the resulting package name
    --src                       # Use the src layout for the project
    --readme: string@[md txt adoc rst rft pdf html dbk odf tex latex texi asciidoc markdown xhtml xht htm xml]  # Specify the readme file format. Default is md
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Publish the package to a remote repository.
export extern "poetry publish" [
    --repository(-r): string@$poetry_sources  # The repository to publish the package to
    --username(-u): string@users              # The username to access the repository
    --password(-p): string@none               # The password to access the repository
    --cert: string@none                       # Certificate authority to access the repository
    --client-cert: string@none                # Client certificate to access the repository
    --dist-dir: directory                     # Dist directory where built artifact are stored. Default is `dist`. [default: "dist"]
    --build                                   # Build the package before publishing
    --dry-run                                 # Perform all actions except upload the package
    --skip-existing                           # Ignore errors from files already existing in the repository
    --help(-h)                                # Print help
    (
        --quiet(-q)                           # Do not output any message
        | --verbose(-v)*                      # More verbose output (repeatable)
    )?
    --version(-V)                             # Print the version
    --[no-]ansi                               # Force ANSI output
    --no-interaction(-n)                      # Do not ask any interactive question
    --no-plugins                              # Disables plugins
    --no-cache                                # Disables Poetry source caches
    --directory(-C): directory                # The working directory for the Poetry command (defaults to the current working directory)
]

# Remove dependencies from pyproject.toml.
export extern "poetry remove" [
    ...packages: string@poetry-dependencies               # The packages to remove
    --group(-G): string@poetry-default-dependency-groups  # The group to add the dependency to. [default: "main"]
    --dry-run                                             # Output the operations but do not execute anything (implicitly enables --verbose)
    --lock                                                # Do not perform operations (only update the lockfile)
    --help(-h)                                            # Print help
    (
        --quiet(-q)                                       # Do not output any message
        | --verbose(-v)*                                  # More verbose output (repeatable)
    )?
    --version(-V)                                         # Print the version
    --[no-]ansi                                           # Force ANSI output
    --no-interaction(-n)                                  # Do not ask any interactive question
    --no-plugins                                          # Disables plugins
    --no-cache                                            # Disables Poetry source caches
    --directory(-C): directory                            # The working directory for the Poetry command (defaults to the current working directory)
]

# Run a command in the virtualenv.
export extern "poetry run" [
    ...command: string@command  # The command and its arguments to run
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Search for packages on remote repositories.
export extern "poetry search" [
    ...tokens: string@none      # The tokens to search for
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Spawn a shell in the virtualenv.
export extern "poetry shell" [
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Show information about the packages.
@at-most-one [--only --with]
@at-most-one [--only --without]
export extern "poetry show" [
    package?: string@poetry-dependencies                # The package to inspect
    --without: string@poetry-default-dependency-groups  # The dependency groups to ignore. (multiple values allowed)
    --with: string@poetry-default-dependency-groups     # The optional dependency groups to include. (multiple values allowed)
    --only: string@poetry-default-dependency-groups     # The only dependency groups to include. (multiple values allowed)
    --tree(-t)                                          # List the dependencies as a tree
    --why                                               # When showing the full list, or a --tree for a single package, display whether they are a direct dependency or required by other packages
    (
        --latest(-l)                                    # Show the latest version
        | --outdated(-o)                                # Show the latest version but only for packages that are outdated
    )?
    --all(-a)                                           # Show all packages (even those not compatible with current system)
    --top-level(-T)                                     # Show only top-level dependencies
    --help(-h)                                          # Print help
    (
        --quiet(-q)                                     # Do not output any message
        | --verbose(-v)*                                # More verbose output (repeatable)
    )?
    --version(-V)                                       # Print the version
    --[no-]ansi                                         # Force ANSI output
    --no-interaction(-n)                                # Do not ask any interactive question
    --no-plugins                                        # Disables plugins
    --no-cache                                          # Disables Poetry source caches
    --directory(-C): directory                          # The working directory for the Poetry command (defaults to the current working directory)
]

# Update the dependencies in the lock file.
@at-most-one [--only --with]
@at-most-one [--only --without]
export extern "poetry update" [
    ...packages: string@poetry-dependencies             # The packages to update
    --without: string@poetry-default-dependency-groups  # The dependency groups to ignore. (multiple values allowed)
    --with: string@poetry-default-dependency-groups     # The optional dependency groups to include. (multiple values allowed)
    --only: string@poetry-default-dependency-groups     # The only dependency groups to include. (multiple values allowed)
    --sync                                              # Synchronize the environment with the locked packages and the specified groups
    --dry-run                                           # Output the operations but do not execute anything (implicitly enables --verbose)
    --lock                                              # Do not perform operations (only update the lockfile)
    --help(-h)                                          # Print help
    (
        --quiet(-q)                                     # Do not output any message
        | --verbose(-v)*                                # More verbose output (repeatable)
    )?
    --version(-V)                                       # Print the version
    --[no-]ansi                                         # Force ANSI output
    --no-interaction(-n)                                # Do not ask any interactive question
    --no-plugins                                        # Disables plugins
    --no-cache                                          # Disables Poetry source caches
    --directory(-C): directory                          # The working directory for the Poetry command (defaults to the current working directory)
]

# Show or bump the project's version.
export extern "poetry version" [
    version?: string@none       # The version number or the rule to update the version
    --short(-s)                 # Output the version number only
    --dry-run                   # Do not update pyproject.toml file
    --next-phase                # Increment the phase of the current version
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Clear poetry's cache.
export extern "poetry cache clear" [
    cache: string@poetry-caches  # The name of the cache to clear
    --all                        # Clear all entries in the cache
    --help(-h)                   # Print help
    (
        --quiet(-q)              # Do not output any message
        | --verbose(-v)*         # More verbose output (repeatable)
    )?
    --version(-V)                # Print the version
    --[no-]ansi                  # Force ANSI output
    --no-interaction(-n)         # Do not ask any interactive question
    --no-plugins                 # Disables plugins
    --no-cache                   # Disables Poetry source caches
    --directory(-C): directory   # The working directory for the Poetry command (defaults to the current working directory)
]

# List poetry's caches.
export extern "poetry cache list" [
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Show debug information.
export extern "poetry debug info" [
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Debug dependency resolution.
export extern "poetry debug resolve" [
    ...package: string@none                         # The packages to resolve
    --extras(-E): string@none                       # Extras to activate for the dependency. (multiple values allowed)
    --python: string@[3.8 3.9 3.10 3.11 3.12 3.13]  # Python version(s) to use for resolution
    --tree                                          # Display the dependency tree
    --install                                       # Show what would be installed for the current system
    --help(-h)                                      # Print help
    (
        --quiet(-q)                                 # Do not output any message
        | --verbose(-v)*                            # More verbose output (repeatable)
    )?
    --version(-V)                                   # Print the version
    --[no-]ansi                                     # Force ANSI output
    --no-interaction(-n)                            # Do not ask any interactive question
    --no-plugins                                    # Disables plugins
    --no-cache                                      # Disables Poetry source caches
    --directory(-C): directory                      # The working directory for the Poetry command (defaults to the current working directory)
]

# Show information about the current environment.
export extern "poetry env info" [
    --path(-p)                  # Only display the environment's path
    --executable(-e)            # Only display the environment's python executable path
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# List the virtualenvs of the project.
export extern "poetry env list" [
    --full-path                 # Output the full paths of the virtualenvs
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Remove virtualenvs of the project.
export extern "poetry env remove" [
    ...python: string@poetry-virtual-environments  # The python executables associated with, or names of the virtual environments which are to be removed
    --all                                          # Remove all managed virtual environments associated with the project
    --help(-h)                                     # Print help
    (
        --quiet(-q)                                # Do not output any message
        | --verbose(-v)*                           # More verbose output (repeatable)
    )?
    --version(-V)                                  # Print the version
    --[no-]ansi                                    # Force ANSI output
    --no-interaction(-n)                           # Do not ask any interactive question
    --no-plugins                                   # Disables plugins
    --no-cache                                     # Disables Poetry source caches
    --directory(-C): directory                     # The working directory for the Poetry command (defaults to the current working directory)
]

# Use a Python interpreter for the project's virtualenv.
export extern "poetry env use" [
    python: string@poetry-virtual-environments  # The python executable to use
    --help(-h)                                  # Print help
    (
        --quiet(-q)                             # Do not output any message
        | --verbose(-v)*                        # More verbose output (repeatable)
    )?
    --version(-V)                               # Print the version
    --[no-]ansi                                 # Force ANSI output
    --no-interaction(-n)                        # Do not ask any interactive question
    --no-plugins                                # Disables plugins
    --no-cache                                  # Disables Poetry source caches
    --directory(-C): directory                  # The working directory for the Poetry command (defaults to the current working directory)
]

# Print the command that activates the virtualenv.
export extern "poetry env activate" [
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Add packages to poetry's own environment.
export extern "poetry self add" [
    ...name: string@none              # The packages to add
    --editable(-e)                    # Add vcs/path dependencies as editable
    --extras(-E): string@none         # Extras to activate for the dependency. (multiple values allowed)
    --source: string@$poetry_sources  # Name of the source to use to install the package
    --allow-prereleases               # Accept prereleases
    --dry-run                         # Output the operations but do not execute anything (implicitly enables --verbose)
    --help(-h)                        # Print help
    (
        --quiet(-q)                   # Do not output any message
        | --verbose(-v)*              # More verbose output (repeatable)
    )?
    --version(-V)                     # Print the version
    --[no-]ansi                       # Force ANSI output
    --no-interaction(-n)              # Do not ask any interactive question
    --no-plugins                      # Disables plugins
    --no-cache                        # Disables Poetry source caches
    --directory(-C): directory        # The working directory for the Poetry command (defaults to the current working directory)
]

# Install the dependencies of poetry's own environment.
export extern "poetry self install" [
    --sync                      # Synchronize the environment with the locked packages and the specified groups
    --dry-run                   # Output the operations but do not execute anything (implicitly enables --verbose)
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Lock poetry's own dependencies.
export extern "poetry self lock" [
    --no-update                 # Do not update locked versions, only refresh lock file
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Remove packages from poetry's own environment.
export extern "poetry self remove" [
    ...packages: string@none    # The packages to remove
    --dry-run                   # Output the operations but do not execute anything (implicitly enables --verbose)
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Show the packages of poetry's own environment.
export extern "poetry self show" [
    package?: string@none       # The package to inspect
    --addons                    # List only add-on packages installed
    --tree(-t)                  # List the dependencies as a tree
    (
        --latest(-l)            # Show the latest version
        | --outdated(-o)        # Show the latest version but only for packages that are outdated
    )?
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Show the installed poetry plugins.
export extern "poetry self show plugins" [
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Update poetry.
export extern "poetry self update" [
    version?: string@none       # The version to update to. [default: "latest"]
    --preview                   # Allow the installation of pre-release versions
    --dry-run                   # Output the operations but do not execute anything (implicitly enables --verbose)
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]

# Add a package source to pyproject.toml.
export extern "poetry source add" [
    name: string@[pypi test test.pypi.org internal-pypi]  # Source repository name
    url?: string@[https:// https://test.pypi.org/legacy/ https://pypi.org/legacy]  # Source repository URL. Required, except for PyPI, for which it is not allowed
    --priority(-p): string@[default primary secondary supplemental explicit]  # Set the priority of this source. One of: default, primary, secondary, supplemental, explicit. Defaults to primary
    --help(-h)                                            # Print help
    (
        --quiet(-q)                                       # Do not output any message
        | --verbose(-v)*                                  # More verbose output (repeatable)
    )?
    --version(-V)                                         # Print the version
    --[no-]ansi                                           # Force ANSI output
    --no-interaction(-n)                                  # Do not ask any interactive question
    --no-plugins                                          # Disables plugins
    --no-cache                                            # Disables Poetry source caches
    --directory(-C): directory                            # The working directory for the Poetry command (defaults to the current working directory)
]

# Remove a package source from pyproject.toml.
export extern "poetry source remove" [
    name: string@[pypi test test.pypi.org internal-pypi]  # Source repository name
    --help(-h)                                            # Print help
    (
        --quiet(-q)                                       # Do not output any message
        | --verbose(-v)*                                  # More verbose output (repeatable)
    )?
    --version(-V)                                         # Print the version
    --[no-]ansi                                           # Force ANSI output
    --no-interaction(-n)                                  # Do not ask any interactive question
    --no-plugins                                          # Disables plugins
    --no-cache                                            # Disables Poetry source caches
    --directory(-C): directory                            # The working directory for the Poetry command (defaults to the current working directory)
]

# Show the package sources of pyproject.toml.
export extern "poetry source show" [
    ...source: string@[pypi test test.pypi.org internal-pypi]  # Source(s) to show information for. Defaults to showing all sources
    --help(-h)                  # Print help
    (
        --quiet(-q)             # Do not output any message
        | --verbose(-v)*        # More verbose output (repeatable)
    )?
    --version(-V)               # Print the version
    --[no-]ansi                 # Force ANSI output
    --no-interaction(-n)        # Do not ask any interactive question
    --no-plugins                # Disables plugins
    --no-cache                  # Disables Poetry source caches
    --directory(-C): directory  # The working directory for the Poetry command (defaults to the current working directory)
]
