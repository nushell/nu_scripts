# Completions for poetry, written in the completion language.
#
# poetry manages Python packaging and dependencies. Dependency groups, extras, sources and
# dependencies come from pyproject.toml (of the project `--project` or `--directory` names) and
# refresh when it changes; `poetry config KEY VALUE` completes each setting's own values
# (booleans, worker counts, cache paths, source URLs); caches and environments come from poetry
# itself.

# --- Sources ---

const POETRY_SETTINGS = [
    [key kind description];
    [cache-dir path "Path to the cache directory used by Poetry"]
    [experimental.system-git-client bool "Use system git client instead of Dulwich"]
    [installer.max-workers int "Maximum number of parallel installation workers"]
    [installer.modern-installation bool "Use faster modern wheel installer"]
    [installer.no-binary binary "Packages not allowed to install from binary wheels"]
    [installer.only-binary binary "Packages only allowed to install from binary wheels"]
    [installer.parallel bool "Execute operations in parallel when using modern installer"]
    [installer.re-resolve bool "Re-resolve markers during installation"]
    [keyring.enabled bool "Enable system keyring for credential lookups"]
    [python.installation-dir path "Directory where Poetry installs managed Pythons"]
    [solver.lazy-wheel bool "Fetch only wheel metadata over HTTP range requests"]
    [virtualenvs.create bool "Create a new virtual environment if none exists"]
    [virtualenvs.in-project bool "Create the virtualenv inside the project's `.venv` directory"]
    [virtualenvs.options.always-copy bool "Copy files instead of symlinking when creating virtualenvs"]
    [virtualenvs.options.no-pip bool "Do not install `pip` into newly created virtualenvs"]
    [virtualenvs.options.no-setuptools bool "Do not install `setuptools` into newly created virtualenvs"]
    [virtualenvs.options.system-site-packages bool "Give virtualenvs access to system `site-packages`"]
    [virtualenvs.path path "Directory where centralized virtualenvs are created"]
    [virtualenvs.prefer-active-python bool "Use currently activated Python when creating virtualenvs"]
    [virtualenvs.prompt prompt "Format string for virtualenv shell prompt"]
    [virtualenvs.use-poetry-python bool "Prefer Poetry's own Python over `PATH` discovery"]
    [repositories.pypi.url url "Repository URL for `pypi`"]
    [repositories.testpypi.url url "Repository URL for `testpypi`"]
    [http-basic.pypi.username user "HTTP Basic username for `pypi`"]
    [http-basic.pypi.password secret "HTTP Basic password for `pypi`"]
    [http-basic.testpypi.username user "HTTP Basic username for `testpypi`"]
    [http-basic.testpypi.password secret "HTTP Basic password for `testpypi`"]
    [pypi-token.pypi secret "PyPI API token for `pypi`"]
    [pypi-token.testpypi secret "PyPI API token for `testpypi`"]
    [certificates.pypi.cert path "Custom CA certificate bundle for `pypi`"]
    [certificates.testpypi.cert path "Custom CA certificate bundle for `testpypi`"]
    [certificates.pypi.client-cert path "Client certificate path for `pypi`"]
    [certificates.testpypi.client-cert path "Client certificate path for `testpypi`"]
    [warnings.export bool "Show warning that `export` comes from a plugin"]
]

const POETRY_DEFAULT_URLS = [
    [value description];
    ["https://pypi.org/simple/" "PyPI Simple API"]
    ["https://test.pypi.org/simple/" "TestPyPI Simple API"]
    ["https://upload.pypi.org/legacy/" "PyPI Upload Endpoint"]
    ["https://test.pypi.org/legacy/" "TestPyPI Upload Endpoint"]
]

const POETRY_LICENSES_LIST = [
    [value description];
    [MIT "MIT License"]
    [Apache-2.0 "Apache License 2.0"]
    [BSD-3-Clause "BSD 3-Clause 'New' or 'Revised' License"]
    [BSD-2-Clause "BSD 2-Clause 'Simplified' License"]
    [GPL-3.0-only "GNU General Public License v3.0 only"]
    [GPL-3.0-or-later "GNU General Public License v3.0 or later"]
    [LGPL-3.0-or-later "GNU Lesser General Public License v3.0 or later"]
    [MPL-2.0 "Mozilla Public License 2.0"]
    [ISC "ISC License"]
    [Unlicense "The Unlicense"]
    [CC0-1.0 "Creative Commons Zero v1.0 Universal"]
    [Proprietary "Proprietary / closed-source license"]
]

const POETRY_VERSION_BUMPS = [
    [value description];
    [patch "Bump patch version (1.2.3 -> 1.2.4)"]
    [minor "Bump minor version (1.2.3 -> 1.3.0)"]
    [major "Bump major version (1.2.3 -> 2.0.0)"]
    [prepatch "Bump patch into prerelease (1.2.3 -> 1.2.4a0)"]
    [preminor "Bump minor into prerelease (1.2.3 -> 1.3.0a0)"]
    [premajor "Bump major into prerelease (1.2.3 -> 2.0.0a0)"]
    [prerelease "Increment prerelease counter (1.2.4a0 -> 1.2.4a1)"]
]

const POETRY_PYTHON_VERSIONS = ["3.9" "3.10" "3.11" "3.12" "3.13" "3.14"]
const POETRY_SOURCE_PRIORITIES = [primary supplemental explicit default secondary]
const POETRY_README_FORMATS = [md rst txt adoc markdown asciidoc]
const POETRY_COMMANDS = [
    about add build check config export help init install list lock new publish
    remove run search shell show sync update version
    "cache clear" "cache list"
    "debug info" "debug resolve" "debug tags"
    "env activate" "env info" "env list" "env remove" "env use"
    "python install" "python list" "python remove"
    "self add" "self install" "self lock" "self remove" "self show" "self show plugins" "self sync" "self update"
    "source add" "source remove" "source show"
]

# Default platform cache directory for Poetry.
def poetry-cache-dir []: nothing -> path {
    match $nu.os-info.name {
        macos => ($nu.home-dir | path join Library Caches pypoetry)
        windows => ($nu.home-dir | path join AppData Local pypoetry Cache)
        _ => ($env.XDG_CACHE_HOME? | default ($nu.home-dir | path join .cache) | path join pypoetry)
    }
}

# Read `pyproject.toml` from `--project`, else `--directory`, else working directory.
def poetry-pyproject [project?: path]: nothing -> record {
    let base = $project | default .
    try { open ($base | path join pyproject.toml) } catch { {} }
}

# Known Poetry configuration keys (open so dynamic repository/token keys validate too).
@refresh once
def poetry-setting-keys []: nothing -> table<key: string, description: string> {
    $POETRY_SETTINGS | select key description
}

# Candidate values for each Poetry configuration key, narrowed by `key`.
@refresh once
def poetry-setting-values []: nothing -> table<key: string, value: string, description: string> {
    let user = $env.USER? | default $env.USERNAME? | default ''
    $POETRY_SETTINGS | each {|s|
        let values = match $s.kind {
            bool => [[value description]; ["true" "Enable"] ["false" "Disable"]]
            binary => [[value description]; [":all:" "Every package"] [":none:" "No package"] ["true" "All packages"] ["false" "Disabled"]]
            int => ([4 8 16 32] | each {|n| {value: ($n | into string), description: 'Worker count'} })
            path => (
                if $s.key == cache-dir {
                    [{value: (poetry-cache-dir | into string), description: 'Default cache directory'}]
                } else if $s.key == virtualenvs.path {
                    [{value: (poetry-cache-dir | path join virtualenvs | into string), description: 'Default virtualenvs directory'}]
                } else { [] }
            )
            prompt => [{value: '{project_name}-py{python_version}', description: 'Default prompt template'}]
            url => $POETRY_DEFAULT_URLS
            user => (if $user != '' { [{value: $user, description: 'Current user'}] } else { [] })
            _ => []
        }
        $values | each {|v| {key: $s.key, value: $v.value, description: $v.description} }
    } | flatten
}

# Common SPDX license identifiers (instant, offline, open to custom SPDX IDs).
@refresh once
export def poetry-licenses []: nothing -> table<value: string, description: string> {
    $POETRY_LICENSES_LIST
}

# Semantic version bump rules for `poetry version` (open to explicit version numbers).
@refresh once
def poetry-version-rules []: nothing -> table<value: string, description: string> {
    $POETRY_VERSION_BUMPS
}

# Dependency groups in `pyproject.toml` (`main`, `tool.poetry.group.*`, and PEP 735 `dependency-groups`).
@refresh --watch [pyproject.toml]
export def poetry-default-dependency-groups [--project(-P): path]: nothing -> table<value: string, description: string> {
    let p = poetry-pyproject $project
    let poetry_groups = $p | get -o tool.poetry.group | default {} | columns | each {|g| {value: $g, description: 'Poetry dependency group'} }
    let pep735 = $p | get -o dependency-groups | default {} | columns | each {|g| {value: $g, description: 'PEP 735 dependency group'} }
    let legacy_dev = if ($p | get -o tool.poetry.dev-dependencies | is-not-empty) { [{value: dev, description: 'Development group'}] } else { [] }
    [{value: main, description: 'Main runtime dependencies'}] ++ $poetry_groups ++ $pep735 ++ $legacy_dev | uniq-by value
}

# Optional extra names in `pyproject.toml` (`project.optional-dependencies` and `tool.poetry.extras`).
@refresh --watch [pyproject.toml]
def poetry-extras [--project(-P): path]: nothing -> table<value: string, description: string> {
    let p = poetry-pyproject $project
    let pep621 = $p | get -o project.optional-dependencies | default {} | transpose value deps | each {|r| {value: $r.value, description: $"($r.deps | length) dependencies"} }
    let legacy = $p | get -o tool.poetry.extras | default {} | transpose value deps | each {|r| {value: $r.value, description: $"($r.deps | length) dependencies"} }
    $pep621 ++ $legacy | uniq-by value
}

# Dependencies declared in `pyproject.toml` (`project.dependencies`, `tool.poetry.dependencies`, and groups).
@refresh --watch [pyproject.toml]
export def poetry-dependencies [--project(-P): path]: nothing -> table<value: string, description: string> {
    let p = poetry-pyproject $project
    let pep621 = $p | get -o project.dependencies | default [] | each {|d|
        let name = $d | parse --regex '^(?<n>[A-Za-z0-9][A-Za-z0-9._-]*)' | get 0?.n? | default ''
        {value: $name, description: $d}
    }
    let main = $p | get -o tool.poetry.dependencies | default {} | columns | where $it != python | each {|n| {value: $n, description: 'tool.poetry.dependencies'} }
    let groups = $p | get -o tool.poetry.group | default {} | items {|g, body|
        $body | get -o dependencies | default {} | columns | each {|n| {value: $n, description: $"group: ($g)"} }
    } | flatten
    let pep735 = $p | get -o dependency-groups | default {} | items {|g, deps|
        $deps | where ($it | describe) == string | each {|d|
            let name = $d | parse --regex '^(?<n>[A-Za-z0-9][A-Za-z0-9._-]*)' | get 0?.n? | default ''
            {value: $name, description: $"group: ($g)"}
        }
    } | flatten
    $pep621 ++ $main ++ $groups ++ $pep735 | where value != '' | uniq-by value
}

# Configured package source names (`[[tool.poetry.source]]`, plus `pypi` and `testpypi`).
@refresh --watch [pyproject.toml]
def poetry-configured-sources [--project(-P): path]: nothing -> table<value: string, description: string> {
    let p = poetry-pyproject $project
    let custom = $p | get -o tool.poetry.source | default [] | each {|s|
        {value: ($s.name? | default ''), description: ($s.url? | default 'configured source')}
    } | where value != ''
    $custom ++ [[value description]; [pypi "Default PyPI repository"] [testpypi "TestPyPI repository"]] | uniq-by value
}

# Caches reported by `poetry cache list`.
@refresh 10sec
export def poetry-caches []: nothing -> table<value: string, description: string> {
    try {
        let out = ^poetry cache list | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines | str trim | where $it != '' | each {|c| {value: $c, description: 'Poetry cache'} }
    } catch { [] }
}

# Virtual environments associated with the project (`poetry env list --full-path`).
@refresh 10sec
export def poetry-virtual-environments [--project(-P): path]: nothing -> table<value: string, description: string> {
    let proj_args = if $project != null { [-P ($project | into string)] } else { [] }
    try {
        let out = ^poetry ...$proj_args env list --full-path | complete
        if $out.exit_code != 0 { return [] }
        $out.stdout | lines | where $it != '' | each {|line|
            let active = if ($line | str contains '(Activated)') { 'Activated virtualenv' } else { 'Project virtualenv' }
            let path_val = $line | str replace '(Activated)' '' | str trim
            [
                {value: ($path_val | path basename), description: $active}
                {value: $path_val, description: $active}
            ]
        } | flatten | uniq-by value
    } catch { [] }
}

# Shared global Poetry options (`Application._default_definition`).
type poetry-global-flags = (
    (
        --quiet(-q)                 # Do not output any message
        | --verbose(-v)*            # More verbose output (repeatable)
    )?
    --[no-]ansi                     # Force ANSI output
    --no-interaction(-n)            # Do not ask any interactive question
    --no-plugins                    # Disables plugins
    --no-cache                      # Disables Poetry source caches
    --project(-P): directory        # Project root directory (paths still resolve from CWD)
    --directory(-C): directory@cwd  # The working directory for the Poetry command (defaults to the current working directory)
    --version(-V)                   # Print the version
    --help(-h)                      # Print help
)

# Shared dependency-group selection options (`GroupCommand._group_dependency_options`).
type poetry-group-filter-flags = (
    --without*: list<string@poetry-default-dependency-groups>  # The dependency groups to ignore. (multiple values allowed)
    --with*: list<string@poetry-default-dependency-groups>     # The optional dependency groups to include. (multiple values allowed)
    --only*: list<string@poetry-default-dependency-groups>     # The only dependency groups to include. (multiple values allowed)
)

# --- poetry ---

# Manage Python dependencies and packaging.
export extern poetry [
    (
        --quiet(-q)                 # Do not output any message
        | --verbose(-v)*            # More verbose output (repeatable)
    )?
    --[no-]ansi                     # Force ANSI output
    --no-interaction(-n)            # Do not ask any interactive question
    --no-plugins                    # Disables plugins
    --no-cache                      # Disables Poetry source caches
    --project(-P): directory        # Project root directory
    --directory(-C): directory@cwd  # The working directory for the Poetry command (defaults to the current working directory)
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
    ...poetry-global-flags
]

# Add dependencies to pyproject.toml and install them.
@at-most-one [--group --dev]
@example "Add required packages" "poetry add <package_name>"
@example "Add required packages to a specific group of dependencies" "poetry add <package_name> --group <group_name>"
@example "Add a specific version of a package" "poetry add <package_name>==<version>"
@example "Add a specific version of a package equal to or earlier than a given version" "poetry add <package_name><=<version>"
@example "Add a specific version of a package equal to or later than a given version" "poetry add <package_name>>=<version>"
@example "Install and add a dependency and its sub-dependencies to the `pyproject.toml` file in the current directory" "poetry add <dependency>"
@example "Add deps" "poetry add <package> <package>@latest"
@example "Add deps" "poetry add -D flake8 black isort pytest pytest-cov mypy types-requests"
@example "Add deps" "poetry add git+https://github.com/sdispater/pendulum.git#develop"
@example "Add deps" "poetry add git+ssh://git@github.com/sdispater/pendulum.git#2.0.5"
@example "Add deps" "poetry add ./my-package/ ../my-package-2/"
@example "Add deps" 'poetry add "<package>[<extra>]"'
export extern "poetry add" [
    ...name: string                               # The packages to add
    --group(-G): string@poetry-default-dependency-groups  # The group to add the dependency to. [default: "main"]
    --dev(-D)                                     # Add to `dev` dependency group (`-G dev`)
    --editable(-e)                                # Add vcs/path dependencies as editable
    --extras(-E)*: list<string@poetry-extras>     # Extras to activate for the dependency. (multiple values allowed)
    --optional: string@poetry-extras              # Add as an optional dependency
    --python: string@$POETRY_PYTHON_VERSIONS      # Python version for which the dependency must be installed
    --platform: string                            # Platforms for which the dependency must be installed
    --markers: string                             # PEP 508 environment markers for dependency
    --source: string@poetry-configured-sources    # Name of the source to use to install the package
    --allow-prereleases                           # Accept prereleases
    --dry-run                                     # Output the operations but do not execute anything (implicitly enables --verbose)
    --lock                                        # Do not perform operations (only update the lockfile)
    ...poetry-global-flags
]

# Build the package as a source distribution and a wheel.
@example "Build a wheel package" "poetry build -f wheel"
@example "Build a source distribution (sdist)" "poetry build -f sdist"
@example "Clean the output directory before building" "poetry build --clean"
@example "Set the output directory" "poetry build -o <path_to_directory>"
export extern "poetry build" [
    --format(-f): string@[sdist wheel]                   # Limit the format to either sdist or wheel
    --clean                                              # Clean output directory before building
    --local-version(-l): string                          # Add local version label to build (deprecated)
    --output(-o): directory                              # Set output directory for build artifacts. Default is `dist`. [default: "dist"]
    --config-settings(-c)*: [key: text "=" value: text]  # Build backend config setting (`key=value`)
    ...poetry-global-flags
]

# Validate pyproject.toml and its consistency with poetry.lock.
@example "Verify that `poetry.lock` exists" "poetry check --lock"
@example "Fail if warnings are reported" "poetry check --strict"
export extern "poetry check" [
    --lock    # Checks that poetry.lock exists for the current version of pyproject.toml
    --strict  # Exit with failure if warnings are reported
    ...poetry-global-flags
]

# Show or change poetry's settings.
@example "List current configuration" "poetry config --list"
@example "Remove the a previously set setting" "poetry config <config_key> --unset"
@example "See the value of a specific setting" "poetry config <config_key>"
@example "Change or add a new configuration setting by passing a value after the setting's name" "poetry config <config_key> <config_value>"
@example "Migrate outdated configuration settings" "poetry config --migrate"
@example "Set/Get settings that are specific to a project" "poetry config --local"
export extern "poetry config" [
    key?: string@poetry-setting-keys.key          # The setting
    ...value: string@poetry-setting-values.value  # Its new value
    (
        --list                                    # List configuration settings
        | --unset                                 # Unset configuration setting
        | --migrate                               # Migrate outdated configuration settings
    )?
    --local                                       # Set/Get from the project's local configuration
    ...poetry-global-flags
]

# Export the lock file to another format.
@at-most-one [--only --with]
@at-most-one [--only --without]
@example "Export dependencies to a `requirements.txt` file" "poetry export -o <requirements_txt>"
@example "Export dependencies including development dependencies" "poetry export -o <requirements-dev_txt> --dev"
@example "Export dependencies without hashes" "poetry export -o <requirements_txt> --without-hashes"
@example "Export dependencies for a specific format" "poetry export -o <requirements_txt> -f <requirements_txt>"
@example "Export only specific dependency groups" "poetry export -o <requirements_txt> --only <main>"
@example "Display help" "poetry export -h"
export extern "poetry export" [
    --format(-f): string@["requirements.txt" "constraints.txt"]  # Format to export to. Currently, only constraints.txt and requirements.txt are supported. [default: "requirements.txt"]
    --output(-o): path                             # The name of the output file
    --without-hashes                               # Exclude hashes from the exported file
    --without-urls                                 # Exclude source repository urls from the exported file
    ...poetry-group-filter-flags
    (
        --extras(-E)*: list<string@poetry-extras>  # Extra sets of dependencies to include. (multiple values allowed)
        | --all-extras                             # Include all sets of extra dependencies
    )?
    --with-credentials                             # Include credentials for extra indices
    ...poetry-global-flags
]

# Print help for a command.
@example "Display help for a specific command" "poetry help <config_show>"
export extern "poetry help" [
    command_name?: string@$POETRY_COMMANDS  # The command name. [default: "help"]
    ...poetry-global-flags
]

# Create a pyproject.toml in the working directory.
@example "Create a `pyproject.toml` file with prefilled values" 'poetry init --name <package_name> --author "<author_name_email_example_com>"'
@example "Create a `pyproject.toml` file without interaction (using defaults)" "poetry init -n"
@example "Create a `pyproject.toml` file and add a dependency" "poetry init --dependency <package_name>"
@example "Create a `pyproject.toml` file and add a development dependency" "poetry init --dev-dependency <package_name>"
@example "Display help" "poetry init -h"
export extern "poetry init" [
    --name: string                            # Name of the package
    --description: string                     # Description of the package
    --author: string                          # Author name of the package
    --python: string@$POETRY_PYTHON_VERSIONS  # Compatible Python versions
    --dependency*: string                     # Package to require, with an optional version constraint, e.g. requests:^2.10.0 or requests=2.11.1. (multiple values allowed)
    --dev-dependency*: string                 # Development package requirement (repeatable)
    --license(-l): string@poetry-licenses     # License of the package
    ...poetry-global-flags
]

# Install the project's dependencies.
@at-most-one [--only --with]
@at-most-one [--only --without]
@at-most-one [--only --all-groups]
@example "Skip installing the project itself as a dependency" "poetry install --no-root"
@example "Install only production dependencies" "poetry install --without dev"
@example "Install optional dependency groups" "poetry install --with test,docs"
@example "Install project" "poetry install --no-dev"
@example "Remove old dependencies no longer present in the lock file" "poetry install --remove-untracked"
export extern "poetry install" [
    ...poetry-group-filter-flags
    --all-groups                                   # Install dependencies from all configured groups
    --sync                                         # Synchronize the environment with the locked packages and the specified groups
    (
        --no-root                                  # Do not install the root package (the current project)
        | --only-root                              # Exclude all dependencies
    )?
    --no-directory                                 # Skip local directory path dependencies (useful for Docker layer caching)
    --dry-run                                      # Output the operations but do not execute anything (implicitly enables --verbose)
    (
        --extras(-E)*: list<string@poetry-extras>  # Extra sets of dependencies to include. (multiple values allowed)
        | --all-extras                             # Install all extra dependencies
    )?
    --compile                                      # Compile Python source files to bytecode. (This option has no effect if modern-installation is disabled because the old installer always compiles.)
    ...poetry-global-flags
]

# List the commands.
@example "List commands for a specific namespace" "poetry list <namespace>"
export extern "poetry list" [
    namespace?: string@[cache debug env python self source]  # The namespace name
    ...poetry-global-flags
]

# Lock the dependencies of pyproject.toml.
@example "Regenerate the existing lock file" "poetry lock --regenerate"
@example "Regenerate lock" "poetry lock --no-update"
export extern "poetry lock" [
    (
        --regenerate   # Ignore existing lockfile and resolve from scratch
        | --no-update  # Do not update locked versions, only refresh lock file
    )?
    ...poetry-global-flags
]

# Create a new Python project.
@at-most-one [--src --flat]
@example "Create a new project (defaults to `src` layout)" "poetry new <path_to_directory>"
@example "Create a new project asking for configuration details interactively" "poetry new <path_to_directory> -i"
@example "Create a new project with a specific package name" "poetry new <path_to_directory> --name <package_name>"
@example "Create a new project using the flat layout (without the `src` directory)" "poetry new <path_to_directory> --flat"
@example "Create a new project with a specific author" 'poetry new <path_to_directory> --author "<Name_email_example_com>"'
@example "Create a new project with a specific README format" "poetry new <path_to_directory> --readme <md_rst_txt>"
@example "Create a new Poetry project in the directory with a specific name" "poetry new <project_name>"
@example "New package" "poetry new my-package"
export extern "poetry new" [
    path: path                                # The path to create the project at
    --interactive(-i)                         # Prompt interactively for project configuration
    --name: string                            # Set the resulting package name
    --src                                     # Use the src layout for the project
    --flat                                    # Use flat top-level package layout
    --readme: string@$POETRY_README_FORMATS   # Specify the readme file format. Default is md
    --description: string                     # Short package description
    --author: string                          # Author (`Name <email>`)
    --python: string@$POETRY_PYTHON_VERSIONS  # Compatible Python version range
    --dependency*: string                     # Runtime package requirement (repeatable)
    --dev-dependency*: string                 # Development package requirement (repeatable)
    --license(-l): string@poetry-licenses     # SPDX license identifier
    ...poetry-global-flags
]

# Publish the package to a remote repository.
@example "Build the package before publishing" "poetry publish --build"
@example "Publish to a specific repository" "poetry publish -r <repository_name>"
@example "Publish with specific credentials" "poetry publish -u <username> -p <password>"
@example "Simulate publishing the current package without actually publishing it" "poetry publish --dry-run"
@example "Skip files that already exist in the repository" "poetry publish --skip-existing"
export extern "poetry publish" [
    --repository(-r): string@poetry-configured-sources  # The repository to publish the package to
    --username(-u): string@users                        # The username to access the repository
    --password(-p): string                              # The password to access the repository
    --cert: path                                        # Certificate authority to access the repository
    --client-cert: path                                 # Client certificate to access the repository
    --dist-dir: directory                               # Dist directory where built artifact are stored. Default is `dist`. [default: "dist"]
    --build                                             # Build the package before publishing
    --dry-run                                           # Perform all actions except upload the package
    --skip-existing                                     # Ignore errors from files already existing in the repository
    ...poetry-global-flags
]

# Remove dependencies from pyproject.toml.
@at-most-one [--group --dev]
@example "Remove one or more packages from the project's dependencies" "poetry remove <package1> <package2>"
@example "Remove a package from the development dependencies" "poetry remove <package> -D"
@example "Remove a package from a specific dependency group" "poetry remove <package> -G <group_name>"
@example "Simulate removing a package without making any changes" "poetry remove <package> --dry-run"
@example "Update the lock file only, without removing the package from the environment" "poetry remove <package> --lock"
@example "Remove package" "poetry remove <package>"
export extern "poetry remove" [
    ...packages: string@poetry-dependencies       # The packages to remove
    --group(-G): string@poetry-default-dependency-groups  # The group to add the dependency to. [default: "main"]
    --dev(-D)                                     # Remove from `dev` dependency group (`-G dev`)
    --dry-run                                     # Output the operations but do not execute anything (implicitly enables --verbose)
    --lock                                        # Do not perform operations (only update the lockfile)
    ...poetry-global-flags
]

# Run a command in the virtualenv.
@example "Run a command inside the virtual environment" "poetry run <command>"
@example "Run a command with arguments" "poetry run <command> <argument1> <argument2>"
@example "Run a script defined in `pyproject.toml`" "poetry run <script_name>"
@example "Run a Python script" "poetry run python <path_to_script_py>"
@example "Run commands" "poetry run python -v"
@example "Scripts" "poetry run my-script"
export extern "poetry run" [
    ...poetry-global-flags
    ...command: string@command  # The command and its arguments to run
]

# Search for packages on remote repositories.
@example "Search for a package" "poetry search <package_name>"
@example "Search for multiple packages" "poetry search <package1> <package2>"
export extern "poetry search" [
    ...tokens: string  # The tokens to search for
    ...poetry-global-flags
]

# Spawn a shell in the virtualenv.
export extern "poetry shell" [
    ...poetry-global-flags
]

# Show information about the packages.
@at-most-one [--only --with]
@at-most-one [--only --without]
@example "Show details of a specific package" "poetry show <package_name>"
@example "Show details as a dependency tree" "poetry show -t"
@example "Only show top-level packages (those explicitly defined in `pyproject.toml`)" "poetry show -T"
@example "Show outdated packages" "poetry show -o"
@example "Show the latest versions for all packages" "poetry show -l"
@example "Exclude a specific dependency group/s" "poetry show --without <group1_group2>"
@example "Only show a specific dependency group/s" "poetry show --only <group1_group2>"
export extern "poetry show" [
    package?: string@poetry-dependencies  # The package to inspect
    ...poetry-group-filter-flags
    --tree(-t)                            # List the dependencies as a tree
    --why                                 # When showing the full list, or a --tree for a single package, display whether they are a direct dependency or required by other packages
    (
        --latest(-l)                      # Show the latest version
        | --outdated(-o)                  # Show the latest version but only for packages that are outdated
    )?
    --all(-a)                             # Show all packages (even those not compatible with current system)
    --top-level(-T)                       # Show only top-level dependencies
    --no-truncate                         # Do not truncate output columns to terminal width
    --format(-f): string@[text json]      # Output format (`json` conflicts with `--tree`)
    ...poetry-global-flags
]

# Update the project's environment strictly according to `poetry.lock`.
@at-most-one [--only --with]
@at-most-one [--only --without]
@at-most-one [--only --all-groups]
@example "Exclude one or more dependency groups for the installation" "poetry sync --without <test_docs>"
@example "Select optional dependency groups" "poetry sync --with <test_docs>"
@example "Install all dependency groups including optional groups" "poetry sync --all-groups"
@example "Install specific dependency groups" "poetry sync --only <test_docs>"
@example "Install project without dependencies" "poetry sync --only-root"
@example "Specify extras to install" "poetry sync -E"
@example "Skip the defaulted package installation for your project" "poetry sync --no-root"
export extern "poetry sync" [
    ...poetry-group-filter-flags
    --all-groups                                   # Include dependencies from all configured groups
    (
        --no-root                                  # Do not install the root project package
        | --only-root                              # Install only the root project package
    )?
    --no-directory                                 # Skip local directory path dependencies
    --dry-run                                      # Output planned operations without executing them
    (
        --extras(-E)*: list<string@poetry-extras>  # Extra dependency sets to install
        | --all-extras                             # Install all extra dependency sets
    )?
    --compile                                      # Compile Python source files to bytecode
    ...poetry-global-flags
]

# Update the dependencies in the lock file.
@at-most-one [--only --with]
@at-most-one [--only --without]
@example "Update one or more specific packages" "poetry update <package1> <package2>"
@example "Update the lock file only, without installing the packages" "poetry update --lock"
@example "Synchronize the environment with the locked packages" "poetry update --sync"
@example "Update dependencies only for a specific group" "poetry update --only <group_name>"
@example "Simulate the update process without making changes" "poetry update --dry-run"
@example "Update package(s)" "poetry update <package> ..."
export extern "poetry update" [
    ...packages: string@poetry-dependencies  # The packages to update
    ...poetry-group-filter-flags
    --sync                                   # Synchronize the environment with the locked packages and the specified groups
    --dry-run                                # Output the operations but do not execute anything (implicitly enables --verbose)
    --lock                                   # Do not perform operations (only update the lockfile)
    ...poetry-global-flags
]

# Show or bump the project's version.
@example "Output the current version" "poetry version -s"
@example "Set project to a specific phase" "poetry version <stage>"
@example "Increment the project to the next prerelease phase" "poetry version --next-phase"
@example "Simulate bumping the version to a given stage without writing to `pyproject.toml`" "poetry version <stage> --dry-run"
@example "Bump the version of the project in `pyproject.toml`" "poetry version <patch_minor_major_prepatch_preminor_premajor_prerelease>"
export extern "poetry version" [
    version?: string@poetry-version-rules  # The version number or the rule to update the version
    --short(-s)                            # Output the version number only
    --dry-run                              # Do not update pyproject.toml file
    --next-phase                           # Increment the phase of the current version
    ...poetry-global-flags
]

# --- poetry cache ---

# Manage Poetry's caches.
export extern "poetry cache" [
    ...poetry-global-flags
]

# Clear poetry's cache.
@example "Remove all packages from a cache (e.g" "poetry cache clear PyPI --all"
@example "Remove a specific package from a cache (Note: must be in format `cache:package:version`)" "poetry cache clear <pypi>:<requests>:<2_24_0>"
export extern "poetry cache clear" [
    cache?: string@poetry-caches  # The name of the cache to clear
    --all                         # Clear all entries in the cache
    ...poetry-global-flags
]

# List poetry's caches.
export extern "poetry cache list" [
    ...poetry-global-flags
]

# --- poetry debug ---

# Debug Poetry environment, resolution, and platform tags.
export extern "poetry debug" [
    ...poetry-global-flags
]

# Show debug information.
export extern "poetry debug info" [
    ...poetry-global-flags
]

# Debug dependency resolution.
export extern "poetry debug resolve" [
    ...package: string                         # The packages to resolve
    --extras(-E)*: list<string@poetry-extras>  # Extras to activate for the dependency. (multiple values allowed)
    --python: string@$POETRY_PYTHON_VERSIONS   # Python version(s) to use for resolution
    --tree                                     # Display the dependency tree
    --install                                  # Show what would be installed for the current system
    ...poetry-global-flags
]

# Show compatible wheel platform tags for the active environment.
export extern "poetry debug tags" [
    ...poetry-global-flags
]

# --- poetry env ---

# Manage virtual environments associated with the project.
export extern "poetry env" [
    ...poetry-global-flags
]

# Print the command that activates the virtualenv.
export extern "poetry env activate" [
    ...poetry-global-flags
]

# Show information about the current environment.
export extern "poetry env info" [
    (
        --path(-p)          # Only display the environment's path
        | --executable(-e)  # Only display the environment's python executable path
    )?
    ...poetry-global-flags
]

# List the virtualenvs of the project.
export extern "poetry env list" [
    --full-path             # Output the full paths of the virtualenvs
    ...poetry-global-flags
]

# Remove virtualenvs of the project.
export extern "poetry env remove" [
    ...python: string@poetry-virtual-environments  # The python executables associated with, or names of the virtual environments which are to be removed
    --all                                          # Remove all managed virtual environments associated with the project
    ...poetry-global-flags
]

# Use a Python interpreter for the project's virtualenv.
export extern "poetry env use" [
    python: string@poetry-virtual-environments  # The python executable to use
    ...poetry-global-flags
]

# --- poetry python ---

# Manage Poetry-installed standalone Python distributions.
export extern "poetry python" [
    ...poetry-global-flags
]

# Download and install a standalone Python version.
export extern "poetry python install" [
    python: string@$POETRY_PYTHON_VERSIONS       # Python version to install (e.g. `3.13`)
    --clean(-c)                                  # Clean up partial directory if post-install check fails
    --free-threaded(-t)                          # Request free-threaded (`t`) build if available
    --implementation(-i): string@[cpython pypy]  # Python implementation (default `cpython`)
    --reinstall(-r)                              # Reinstall even if already installed
    ...poetry-global-flags
]

# List Python versions available in this environment or for download.
export extern "poetry python list" [
    version?: string@$POETRY_PYTHON_VERSIONS     # Version prefix to filter by
    --all(-a)                                    # Include downloadable versions not yet installed
    --free-threaded(-t)                          # Show only free-threaded Python builds
    --implementation(-i): string@[cpython pypy]  # Filter by Python implementation
    --managed(-m)                                # Show only Poetry-managed Python installations
    ...poetry-global-flags
]

# Remove Poetry-managed standalone Python installations.
export extern "poetry python remove" [
    ...python: string@$POETRY_PYTHON_VERSIONS    # Python version(s) to remove
    --free-threaded(-t)                          # Target free-threaded (`t`) build
    --implementation(-i): string@[cpython pypy]  # Python implementation (default `cpython`)
    ...poetry-global-flags
]

# --- poetry self ---

# Manage the Poetry installation itself and its system plugins.
export extern "poetry self" [
    ...poetry-global-flags
]

# Add packages to poetry's own environment.
export extern "poetry self add" [
    ...name: string                             # The packages to add
    --editable(-e)                              # Add vcs/path dependencies as editable
    --extras(-E)*: list<string>                 # Extras to activate for the dependency. (multiple values allowed)
    --source: string@poetry-configured-sources  # Name of the source to use to install the package
    --allow-prereleases                         # Accept prereleases
    --dry-run                                   # Output the operations but do not execute anything (implicitly enables --verbose)
    ...poetry-global-flags
]

# Install the dependencies of poetry's own environment.
export extern "poetry self install" [
    --sync     # Synchronize the environment with the locked packages and the specified groups
    --dry-run  # Output the operations but do not execute anything (implicitly enables --verbose)
    ...poetry-global-flags
]

# Lock poetry's own dependencies.
export extern "poetry self lock" [
    --regenerate  # Ignore existing lockfile and resolve from scratch
    --no-update   # Do not update locked versions, only refresh lock file
    ...poetry-global-flags
]

# Remove packages from poetry's own environment.
export extern "poetry self remove" [
    ...packages: string  # The packages to remove
    --dry-run            # Output the operations but do not execute anything (implicitly enables --verbose)
    ...poetry-global-flags
]

# Show the packages of poetry's own environment.
export extern "poetry self show" [
    package?: string                  # The package to inspect
    --addons                          # List only add-on packages installed
    --tree(-t)                        # List the dependencies as a tree
    (
        --latest(-l)                  # Show the latest version
        | --outdated(-o)              # Show the latest version but only for packages that are outdated
    )?
    --format(-f): string@[text json]  # Output format
    ...poetry-global-flags
]

# Show the installed poetry plugins.
export extern "poetry self show plugins" [
    ...poetry-global-flags
]

# Synchronize Poetry's own runtime environment with its lockfile.
export extern "poetry self sync" [
    --dry-run               # Output planned operations without executing them
    ...poetry-global-flags
]

# Update poetry.
export extern "poetry self update" [
    version?: string  # The version to update to. [default: "latest"]
    --preview         # Allow the installation of pre-release versions
    --dry-run         # Output the operations but do not execute anything (implicitly enables --verbose)
    ...poetry-global-flags
]

# --- poetry source ---

# Manage package repository sources configured in `pyproject.toml`.
export extern "poetry source" [
    ...poetry-global-flags
]

# Add a package source to pyproject.toml.
@example "Add a source configuration" "poetry source add <source_name> <source_url>"
@example "Set the priority of a source" "poetry source add --priority <primary_supplemental_explicit> <source_name> <source_url>"
export extern "poetry source add" [
    name: string@poetry-configured-sources            # Source repository name
    url?: string@$POETRY_DEFAULT_URLS                 # Source repository URL. Required, except for PyPI, for which it is not allowed
    --priority(-p): string@$POETRY_SOURCE_PRIORITIES  # Set the priority of this source. One of: default, primary, secondary, supplemental, explicit. Defaults to primary
    ...poetry-global-flags
]

# Remove a package source from pyproject.toml.
@example "Remove a source from your `pyproject.toml` file" "poetry source remove <source_name>"
export extern "poetry source remove" [
    name: string@poetry-configured-sources  # Source repository name
    ...poetry-global-flags
]

# Show the package sources of pyproject.toml.
@example "Display info for a specific source" "poetry source show <source_name>"
export extern "poetry source show" [
    ...source: string@poetry-configured-sources  # Source(s) to show information for. Defaults to showing all sources
    ...poetry-global-flags
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
