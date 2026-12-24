# Completions for conda, the cross-platform package and environment manager, in the completion language.
# Exports reusable `conda-*` flag spreads and live environment/package providers shared with `mamba` and `micromamba`.
# Load with `use conda-completions.nu *`.

export const CONDA_PLATFORMS = {
    linux-64: "64-bit x86 Linux"
    linux-aarch64: "64-bit ARM Linux (aarch64)"
    linux-ppc64le: "64-bit Little-Endian PowerPC Linux"
    linux-riscv64: "64-bit RISC-V Linux"
    linux-s390x: "IBM Z (s390x) Linux"
    linux-32: "32-bit x86 Linux"
    osx-arm64: "Apple Silicon macOS (arm64)"
    osx-64: "64-bit Intel macOS (x86_64)"
    win-64: "64-bit x86 Windows"
    win-arm64: "64-bit ARM Windows"
    win-32: "32-bit x86 Windows"
    noarch: "Platform-independent package architecture"
}

export const CONDA_CHANNELS = {
    conda-forge: "Community-maintained conda-forge package repository"
    bioconda: "Bioinformatics software channel"
    pytorch: "PyTorch official channel"
    nvidia: "NVIDIA CUDA toolkit channel"
    defaults: "Anaconda default channels"
    nodefaults: "Ignore default channels from `.condarc`"
}

export const CONDA_CHANNEL_PRIORITIES = {
    strict: "Prefer packages from highest-priority channel containing any version"
    flexible: "Prefer higher-priority channels while falling back for dependency compatibility"
    disabled: "Rank candidates solely by highest version number across channels"
}

export const CONDA_SOLVERS = {
    libmamba: "Fast libsolv-based C++ dependency solver (default)"
    classic: "Legacy pycosat/SAT Python dependency solver"
}

export const CONDA_SHELLS = {
    bash: "Bourne Again SHell"
    zsh: "Z shell"
    fish: "Friendly Interactive SHell"
    xonsh: "Xonsh Python-powered shell"
    tcsh: "TENEX C shell"
    powershell: "PowerShell"
    "cmd.exe": "Windows Command Prompt"
    posix: "POSIX-compliant shell"
    nu: "Nushell"
}

export const CONDA_EXPORT_FORMATS = {
    environment-yaml: "Standard Conda `environment.yml` format"
    environment-json: "JSON representation of `environment.yml`"
    explicit: "Pinned `@EXPLICIT` URL lockfile format"
    reqs: "Conda `package=version=build` requirements text format"
}

export const CONDA_EXPERIMENTAL = {
    jlap: "Incremental `.jlap` repodata patch downloads"
    lock: "Filesystem lock contention protection on package caches"
}

export const CONDA_CONFIG_KEYS = {
    channels: "Ordered list of Conda channels searched for packages"
    channel_priority: "Channel precedence policy (`strict`, `flexible`, `disabled`)"
    channel_alias: "Base URL prepended to short channel names"
    default_channels: "Channels expanded when `defaults` is present"
    custom_channels: "Mapping of custom channel names to base URLs"
    migrated_custom_channels: "Historical URLs of migrated custom channels"
    override_channels_enabled: "Whether `--override-channels` is permitted"
    allowlist_channels: "Explicit allowlist of permitted Conda channels"
    auto_activate: "Automatically activate `base` environment on shell startup"
    auto_activate_base: "Automatically activate `base` environment on shell startup"
    auto_stack: "Maximum depth of automatic `--stack` activations"
    auto_update_conda: "Automatically update `conda` alongside `conda update`"
    always_yes: "Assume `--yes` on confirmation prompts"
    always_copy: "Copy files instead of hard-linking from package cache"
    always_softlink: "Soft-link files from package cache when possible"
    allow_softlinks: "Allow falling back to soft-links across filesystems"
    changeps1: "Prepend active `(env)` indicator to shell prompt"
    env_prompt: "Template string for active environment prompt prefix"
    envs_dirs: "Directories searched for named Conda environments"
    pkgs_dirs: "Directories used for Conda package caches"
    solver: "Dependency solver backend (`libmamba` or `classic`)"
    ssl_verify: "TLS certificate verification (`true`, `false`, or CA bundle path)"
    client_ssl_cert: "Client TLS certificate file path"
    client_ssl_cert_key: "Client TLS private key file path"
    proxy_servers: "HTTP and HTTPS proxy URL mapping"
    remote_connect_timeout_secs: "HTTP connection timeout in seconds"
    remote_read_timeout_secs: "HTTP read timeout in seconds"
    remote_max_retries: "Maximum HTTP retry attempts"
    local_repodata_ttl: "Repodata cache TTL in seconds (`1` uses HTTP Cache-Control)"
    repodata_fns: "Repodata filenames queried in order (e.g. `current_repodata.json`, `repodata.json`)"
    repodata_threads: "Thread pool size for repodata fetching and parsing"
    fetch_threads: "Thread pool size for parallel package archive downloads"
    verify_threads: "Thread pool size for package integrity verification"
    execute_threads: "Thread pool size for package extraction and linking"
    safety_checks: "Package verification level (`enabled`, `warn`, `disabled`)"
    extra_safety_checks: "Verify SHA-256 checksums of extracted package members"
    path_conflict: "File conflict policy (`clobber`, `warn`, `prevent`)"
    pip_interop_enabled: "Allow solver to account for pip-installed distributions"
    report_errors: "Prompt or send crash reports automatically"
    show_channel_urls: "Display channel names in `conda list` and transaction tables"
    shortcuts: "Create OS Start Menu / desktop shortcuts on package install"
    subdir: "Target platform subdirectory override (e.g. `linux-64`, `osx-arm64`)"
    subdirs: "Ordered platform subdirectories queried by solver"
    track_features: "List of Conda track-features to enable"
    use_only_tar_bz2: "Ignore `.conda` v2 archives and fetch `.tar.bz2` only"
    create_default_packages: "Packages installed automatically into every new environment"
    pinned_packages: "Package version constraints enforced on every environment transaction"
    aggressive_update_packages: "Critical security packages updated on every transaction"
     disallowed_packages: "Package specs prohibited from being installed"
}

# Derive human-friendly Conda environment name + path rows from prefix paths
def conda-prefixes-to-rows [prefixes: list<string>, root_hint?: string]: nothing -> table<name: string, prefix: string, description: string> {
    let norm_root = if ($root_hint | is-not-empty) { $root_hint | path expand } else { "" }
    $prefixes
    | where ($it | str trim | is-not-empty)
    | each {|raw| $raw | str trim | path expand }
    | uniq
    | each {|pfx|
        let parent_base = ($pfx | path dirname | path basename)
        let base_name = ($pfx | path basename)
        let env_name = if ($norm_root | is-not-empty) and ($pfx == $norm_root) {
            "base"
        } else if $parent_base == "envs" {
            $base_name
        } else if ($base_name =~ '^(miniconda|anaconda|miniforge|mambaforge|micromamba|conda)') {
            "base"
        } else {
            $base_name
        }
        {name: $env_name, prefix: $pfx, description: $pfx}
    }
    | uniq-by name
}

# Known Conda/Mamba/Micromamba environments from `~/.conda/environments.txt` and `<root>/envs/*`
@refresh 5sec
export def conda-envs [
    --root-prefix(-r): directory                       # Optional Conda/Mamba root prefix override
]: nothing -> table<name: string, prefix: string, description: string> {
    let envs_txt = (
        $env.CONDA_ENVIRONMENTS_TXT?
        | default ($nu.home-dir | path join ".conda/environments.txt")
        | path expand
    )
    let from_txt = if ($envs_txt | path exists) {
        try {
            open --raw $envs_txt
            | lines
            | where {|l| ($l | str trim | is-not-empty) and not ($l | str trim | str starts-with "#") }
        } catch { [] }
    } else {
        []
    }
    let root_candidates = [
        ($root_prefix | default "")
        ($env.MAMBA_ROOT_PREFIX? | default "")
        ($env.CONDA_ROOT? | default "")
        (if ($env.CONDA_EXE? | default "" | is-not-empty) { $env.CONDA_EXE | path dirname | path dirname } else { "" })
        ($nu.home-dir | path join "miniforge3")
        ($nu.home-dir | path join "mambaforge")
        ($nu.home-dir | path join "miniconda3")
        ($nu.home-dir | path join "anaconda3")
        ($nu.home-dir | path join "micromamba")
        ($nu.home-dir | path join ".local/share/mamba")
    ]
    | where ($it | is-not-empty)
    | each { path expand }
    | uniq

    let primary_root = ($root_candidates | where ($it | path exists) | get -o 0 | default "")
    let from_dirs = (
        $root_candidates
        | where ($it | path exists)
        | each {|root|
            let base_entry = if ($root | path join "conda-meta" | path exists) { [$root] } else { [] }
            let envs_dir = ($root | path join "envs")
            let sub_entries = if ($envs_dir | path exists) {
                try {
                    %ls $envs_dir
                    | where type in [dir symlink]
                    | get name
                    | where {|d| ($d | path join "conda-meta" | path exists) }
                } catch { [] }
            } else {
                []
            }
            $base_entry ++ $sub_entries
        }
        | flatten
    )

    let rows = (conda-prefixes-to-rows ($from_txt ++ $from_dirs) $primary_root)
    if ($rows | is-empty) {
        [{name: "base", prefix: "", description: "Base Conda environment"}]
    } else if ("base" in ($rows | get name)) {
        $rows
    } else {
        [{name: "base", prefix: "", description: "Base Conda environment"}] ++ $rows
    }
}

# Installed Conda packages read directly from `<prefix>/conda-meta/*.json`
@refresh 10sec
export def conda-installed [
    --name(-n): string                                 # Target environment name
    --prefix(-p): directory                            # Target environment prefix path
    --root-prefix(-r): directory                       # Optional Conda/Mamba root prefix override
]: nothing -> table<name: string, description: string> {
    let target_prefix = if ($prefix | is-not-empty) {
        $prefix | path expand
    } else if ($name | is-not-empty) {
        let matched = (
            conda-envs --root-prefix $root_prefix
            | where name == $name
            | get -o 0.prefix
            | default ""
        )
        $matched
    } else {
        $env.CONDA_PREFIX? | default ""
    }
    if ($target_prefix | is-empty) or not ($target_prefix | path join "conda-meta" | path exists) {
        return []
    }
    try {
        %ls ($target_prefix | path join "conda-meta")
        | where ($it.name | str ends-with ".json")
        | each {|entry|
            let stem = ($entry.name | path basename | str replace --regex '\.json$' '')
            let parsed = ($stem | parse --regex '^(?<pkg>.+)-(?<ver>[^-]+)-(?<build>[^-]+)$' | get -o 0)
            if $parsed != null {
                {name: $parsed.pkg, description: $"($parsed.ver) · ($parsed.build)"}
            }
        }
        | compact
        | uniq-by name
    } catch { [] }
}

# Open Conda environment name (`base` and `~/.conda/environments.txt` entries, or new/custom env name)
export type conda-env-name = string@conda-envs.name | string

# Environment name or filesystem prefix directory (for `activate` and `--clone`)
export type conda-env-or-prefix = string@conda-envs.name | directory | string

# Installed Conda package name in the selected environment (open under `--strict`)
export type conda-installed-pkg = string@conda-installed.name | string

# Conda channel name or URL
export type conda-channel = string@$CONDA_CHANNELS | string

# Conda platform subdirectory (`linux-64`, `osx-arm64`, `win-64`, `noarch`, ...)
export type conda-platform = string@$CONDA_PLATFORMS | string

# Conda `.condarc` configuration key
export type conda-config-key = string@$CONDA_CONFIG_KEYS | string

# `KEY=VALUE` environment variable assignment
export type conda-kv = [key: string "=" value: text]

# Target environment selector shared across `conda`, `mamba`, and `micromamba`
export type conda-target-env = (
    (
        --name(-n): conda-env-name                     # Name of target environment
        | --prefix(-p): directory                      # Full filesystem path to environment prefix
    )?
)

# Channel selection and priority options shared across `conda`, `mamba`, and `micromamba`
export type conda-channel-flags = (
    --channel(-c)*: conda-channel                      # Additional channel(s) to search for packages
    --override-channels                                # Do not search default or `.condarc` channels
    (
        --strict-channel-priority                      # Prefer packages from highest-priority channel strictly
        | --no-channel-priority                        # Disable channel priority ranking
        | --channel-priority: string@$CONDA_CHANNEL_PRIORITIES # Set channel priority mode (`strict`, `flexible`, `disabled`)
    )?
)

# Output, confirmation, and verbosity options shared across `conda`, `mamba`, and `micromamba`
export type conda-output-flags = (
    --json                                             # Report all output as machine-readable JSON
    --quiet(-q)                                        # Do not display progress bars
    --verbose(-v)*                                     # Increase output verbosity (`-v` info, `-vv` debug, `-vvv` trace)
    --yes(-y)                                          # Do not ask for interactive confirmation
    --dry-run                                          # Only display what would have been done
)

# Dependency solver mode options shared across `conda`, `mamba`, and `micromamba`
export type conda-solver-flags = (
    (
        --no-deps                                      # Do not install or update transitive dependencies
        | --only-deps                                  # Only install dependencies of the requested specs
    )?
    --no-pin                                           # Ignore pinned package specs
    --exclude-newer: string                            # Exclude packages uploaded after date/timestamp or duration
)

# Package cache cleanup targets shared across `conda`, `mamba`, and `micromamba`
export type conda-clean-flags = (
    --all(-a)                                          # Remove index cache, lock files, unused cache packages, and tarballs
    --index-cache(-i)                                  # Remove cached channel `repodata.json` index files
    --packages(-p)                                     # Remove unused extracted packages from writable package caches
    --tarballs(-t)                                     # Remove cached `.tar.bz2` and `.conda` package archives
    --force-pkgs-dirs(-f)                              # Remove all writable package cache directories completely
)

# Conda-specific extra channel and repodata flags
type conda-extra-channel-flags = (
    -O                                                 # Short alias for `--override-channels`
    --use-local                                        # Use locally built `conda-build` packages
    --repodata-fn*: string                             # Repodata filename(s) to fetch (e.g. `repodata.json`)
    --experimental*: string@$CONDA_EXPERIMENTAL        # Experimental repodata transport features (`jlap`, `lock`)
    --no-lock                                          # Disable package cache file locking
    --repodata-use-zst                                 # Check for `.json.zst` compressed repodata
    --repodata-use-shards                              # Enable CEP-16 sharded repodata fetching
)

# Conda-specific networking flags
type conda-networking-flags = (
    --use-index-cache(-C)                              # Use cached channel index files even if expired
    --insecure(-k)                                     # Allow `conda` to perform insecure SSL connections
    --offline                                          # Offline mode; do not connect to the Internet
)

# Conda-specific package linking and shortcut flags
type conda-package-link-flags = (
    --copy                                             # Install all packages using copies rather than hard-links
    (
        --shortcuts                                    # Install OS desktop/menu shortcuts
        | --no-shortcuts                               # Do not install OS desktop/menu shortcuts
    )?
    --shortcuts-only*: string                          # Install shortcuts only for these package name(s)
    --clobber                                          # Allow clobbering overlapping file paths between packages
)

# Conda-specific update modifier flags
type conda-update-modifier-flags = (
    (
        --freeze-installed                             # Do not update or change already-installed packages
        | --update-deps                                # Update transitive dependencies to latest compatible versions
        | --no-update-deps                             # Do not update transitive dependencies
        | --update-all(--all)                          # Update all installed packages in the environment
        | --update-specs                               # Update packages based on explicitly requested specs
    )?
    --satisfied-skip-solve(-S)                         # Exit early when requested specs are already satisfied
)

# Cross-platform, language-agnostic binary package and environment manager
@global
export extern conda [
    --help(-h)                                         # Show help message and exit
    --no-plugins                                       # Disable all third-party Conda plugins
]

# Show Conda version or help
export extern conda [
    (
        --version(-V)                                  # Show the conda version number and exit
        | --help(-h)                                   # Show help message and exit
    )
]

# Activate a Conda environment by name or prefix path
@example "Activate an existing environment named `myenv`" "conda activate myenv"
@example "Activate an existing environment located at custom path" "conda activate <path_to_myenv>"
@example "Stack `myenv` environment on top of a previous environment making libraries/commands/variables from both accessible" "conda activate --stack myenv"
@example "Start a clean environment `myenv` without stacking it making previous environment libraries/commands/variables not accessible" "conda activate --no-stack myenv"
@example "Display help" "conda activate -h"
@example "Activate an environment" "conda activate <environment_name>"
export extern "conda activate" [
    (
        --stack                                        # Stack environment onto `PATH` without deactivating current env
        | --no-stack                                   # Deactivate current environment before activating the new one
    )?
    env_name_or_prefix?: conda-env-or-prefix           # Environment name or prefix directory to activate (default: `base`)
]

# Deactivate the currently active Conda environment
export extern "conda deactivate" []

# Remove unused packages and caches
@example "Delete all temporary or unused files verbosely and say yes to all confirmations" "conda clean -avy"
@example "Delete only index cache, tarballs, and log files" "conda clean -itl"
@example "Delete only temporary cache files that could not be deleted earlier due to being in use" "conda clean -c <path_to_tempfiles>"
@example "Delete only unused packages" "conda clean -p"
@example "Force delete all writable packages" "conda clean -f"
@example "Display help" "conda clean -h"
@example "Delete unused packages and caches" "conda clean -a"
export extern "conda clean" [
    ...conda-clean-flags
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --console: string                                  # Select console reporter backend
    --tempfiles(-c)*: path                             # Remove temporary `.c~` / `.trash` files left behind in prefixes
    --logfiles(-l)                                     # Remove Conda log files
]

# List all available Conda built-in and plugin subcommands
export extern "conda commands" []

# Compare packages in a Conda environment against an `environment.yml` specification
@example "Compare packages in the current directory to packages from the file `file.yml`" "conda compare file.yml"
@example "Compare packages in environment named `myenv` to packages from the file `file.yml`" "conda compare -n myenv <path_to_file_yml>"
@example "Compare packages in environment `myenv` at custom path (i.e. prefix) to packages from the file `file.yml`" "conda compare -p <path_to_myenv> <path_to_file_yml>"
@example "Display help" "conda compare -h"
export extern "conda compare" [
    ...conda-target-env
    ...conda-output-flags
    file: path                                         # Path to the `environment.yml` file to compare against
]

# Modify configuration values in `.condarc`
@example "Show all configuration values" "conda config --show"
@example "Show current value of a configuration option" "conda config --show <config_option>"
@example "Set a configuration value" "conda config --set <key> <value>"
@example "Remove a configuration value" "conda config --remove <key> <value>"
@example "Append a value to an existing configuration key list" "conda config --append <key> <value>"
@example "Prepend a value to an existing configuration key list" "conda config --prepend <key> <value>"
@example "Describe given configuration option" "conda config --describe <config_option>"
export extern "conda config" [
    ...conda-output-flags
    (
        --system                                       # Write to the system `.condarc` file
        | --env                                        # Write to the active Conda environment's `.condarc` file
        | --file: path                                 # Write to an explicit `.condarc` file path
    )?
    --show?: ...conda-config-key                       # Display active configuration values (all or specified keys)
    --show-sources                                     # Display all identified configuration sources and their keys
    --validate                                         # Validate all loaded `.condarc` configuration files
    --describe?: ...conda-config-key                   # Describe configuration parameters (all or specified keys)
    --write-default                                    # Write the default configuration template to `.condarc`
    --get?: ...conda-config-key                        # Get active value and source of configuration key(s)
    --append*: (key: conda-config-key, value: string)  # Append a value to the end of a list configuration key
    --prepend*: (key: conda-config-key, value: string) # Prepend a value to the start of a list configuration key
    --add*: (key: conda-config-key, value: string)     # Alias for `--prepend` on a list configuration key
    --set*: (key: conda-config-key, value: string)     # Set a scalar boolean or string configuration key
    --remove*: (key: conda-config-key, value: string)  # Remove a specific value from a list configuration key
    --remove-key*: conda-config-key                    # Remove a configuration key completely
    --stdin                                            # Apply YAML configuration piped via standard input
]

# Create a new Conda environment from a list of specified packages
@example "Create a new environment named `py39`, install Python 3.9, NumPy v1.11 or above in it, and the latest stable version of SciPy" 'conda create -y -n py39 python=3.9 "numpy>=1.11" scipy'
@example "Create a new environment named `myenv` and install packages listed in files" "conda create -n myenv --file <file1_yml> --file <file2_yml>"
@example "Create a new environment at a custom path (i.e. prefix)" "conda create -p <path_to_myenv>"
@example "Make exact copy of an environment named `py39`" "conda create --clone py39 -n <py39-copy>"
@example "Display help" "conda create -h"
@example "Create a new environment, installing named packages into it" "conda create -n <environment_name> <python_3_9_matplotlib>"
@example "Initialise an environment" "conda create --name <environment_name>"
@example "Initialise an environment with python3.10" "conda create --name <environment_name> python=3.10"
@example "Clone an environment" "conda create --clone <old_environment_name> --name <new_environment_name>"
export extern "conda create" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-extra-channel-flags
    ...conda-solver-flags
    ...conda-networking-flags
    ...conda-package-link-flags
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --console: string                                  # Select console reporter backend
    --clone: conda-env-or-prefix                       # Existing environment name or path to clone
    --file(-f)*: path                                  # Read package specs from the given requirements or `@EXPLICIT` file(s)
    --download-only                                    # Populate package cache without extracting or linking an environment
    --show-channel-urls                                # Show channel URLs in transaction output
    --no-show-channel-urls                             # Hide channel URLs in transaction output
    --no-default-packages                              # Ignore `create_default_packages` listed in `.condarc`
    --solver: string@$CONDA_SOLVERS                    # Choose solver backend (`libmamba` or `classic`)
    --subdir(--platform): conda-platform               # Target platform subdir (`linux-64`, `osx-arm64`, ...)
    --dev                                              # Run `python -m conda` in development mode
    ...package_specs: string                           # Package specifications to install into the new environment
]

# Display a health report for a Conda environment and optionally fix issues
@example "Specify an environment by name" "conda doctor -n <environment_name>"
@example "Specify an environment by its path" "conda doctor -p <path_to_environment>"
@example "Enable verbose output (Note: the `-v` flag can be repeated to increase verbosity)" "conda doctor -v"
export extern "conda doctor" [
    ...conda-target-env
    ...conda-output-flags
    --list                                             # List all registered health checks and exit
    --fix(--heal)                                      # Attempt to fix detected environment health issues
]

# Create, export, list, remove, update, and configure Conda environments
export extern "conda env" []

# Create an environment based on an `environment.yml` definition file
@example "Create an environment from an environment file (YAML, TXT, etc.)" "conda env create -f <path_to_file>"
export extern "conda env create" [
    ...conda-target-env
    ...conda-networking-flags
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --console: string                                  # Select console reporter backend
    --file(-f): path                                   # Environment definition file (default: `environment.yml`)
    --force                                            # Replace existing environment if present
    --no-default-packages                              # Ignore `create_default_packages` from `.condarc`
    --solver: string@$CONDA_SOLVERS                    # Choose solver backend (`libmamba` or `classic`)
    --subdir(--platform): conda-platform               # Target platform subdir (`linux-64`, `osx-arm64`, ...)
    --env-spec(--environment-specifier): string        # Environment specifier plugin name
    remote_definition?: string                         # Optional `user/env` remote environment specification
]

# Export a Conda environment's specification
@example "Export an activated environment" "conda env export o> <environment.yml>"
@example "Export an activated environment, listing only manually installed packages (no dependencies)" "conda env export --from-history o> <environment.yml>"
export extern "conda env export" [
    ...conda-target-env
    ...conda-channel-flags
    -O                                                 # Short alias for `--override-channels`
    ...conda-output-flags
    --file(-f): path                                   # File path to write exported environment definition to
    --format: string@$CONDA_EXPORT_FORMATS             # Export file format
    --no-builds                                        # Omit build strings from package specifications
    --ignore-channels                                  # Do not include channel names with package specifications
    --from-history                                     # Export only explicitly requested specs from environment history
    --platform(--subdir)*: conda-platform              # Target platform(s) for multi-platform export
    --override-platforms                               # Override default platform selection during export
]

# List all known Conda environments
export extern "conda env list" [
    ...conda-output-flags
    --size                                             # Report total disk usage of each environment
]

# Remove an entire Conda environment
@example "Delete an environment and everything in it" "conda env remove -n <environment_name>"
@example "Remove an environment" "conda env remove --name <environment_name>"
@example "Or" "conda env remove --prefix <path/to/env>"
export extern "conda env remove" [
    ...conda-target-env
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --solver: string@$CONDA_SOLVERS                    # Choose solver backend (`libmamba` or `classic`)
    --all                                              # Remove all packages in the target environment
]

# Update the current environment based on an `environment.yml` file
@example "Update an environment based on an environment file" "conda env update -f <path_to_file> --prune"
export extern "conda env update" [
    ...conda-target-env
    ...conda-networking-flags
    ...conda-output-flags
    --file(-f): path                                   # Environment definition file (default: `environment.yml`)
    --prune                                            # Remove installed packages not listed in `environment.yml`
    --solver: string@$CONDA_SOLVERS                    # Choose solver backend (`libmamba` or `classic`)
    --env-spec(--environment-specifier): string        # Environment specifier plugin name
    remote_definition?: string                         # Optional `user/env` remote environment specification
]

# Configure per-environment settings and persistent environment variables
export extern "conda env config" []

# Interact with environment variables persisted inside a Conda environment
export extern "conda env config vars" []

# List persistent environment variables configured for a Conda environment
export extern "conda env config vars list" [
    ...conda-target-env
    ...conda-output-flags
]

# Set persistent `KEY=VALUE` environment variables on a Conda environment
@example "Set environment variables" "conda env config vars set <my_var>=<value>"
export extern "conda env config vars set" [
    ...conda-target-env
    ...conda-output-flags
    ...vars: conda-kv                                  # `KEY=VALUE` environment variable assignments
]

# Unset persistent environment variables from a Conda environment
export extern "conda env config vars unset" [
    ...conda-target-env
    ...conda-output-flags
    ...keys: string                                    # Environment variable names to unset
]

# Export a given environment (top-level `conda export` command)
@example "Export the current environment details to a `YAML` file" "conda export -f <path_to_environment_yaml>"
@example "Export details in a specific format" "conda export --format <environment-json_environment-yaml_explicit_json_reqs_requirements_txt_yaml_yml>"
@example "Target an environment by name" "conda export -n <environment_name>"
@example "Target an environment by its path" "conda export -p <path_to_environment>"
@example "Include a specific channel" "conda export -c <channel_name>"
export extern "conda export" [
    ...conda-target-env
    ...conda-channel-flags
    -O                                                 # Short alias for `--override-channels`
    ...conda-output-flags
    --file(-f): path                                   # Output file path
    --format: string@$CONDA_EXPORT_FORMATS             # Export format
    --no-builds                                        # Omit package build strings
    --ignore-channels                                  # Omit channel names
    --from-history                                     # Export only explicitly requested history specs
    --platform(--subdir)*: conda-platform              # Target platform(s) to export for
    --override-platforms                               # Ignore current host platform when `--platform` is given
]

# Display details about the current Conda installation and environments
@example "Show all information" "conda info -a"
@example "Display base environment path" "conda info --base"
@example "List all conda environments" "conda info -e"
@example "List environment variables" "conda info -s"
@example "Display list of channels with tokens exposed" "conda info --unsafe-channels"
export extern "conda info" [
    ...conda-output-flags
    --offline                                          # Run in offline mode
    --all(-a)                                          # Show all installation, environment, and system details
    --base                                             # Display path of the `base` environment
    --envs(-e)                                         # List all known Conda environments
    --system(-s)                                       # List environment variables of the host system
    --size                                             # Show disk sizes when listing environments
    --unsafe-channels                                  # Display channel URLs including embedded authentication tokens
]

# Initialize Conda for shell interaction
@example "Initialize a specific shell (if none is specified, defaults to `bash` for UNIX and `powershell` for Windows)" "conda init <zsh_bash_powershell_fish_tcsh_xonsh>"
@example "Initialize all available shells" "conda init --all"
@example "Initialize conda for all users on the system" "conda init --system"
@example "Don't initialize conda for the current user" "conda init --no-user"
@example "Add `condabin/` directory to `$PATH`" "conda init --condabin"
@example "Undo effects of the last `conda init`" "conda init --reverse"
export extern "conda init" [
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --all                                              # Initialize all currently available shells
    --install                                          # Install Conda shell wrapper scripts
    --condabin                                         # Add only `condabin/` to `PATH` without full shell hook
    (
        --user                                         # Initialize Conda for the current user (default)
        | --no-user                                    # Do not initialize for the current user
        | --system                                     # Initialize Conda for all users on the system
    )?
    --reverse                                          # Undo effects of a previous `conda init`
    --anaconda-prompt                                  # Add an Anaconda Prompt shortcut (Windows)
    --dev                                              # Configure shell to run Conda from a development checkout
    ...shells: string@$CONDA_SHELLS                    # Shell(s) to initialize
]

# Install a list of packages into a specified Conda environment
@example "Install one or more package into the currently active conda environment" "conda install <package1> <package2>"
@example "Install a single package into the currently active conda environment using channel conda-forge" "conda install -c conda-forge <package>"
@example "Install a single package into the currently active conda environment using channel conda-forge and ignoring other channels" "conda install -c conda-forge --override-channels <package>"
@example "Install a specific version of a package" "conda install <package>=<version>"
@example "Install a package into a specific environment" "conda install -n <environment> <package>"
@example "Update a package in the current environment" "conda install --upgrade <package>"
@example "Install a package and agree to the transactions without prompting" "conda install -y <package>"
@example "Install packages into the current environment" "conda install <python_3_4_numpy>"
@example "Install from a file" "conda install --file <requirements.txt>"
export extern "conda install" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-extra-channel-flags
    ...conda-solver-flags
    ...conda-update-modifier-flags
    ...conda-networking-flags
    ...conda-package-link-flags
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --console: string                                  # Select console reporter backend
    --revision: string                                 # Revert environment to the specified history revision number
    --file(-f)*: path                                  # Read package specs from the given requirements or `@EXPLICIT` file(s)
    --force-reinstall                                  # Ensure any user-requested package is reinstalled even if present
    --download-only                                    # Populate package cache without modifying the environment
    --override-frozen                                  # Override frozen environment protection marker
    --show-channel-urls                                # Show channel URLs in transaction output
    --no-show-channel-urls                             # Hide channel URLs in transaction output
    --solver: string@$CONDA_SOLVERS                    # Choose solver backend (`libmamba` or `classic`)
    --subdir(--platform): conda-platform               # Target platform subdir (`linux-64`, `osx-arm64`, ...)
    --dev                                              # Run `python -m conda` in development mode
    ...package_specs: string                           # Package specifications to install
]

# List installed packages in a Conda environment
@example "List packages in the named environment" "conda list -n <environment>"
@example "List packages installed in a given path" "conda list -p <path_to_environment>"
@example "Filter installed packages using `regex`" "conda list <regex>"
@example "Save packages for future use" "conda list -e o> <path_to_package-list_txt>"
@example "List all packages in an environment" "conda list --name <environment_name>"
export extern "conda list" [
    ...conda-target-env
    ...conda-output-flags
    --show-channel-urls                                # Show channel URLs alongside package rows
    --no-show-channel-urls                             # Hide channel URLs
    --reverse                                          # List installed packages in reverse alphabetical order
    --canonical(-c)                                    # Output canonical `dist_name` package identifiers only
    --full-name(-f)                                    # Match `<regex>` only against full package names (`^<regex>$`)
    --explicit                                         # Output `@EXPLICIT` package archive URLs for reproducible installs
    --md5                                              # Append `#<md5>` checksums to `--explicit` URLs
    --sha256                                           # Append `#<sha256>` checksums to `--explicit` URLs
    --export(-e)                                       # Output `package=version=build` lines usable by `conda create --file`
    --revisions(-r)                                    # List the environment's revision history
    --size                                             # Show disk usage per installed package
    --no-pip                                           # Omit packages installed solely via `pip`
    --auth                                             # Retain authentication credentials in `--explicit` URLs
    --fields: list<string>                             # Comma-separated metadata fields to display
    regex?: string                                     # Optional regular expression filtering package names
]

# Retrieve and display latest channel notices
@example "Include a specific channel" "conda notices -c <channel_name>"
@example "Ignore default and `.condarc` channels" "conda notices -c <channel_name> --override-channels"
export extern "conda notices" [
    ...conda-channel-flags
    -O                                                 # Short alias for `--override-channels`
    ...conda-networking-flags
    ...conda-output-flags
]

# Low-level Conda package utility for inspecting or bundling untracked files
@example "Get conda package from file" "conda package -w <path_to_file>"
@example "Remove all untracked files" "conda package -r"
@example "Display all untracked files" "conda package -u"
@example "Designate package name of the package being created" "conda package --pkg-name <name>"
@example "Designate package version of the package being created" "conda package --pkg-version <version>"
@example "Designate package build number of the package being created" "conda package --pkg-build <build_number>"
export extern "conda package" [
    ...conda-target-env
    ...conda-output-flags
    --which(-w)*: path                                 # Report which installed Conda package owns the given file path(s)
    --reset(-r)                                        # Remove all untracked files from the target environment
    --untracked(-u)                                    # Display all untracked files in the target environment
    --pkg-name: string                                 # Package name for bundling untracked files into an archive
    --pkg-version: string                              # Package version for bundling untracked files
    --pkg-build: string                                # Package build number/string for bundling untracked files
]

# Remove a list of packages from a specified Conda environment
@example "Remove `scipy` from the currently active environment" "conda remove scipy"
@example "Remove a list of packages from the specified environment" "conda remove -n <environment_name> <package1> <package2>"
@example "Remove all packages and the environment itself" "conda remove -n <environment_name> --all"
@example "Remove all packages, but keep the environment" "conda remove -n <environment_name> --all --keep-env"
export extern "conda remove(uninstall)" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-extra-channel-flags
    ...conda-networking-flags
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --console: string                                  # Select console reporter backend
    --all                                              # Remove all packages and delete the environment itself
    --keep-env                                         # With `--all`, remove all packages while keeping the empty prefix directory
    --features                                         # Remove tracked features instead of packages
    --force-remove(--force)                            # Remove package files without solving or removing dependents
    --no-pin                                           # Ignore pinned package specs
    --prune                                            # Prune orphaned dependencies no longer required
    --override-frozen                                  # Override frozen environment protection marker
    --solver: string@$CONDA_SOLVERS                    # Choose solver backend (`libmamba` or `classic`)
    --dev                                              # Run `python -m conda` in development mode
    ...package_names: conda-installed-pkg              # Installed package name(s) to remove
]

# Rename an existing Conda environment
@example "Rename an environment via its name" "conda rename -n <current_name> <new_name>"
@example "Rename an environment via its full path (i.e. prefix)" "conda rename -p <path_to_env> <new_name>"
export extern "conda rename" [
    ...conda-target-env
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --force                                            # Overwrite destination environment if it already exists
    destination: string                                # New name or destination prefix path for the environment
]

# Query package dependencies, reverse dependents, and channel metadata (conda-libmamba-solver)
export extern "conda repoquery" []

# List packages that depend on the given package (`whoneeds`)
@example "Show packages that depend on the specified package" "conda repoquery whoneeds <package>"
export extern "conda repoquery whoneeds" [
    ...conda-target-env
    ...conda-channel-flags
    -O                                                 # Short alias for `--override-channels`
    ...conda-networking-flags
    ...conda-output-flags
    --tree(-t)                                         # Format reverse dependencies as a hierarchy tree
    --recursive                                        # Show transitive reverse dependents recursively
    --remote                                           # Query remote channel repodata rather than the installed prefix
    --platform(--subdir): conda-platform               # Target platform subdir to query
    ...specs: conda-installed-pkg                      # Package name or MatchSpec to inspect
]

# List dependencies required by the given package (`depends`)
@example "Show dependencies of the specified package" "conda repoquery depends <package>"
export extern "conda repoquery depends" [
    ...conda-target-env
    ...conda-channel-flags
    -O                                                 # Short alias for `--override-channels`
    ...conda-networking-flags
    ...conda-output-flags
    --tree(-t)                                         # Format dependencies as a hierarchy tree
    --recursive                                        # Show transitive dependencies recursively
    --remote                                           # Query remote channel repodata rather than the installed prefix
    --platform(--subdir): conda-platform               # Target platform subdir to query
    ...specs: conda-installed-pkg                      # Package name or MatchSpec to inspect
]

# Search remote channels or local environment via libmamba repoquery
@example "Show available versions of the specified package" "conda repoquery search <package>"
export extern "conda repoquery search" [
    ...conda-target-env
    ...conda-channel-flags
    -O                                                 # Short alias for `--override-channels`
    ...conda-networking-flags
    ...conda-output-flags
    --pretty                                           # Display detailed single-package card view
    --local                                            # Search installed prefix packages instead of remote channels
    --platform(--subdir): conda-platform               # Target platform subdir to search
    ...specs: string                                   # Package glob or MatchSpec query
]

# Run an executable inside a Conda environment without interactive activation
@options-first
@example "Run a command in the currently active environment" "conda run <command>"
@example "Target an environment by name" "conda run -n <environment_name> <command>"
@example "Target an environment by its path (i.e. prefix)" "conda run -p <path_to_env> <command>"
export extern "conda run" [
    ...conda-target-env
    --verbose(-v)*                                     # Increase wrapper logging verbosity
    --dev                                              # Set `PYTHONPATH` to run Conda from development source
    --debug-wrapper-scripts                            # Print generated activation wrapper scripts for debugging
    --cwd: directory                                   # Change working directory before executing command
    --no-capture-output(-s --live-stream)              # Stream stdout and stderr live without buffering
    executable: string                                 # Executable command to run in the environment
    ...args: string                                    # Arguments passed directly to the executable
]

# Search for packages and display available versions and build metadata
@example "Search for a specific package" "conda search <package_name>"
@example "Search for a package along with its details" "conda search <package_name> -i"
@example "Search for packages containing `string` in the package name" 'conda search "*string*"'
@example "Search for specific version of the package" 'conda search "<package_name>>=<package_version>"'
@example "Search a package within a specific channel" "conda search <channel>::<package_name>"
@example "Search if package is installed in any local environments" "conda search --envs <package_name>"
export extern "conda search" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-extra-channel-flags
    ...conda-networking-flags
    ...conda-output-flags
    --envs                                             # Search all local environments instead of remote channels
    --info(-i)                                         # Provide detailed metadata about each matching package record
    --subdir(--platform): conda-platform               # Target platform subdir (`linux-64`, `osx-arm64`, ...)
    --skip-flexible-search                             # Do not fall back to `*query*` wildcard search on exact miss
    --canonical                                        # Output canonical package names only
    --full-name(-f)                                    # Match query against full package names only
    --names-only                                       # Output matching package names without version tables
    --outdated(-o)                                     # List installed packages with newer versions available
    --spec                                             # Treat positional argument strictly as a MatchSpec
    --reverse-dependency                               # Show packages that depend on the queried package
    query?: string                                     # Package name, wildcard pattern, or MatchSpec
]

# Update Conda packages to the latest compatible version
@example "Update all packages in the current environment" "conda update --all"
@example "Update a specific package in the current environment" "conda update <package_name>"
@example "Update conda itself in the base environment" "conda update -n base conda"
@example "Update packages while ignoring pinned packages" "conda update --no-pin"
@example "Update packages in offline mode" "conda update --offline"
export extern "conda update(upgrade)" [
    ...conda-target-env
    ...conda-channel-flags
    ...conda-extra-channel-flags
    ...conda-solver-flags
    ...conda-update-modifier-flags
    ...conda-networking-flags
    ...conda-package-link-flags
    ...conda-output-flags
    -d                                                 # Short alias for `--dry-run`
    --console: string                                  # Select console reporter backend
    --file(-f)*: path                                  # Read package specs to update from file(s)
    --force-reinstall                                  # Reinstall updated packages even if version matches
    --download-only                                    # Populate package cache without modifying the environment
    --override-frozen                                  # Override frozen environment protection marker
    --prune                                            # Remove orphaned dependencies no longer required
    --show-channel-urls                                # Show channel URLs in transaction output
    --no-show-channel-urls                             # Hide channel URLs in transaction output
    --solver: string@$CONDA_SOLVERS                    # Choose solver backend (`libmamba` or `classic`)
    --subdir(--platform): conda-platform               # Target platform subdir (`linux-64`, `osx-arm64`, ...)
    ...package_names: conda-installed-pkg              # Installed package name(s) to update
]

# Some examples are from tldr-pages (https://github.com/tldr-pages/tldr), under CC BY 4.0.
