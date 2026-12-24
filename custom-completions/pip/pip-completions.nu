# Completions for pip and pip3, the Python package installer, in the completion language.
# Load with `use pip-completions.nu *`.

const PIP_PROGRESS_BARS = {
    auto: "Enable progress bar unless output is suppressed (default)"
    on: "Always display the progress bar"
    off: "Disable the progress bar"
    raw: "Emit raw progress lines for programmatic consumers"
}

const PIP_KEYRING_PROVIDERS = {
    auto: "Use keyring automatically when user input is allowed (default)"
    disabled: "Do not look up credentials via keyring"
    import: "Use the in-process Python `keyring` package"
    subprocess: "Invoke the external `keyring` CLI executable"
}

const PIP_EXISTS_ACTIONS = {
    s: "Switch VCS checkout to the requested URL/revision"
    i: "Ignore the existing path"
    w: "Wipe the existing path before proceeding"
    b: "Back up the existing path before proceeding"
    a: "Abort when the target path already exists"
}

const PIP_ROOT_ACTIONS = {
    warn: "Emit a warning when running pip as root (default)"
    ignore: "Suppress root-user execution warnings"
}

const PIP_UPGRADE_STRATEGIES = {
    only-if-needed: "Upgrade dependencies only when current versions do not satisfy constraints"
    eager: "Upgrade all transitive dependencies regardless of current compatibility"
}

const PIP_LIST_FORMATS = {
    columns: "Aligned human-readable table columns (default)"
    freeze: "Pinned `package==version` requirements lines"
    json: "Machine-readable JSON array"
}

const PIP_CACHE_FORMATS = {
    human: "Human-readable cached wheel names and sizes (default)"
    abspath: "One absolute cached wheel file path per line"
}

const PIP_HASH_ALGORITHMS = {
    sha256: "SHA-256 digest (default)"
    sha384: "SHA-384 digest"
    sha512: "SHA-512 digest"
}

const PIP_IMPLEMENTATIONS = {
    cp: "CPython"
    pp: "PyPy"
    py: "Pure-Python implementation-agnostic wheel"
    ip: "IronPython"
    jy: "Jython"
}

const PIP_FEATURES = {
    fast-deps: "Fetch wheel metadata via HTTP range requests before full download"
    inprocess-build-deps: "Resolve build dependencies using pip in-process"
    venv-isolation: "Isolate PEP 517 build environments using virtual environments"
    truststore: "Use OS certificate trust store (enabled by default)"
    no-binary-enable-wheel-cache: "Cache locally built wheels even with `--no-binary`"
    build-constraint: "Honor `--build-constraint` files during builds"
}

const PIP_DEPRECATED_FEATURES = {
    legacy-resolver: "Use the deprecated backtracking-free legacy dependency resolver"
    legacy-certs: "Use bundled certifi CA bundle instead of OS trust store"
}

const PIP_FORMAT_SENTINELS = {
    ":all:": "Apply to all packages"
    ":none:": "Clear the package set"
}

const PIP_CONFIG_KEYS = {
    "global.index-url": "Base URL of the Python Package Index"
    "global.extra-index-url": "Additional package index URLs"
    "global.trusted-host": "Hosts trusted without HTTPS verification"
    "global.find-links": "Additional local directories or HTML archive indexes"
    "global.timeout": "HTTP socket timeout in seconds"
    "global.retries": "Maximum HTTP connection retries"
    "global.proxy": "HTTP/HTTPS proxy URL"
    "global.cert": "Path to PEM CA certificate bundle"
    "global.client-cert": "Path to SSL client certificate PEM file"
    "global.cache-dir": "Directory used to store pip cache data"
    "global.no-cache-dir": "Disable the pip wheel and HTTP cache"
    "global.require-virtualenv": "Refuse to run outside an active virtual environment"
    "global.disable-pip-version-check": "Disable periodic PyPI checks for newer pip releases"
    "global.keyring-provider": "Keyring credential lookup mode"
    "install.upgrade-strategy": "Default dependency upgrade strategy"
    "install.no-compile": "Skip compiling installed `.py` files to bytecode"
    "install.user": "Install into the user site-packages directory by default"
    "install.break-system-packages": "Allow modifying externally managed environments"
    "list.format": "Default output format for `pip list`"
}

const PIP_SUBCOMMANDS = {
    install: "Install packages"
    lock: "Generate a PEP 751 lock file"
    download: "Download packages"
    uninstall: "Uninstall packages"
    freeze: "Output installed packages in requirements format"
    inspect: "Inspect the Python environment as JSON"
    list: "List installed packages"
    show: "Show information about installed packages"
    check: "Verify installed packages have compatible dependencies"
    config: "Manage local and global configuration"
    search: "Search PyPI for packages"
    cache: "Inspect and manage pip's wheel cache"
    index: "Inspect information available from package indexes"
    wheel: "Build wheels from your requirements"
    hash: "Compute hashes of package archives"
    completion: "Print shell command-completion helper script"
    debug: "Show information useful for debugging"
    help: "Show help for commands"
}

# Nearest ancestor directory containing `file`, or null
def pip-find-up [file: string]: nothing -> any {
    mut dir = ($env.PWD | path expand)
    loop {
        if ($dir | path join $file | path exists) { return $dir }
        let parent = ($dir | path dirname)
        if $parent == $dir { return null }
        $dir = $parent
    }
}

# PEP 735 `[dependency-groups]` defined in the nearest `pyproject.toml`
@refresh --watch [pyproject.toml]
def pip-dependency-groups []: nothing -> table<name: string, description: string> {
    let root = (pip-find-up pyproject.toml)
    if $root == null { return [] }
    try {
        open ($root | path join pyproject.toml)
        | get -o dependency-groups
        | default {}
        | transpose name specs
        | each {|row|
            let summary = (
                $row.specs
                | where ($it | describe) == string
                | first 5
                | str join ", "
            )
            {name: $row.name, description: ($summary | default "dependency group")}
        }
    } catch { [] }
}

# Installed packages discovered from `.dist-info` directories in the active or local environment
@refresh 10sec
def pip-installed [--python: path, --path: directory]: nothing -> table<name: string, description: string> {
    mut roots = []
    if ($path | is-not-empty) {
        $roots = ($roots ++ [($path | path expand)])
    } else if ($python | is-not-empty) {
        let p = ($python | path expand)
        let base = if ($p | path type) == dir { $p } else { $p | path dirname | path dirname }
        $roots = ($roots ++ (try { glob ($base | path join "lib/python*/site-packages") } catch { [] }))
    } else {
        for env_root in [
            ($env.VIRTUAL_ENV? | default "")
            ($env.CONDA_PREFIX? | default "")
            ($env.PWD | path join ".venv")
            ($nu.home-dir | path join ".local")
        ] {
            if ($env_root | is-not-empty) and ($env_root | path exists) {
                let matches = (try { glob ($env_root | path join "lib/python*/site-packages") } catch { [] })
                $roots = ($roots ++ $matches)
            }
        }
    }
    $roots
    | uniq
    | each {|sp|
        try {
            %ls $sp
            | where ($it.name | str ends-with ".dist-info")
            | each {|entry|
                let stem = ($entry.name | path basename | str replace --regex '\.dist-info$' '')
                let parts = ($stem | parse --regex '^(?<pkg>.+?)-(?<ver>[0-9][^-]*)$' | get -o 0)
                if $parts != null {
                    {
                        name: ($parts.pkg | str replace --all "_" "-")
                        description: $"installed ($parts.ver)"
                    }
                }
            }
            | compact
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# Package name from installed distributions or arbitrary package specifier
type pip-package-name = string@pip-installed.name | string

# Comma-separated format-control value (`:all:`, `:none:`, or `pkg1,pkg2`)
type pip-format-control = list<string@$PIP_FORMAT_SENTINELS | pip-package-name>

# PEP 517 build-backend setting (`KEY=VALUE`)
type pip-config-setting = [key: string "=" value: text]

# Dependency group specifier (`group` or `path/to/pyproject.toml:group`)
type pip-group-spec = string@pip-dependency-groups.name | [manifest: path ":" group: string] | string

# Open pip config key
type pip-config-key = string@$PIP_CONFIG_KEYS | string

# Package Index Options
type pip-index-flags = (
    --index-url(-i --pypi-url): string                 # Base URL of the Python Package Index (PEP 503)
    --extra-index-url*: string                         # Additional package index URLs to query alongside `--index-url`
    --no-index                                         # Ignore package index and look only at `--find-links` locations
    --find-links(-f)*: path | string                   # URL or local directory/HTML file to scan for distributions
    --refresh-package*: pip-format-control             # Refresh cached index responses for `:all:` or comma-separated packages
    --uploaded-prior-to: string                        # Only consider packages uploaded prior to ISO-8601 timestamp or `P<n>D`
)

# Package Selection Options
type pip-package-selection-flags = (
    --pre                                              # Include pre-release and development versions
    --all-releases*: pip-format-control                # Allow pre-releases for `:all:`, `:none:`, or comma-separated packages
    --only-final*: pip-format-control                  # Restrict `:all:`, `:none:`, or comma-separated packages to final releases
    --no-binary*: pip-format-control                   # Do not use binary wheels for `:all:`, `:none:`, or listed packages
    --only-binary*: pip-format-control                 # Only use binary wheels for `:all:`, `:none:`, or listed packages
    --prefer-binary                                    # Prefer older binary wheels over newer source distributions
)

# Target Python Environment Constraints
type pip-target-python-flags = (
    --platform*: string                                # Only use wheels compatible with `<platform>`
    --python-version: string                           # Python version (`3`, `3.12`, `312`) for wheel compatibility checks
    --implementation: string@$PIP_IMPLEMENTATIONS | string  # Interpreter implementation
    --abi*: string                                     # Only use wheels compatible with `<abi>` (e.g. `cp312`, `abi3`)
)

# Shared Requirement & Build Resolution Options
type pip-requirement-flags = (
    --requirement(-r)*: path                           # Install or resolve from requirements.txt or pylock.toml file
    --requirements-from-script*: path                  # Read PEP 723 inline script dependencies from `<file>`
    --constraint(-c)*: path                            # Constrain package versions using a constraints file
    --build-constraint*: path                          # Constrain PEP 517 build dependencies using a constraints file
    --group*: pip-group-spec                           # Select a dependency group (`group` or `pyproject.toml:group`)
    --no-deps(--no-dependencies)                       # Do not resolve or install package dependencies
    --only-deps(--only-dependencies)                   # Resolve/install only dependencies of the given requirements
    --src(--source --source-dir --source-directory): directory  # Directory to check out editable VCS projects into
    --ignore-requires-python                           # Ignore `Requires-Python` metadata constraints
    --no-build-isolation                               # Disable isolated build environments when building sdists
    --use-pep517                                       # Build source distributions using PEP 517 backends
    --check-build-dependencies                         # Check build dependencies when `--no-build-isolation` is active
    --require-hashes                                   # Require cryptographic hash verification for every package
    --no-require-hashes                                # Do not implicitly enable `--require-hashes` when hashes appear
    --progress-bar: string@$PIP_PROGRESS_BARS          # Progress bar display mode
)

# The PyPA Python package installer
@global
export extern pip [
    --help(-h)                                         # Show help message
    --debug                                            # Let unhandled exceptions propagate instead of logging them
    --isolated                                         # Ignore environment variables and user configuration files
    --require-virtualenv(--require-venv)               # Refuse to run outside a virtual environment
    --python: path                                     # Run pip using the specified Python interpreter or virtualenv
    --verbose(-v)*                                     # Increase output verbosity (repeatable up to 3 times)
    --quiet(-q)*                                       # Decrease output verbosity (repeatable up to 3 times)
    --log(--log-file --local-log): path                # Path to a verbose appending log file
    --no-input                                         # Disable all interactive prompts for credentials or confirmation
    --keyring-provider: string@$PIP_KEYRING_PROVIDERS  # Credential lookup mechanism via `keyring`
    --proxy: string                                    # HTTP/HTTPS proxy (`scheme://[user:passwd@]host:port`)
    --no-proxy-env                                     # Ignore proxy environment variables
    --retries: int                                     # Maximum HTTP connection attempts per request
    --resume-retries: int                              # Maximum attempts to resume incomplete downloads
    --timeout(--default-timeout): float                # Socket timeout in seconds
    --exists-action*: string@$PIP_EXISTS_ACTIONS       # Action when a checkout or path already exists
    --trusted-host*: string                            # Host or `host:port` trusted without valid HTTPS
    --cert: path                                       # Path to PEM-encoded CA certificate bundle
    --client-cert: path                                # Path to PEM SSL client certificate and private key
    --cache-dir: directory                             # Store cache data in `<dir>`
    --no-cache-dir                                     # Disable the wheel and HTTP cache
    --disable-pip-version-check                        # Skip periodic PyPI check for newer pip versions
    --no-color                                         # Suppress colored output
    --use-feature*: string@$PIP_FEATURES               # Enable opt-in pip feature flags
    --use-deprecated*: string@$PIP_DEPRECATED_FEATURES # Enable deprecated pip behavior
]

# Show pip version or help
export extern pip [
    (
        --version(-V)                                  # Show pip version and exit
        | --help(-h)                                   # Show help message
    )
]

# The PyPA Python 3 package installer
export extern pip3 [
    ...args: string@(argv-of pip)                      # Arguments forwarded to pip
]

# Install Python packages
@at-most-one [--only-deps --no-deps]
@at-most-one [--only-deps --no-dependencies]
@at-most-one [--only-deps --requirement]
@at-most-one [--only-deps --requirements-from-script]
@at-most-one [--only-deps --group]
@at-most-one [--pre --all-releases]
@at-most-one [--pre --only-final]
@example "Install one or more packages" "pip install <package1> <package2>"
@example "Upgrade all specified packages to the latest version, installing any that are not already present" "pip install <package1> <package2> -U"
@example "Install a specific version of a package" "pip install <package>==<version>"
@example "Install packages listed in a file" "pip install -r <path_to_requirements_txt>"
@example "Install a package from a local archive or directory" "pip install <path_to_file_whl_path_to_file_tar_gz_path_to_directory>"
@example "Install a package from a Git repository" "pip install git+https://<example_com>/<user>/<repository>.git"
@example "Install a package from an alternative source (URL or directory) instead of PyPI" "pip install -f <url_path_to_directory> <package>"
@example "Install the local package in the current directory in develop (editable) mode" "pip install -e ."
@example "Install a package (see `pip install` for more install examples)" "pip install <package>"
@example "Install a package to the user's directory instead of the system-wide default location" "pip install --user <package>"
@example "Upgrade a package" "pip install -U <package>"
@example "Install packages from a file" "pip install -r <requirements_txt>"
@example "Install packages" "pip install <package>..."
@example "Upgrade a package" "pip install --upgrade <package>"
@example "Output and install packages in a requirement file" "pip install -r requirements.txt"
@example "Install specific version of a package" "pip install -I SomePackage1==1.1.0 'SomePackage2>=1.0.4'"
export extern "pip install" [
    ...pip-requirement-flags
    ...pip-target-python-flags
    ...pip-index-flags
    ...pip-package-selection-flags
    --editable(-e)*: path | string                     # Install local project path or VCS URL in editable mode
    --dry-run                                          # Report what would be installed without modifying the environment
    --target(-t): directory                            # Install packages directly into `<dir>`
    --[no-]user                                        # Install to the Python user site-packages directory
    --root: directory                                  # Install everything relative to this alternate root directory
    --prefix: directory                                # Installation prefix where `lib`, `bin`, and data folders go
    --upgrade(-U)                                      # Upgrade specified packages to the newest available version
    --upgrade-strategy: string@$PIP_UPGRADE_STRATEGIES # How transitive dependency upgrades are handled
    --force-reinstall                                  # Reinstall all packages even if already up to date
    --ignore-installed(-I)                             # Ignore already installed packages and overwrite them
    --break-system-packages                            # Allow modifying an `EXTERNALLY-MANAGED` Python environment
    --config-settings(-C)*: pip-config-setting         # `KEY=VALUE` build settings passed to the PEP 517 backend
    --[no-]compile                                     # Compile installed Python source files to bytecode
    --no-warn-script-location                          # Do not warn when installing scripts outside `PATH`
    --no-warn-conflicts                                # Do not warn about broken dependency conflicts
    --root-user-action: string@$PIP_ROOT_ACTIONS       # Action when pip is invoked as root (`warn` or `ignore`)
    --report: path                                     # Write a JSON installation report to `<file>` (`-` for stdout)
    --no-clean                                         # Do not clean up temporary build directories
    ...requirements: path | string                     # Package requirement specifiers, URLs, wheels, or project paths
]

# Generate an experimental PEP 751 pylock.toml lock file
@at-most-one [--only-deps --no-deps]
@at-most-one [--only-deps --requirement]
@at-most-one [--only-deps --group]
@at-most-one [--pre --all-releases]
@at-most-one [--pre --only-final]
@example "Generate a `pylock.toml` for the current project" "pip lock -e ."
@example "Lock dependencies from a requirements file" "pip lock -r <path_to_requirements_txt>"
@example "Specify a custom output file for the lock" "pip lock -o <path_to_lockfile_toml>"
@example "Lock a specific package and its dependencies" "pip lock <package>"
export extern "pip lock" [
    --output(-o): path                                 # Output lockfile path (default: `pylock.toml`, `-` for stdout)
    ...pip-requirement-flags
    ...pip-index-flags
    ...pip-package-selection-flags
    --editable(-e)*: path | string                     # Lock local project path or VCS URL in editable mode
    --config-settings(-C)*: pip-config-setting         # `KEY=VALUE` build settings passed to the PEP 517 backend
    ...requirements: path | string                     # Package requirement specifiers or project paths to lock
]

# Download packages and archives without installing them
@at-most-one [--only-deps --no-deps]
@at-most-one [--only-deps --requirement]
@at-most-one [--only-deps --group]
@at-most-one [--pre --all-releases]
@at-most-one [--pre --only-final]
@example "Download a package wheel or source archive to the current directory" "pip download <package>"
@example "Download a specific version of a package" "pip download <package>==<version>"
@example "Download a package and its dependencies to a specific directory" "pip download <package> -d <path_to_directory>"
@example "Download a package for a specific platform and Python version" "pip download <package> --only-binary :all: --platform <platform> --python-version <version>"
@example "Download a package from a specific index URL" "pip download <package> -i <url>"
export extern "pip download" [
    --dest(-d --destination-dir --destination-directory): directory  # Download packages into `<dir>`
    --no-clean                                         # Do not clean up temporary build directories
    ...pip-requirement-flags
    ...pip-target-python-flags
    ...pip-index-flags
    ...pip-package-selection-flags
    ...requirements: path | string                     # Package requirement specifiers, URLs, or project paths
]

# Uninstall packages from the environment
@example "Uninstall a package" "pip uninstall <package>"
@example "Uninstall packages listed in a specific file" "pip uninstall -r <path_to_requirements_txt>"
@example "Uninstall package without asking for confirmation" "pip uninstall -y <package>"
export extern "pip uninstall" [
    --requirement(-r)*: path                           # Uninstall all packages listed in the given requirements file
    --yes(-y)                                          # Do not ask for confirmation before removing files
    --root-user-action: string@$PIP_ROOT_ACTIONS       # Action when pip is invoked as root (`warn` or `ignore`)
    --break-system-packages                            # Allow modifying an `EXTERNALLY-MANAGED` Python environment
    ...packages: pip-package-name                      # Installed packages to uninstall
]

# Output installed packages in pinned requirements format
@at-most-one [--path --user]
@at-most-one [--path --local]
@example "Write installed packages to the `requirements.txt` file" "pip freeze o> requirements.txt"
@example "List installed packages in a virtual environment, excluding globally installed packages" "pip freeze -l"
@example "List installed packages in the user-site" "pip freeze --user"
@example "List all packages, including `pip`, `distribute`, `setuptools`, and `wheel` (they are skipped by default)" "pip freeze --all"
@example "Save installed packages to file" "pip freeze o> <requirements_txt>"
@example "Output and install packages in a requirement file" "pip freeze o> requirements.txt"
export extern "pip freeze" [
    --requirement(-r)*: path                           # Preserve ordering and comments from an existing requirements file
    --local(-l)                                        # Omit globally installed packages inside virtualenvs with global access
    --user                                             # Only output packages installed in user-site
    --path*: directory                                 # Restrict listing to the specified installation path(s)
    --all                                              # Include packaging tools (`pip`, `setuptools`, `wheel`, `distribute`)
    --exclude-editable                                 # Exclude editable installations from output
    --exclude*: pip-package-name                       # Exclude specific package(s) from output
]

# Inspect the Python environment and emit a JSON report
@at-most-one [--path --user]
@at-most-one [--path --local]
@example "Inspect and save output to a file" "pip inspect o> <environment_report_json>"
@example "Inspect only locally installed packages (not global)" "pip inspect --local"
@example "Inspect only user-installed packages" "pip inspect --user"
@example "Inspect packages in a specific path" "pip inspect --path <path_to_environment>"
@example "Inspect with verbose output (Note: the `-v` flag can be repeated to increase verbosity)" "pip inspect -v"
export extern "pip inspect" [
    --local                                            # Omit globally installed packages inside virtualenvs with global access
    --user                                             # Only inspect packages installed in user-site
    --path*: directory                                 # Restrict inspection to the specified installation path(s)
]

# List installed packages
@at-most-one [--outdated --uptodate]
@at-most-one [--path --user]
@at-most-one [--path --local]
@at-most-one [--pre --all-releases]
@at-most-one [--pre --only-final]
@example "List outdated packages that can be upgraded" "pip list -o"
@example "List up-to-date packages" "pip list -u"
@example "List packages with JSON formatting" "pip list --format json"
@example "List packages that are not required by other packages" "pip list --not-required"
@example "List packages installed in user-site only" "pip list --user"
@example "List packages and exclude editable packages from output" "pip list --exclude-editable"
@example "List packages in freeze format (unlike `pip freeze`, does not show editable install information)" "pip list --format freeze"
@example "List outdated packages" "pip list --outdated"
export extern "pip list" [
    --outdated(-o)                                     # List outdated packages with latest available versions
    --uptodate(-u)                                     # List packages that are already up to date
    --editable(-e)                                     # List only editable projects
    --local(-l)                                        # Omit globally installed packages inside virtualenvs with global access
    --user                                             # Only list packages installed in user-site
    --path*: directory                                 # Restrict listing to the specified installation path(s)
    --format: string@$PIP_LIST_FORMATS                 # Output format (`columns`, `freeze`, or `json`)
    --not-required                                     # List only top-level packages not required by any other installed package
    (
        --exclude-editable                             # Exclude editable packages from output
        | --include-editable                           # Include editable packages in output (default)
    )?
    --exclude*: pip-package-name                       # Exclude specific package(s) from output
    ...pip-index-flags
    ...pip-package-selection-flags
]

# Show metadata about one or more installed packages
@example "Show information about a package" "pip show <package>"
@example "Show all information about a package" "pip show -v <package>"
@example "Show all installed files for a package" "pip show -f <package>"
export extern "pip show" [
    --files(-f)                                        # Show the full list of installed files for each package
    ...packages: pip-package-name                      # Installed package name(s) to inspect
]

# Verify installed packages have compatible dependencies
@example "Check and log output to a file" "pip check --log <path_to_file>"
export extern "pip check" []

# Manage local, user, and global pip configuration
@global
export extern "pip config" [
    --editor: string                                   # Editor executable to open configuration files with
    (
        --global                                       # Act on the system-wide configuration file only
        | --user                                       # Act on the user configuration file only
        | --site                                       # Act on the active virtual environment configuration file only
    )?
]

# List active configuration key-value settings
export extern "pip config list" []

# Edit a configuration file in an editor
@example "Edit the configuration file with the default editor" "pip config edit <--global_--user_--site>"
@example "Edit the configuration file with a specific editor" "pip config edit <--global_--user_--site> --editor <path_to_editor_binary>"
export extern "pip config edit" []

# Get the value of a `section.option` setting
@example "Get the value for a command option" "pip config get <command_option> <--global_--user_--site>"
export extern "pip config get" [
    name: pip-config-key                               # Configuration key in `section.option` form
]

# Set the value of a `section.option` setting
@example "Set the value for a command option" "pip config set <command_option> <value> <--global_--user_--site>"
export extern "pip config set" [
    name: pip-config-key                               # Configuration key in `section.option` form
    value: string                                      # Value to assign
]

# Remove a `section.option` setting
@example "Unset the value for a command option" "pip config unset <command_option> <--global_--user_--site>"
export extern "pip config unset" [
    name: pip-config-key                               # Configuration key in `section.option` form
]

# List configuration files and values defined under each
export extern "pip config debug" []

# Search PyPI for packages
@example "Search for packages using a custom package index" "pip search -i <example_com> <query>"
@example "Search for a package" "pip search <package>"
export extern "pip search" [
    --index(-i): string                                # Base URL of Python Package Index XML-RPC endpoint
    ...query: string                                   # Search terms
]

# Inspect and manage pip's wheel cache
export extern "pip cache" []

# Print the filesystem path of pip's cache directory
export extern "pip cache dir" []

# Show statistics about pip's HTTP and locally built wheel caches
export extern "pip cache info" []

# List filenames of wheels stored in pip's cache
export extern "pip cache list" [
    pattern?: string                                   # Optional package name or glob pattern filter
    --format: string@$PIP_CACHE_FORMATS                # Output format (`human` or `abspath`)
]

# Remove wheel entries matching `<pattern>` from pip's cache
@example "Remove cached files matching a specific package name" "pip cache remove <package_name>"
export extern "pip cache remove" [
    pattern: string                                    # Package name or glob pattern (`*` for all wheels)
]

# Remove all items from pip's HTTP and wheel caches
export extern "pip cache purge" []

# Inspect information available from package indexes
export extern "pip index" []

# List available versions of a package from package indexes
@at-most-one [--pre --all-releases]
@at-most-one [--pre --only-final]
@example "List all available versions of a package" "pip index versions <package>"
@example "List versions from a specific index" "pip index versions <package> --index-url <https_test_pypi_org_simple>"
@example "Include pre-release versions" "pip index versions <package> --pre"
@example "Include an additional index" "pip index versions <package> --extra-index-url <https_example_com_simple>"
@example "List versions for a specific platform" "pip index versions <package> --platform <linux_x86_64>"
export extern "pip index versions" [
    package: string                                    # Package name to query available versions for
    --ignore-requires-python                           # Ignore `Requires-Python` compatibility checks
    --json                                             # Emit machine-readable JSON output
    ...pip-target-python-flags
    ...pip-index-flags
    ...pip-package-selection-flags
]

# Build Wheel archives for requirements and dependencies
@at-most-one [--only-deps --no-deps]
@at-most-one [--only-deps --requirement]
@at-most-one [--only-deps --group]
@at-most-one [--pre --all-releases]
@at-most-one [--pre --only-final]
@example "Build a wheel for a package" "pip wheel <package>"
@example "Build wheels for packages in requirements file" "pip wheel -r <path_to_requirements_txt>"
@example "Build wheel to a specific directory" "pip wheel <package> -w <path_to_directory>"
@example "Build wheel without dependencies" "pip wheel <package> --no-deps"
@example "Build wheel from local project" "pip wheel <path_to_project>"
@example "Build wheel from Git repository" "pip wheel git+<https_github_com_user_repo_git>"
export extern "pip wheel" [
    --wheel-dir(-w): directory                         # Build wheels into `<dir>` (default: current directory)
    --no-verify                                        # Skip verifying whether built wheel archives are valid
    --no-clean                                         # Do not clean up temporary build directories
    --editable(-e)*: path | string                     # Build an editable project path or VCS URL
    --config-settings(-C)*: pip-config-setting         # `KEY=VALUE` build settings passed to the PEP 517 backend
    ...pip-requirement-flags
    ...pip-index-flags
    ...pip-package-selection-flags
    ...requirements: path | string                     # Package requirement specifiers, URLs, or project paths
]

# Compute cryptographic hashes of local package archives
@example "Generate hash for a package file" "pip hash <path_to_package_whl>"
@example "Generate hash using a specific algorithm" "pip hash -a <sha256_sha384_sha512> <path_to_package_whl>"
@example "Generate hashes for multiple files" "pip hash <path_to_package1_whl> <path_to_package2_whl>"
@example "Generate hash for downloaded archive" "pip hash <path_to_package_tar_gz>"
export extern "pip hash" [
    --algorithm(-a): string@$PIP_HASH_ALGORITHMS       # Hash digest algorithm (`sha256`, `sha384`, `sha512`)
    ...files: path                                     # Package archive files to hash
]

# Emit command-completion script for a shell
export extern "pip completion" [
    (
        --bash(-b)                                     # Emit completion script for bash
        | --zsh(-z)                                    # Emit completion script for zsh
        | --fish(-f)                                   # Emit completion script for fish
        | --powershell(-p)                             # Emit completion script for PowerShell
    )?
]

# Show environment, tag, and configuration details useful for debugging
@example "Show debug information for a specific platform" "pip debug --platform <platform>"
@example "Show debug information for a specific Python version" "pip debug --python-version <version>"
@example "Show debug information for a specific Python implementation" "pip debug --implementation <implementation>"
@example "Show debug information for a specific ABI" "pip debug --abi <abi>"
export extern "pip debug" [
    ...pip-target-python-flags
]

# Show help for a pip command
export extern "pip help" [
    subcommand?: string@$PIP_SUBCOMMANDS               # Subcommand to show help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
