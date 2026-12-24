# Completions for pipx, the isolated Python application installer and runner, in the completion language.
# Load with `use pipx-completions.nu *`.

const PIPX_FETCH_PYTHON = {
    always: "Always fetch and use a standalone python-build-standalone interpreter"
    missing: "Download a standalone Python interpreter only when not found locally"
    never: "Never download standalone Python interpreters (default)"
}

const PIPX_BACKENDS = {
    pip: "Create virtual environments and manage packages using venv and pip"
    uv: "Create virtual environments and manage packages using uv"
}

const PIPX_UPGRADE_STRATEGIES = {
    only-if-needed: "Upgrade dependencies only when current versions do not satisfy constraints"
    eager: "Upgrade all transitive dependencies regardless of compatibility"
}

const PIPX_OUTPUT_FORMATS = {
    human: "Human-readable terminal output (default)"
    json: "Machine-readable JSON operation envelope"
}

const PIPX_ENV_VARS = {
    PIPX_HOME: "Base pipx home directory containing `venvs/`"
    PIPX_LOCAL_VENVS: "Directory holding pipx-managed virtual environments"
    PIPX_BIN_DIR: "Directory where exposed application binaries are linked"
    PIPX_MAN_DIR: "Directory where exposed manual pages are linked"
    PIPX_COMPLETION_DIR: "Directory where exposed shell completion scripts are linked"
    PIPX_SHARED_LIBS: "Directory holding shared pip/packaging libraries"
    PIPX_LOG_DIR: "Directory holding pipx command execution logs"
    PIPX_TRASH_DIR: "Directory used for atomic removal staging"
    PIPX_VENV_CACHEDIR: "Directory caching temporary `pipx run` environments"
    PIPX_STANDALONE_PYTHON_CACHEDIR: "Directory storing standalone Python builds"
    PIPX_DEFAULT_PYTHON: "Default Python interpreter used for new virtual environments"
    PIPX_DEFAULT_BACKEND: "Configured default backend (`pip` or `uv`)"
    PIPX_RESOLVED_BACKEND: "Effective backend selected for new virtual environments"
    PIPX_FETCH_PYTHON: "Default standalone Python download policy (`always`, `missing`, `never`)"
    PIPX_COOLDOWN: "Default minimum package upload age in days"
    PIPX_MAX_LOGS: "Maximum number of retained command log files"
    PIPX_USE_EMOJI: "Whether emoji glyphs are rendered in terminal output"
    PIPX_GLOBAL_HOME: "Global pipx home directory used with `--global`"
    PIPX_GLOBAL_BIN_DIR: "Global binary directory used with `--global`"
    PIPX_GLOBAL_MAN_DIR: "Global manual page directory used with `--global`"
    PIPX_GLOBAL_COMPLETION_DIR: "Global completion directory used with `--global`"
}

const PIPX_SUBCOMMANDS = {
    install: "Install an application package into an isolated virtual environment"
    install-all: "Install all packages from a `pipx list --json` metadata file"
    uninject: "Uninstall injected packages from an existing virtual environment"
    inject: "Install extra packages into an existing virtual environment"
    expose: "Relink hidden or missing binaries and man pages of an environment"
    unexpose: "Hide binaries and man pages without deleting the environment"
    pin: "Pin an environment or its injected packages to prevent upgrades"
    unpin: "Unpin an environment and its injected packages"
    upgrade: "Upgrade one or more pipx-managed packages"
    upgrade-all: "Upgrade all pipx-managed packages"
    upgrade-shared: "Upgrade pipx's shared packaging libraries"
    uninstall: "Uninstall a pipx-managed virtual environment"
    uninstall-all: "Uninstall all pipx-managed packages"
    reset: "Remove all pipx packages, caches, logs, and standalone interpreters"
    reinstall: "Reinstall a pipx-managed package"
    reinstall-all: "Reinstall all pipx-managed packages"
    health: "Check whether installed virtual environments can run their Python interpreter"
    repair: "Repair broken package virtual environments"
    list: "List packages and applications installed with pipx"
    interpreter: "Inspect, prune, or upgrade pipx-managed standalone Python interpreters"
    cache: "Inspect or purge cached `pipx run` virtual environments"
    manifest: "Lock or sync tools declared in an explicit tool manifest"
    run: "Download and execute an application in a temporary cached virtual environment"
    exec: "Run an application from an existing pipx virtual environment"
    runpip: "Run pip (or `uv pip`) inside an existing pipx virtual environment"
    ensurepath: "Ensure pipx binary directories are on `PATH`"
    environment: "Print environment variables and derived paths used by pipx"
    completions: "Print instructions for enabling shell completions"
    help: "Show help for pipx or a subcommand"
}

# Candidate pipx `venvs` directories resolved from `$PIPX_LOCAL_VENVS`, `$PIPX_HOME`, or XDG defaults
def pipx-venv-roots [is_global: bool]: nothing -> list<string> {
    if $is_global {
        let ghome = ($env.PIPX_GLOBAL_HOME? | default "/opt/pipx" | path expand)
        return [($ghome | path join "venvs")]
    }
    if ($env.PIPX_LOCAL_VENVS? | default "" | is-not-empty) {
        return [($env.PIPX_LOCAL_VENVS | path expand)]
    }
    if ($env.PIPX_HOME? | default "" | is-not-empty) {
        return [($env.PIPX_HOME | path expand | path join "venvs")]
    }
    let xdg_data = ($env.XDG_DATA_HOME? | default ($nu.home-dir | path join ".local/share") | path expand)
    [
        ($xdg_data | path join "pipx/venvs")
        ($nu.home-dir | path join ".local/pipx/venvs")
    ]
}

# Installed pipx virtual environments with version and app metadata from `pipx_metadata.json`
@refresh 5sec
def pipx-venvs [--global]: nothing -> table<name: string, description: string> {
    pipx-venv-roots $global
    | where ($it | path exists)
    | each {|root|
        try {
            %ls $root
            | where type in [dir symlink]
            | each {|entry|
                let name = ($entry.name | path basename)
                let meta_path = ($entry.name | path join "pipx_metadata.json")
                let desc = if ($meta_path | path exists) {
                    try {
                        let meta = (open $meta_path)
                        let ver = ($meta | get -o main_package.package_version | default "")
                        let apps = ($meta | get -o main_package.apps | default [] | str join ", ")
                        if ($apps | is-not-empty) {
                            [$ver $"apps: ($apps)"] | where ($it | is-not-empty) | str join " · "
                        } else {
                            $ver | default "pipx venv"
                        }
                    } catch { "pipx venv" }
                } else {
                    "pipx venv"
                }
                {name: $name, description: $desc}
            }
        } catch { [] }
    }
    | flatten
    | uniq-by name
}

# Installed pipx environment name (open under `--strict` so uncreated/custom names pass too)
type pipx-venv-name = string@pipx-venvs.name | string

# Package specifier, PEP 723 script path, archive, or VCS URL
type pipx-package-spec = path | string

# Dependency app exposure options
type pipx-dep-app-flags = (
    (
        --include-deps                                 # Expose apps and man pages from all dependencies
        | --include-resources-from*: string            # Expose apps and man pages from specific dependency package(s)
    )?
)

# Python interpreter and standalone build fetching options
type pipx-python-flags = (
    --python: path | string                            # Python executable name, version (`3.12`), or interpreter path
    (
        --fetch-python: string@$PIPX_FETCH_PYTHON      # Policy for downloading standalone Python builds
        | --fetch-missing-python                       # Deprecated alias for `--fetch-python=missing`
    )?
)

# Virtual environment & pip/uv installer forwarding options
type pipx-venv-flags = (
    --system-site-packages                             # Give the virtual environment access to system site-packages
    --index-url(-i): string                            # Base URL of the Python Package Index
    --editable(-e)                                     # Install project in editable mode
    --pip-args: string                                 # Arbitrary arguments forwarded to `pip install` / `uv pip install`
    --cooldown: int                                    # Ignore index artifacts uploaded fewer than `<DAYS>` days ago
)

# Output format option
type pipx-output-flag = (
    --output: string@$PIPX_OUTPUT_FORMATS              # Output format (`human` or `json`)
)

# Install and execute applications from Python packages in isolated virtual environments
@global
@example "Upgrade/reinstall/uninstall all installed packages" "pipx <upgrade-all_uninstall-all_reinstall-all>"
export extern pipx [
    --quiet(-q)*                                       # Give less output (repeatable up to 2 times)
    --verbose(-v)*                                     # Give more output (repeatable up to 3 times)
    --skip-maintenance                                 # Skip automatic upgrades of shared packaging libraries
    --global                                           # Perform action globally for all users
    --help(-h)                                         # Show help message
]

# Print pipx version or help
export extern pipx [
    (
        --version                                      # Print version and exit
        | --help(-h)                                   # Show help message
    )
]

# Install one or more packages or PEP 723 scripts into isolated virtual environments
@example "Install a package in a virtual environment and add entry points to path" "pipx install <package>"
@example "Install a package in a virtual environment with pip arguments" "pipx install --pip-args='<pip-args>' <package>"
export extern "pipx install" [
    ...pipx-dep-app-flags
    --force(-f)                                        # Overwrite existing virtual environment and exposed app links
    --upgrade(-U)                                      # Upgrade or downgrade existing environment if spec differs
    --upgrade-strategy: string@$PIPX_UPGRADE_STRATEGIES # Dependency upgrade strategy when `--upgrade` is active
    --suffix: string                                   # Suffix appended to virtual environment and app executable names
    ...pipx-python-flags
    --preinstall*: string                              # Package(s) to preinstall into the venv before the main package
    --app*: string                                     # Require this application entry point after installation
    --lock: path                                       # Install environment from an explicit `pylock.toml` lockfile
    ...pipx-venv-flags
    --backend: string@$PIPX_BACKENDS                   # Backend for creating venvs and installing (`pip` or `uv`)
    ...pipx-output-flag
    ...package_specs: pipx-package-spec                # Package name(s), PEP 723 script(s), local path(s), or VCS URL(s)
]

# Install all packages listed in a `pipx list --json` metadata file
export extern "pipx install-all" [
    --force(-f)                                        # Overwrite existing virtual environments and exposed app links
    ...pipx-python-flags
    ...pipx-venv-flags
    --backend: string@$PIPX_BACKENDS                   # Backend for creating venvs and installing (`pip` or `uv`)
    spec_metadata_file: path                           # JSON metadata snapshot generated by `pipx list --json`
]

# Uninstall injected packages from an existing pipx virtual environment
export extern "pipx uninject" [
    --leave-deps                                       # Uninstall only the named injected packages, leaving dependencies
    ...pipx-output-flag
    environment: pipx-venv-name                        # Existing pipx virtual environment to uninject from
    ...dependencies: string                            # Injected package name(s) to remove
]

# Install additional packages into an existing pipx virtual environment
@example "Inject dependencies into an existing virtual environment" "pipx inject <package> <dependency1> <dependency2>"
export extern "pipx inject" [
    --requirement(-r)*: path                           # File listing packages to inject (one requirement per line)
    --include-apps                                     # Expose binaries and man pages from the injected packages
    ...pipx-dep-app-flags
    ...pipx-venv-flags
    --force(-f)                                        # Overwrite existing files in `PIPX_BIN_DIR` and `PIPX_MAN_DIR`
    --with-suffix                                      # Apply the target environment's suffix to injected app binaries
    --backend: string@$PIPX_BACKENDS                   # Backend override (`pip` or `uv`)
    ...pipx-output-flag
    environment: pipx-venv-name                        # Existing pipx virtual environment to inject into
    ...dependencies: pipx-package-spec                 # Package name(s) or requirement specifiers to inject
]

# Relink hidden or missing binaries, man pages, and completions of an environment
export extern "pipx expose" [
    ...pipx-output-flag
    environment: pipx-venv-name                        # Existing pipx virtual environment to expose
]

# Hide binaries, man pages, and completions without deleting an environment
export extern "pipx unexpose" [
    ...pipx-output-flag
    environment: pipx-venv-name                        # Existing pipx virtual environment to hide
]

# Pin an installed package or its injected packages to prevent upgrades
export extern "pipx pin" [
    --injected-only                                    # Pin only injected packages inside the virtual environment
    --skip: ...string                                  # Skip pinning these injected packages (implies `--injected-only`)
    ...pipx-output-flag
    environment: pipx-venv-name                        # Existing pipx virtual environment to pin
]

# Unpin a pinned package and all injected packages in its virtual environment
export extern "pipx unpin" [
    ...pipx-output-flag
    environment: pipx-venv-name                        # Existing pipx virtual environment to unpin
]

# Upgrade one or more packages in their pipx virtual environments
export extern "pipx upgrade" [
    --include-injected                                 # Also upgrade packages injected into the environment
    --force(-f)                                        # Overwrite existing files in `PIPX_BIN_DIR` and `PIPX_MAN_DIR`
    ...pipx-venv-flags
    --install                                          # Install the package if not already installed
    ...pipx-python-flags
    --backend: string@$PIPX_BACKENDS                   # Backend override (`pip` or `uv`)
    ...pipx-output-flag
    ...packages: pipx-venv-name                        # Installed pipx environment(s) to upgrade
]

# Upgrade all pipx-managed packages
export extern "pipx upgrade-all" [
    --include-injected                                 # Also upgrade packages injected into each environment
    --skip: ...pipx-venv-name                          # Skip upgrading these pipx environments
    --force(-f)                                        # Overwrite existing files in `PIPX_BIN_DIR` and `PIPX_MAN_DIR`
    ...pipx-venv-flags
    --backend: string@$PIPX_BACKENDS                   # Backend override (`pip` or `uv`)
    ...pipx-output-flag
]

# Upgrade pipx's shared packaging libraries immediately
export extern "pipx upgrade-shared" [
    --pip-args: string                                 # Arbitrary arguments forwarded to `pip install --upgrade`
    ...pipx-output-flag
]

# Uninstall a pipx-managed virtual environment and its exposed binaries
@example "Uninstall a package" "pipx uninstall <package>"
export extern "pipx uninstall" [
    ...pipx-output-flag
    environment: pipx-venv-name                        # Existing pipx virtual environment to uninstall
]

# Uninstall all pipx-managed packages
export extern "pipx uninstall-all" [
    ...pipx-output-flag
]

# Uninstall all pipx packages and remove shared libraries, caches, interpreters, and logs
export extern "pipx reset" [
    --yes(-y)                                          # Reset without asking for interactive confirmation
    --dry-run                                          # Report what would be removed without deleting anything
    ...pipx-output-flag
]

# Reinstall an existing pipx-managed package
export extern "pipx reinstall" [
    ...pipx-python-flags
    --backend: string@$PIPX_BACKENDS                   # Rebuild the environment using this backend (`pip` or `uv`)
    ...pipx-output-flag
    environment: pipx-venv-name                        # Existing pipx virtual environment to reinstall
]

# Reinstall all pipx-managed packages
export extern "pipx reinstall-all" [
    ...pipx-python-flags
    --skip: ...pipx-venv-name                          # Skip reinstalling these pipx environments
    --backend: string@$PIPX_BACKENDS                   # Rebuild environments using this backend (`pip` or `uv`)
    ...pipx-output-flag
]

# Check whether installed package virtual environments have working Python interpreters
export extern "pipx health" [
    ...pipx-output-flag
    ...packages: pipx-venv-name                        # Optional subset of pipx environments to check
]

# Repair broken package virtual environments
export extern "pipx repair" [
    ...pipx-python-flags
    --backend: string@$PIPX_BACKENDS                   # Rebuild broken environments using this backend (`pip` or `uv`)
    ...pipx-output-flag
    ...packages: pipx-venv-name                        # Optional subset of pipx environments to repair
]

# List packages and applications installed with pipx
@at-most-one [--outdated --short]
@at-most-one [--outdated --pinned]
@at-most-one [--json --short]
@at-most-one [--json --pinned]
export extern "pipx list" [
    --include-injected                                 # Include packages injected into each main environment
    --outdated                                         # List only packages with an available upgrade
    (
        --short                                        # List package names and versions only
        | --pinned                                     # List pinned packages only
    )?
    (
        --output: string@$PIPX_OUTPUT_FORMATS          # Output format (`human` or `json`)
        | --json                                       # Print versioned JSON package snapshot for `pipx install-all`
    )?
    ...packages: pipx-venv-name                        # Optional subset of installed environments to list
]

# Interact with standalone Python interpreters managed by pipx
export extern "pipx interpreter" []

# List available pipx-managed standalone Python interpreters
export extern "pipx interpreter list" [
    ...pipx-output-flag
]

# Prune unused pipx-managed standalone Python interpreters
export extern "pipx interpreter prune" [
    ...pipx-output-flag
]

# Upgrade installed standalone Python interpreters to the latest patch release
export extern "pipx interpreter upgrade" [
    ...pipx-output-flag
]

# Manage cached `pipx run` virtual environments
export extern "pipx cache" []

# Print the cache directory for `pipx run` virtual environments
export extern "pipx cache dir" [
    ...pipx-output-flag
]

# Remove all cached `pipx run` virtual environments
export extern "pipx cache purge" [
    ...pipx-output-flag
]

# Manage tools declared in an explicit tool manifest
export extern "pipx manifest" []

# Resolve each tool in an explicit manifest into PEP 751 lock files
export extern "pipx manifest lock" [
    ...pipx-output-flag
    manifest: path                                     # Path to the tool manifest file
]

# Apply an explicit tool manifest by installing, upgrading, or pruning tools
export extern "pipx manifest sync" [
    --prune                                            # Uninstall environments absent from the manifest
    --backend: string@$PIPX_BACKENDS                   # Backend for new environments (`pip` or `uv`)
    ...pipx-output-flag
    manifest: path                                     # Path to the tool manifest file
]

# Download and run an application in a temporary cached virtual environment
@options-first
@example "Run an app in a temporary virtual environment" "pipx run <pycowsay> <moo>"
@example "Run an app in a temporary virtual environment with a package name different from the executable" "pipx run --spec <httpx-cli> <httpx> <http_www_github_com>"
export extern "pipx run" [
    (
        --no-cache                                     # Do not reuse a cached virtual environment if one exists
        | --refresh                                    # Rebuild and overwrite the cached virtual environment
    )?
    --no-path-check                                    # Skip checking whether the app is already on `PATH`
    --python-args: string                              # Arguments passed to the Python interpreter executing the app
    --path                                             # Interpret the application argument as a local script path
    --pypackages                                       # Run the application from local `__pypackages__` (PEP 582)
    --with*: string                                    # Extra dependencies to install into the temporary environment
    --spec: pipx-package-spec                          # Explicit package specifier or VCS URL providing the app
    ...pipx-python-flags
    ...pipx-venv-flags
    --backend: string@$PIPX_BACKENDS                   # Backend for the temporary environment (`pip` or `uv`)
    app: pipx-package-spec                             # Application or PEP 723 script to run
    ...app_args: string                                # Arguments forwarded directly to the application
]

# Run an application binary from an existing pipx virtual environment
@options-first
export extern "pipx exec" [
    environment: pipx-venv-name                        # Existing pipx virtual environment
    app: string                                        # Application executable inside the environment
    ...app_args: string                                # Arguments forwarded directly to the application
]

# Run pip (or `uv pip`) inside an existing pipx virtual environment
@options-first
export extern "pipx runpip" [
    package: pipx-venv-name                            # Existing pipx virtual environment to run pip inside
    ...pipargs: string                                 # Arguments forwarded directly to pip
]

# Ensure pipx binary and man directories are configured in `PATH`
export extern "pipx ensurepath" [
    --prepend                                          # Prepend pipx binary directory ahead of existing `PATH` entries
    --force(-f)                                        # Modify shell configuration even if `PATH` appears configured
    --all-shells                                       # Configure `PATH` across all supported shells
    --dry-run                                          # Report planned `PATH` edits without modifying shell files
]

# Print environment variables and derived paths used by pipx
export extern "pipx environment" [
    --value(-V): string@$PIPX_ENV_VARS | string        # Print only the value of the specified pipx variable
]

# Print instructions for enabling shell command completions for pipx
export extern "pipx completions" []

# Show help for pipx or a subcommand
export extern "pipx help" [
    subcommand?: string@$PIPX_SUBCOMMANDS              # Subcommand to show help for
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
